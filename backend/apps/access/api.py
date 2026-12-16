from secrets import token_hex

from django.db import transaction
from django.http import FileResponse, HttpRequest
from django.utils import timezone
from ninja import Body, FileEx, FormEx, Router, UploadedFile
from ninja.errors import HttpError
from ninja.security import django_auth

from apps.audit.services import log_action
from apps.datasets import storage
from apps.datasets.models import Dataset
from apps.users.permissions import require_investigator, require_moderator, require_role

from .models import DatasetAccess, Download
from .proofs import validate_proof

router = Router(tags=['Acesso'])


def _access_dict(access):
    return {
        'access_id': access.access_id,
        'dataset_id': access.dataset_id,
        'dataset_name': access.dataset.name,
        'user_id': access.user_id,
        'user_name': access.user.nome,
        'status': access.status,
        'justification': access.justification,
        'proof_path': f'/api/v1/access/{access.access_id}/proof' if access.proof_path else None,
        'requested_at': access.requested_at,
        'decided_by': access.decided_by_id,
        'decided_at': access.decided_at,
        'decision_note': access.decision_note,
        'price': float(access.dataset.price),
    }


def _safe_file(rel, prefix):
    if not rel or not rel.startswith(f'storage/{prefix}/'):
        raise HttpError(404, 'Ficheiro não encontrado')
    root = (storage.storage_root() / prefix).resolve()
    path = storage.resolve(rel).resolve()
    if not path.is_relative_to(root) or not path.is_file():
        raise HttpError(404, 'Ficheiro não encontrado')
    return path


def _open_file(rel, prefix):
    path = _safe_file(rel, prefix)
    try:
        return path, path.open('rb')
    except OSError:
        raise HttpError(404, 'Ficheiro não encontrado') from None


@router.post('/datasets/{dataset_id}', auth=django_auth)
def request_access(
    request: HttpRequest,
    dataset_id: int,
    justification: FormEx[str],
    proof: FileEx[UploadedFile | None] = None,
):
    user = require_investigator(request)
    if not justification.strip():
        raise HttpError(400, 'A justificação é obrigatória')
    proof_data = validate_proof(proof) if proof is not None else None
    new_path = None
    created_file = False
    try:
        with transaction.atomic():
            try:
                dataset = Dataset.objects.select_for_update().get(
                    dataset_id=dataset_id, status='publicado'
                )
            except Dataset.DoesNotExist:
                raise HttpError(404, 'Dataset não encontrado') from None
            if dataset.visibility != 'privado':
                raise HttpError(400, 'Datasets públicos não geram pedidos de acesso')
            if dataset.owner_id == user.user_id:
                raise HttpError(400, 'O proprietário já tem acesso ao dataset')
            paid = dataset.price > 0
            if paid and proof_data is None:
                raise HttpError(400, 'O comprovativo de pagamento é obrigatório')
            if not paid and proof_data is not None:
                raise HttpError(400, 'Este dataset não exige comprovativo')

            access = DatasetAccess.objects.select_for_update().filter(
                dataset=dataset, user=user
            ).first()
            if access and access.status in ('pendente', 'em_validacao'):
                raise HttpError(409, 'Já existe um pedido ativo para este dataset')
            if access and access.status == 'aprovado':
                raise HttpError(409, 'Já tens acesso permanente a este dataset')

            status = 'em_validacao' if paid else 'pendente'
            if access is None:
                access = DatasetAccess.objects.create(
                    dataset=dataset, user=user, status=status, justification=justification.strip()
                )
            else:
                access.status = status
                access.justification = justification.strip()
                access.requested_at = timezone.now()
                access.decided_by = None
                access.decided_at = None
                access.decision_note = None
                access.proof_path = None

            if proof_data is not None:
                extension, content = proof_data
                rel = f'storage/payments/{user.user_id}/{access.access_id}_{token_hex(16)}{extension}'
                new_path = storage.resolve(rel)
                new_path.parent.mkdir(parents=True, exist_ok=True)
                with new_path.open('xb') as output:
                    created_file = True
                    output.write(content)
                access.proof_path = rel
            access.save()
    except Exception:
        if created_file:
            new_path.unlink(missing_ok=True)
        raise

    log_action(user.email, 'acesso_pedido', f'access_id={access.access_id} dataset_id={dataset_id}')
    return _access_dict(access)


@router.get('/mine', auth=django_auth)
def my_access_requests(request: HttpRequest):
    user = require_investigator(request)
    items = DatasetAccess.objects.filter(user=user).select_related('dataset', 'user')
    return [_access_dict(item) for item in items.order_by('-requested_at')]


@router.get('/contributor', auth=django_auth)
def contributor_access_requests(request: HttpRequest):
    user = require_role(request, 'contribuidor')
    items = DatasetAccess.objects.filter(
        dataset__owner=user,
        dataset__visibility='privado',
        dataset__price=0,
    ).select_related('dataset', 'user')
    return [_access_dict(item) for item in items.order_by('-requested_at')]


@router.get('/pending', auth=django_auth)
def pending_access(request: HttpRequest, include_decided: bool = False):
    from django.db.models import Q

    user = require_role(request, 'moderador', 'contribuidor')
    query = Q(pk__in=[])
    if user.has_role('moderador'):
        if include_decided:
            query |= Q(dataset__price__gt=0)
        else:
            query |= Q(status='em_validacao')
    if user.has_role('contribuidor'):
        query |= Q(status='pendente', dataset__owner=user, dataset__price=0)
    items = DatasetAccess.objects.filter(query).select_related('dataset', 'user')
    return [_access_dict(item) for item in items.order_by('-requested_at' if include_decided else 'requested_at')]


@router.post('/{access_id}/decision', auth=django_auth)
def decide_access(request: HttpRequest, access_id: int, payload: Body[dict]):
    user = require_role(request, 'moderador', 'contribuidor')
    decision = payload.get('decision')
    note = payload.get('decision_note')
    if decision not in ('aprovado', 'rejeitado'):
        raise HttpError(400, "decision tem de ser 'aprovado' ou 'rejeitado'")
    if not isinstance(note, str) or not note.strip():
        raise HttpError(400, 'A nota de decisão é obrigatória')

    with transaction.atomic():
        try:
            access = DatasetAccess.objects.select_for_update().select_related('dataset').get(
                access_id=access_id
            )
        except DatasetAccess.DoesNotExist:
            raise HttpError(404, 'Pedido não encontrado') from None
        if access.status == 'pendente' and access.dataset.price == 0:
            if not user.has_role('contribuidor') or access.dataset.owner_id != user.user_id:
                raise HttpError(403, 'Só o contribuidor proprietário pode decidir este pedido')
        elif access.status == 'em_validacao':
            require_moderator(request)
        else:
            raise HttpError(409, 'Este pedido já foi decidido')
        access.status = decision
        access.decided_by = user
        access.decided_at = timezone.now()
        access.decision_note = note.strip()
        access.save(update_fields=['status', 'decided_by', 'decided_at', 'decision_note'])

    log_action(user.email, f'acesso_{decision}', f'access_id={access_id}')
    return _access_dict(access)


@router.get('/{access_id}/proof', auth=django_auth)
def access_proof(request: HttpRequest, access_id: int):
    user = require_role(request, 'investigador', 'moderador')
    try:
        access = DatasetAccess.objects.get(access_id=access_id)
    except DatasetAccess.DoesNotExist:
        raise HttpError(404, 'Pedido não encontrado') from None
    if not (user.has_role('moderador') or
            (user.has_role('investigador') and access.user_id == user.user_id)):
        raise HttpError(403, 'Não tem permissão para consultar o comprovativo')
    path, handle = _open_file(access.proof_path, 'payments')
    response = FileResponse(handle, as_attachment=True, filename=path.name)
    response['X-Content-Type-Options'] = 'nosniff'
    response['Cache-Control'] = 'private, no-store'
    return response


def _authorized_dataset(request, dataset_id):
    user = require_investigator(request)
    try:
        dataset = Dataset.objects.get(dataset_id=dataset_id, status='publicado')
    except Dataset.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado') from None
    allowed = dataset.owner_id == user.user_id or dataset.visibility == 'publico'
    if dataset.visibility == 'privado' and not allowed:
        allowed = DatasetAccess.objects.filter(dataset=dataset, user=user, status='aprovado').exists()
    if not allowed:
        raise HttpError(403, 'Não tens acesso a este dataset')
    return user, dataset


@router.get('/datasets/{dataset_id}/download', auth=django_auth)
def download_dataset(request: HttpRequest, dataset_id: int):
    _, dataset = _authorized_dataset(request, dataset_id)
    path = _safe_file(dataset.file_path, 'datasets')
    return {
        'dataset_id': dataset_id,
        'filename': path.name,
        'download_url': f'/api/v1/access/datasets/{dataset_id}/file',
    }


@router.get('/datasets/{dataset_id}/file', auth=django_auth)
def dataset_file(request: HttpRequest, dataset_id: int):
    user, dataset = _authorized_dataset(request, dataset_id)
    path, handle = _open_file(dataset.file_path, 'datasets')
    try:
        with transaction.atomic():
            Download.objects.create(dataset=dataset, user=user)
            log_action(user.email, 'dataset_download', f'dataset_id={dataset_id}')
        response = FileResponse(handle, as_attachment=True, filename=path.name)
        response['X-Content-Type-Options'] = 'nosniff'
        return response
    except Exception:
        handle.close()
        raise

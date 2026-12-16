from pathlib import Path

from django.db import transaction
from django.db.models import Q
from django.http import FileResponse, HttpRequest
from django.utils import timezone
from ninja import Body, FileEx, FormEx, Router, UploadedFile
from ninja.errors import HttpError
from ninja.security import django_auth

from apps.access.models import Download
from apps.audit.services import log_action
from apps.datasets import storage
from apps.datasets.models import Dataset
from apps.users.models import User
from apps.users.permissions import (
    require_contributor,
    require_investigator,
    require_moderator,
)

from .models import Certification, Message, Report, Review

router = Router(tags=['Moderação e interação'])

MAX_EVIDENCE_BYTES = 10 * 1024 * 1024
EVIDENCE_EXTENSIONS = {'.pdf', '.png', '.jpg', '.jpeg'}


@router.post('/datasets/{dataset_id}/reviews', auth=django_auth)
def create_review(request: HttpRequest, dataset_id: int, payload: Body[dict]):
    user = require_investigator(request)
    rating = payload.get('rating')
    if rating not in (-1, 0, 1):
        raise HttpError(400, 'rating tem de ser -1, 0 ou 1')
    try:
        dataset = Dataset.objects.get(dataset_id=dataset_id, status='publicado')
    except Dataset.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado') from None
    if not Download.objects.filter(dataset=dataset, user=user).exists():
        raise HttpError(403, 'Só podes avaliar um dataset que já descarregaste')
    if Review.objects.filter(dataset=dataset, user=user).exists():
        raise HttpError(409, 'Já avaliaste este dataset')
    review = Review.objects.create(
        dataset=dataset,
        user=user,
        rating=rating,
        comment=(payload.get('comment') or '').strip()[:500] or None,
    )
    return {
        'review_id': review.review_id,
        'dataset_id': dataset_id,
        'rating': review.rating,
        'comment': review.comment,
        'created_at': review.created_at,
    }


@router.post('/reports', auth=django_auth)
def create_report(request: HttpRequest, payload: Body[dict]):
    user = require_investigator(request)
    dataset_id = payload.get('dataset_id')
    target_user_id = payload.get('target_user_id')
    category = payload.get('category')
    description = (payload.get('description') or '').strip()
    categories = {'ficheiro_corrompido', 'metadados_incorretos', 'dados_falsos', 'privacidade', 'comportamento'}
    if category not in categories:
        raise HttpError(400, 'Categoria inválida')
    if not description:
        raise HttpError(400, 'A descrição é obrigatória')
    if not dataset_id and not target_user_id:
        raise HttpError(400, 'Indica um dataset ou um utilizador')
    dataset = Dataset.objects.filter(dataset_id=dataset_id).first() if dataset_id else None
    target = User.objects.filter(user_id=target_user_id).first() if target_user_id else None
    if dataset_id and dataset is None:
        raise HttpError(404, 'Dataset não encontrado')
    if target_user_id and target is None:
        raise HttpError(404, 'Utilizador não encontrado')
    report = Report.objects.create(
        reporter=user, dataset=dataset, target_user=target,
        category=category, description=description,
    )
    log_action(user.email, 'report_criado', f'report_id={report.report_id}')
    return {'report_id': report.report_id, 'status': report.status}


@router.get('/reports', auth=django_auth)
def list_reports(request: HttpRequest, include_closed: bool = False):
    require_moderator(request)
    qs = Report.objects.all() if include_closed else Report.objects.filter(status__in=('aberto', 'em_analise'))
    items = qs.select_related(
        'dataset', 'reporter', 'target_user', 'resolved_by'
    ).order_by('-created_at' if include_closed else 'created_at')
    return [{
        'report_id': item.report_id,
        'dataset_id': item.dataset_id,
        'dataset_name': item.dataset.name if item.dataset else None,
        'dataset_owner_id': item.dataset.owner_id if item.dataset else None,
        'target_user_id': item.target_user_id,
        'target_user_name': item.target_user.nome if item.target_user else None,
        'reporter_name': item.reporter.nome,
        'category': item.category,
        'description': item.description,
        'status': item.status,
        'resolution_note': item.resolution_note,
        'resolved_at': item.resolved_at,
        'created_at': item.created_at,
    } for item in items]


@router.post('/reports/{report_id}/review', auth=django_auth)
def mark_report_in_review(request: HttpRequest, report_id: int):
    user = require_moderator(request)
    with transaction.atomic():
        try:
            report = Report.objects.select_for_update().get(report_id=report_id)
        except Report.DoesNotExist:
            raise HttpError(404, 'Report não encontrado') from None
        if report.status not in ('aberto', 'em_analise'):
            raise HttpError(409, 'Este report já foi resolvido')
        report.status = 'em_analise'
        report.save(update_fields=['status'])
    log_action(user.email, 'report_em_analise', f'report_id={report_id}')
    return {'report_id': report_id, 'status': report.status}


@router.post('/reports/{report_id}/decision', auth=django_auth)
def decide_report(request: HttpRequest, report_id: int, payload: Body[dict]):
    user = require_moderator(request)
    decision = payload.get('decision')
    note = (payload.get('resolution_note') or '').strip()
    if decision not in ('resolvido', 'rejeitado'):
        raise HttpError(400, "decision tem de ser 'resolvido' ou 'rejeitado'")
    if not note:
        raise HttpError(400, 'A nota de resolução é obrigatória')
    with transaction.atomic():
        try:
            report = Report.objects.select_for_update().get(report_id=report_id)
        except Report.DoesNotExist:
            raise HttpError(404, 'Report não encontrado') from None
        if report.status not in ('aberto', 'em_analise'):
            raise HttpError(409, 'Este report já foi resolvido')
        report.status = decision
        report.resolved_by = user
        report.resolved_at = timezone.now()
        report.resolution_note = note
        report.save()
        if payload.get('unpublish') and report.dataset:
            report.dataset.status = 'escondido'
            report.dataset.save(update_fields=['status', 'updated_at'])
            log_action(user.email, 'dataset_despublicado', f'dataset_id={report.dataset_id}')
    log_action(user.email, f'report_{decision}', f'report_id={report_id}')
    return {'report_id': report_id, 'status': report.status}


@router.post('/datasets/{dataset_id}/certifications', auth=django_auth)
def request_certification(
    request: HttpRequest,
    dataset_id: int,
    robot_desc: FormEx[str],
    env_desc: FormEx[str],
    real_robot: FormEx[bool],
    not_simulated: FormEx[bool],
    evidence: FileEx[UploadedFile | None] = None,
):
    user = require_contributor(request)
    try:
        dataset = Dataset.objects.get(dataset_id=dataset_id, owner=user, status='publicado')
    except Dataset.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado ou não és o proprietário') from None
    if not robot_desc.strip() or not env_desc.strip():
        raise HttpError(400, 'Descrição do robô e do ambiente são obrigatórias')
    if not real_robot or not not_simulated:
        raise HttpError(400, 'Confirma que os dados vêm de um robô real e não são simulados')
    if evidence is None:
        raise HttpError(400, 'A evidência da recolha é obrigatória')
    if Certification.objects.filter(dataset=dataset, status='pendente').exists():
        raise HttpError(409, 'Já existe um pedido de certificação pendente')
    if evidence.size > MAX_EVIDENCE_BYTES:
        raise HttpError(413, 'A evidência excede 10 MB')
    if Path(evidence.name).suffix.lower() not in EVIDENCE_EXTENSIONS:
        raise HttpError(400, 'Evidência tem de ser PDF, PNG ou JPG')

    cert = Certification.objects.create(
        dataset=dataset, robot_desc=robot_desc.strip(), env_desc=env_desc.strip()
    )
    rel = f'storage/evidence/{user.user_id}/{cert.cert_id}_{Path(evidence.name).name}'
    path = storage.resolve(rel)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(evidence.read())
    cert.evidence_path = rel
    cert.save(update_fields=['evidence_path'])
    log_action(user.email, 'certificacao_pedida', f'cert_id={cert.cert_id}')
    return {'cert_id': cert.cert_id, 'status': cert.status}


@router.get('/certifications', auth=django_auth)
def list_certifications(request: HttpRequest, include_decided: bool = False):
    require_moderator(request)
    qs = Certification.objects.all() if include_decided else Certification.objects.filter(status='pendente')
    items = qs.select_related('dataset', 'dataset__owner', 'decided_by')
    return [{
        'cert_id': item.cert_id,
        'dataset_id': item.dataset_id,
        'dataset_name': item.dataset.name,
        'owner_name': item.dataset.owner.nome,
        'status': item.status,
        'robot_desc': item.robot_desc,
        'env_desc': item.env_desc,
        'evidence_path': item.evidence_path,
        'requested_at': item.requested_at,
        'decided_at': item.decided_at,
        'decision_note': item.decision_note,
    } for item in items.order_by('-requested_at' if include_decided else 'requested_at')]


@router.post('/certifications/{cert_id}/decision', auth=django_auth)
def decide_certification(request: HttpRequest, cert_id: int, payload: Body[dict]):
    user = require_moderator(request)
    decision = payload.get('decision')
    note = (payload.get('decision_note') or '').strip()
    if decision not in ('aprovado', 'rejeitado'):
        raise HttpError(400, "decision tem de ser 'aprovado' ou 'rejeitado'")
    if not note:
        raise HttpError(400, 'A nota de decisão é obrigatória')
    with transaction.atomic():
        try:
            cert = Certification.objects.select_for_update().get(cert_id=cert_id)
        except Certification.DoesNotExist:
            raise HttpError(404, 'Certificação não encontrada') from None
        if cert.status != 'pendente':
            raise HttpError(409, 'Esta certificação já foi decidida')
        cert.status = decision
        cert.decided_by = user
        cert.decided_at = timezone.now()
        cert.decision_note = note
        cert.save()
    log_action(user.email, f'certificacao_{decision}', f'cert_id={cert_id}')
    return {'cert_id': cert_id, 'status': cert.status}


@router.get('/certifications/{cert_id}/evidence', auth=django_auth)
def certification_evidence(request: HttpRequest, cert_id: int):
    user = require_moderator(request)
    try:
        cert = Certification.objects.select_related('dataset').get(cert_id=cert_id)
    except Certification.DoesNotExist:
        raise HttpError(404, 'Certificação não encontrada') from None
    rel = cert.evidence_path
    if not rel or not rel.startswith(f'storage/evidence/{cert.dataset.owner_id}/'):
        raise HttpError(404, 'Evidência não encontrada')
    root = (storage.storage_root() / 'evidence').resolve()
    path = storage.resolve(rel).resolve()
    if not path.is_relative_to(root) or not path.is_file():
        raise HttpError(404, 'Evidência não encontrada')
    try:
        handle = path.open('rb')
    except OSError:
        raise HttpError(404, 'Evidência não encontrada') from None
    log_action(user.email, 'evidencia_certificacao_consultada', f'cert_id={cert_id}')
    response = FileResponse(handle, as_attachment=True, filename=path.name)
    response['X-Content-Type-Options'] = 'nosniff'
    response['Cache-Control'] = 'private, no-store'
    return response


@router.post('/reviews/{review_id}/visibility', auth=django_auth)
def moderate_review(request: HttpRequest, review_id: int, payload: Body[dict]):
    user = require_moderator(request)
    try:
        review = Review.objects.get(review_id=review_id)
    except Review.DoesNotExist:
        raise HttpError(404, 'Review não encontrada') from None
    review.hidden = bool(payload.get('hidden', True))
    review.save(update_fields=['hidden'])
    log_action(user.email, 'review_moderada', f'review_id={review_id} hidden={review.hidden}')
    return {'review_id': review_id, 'hidden': review.hidden}


@router.post('/users/{user_id}/flag', auth=django_auth)
def flag_user(request: HttpRequest, user_id: int):
    user = require_moderator(request)
    try:
        target = User.objects.get(user_id=user_id)
    except User.DoesNotExist:
        raise HttpError(404, 'Utilizador não encontrado') from None
    flags = target.flag_set | {'sinalizado'}
    target.flags = ','.join(sorted(flags))
    target.save(update_fields=['flags'])
    log_action(user.email, 'utilizador_sinalizado', f'user_id={user_id}')
    return {'user_id': user_id, 'flags': target.flags}


@router.get('/messages', auth=django_auth)
def conversations(request: HttpRequest):
    user = request.auth
    messages = Message.objects.filter(Q(sender=user) | Q(receiver=user)).select_related(
        'sender', 'receiver', 'dataset'
    ).order_by('-created_at')
    return [{
        'message_id': item.message_id,
        'dataset_id': item.dataset_id,
        'dataset_name': item.dataset.name if item.dataset else None,
        'sender_id': item.sender_id,
        'sender_name': item.sender.nome,
        'receiver_id': item.receiver_id,
        'receiver_name': item.receiver.nome,
        'parent_id': item.parent_id,
        'body': item.body,
        'created_at': item.created_at,
        'read_at': item.read_at,
    } for item in messages]


@router.post('/messages', auth=django_auth)
def send_message(request: HttpRequest, payload: Body[dict]):
    user = request.auth
    try:
        receiver = User.objects.get(user_id=payload.get('receiver_id'))
    except (User.DoesNotExist, TypeError):
        raise HttpError(404, 'Destinatário não encontrado') from None
    if receiver.user_id == user.user_id:
        raise HttpError(400, 'Não podes enviar mensagem a ti próprio')
    body = (payload.get('body') or '').strip()
    if not body:
        raise HttpError(400, 'A mensagem não pode estar vazia')
    dataset = None
    if payload.get('dataset_id'):
        dataset = Dataset.objects.filter(dataset_id=payload['dataset_id']).first()
        if dataset is None:
            raise HttpError(404, 'Dataset não encontrado')
    parent = None
    if payload.get('parent_id'):
        parent = Message.objects.filter(message_id=payload['parent_id']).first()
        if parent is None:
            raise HttpError(404, 'Mensagem original não encontrada')
        if {parent.sender_id, parent.receiver_id} != {user.user_id, receiver.user_id}:
            raise HttpError(400, 'A mensagem original pertence a outra conversa')
    message = Message.objects.create(
        sender=user, receiver=receiver, dataset=dataset, parent=parent, body=body
    )
    return {'message_id': message.message_id, 'created_at': message.created_at}


@router.post('/messages/{message_id}/read', auth=django_auth)
def mark_message_read(request: HttpRequest, message_id: int):
    try:
        message = Message.objects.get(message_id=message_id, receiver=request.auth)
    except Message.DoesNotExist:
        raise HttpError(404, 'Mensagem não encontrada') from None
    if message.read_at is None:
        message.read_at = timezone.now()
        message.save(update_fields=['read_at'])
    return {'message_id': message_id, 'read_at': message.read_at}

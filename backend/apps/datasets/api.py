"""API de datasets: upload/validação de CSV e criação de dataset (WF 07)."""

from __future__ import annotations

from django.db import connection, transaction
from django.http import HttpRequest
from django.utils import timezone
from ninja import FileEx, Router, UploadedFile
from ninja.errors import HttpError
from ninja.security import django_auth

from apps.access.models import DatasetAccess
from apps.audit.services import log_action
from apps.moderation.models import Certification, Review
from apps.users.permissions import require_contributor

from . import drafts, storage
from .domain.csv_validation import build_preview, validate_csv
from .models import Dataset, DatasetSensor, Tag
from .schemas import (
    CsvErrorOut,
    DatasetCreateIn,
    DatasetDraftIn,
    DatasetOut,
    UploadValidationOut,
)

router = Router(tags=['Datasets'])

MAX_CSV_BYTES = 50 * 1024 * 1024  # 50 MB


def _require_contributor(request: HttpRequest):
    return require_contributor(request)


@router.post('/upload', auth=django_auth, response=UploadValidationOut)
def upload_csv(request: HttpRequest, file: FileEx[UploadedFile]):
    """Valida o CSV (SYS-1), guarda em staging e devolve preview_json + nota Q."""
    user = _require_contributor(request)

    if not file.name.lower().endswith('.csv'):
        raise HttpError(400, 'O ficheiro tem de ter extensão .csv')
    if file.size > MAX_CSV_BYTES:
        raise HttpError(413, 'O ficheiro excede o limite de 50 MB')

    data = file.read()
    report = validate_csv(data)

    token = None
    if report.valid:
        token = storage.new_token()
        storage.write_staging(
            user.user_id,
            token,
            file.name,
            data,
            {
                'quality': report.quality,
                'metrics': report.metrics,
                'preview': report.preview,
                'warnings': report.warnings,
            },
        )

    return {
        'token': token,
        'filename': file.name,
        'size': len(data),
        'valid': report.valid,
        'errors': [
            CsvErrorOut(line=e.line, column=e.column, message=e.message)
            for e in report.errors
        ],
        'warnings': report.warnings,
        'columns': report.columns,
        'total_rows': report.total_rows,
        'preview_json': report.preview,
        'quality': report.quality,
        'metrics': report.metrics,
    }


@router.get('/drafts', auth=django_auth)
def list_dataset_drafts(request: HttpRequest):
    user = _require_contributor(request)
    return [
        _include_staged_upload(user.user_id, draft)
        for draft in drafts.list_drafts(user.user_id)
    ]


@router.get('/drafts/{draft_id}', auth=django_auth)
def get_dataset_draft(request: HttpRequest, draft_id: str):
    user = _require_contributor(request)
    draft = drafts.get_draft(user.user_id, draft_id)
    if draft is None:
        raise HttpError(404, 'Rascunho não encontrado')
    return _include_staged_upload(user.user_id, draft, include_dataset=True)


def _include_staged_upload(
    user_id: int, draft: dict, include_dataset: bool = False
) -> dict:
    token = draft.get('upload_token')
    meta = storage.read_staging_meta(user_id, token) if token else None
    source = storage.resolve(storage.staging_rel_path(user_id, token)) if meta else None
    upload = None
    if meta and source and source.is_file():
        upload = {
            'token': token,
            'filename': meta.get('filename', 'dataset.csv'),
            'size': source.stat().st_size,
            'valid': True,
            'errors': [],
            'warnings': meta.get('warnings', []),
            'total_rows': meta.get('preview', {}).get('total_rows', 0),
            'preview_json': meta.get('preview', {}),
            'quality': meta.get('quality', 0),
            'metrics': meta.get('metrics', {}),
        }
    response = {**draft, 'upload': upload}
    if include_dataset and draft.get('dataset_id') is not None:
        try:
            dataset = Dataset.objects.get(dataset_id=draft['dataset_id'], owner_id=user_id)
        except Dataset.DoesNotExist:
            response['dataset'] = None
        else:
            response['dataset'] = _dataset_edit_dict(dataset)
    return response


def _dataset_edit_dict(dataset: Dataset) -> dict:
    return {
        'dataset_id': dataset.dataset_id,
        'name': dataset.name,
        'dataset_version': dataset.dataset_version,
        'description': dataset.description,
        'visibility': dataset.visibility,
        'price': str(dataset.price),
        'sample_rate': str(dataset.sample_rate) if dataset.sample_rate is not None else '',
        'device_model': dataset.device_model or '',
        'connection': dataset.connection,
        'tags': list(dataset.dataset_tags.select_related('tag').values_list('tag__name', flat=True)),
        'sensors': list(dataset.sensors.values('model', 'position', 'details')),
    }


@router.put('/drafts/{draft_id}', auth=django_auth)
def update_dataset_draft(request: HttpRequest, draft_id: str, payload: DatasetDraftIn):
    user = _require_contributor(request)
    existing = drafts.get_draft(user.user_id, draft_id)
    if existing is None:
        raise HttpError(404, 'Rascunho não encontrado')
    if payload.draft_id not in (None, draft_id):
        raise HttpError(400, 'O identificador do rascunho não corresponde ao URL')
    return _save_draft(user.user_id, payload, draft_id, existing)


@router.post('/drafts', auth=django_auth)
def create_dataset_draft(request: HttpRequest, payload: DatasetDraftIn):
    user = _require_contributor(request)
    if payload.draft_id:
        raise HttpError(400, 'Não envies draft_id ao criar um rascunho')
    return _save_draft(user.user_id, payload)


def _save_draft(
    user_id: int,
    payload: DatasetDraftIn,
    draft_id: str | None = None,
    existing: dict | None = None,
):
    if not 1 <= payload.step <= 4:
        raise HttpError(400, 'Passo do rascunho inválido')
    metadata = payload.metadata
    allowed_metadata = {
        'name', 'dataset_version', 'description', 'visibility', 'price',
        'sample_rate', 'device_model', 'connection', 'tags',
    }
    if set(metadata) - allowed_metadata:
        raise HttpError(400, 'Metadados inválidos')
    token = payload.upload_token
    if token and not storage.read_staging_meta(user_id, token):
        raise HttpError(400, 'O upload associado ao rascunho não existe')
    old_token = existing.get('upload_token') if existing else None
    dataset_id = payload.dataset_id
    if dataset_id is not None:
        if not Dataset.objects.filter(dataset_id=dataset_id, owner_id=user_id).exists():
            raise HttpError(404, 'Dataset não encontrado')
        if existing and existing.get('dataset_id') not in (None, dataset_id):
            raise HttpError(400, 'O dataset associado ao rascunho não pode ser alterado')
    elif existing:
        dataset_id = existing.get('dataset_id')
    saved = drafts.save_draft(user_id, draft_id, {
        'dataset_id': dataset_id,
        'step': payload.step,
        'metadata': metadata,
        'sensors': [sensor.model_dump() for sensor in payload.sensors],
        'upload_token': token,
        'real_data': payload.real_data,
        'accept_requests': payload.accept_requests,
        'updated_at': timezone.now().isoformat(),
    })
    if old_token and old_token != token:
        storage.delete_staging(user_id, old_token)
    return saved


@router.delete('/drafts/{draft_id}', auth=django_auth)
def delete_dataset_draft(request: HttpRequest, draft_id: str):
    user = _require_contributor(request)
    draft = drafts.get_draft(user.user_id, draft_id)
    if draft is None or not drafts.delete_draft(user.user_id, draft_id):
        raise HttpError(404, 'Rascunho não encontrado')
    if draft.get('upload_token'):
        storage.delete_staging(user.user_id, draft['upload_token'])
    return {'success': True}


@router.post('', auth=django_auth, response=DatasetOut)
def create_dataset(request: HttpRequest, payload: DatasetCreateIn):
    """Cria o dataset a partir do upload validado (passo 4 do assistente)."""
    user = _require_contributor(request)

    if payload.visibility not in ('publico', 'privado'):
        raise HttpError(400, "visibility tem de ser 'publico' ou 'privado'")
    if payload.connection not in ('wired', 'wireless'):
        raise HttpError(400, "connection tem de ser 'wired' ou 'wireless'")
    if payload.visibility == 'publico' and payload.price != 0:
        raise HttpError(400, 'Um dataset público não pode ter preço')
    if payload.price < 0:
        raise HttpError(400, 'O preço não pode ser negativo')
    if not payload.sensors:
        raise HttpError(400, 'É necessário pelo menos um sensor')
    if not payload.tags:
        raise HttpError(400, 'É necessária pelo menos uma tag')
    if len(payload.description) < 100:
        raise HttpError(400, 'A descrição tem de ter pelo menos 100 caracteres')

    meta = storage.read_staging_meta(user.user_id, payload.upload_token)
    if meta is None:
        raise HttpError(400, 'Upload inválido ou expirado; volte a carregar o CSV')
    if payload.draft_id:
        draft = drafts.get_draft(user.user_id, payload.draft_id)
        if draft is None:
            raise HttpError(404, 'Rascunho não encontrado')
        if draft.get('dataset_id') is not None:
            raise HttpError(400, 'Este rascunho destina-se a atualizar um dataset existente')

    with transaction.atomic():
        dataset = Dataset.objects.create(
            owner=user,
            name=payload.name,
            description=payload.description,
            dataset_version=payload.dataset_version,
            visibility=payload.visibility,
            status='publicado',
            price=payload.price,
            sample_rate=payload.sample_rate,
            device_model=payload.device_model,
            connection=payload.connection,
            file_path='',
            preview_json=meta.get('preview'),
        )

        rel_path, _ = storage.promote_staging(
            user.user_id, payload.upload_token, dataset.dataset_id
        )
        dataset.file_path = rel_path
        dataset.save(update_fields=['file_path'])

        DatasetSensor.objects.bulk_create(
            [
                DatasetSensor(
                    dataset=dataset,
                    model=s.model,
                    position=s.position,
                    details=s.details,
                )
                for s in payload.sensors
            ]
        )

        for tag_name in payload.tags:
            tag, _ = Tag.objects.get_or_create(name=tag_name.strip()[:60])
            with connection.cursor() as cursor:
                cursor.execute(
                    'INSERT IGNORE INTO dataset_tags (dataset_id, tag_id) VALUES (%s, %s)',
                    [dataset.dataset_id, tag.tag_id],
                )

    if payload.draft_id:
        draft = drafts.get_draft(user.user_id, payload.draft_id)
        drafts.delete_draft(user.user_id, payload.draft_id)
        old_token = draft.get('upload_token') if draft else None
        if old_token and old_token != payload.upload_token:
            storage.delete_staging(user.user_id, old_token)
    log_action(
        user.email,
        'dataset_criado',
        f'dataset_id={dataset.dataset_id} name={dataset.name!r}',
    )

    return {
        'dataset_id': dataset.dataset_id,
        'name': dataset.name,
        'dataset_version': dataset.dataset_version,
        'visibility': dataset.visibility,
        'status': dataset.status,
        'price': float(dataset.price),
        'sample_rate': float(dataset.sample_rate) if dataset.sample_rate else None,
        'device_model': dataset.device_model,
        'connection': dataset.connection,
        'file_path': dataset.file_path,
        'preview_json': dataset.preview_json,
        'quality': meta.get('quality'),
    }


@router.get('/{dataset_id}/edit', auth=django_auth)
def edit_dataset(request: HttpRequest, dataset_id: int):
    user = _require_contributor(request)
    try:
        dataset = Dataset.objects.get(dataset_id=dataset_id, owner=user)
    except Dataset.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado ou não és o proprietário') from None
    return _dataset_edit_dict(dataset)


@router.get('/{dataset_id}/preview')
def dataset_preview(request: HttpRequest, dataset_id: int):
    """Devolve o preview_json persistido; regenera a partir do CSV se estiver vazio."""
    try:
        dataset = Dataset.objects.get(dataset_id=dataset_id, status='publicado')
    except Dataset.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado') from None

    user = getattr(request, 'auth', None)
    if dataset.visibility == 'privado' and not (
        user and not user.is_suspended and (
            dataset.owner_id == user.user_id
            or DatasetAccess.objects.filter(
                dataset=dataset, user=user, status='aprovado'
            ).exists()
        )
    ):
        raise HttpError(403, 'É necessário ter acesso aprovado para pré-visualizar este dataset')

    preview = dataset.preview_json
    if not preview:
        path = storage.resolve(dataset.file_path)
        if not path.is_file():
            raise HttpError(404, 'Ficheiro do dataset não encontrado em storage')
        preview = build_preview(path)
        dataset.preview_json = preview
        dataset.save(update_fields=['preview_json'])

    return {'dataset_id': dataset_id, 'preview_json': preview}


@router.post('/{dataset_id}/version', auth=django_auth, response=DatasetOut)
def new_version(request: HttpRequest, dataset_id: int, payload: DatasetCreateIn):
    """Publica uma nova versão imutável e limpa reviews/certificações anteriores."""
    user = _require_contributor(request)
    try:
        current = Dataset.objects.get(dataset_id=dataset_id, owner=user)
    except Dataset.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado ou não és o proprietário') from None
    if payload.dataset_version == current.dataset_version:
        raise HttpError(400, 'Indica uma versão diferente da atual')
    if not payload.sensors or not payload.tags:
        raise HttpError(400, 'São necessários pelo menos um sensor e uma tag')
    if len(payload.description) < 100:
        raise HttpError(400, 'A descrição tem de ter pelo menos 100 caracteres')
    if payload.visibility == 'publico' and payload.price != 0:
        raise HttpError(400, 'Um dataset público não pode ter preço')
    if payload.visibility not in ('publico', 'privado'):
        raise HttpError(400, 'Visibilidade inválida')
    if payload.connection not in ('wired', 'wireless'):
        raise HttpError(400, 'Conexão inválida')
    if payload.price < 0:
        raise HttpError(400, 'O preço não pode ser negativo')

    meta = storage.read_staging_meta(user.user_id, payload.upload_token)
    if meta is None:
        raise HttpError(400, 'Upload inválido ou expirado; volte a carregar o CSV')
    draft = None
    if payload.draft_id:
        draft = drafts.get_draft(user.user_id, payload.draft_id)
        if draft is None:
            raise HttpError(404, 'Rascunho não encontrado')
        if draft.get('dataset_id') != dataset_id:
            raise HttpError(400, 'Este rascunho não corresponde ao dataset atualizado')

    with transaction.atomic():
        Review.objects.filter(dataset=current).delete()
        Certification.objects.filter(dataset=current).delete()
        current.name = payload.name
        current.description = payload.description
        current.dataset_version = payload.dataset_version
        current.visibility = payload.visibility
        current.price = payload.price
        current.sample_rate = payload.sample_rate
        current.device_model = payload.device_model
        current.connection = payload.connection
        current.preview_json = meta.get('preview')
        current.status = 'publicado'
        current.sensors.all().delete()
        DatasetSensor.objects.bulk_create([
            DatasetSensor(dataset=current, model=s.model, position=s.position, details=s.details)
            for s in payload.sensors
        ])
        with connection.cursor() as cursor:
            cursor.execute('DELETE FROM dataset_tags WHERE dataset_id = %s', [dataset_id])
        for tag_name in payload.tags:
            tag, _ = Tag.objects.get_or_create(name=tag_name.strip()[:60])
            with connection.cursor() as cursor:
                cursor.execute(
                    'INSERT IGNORE INTO dataset_tags (dataset_id, tag_id) VALUES (%s, %s)',
                    [dataset_id, tag.tag_id],
                )
        rel_path, _ = storage.promote_staging(user.user_id, payload.upload_token, dataset_id)
        current.file_path = rel_path
        current.save()

    if payload.draft_id:
        drafts.delete_draft(user.user_id, payload.draft_id)
        if draft and draft.get('upload_token'):
            storage.delete_staging(user.user_id, draft['upload_token'])
    log_action(user.email, 'dataset_nova_versao', f'dataset_id={dataset_id} version={payload.dataset_version}')
    return {
        'dataset_id': current.dataset_id,
        'name': current.name,
        'dataset_version': current.dataset_version,
        'visibility': current.visibility,
        'status': current.status,
        'price': float(current.price),
        'sample_rate': float(current.sample_rate) if current.sample_rate else None,
        'device_model': current.device_model,
        'connection': current.connection,
        'file_path': current.file_path,
        'preview_json': current.preview_json,
        'quality': meta.get('quality'),
    }

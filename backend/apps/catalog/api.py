from django.db.models import Count, Q
from django.http import HttpRequest
from ninja import Body, Router
from ninja.errors import HttpError
from ninja.security import django_auth

from apps.access.models import DatasetAccess, Download
from apps.audit.services import log_action
from apps.datasets.models import Dataset, DatasetSensor, Tag
from apps.moderation.models import Certification, Review
from apps.users.models import User
from apps.users.permissions import require_admin

from .models import DatasetCatalog

router = Router(tags=['Catálogo'])


def _current_user(request: HttpRequest):
    user = getattr(request, 'auth', None)
    if user is None and getattr(request, 'user', None) and request.user.is_authenticated:
        user = request.user
    return user


def _attach_user_state(items_dicts: list[dict], user) -> list[dict]:
    if not items_dicts or not user or getattr(user, 'is_suspended', False):
        return items_dicts
    ids = [item['dataset_id'] for item in items_dicts]
    downloaded_ids = set(
        Download.objects.filter(user=user, dataset_id__in=ids).values_list('dataset_id', flat=True)
    )
    reviewed_map = dict(
        Review.objects.filter(user=user, dataset_id__in=ids).values_list('dataset_id', 'rating')
    )
    access_map = dict(
        DatasetAccess.objects.filter(user=user, dataset_id__in=ids).values_list('dataset_id', 'status')
    )
    for item in items_dicts:
        did = item['dataset_id']
        item['user_downloaded'] = did in downloaded_ids
        item['user_reviewed'] = did in reviewed_map
        item['user_review_rating'] = reviewed_map.get(did)
        item['user_access_status'] = access_map.get(did)
    return items_dicts


def _catalog_dict(item):
    return {
        'dataset_id': item.dataset_id,
        'owner_id': item.owner_id,
        'owner_name': item.owner_name,
        'owner_affiliation': item.owner_affiliation,
        'name': item.name,
        'description': item.description,
        'dataset_version': item.dataset_version,
        'visibility': item.visibility,
        'price': float(item.price),
        'sample_rate': float(item.sample_rate) if item.sample_rate else None,
        'device_model': item.device_model,
        'connection': item.connection,
        'downloads': item.downloads,
        'review_count': item.review_count,
        'avg_rating': float(item.avg_rating) if item.avg_rating is not None else None,
        'reviews_bom': item.reviews_bom,
        'reviews_neutra': item.reviews_neutra,
        'reviews_mau': item.reviews_mau,
        'qualitative_label': item.qualitative_label,
        'is_certified': bool(item.is_certified),
        'created_at': item.created_at,
        'updated_at': item.updated_at,
    }


@router.get('/datasets')
def list_datasets(
    request: HttpRequest,
    q: str = '',
    visibility: str = '',
    certified: bool | None = None,
    price_type: str = '',
    max_price: float | None = None,
    sensor: str = '',
    connection: str = '',
    min_sample_rate: float | None = None,
    max_sample_rate: float | None = None,
    tag: str = '',
    owner: str = '',
    ordering: str = 'recent',
    limit: int = 50,
    offset: int = 0,
):
    queryset = DatasetCatalog.objects.all()
    if q:
        queryset = queryset.filter(
            Q(name__icontains=q)
            | Q(description__icontains=q)
            | Q(owner_name__icontains=q)
            | Q(dataset_id__in=Dataset.objects.filter(
                dataset_tags__tag__name__icontains=q
            ).values('dataset_id'))
        )
    if visibility in ('publico', 'privado'):
        queryset = queryset.filter(visibility=visibility)
    if certified is not None:
        queryset = queryset.filter(is_certified=certified)
    if price_type == 'free':
        queryset = queryset.filter(price=0)
    elif price_type == 'paid':
        queryset = queryset.filter(price__gt=0)
    if max_price is not None:
        queryset = queryset.filter(price__lte=max_price)
    if connection in ('wired', 'wireless'):
        queryset = queryset.filter(connection=connection)
    if min_sample_rate is not None:
        queryset = queryset.filter(sample_rate__gte=min_sample_rate)
    if max_sample_rate is not None:
        queryset = queryset.filter(sample_rate__lte=max_sample_rate)
    if owner:
        queryset = queryset.filter(owner_name__icontains=owner)
    if sensor:
        queryset = queryset.filter(dataset_id__in=DatasetSensor.objects.filter(
            model__icontains=sensor
        ).values('dataset_id'))
    if tag:
        queryset = queryset.filter(dataset_id__in=Dataset.objects.filter(
            dataset_tags__tag__name__iexact=tag
        ).values('dataset_id'))

    order_fields = {
        'recent': '-created_at',
        'downloads': '-downloads',
        'rating': '-avg_rating',
        'name': 'name',
    }
    queryset = queryset.order_by(order_fields.get(ordering, '-created_at'))
    total = queryset.count()
    limit = min(max(limit, 1), 100)
    items = [_catalog_dict(item) for item in queryset[offset:offset + limit]]
    _attach_user_state(items, _current_user(request))
    return {
        'total': total,
        'items': items,
    }


@router.get('/datasets/{dataset_id}')
def dataset_detail(request: HttpRequest, dataset_id: int):
    try:
        item = DatasetCatalog.objects.get(dataset_id=dataset_id)
    except DatasetCatalog.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado ou não publicado') from None
    dataset = Dataset.objects.get(dataset_id=dataset_id)
    user = _current_user(request)
    is_owner = bool(user and dataset.owner_id == user.user_id)
    is_moderator = bool(user and not user.is_suspended and user.has_role('moderador'))
    can_view_preview = dataset.visibility == 'publico' or bool(
        user and not user.is_suspended and (
            is_owner
            or is_moderator
            or DatasetAccess.objects.filter(
                dataset=dataset, user=user, status='aprovado'
            ).exists()
        )
    )
    reviews_qs = dataset.reviews.all() if is_moderator else dataset.reviews.filter(hidden=False)
    result = _catalog_dict(item)
    _attach_user_state([result], user)
    latest_cert_status = None
    if is_owner or is_moderator:
        latest_cert = Certification.objects.filter(dataset=dataset).order_by('-requested_at', '-cert_id').first()
        latest_cert_status = latest_cert.status if latest_cert else None
    result.update({
        'sensors': list(dataset.sensors.values('model', 'position', 'details')),
        'tags': list(Tag.objects.filter(dataset_tags__dataset=dataset).values_list('name', flat=True)),
        'preview_json': dataset.preview_json if can_view_preview else None,
        'preview_restricted': dataset.visibility == 'privado' and not can_view_preview,
        'user_certification_status': latest_cert_status,
        'reviews': list(reviews_qs.values(
            'review_id', 'rating', 'comment', 'hidden', 'created_at', 'user__nome'
        ).order_by('-created_at')),
    })
    return result


@router.get('/rankings')
def rankings(request: HttpRequest, by: str = 'rating', limit: int = 10):
    if by not in ('rating', 'downloads'):
        raise HttpError(400, "by tem de ser 'rating' ou 'downloads'")
    field = '-avg_rating' if by == 'rating' else '-downloads'
    items = DatasetCatalog.objects.order_by(field)[:min(max(limit, 1), 50)]
    result = [_catalog_dict(item) for item in items]
    _attach_user_state(result, _current_user(request))
    return result


@router.get('/contributors/{user_id}')
def contributor_profile(request: HttpRequest, user_id: int):
    try:
        user = User.objects.get(user_id=user_id)
    except User.DoesNotExist:
        raise HttpError(404, 'Contribuidor não encontrado') from None
    datasets = list(DatasetCatalog.objects.filter(owner_id=user_id, visibility='publico'))
    sensor_counts = dict(
        DatasetSensor.objects.filter(
            dataset_id__in=[d.dataset_id for d in datasets]
        ).values('dataset_id').annotate(c=Count('sensor_id')).values_list('dataset_id', 'c')
    )
    items = []
    for item in datasets:
        d = _catalog_dict(item)
        d['sensor_count'] = sensor_counts.get(item.dataset_id, 0)
        items.append(d)
    _attach_user_state(items, _current_user(request))
    return {
        'user_id': user.user_id,
        'nome': user.nome,
        'affiliation': user.affiliation,
        'created_at': user.created_at,
        'datasets': items,
    }


@router.get('/tags')
def list_tags(request: HttpRequest):
    return list(
        Tag.objects.annotate(dataset_count=Count('dataset_tags__dataset_id', distinct=True))
        .order_by('name')
        .values('tag_id', 'name', 'dataset_count')
    )


@router.post('/tags', auth=django_auth)
def create_tag(request: HttpRequest, payload: Body[dict]):
    admin = require_admin(request)
    name = (payload.get('name') or '').strip()
    if not name or len(name) > 60:
        raise HttpError(400, 'O nome da tag é obrigatório e deve ter até 60 caracteres')
    if Tag.objects.filter(name=name).exists():
        raise HttpError(409, 'Esta tag já existe')
    tag = Tag.objects.create(name=name)
    log_action(admin.email, 'tag_criada', f'tag_id={tag.tag_id} name={tag.name!r}')
    return {'tag_id': tag.tag_id, 'name': tag.name}


@router.patch('/tags/{tag_id}', auth=django_auth)
def update_tag(request: HttpRequest, tag_id: int, payload: Body[dict]):
    admin = require_admin(request)
    name = (payload.get('name') or '').strip()
    if not name or len(name) > 60:
        raise HttpError(400, 'O nome da tag é obrigatório e deve ter até 60 caracteres')
    try:
        tag = Tag.objects.get(tag_id=tag_id)
    except Tag.DoesNotExist:
        raise HttpError(404, 'Tag não encontrada') from None
    if Tag.objects.exclude(tag_id=tag_id).filter(name=name).exists():
        raise HttpError(409, 'Esta tag já existe')
    old_name = tag.name
    tag.name = name
    tag.save(update_fields=['name'])
    log_action(admin.email, 'tag_atualizada', f'tag_id={tag_id} old={old_name!r} new={name!r}')
    return {'tag_id': tag.tag_id, 'name': tag.name}


@router.delete('/tags/{tag_id}', auth=django_auth)
def delete_tag(request: HttpRequest, tag_id: int):
    admin = require_admin(request)
    try:
        tag = Tag.objects.get(tag_id=tag_id)
    except Tag.DoesNotExist:
        raise HttpError(404, 'Tag não encontrada') from None
    tag_name = tag.name
    tag.delete()
    log_action(admin.email, 'tag_eliminada', f'tag_id={tag_id} name={tag_name!r}')
    return {'success': True}


@router.get('/library', auth=django_auth)
def library(request: HttpRequest):
    public_downloads = Dataset.objects.filter(
        download_events__user=request.auth
    ).values_list('dataset_id', flat=True)
    private_access = DatasetAccess.objects.filter(
        user=request.auth, status='aprovado'
    ).values_list('dataset_id', flat=True)
    items = DatasetCatalog.objects.filter(
        dataset_id__in=list(public_downloads) + list(private_access)
    )
    result = [_catalog_dict(item) for item in items]
    _attach_user_state(result, request.auth)
    return result

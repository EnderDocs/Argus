from apps.access.models import DatasetAccess
from apps.datasets.models import Dataset, DatasetSensor, Tag
from apps.users.models import User
from django.db.models import Q
from django.http import HttpRequest
from ninja import Router
from ninja.errors import HttpError
from ninja.security import django_auth

from .models import DatasetCatalog

router = Router(tags=['Catálogo'])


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
    return {
        'total': total,
        'items': [_catalog_dict(item) for item in queryset[offset:offset + limit]],
    }


@router.get('/datasets/{dataset_id}')
def dataset_detail(request: HttpRequest, dataset_id: int):
    try:
        item = DatasetCatalog.objects.get(dataset_id=dataset_id)
    except DatasetCatalog.DoesNotExist:
        raise HttpError(404, 'Dataset não encontrado ou não publicado') from None
    dataset = Dataset.objects.get(dataset_id=dataset_id)
    result = _catalog_dict(item)
    result.update({
        'sensors': list(dataset.sensors.values('model', 'position', 'details')),
        'tags': list(Tag.objects.filter(dataset_tags__dataset=dataset).values_list('name', flat=True)),
        'preview_json': dataset.preview_json,
        'reviews': list(dataset.reviews.filter(hidden=False).values(
            'review_id', 'rating', 'comment', 'created_at', 'user__nome'
        ).order_by('-created_at')),
    })
    return result


@router.get('/rankings')
def rankings(request: HttpRequest, by: str = 'rating', limit: int = 10):
    if by not in ('rating', 'downloads'):
        raise HttpError(400, "by tem de ser 'rating' ou 'downloads'")
    field = '-avg_rating' if by == 'rating' else '-downloads'
    items = DatasetCatalog.objects.order_by(field)[:min(max(limit, 1), 50)]
    return [_catalog_dict(item) for item in items]


@router.get('/contributors/{user_id}')
def contributor_profile(request: HttpRequest, user_id: int):
    try:
        user = User.objects.get(user_id=user_id)
    except User.DoesNotExist:
        raise HttpError(404, 'Contribuidor não encontrado') from None
    datasets = DatasetCatalog.objects.filter(owner_id=user_id)
    return {
        'user_id': user.user_id,
        'nome': user.nome,
        'affiliation': user.affiliation,
        'created_at': user.created_at,
        'datasets': [_catalog_dict(item) for item in datasets],
    }


@router.get('/tags')
def list_tags(request: HttpRequest):
    return list(Tag.objects.order_by('name').values('tag_id', 'name'))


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
    return [_catalog_dict(item) for item in items]

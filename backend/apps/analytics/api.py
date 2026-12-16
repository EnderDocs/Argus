from apps.access.models import DatasetAccess
from apps.datasets import storage
from apps.datasets.models import Dataset
from apps.users.permissions import require_contributor
from django.db.models import Avg, Count, Q
from django.http import HttpRequest
from ninja import Router
from ninja.errors import HttpError
from ninja.security import django_auth

from .models import AdminDashboard, MonthlyDownloads, RoleDistribution

router = Router(tags=['Analytics'])


def _storage_bytes() -> int:
    root = storage.storage_root()
    if not root.exists():
        return 0
    return sum(p.stat().st_size for p in root.rglob('*') if p.is_file())


@router.get('/admin', auth=django_auth)
def admin_dashboard(request: HttpRequest):
    user = request.auth
    if not user.has_role('admin', 'moderador'):
        raise HttpError(403, 'Não tem permissão para esta ação') from None
    dashboard = AdminDashboard.objects.first()
    return {
        'total_users': dashboard.total_users,
        'suspended_users': dashboard.suspended_users,
        'flagged_users': dashboard.flagged_users,
        'total_datasets': dashboard.total_datasets,
        'published_datasets': dashboard.published_datasets,
        'total_downloads': dashboard.total_downloads,
        'open_reports': dashboard.open_reports,
        'pending_certifications': dashboard.pending_certifications,
        'pending_payments': dashboard.pending_payments,
        'storage_bytes': _storage_bytes(),
        'roles': list(RoleDistribution.objects.values('role', 'total')),
        'monthly_downloads': list(MonthlyDownloads.objects.order_by('year_month').values(
            'year_month', 'total_downloads', 'unique_users', 'active_datasets'
        )),
    }


@router.get('/contributor', auth=django_auth)
def contributor_dashboard(request: HttpRequest):
    user = require_contributor(request)
    datasets = Dataset.objects.filter(owner=user)
    stats = datasets.aggregate(
        total=Count('dataset_id', distinct=True),
        published=Count('dataset_id', filter=Q(status='publicado'), distinct=True),
        downloads=Count('download_events', distinct=True),
        avg_rating=Avg('reviews__rating', filter=Q(reviews__hidden=False)),
    )
    pending = DatasetAccess.objects.filter(
        dataset__owner=user, dataset__price=0, status='pendente'
    ).count()
    annotated = datasets.annotate(
        downloads=Count('download_events', distinct=True),
        avg_rating=Avg('reviews__rating', filter=Q(reviews__hidden=False)),
    ).order_by('-updated_at')
    dataset_rows = [{
        'dataset_id': d.dataset_id,
        'name': d.name,
        'dataset_version': d.dataset_version,
        'visibility': d.visibility,
        'status': d.status,
        'price': d.price,
        'updated_at': d.updated_at,
        'downloads': d.downloads,
        'avg_rating': round(d.avg_rating, 2) if d.avg_rating is not None else None,
    } for d in annotated]
    return {
        'total_datasets': stats['total'],
        'published_datasets': stats['published'],
        'downloads': stats['downloads'],
        'avg_rating': round(stats['avg_rating'], 2) if stats['avg_rating'] is not None else None,
        'pending_access': pending,
        'datasets': dataset_rows,
    }

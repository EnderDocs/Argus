from ninja import NinjaAPI

from apps.access.api import router as access_router
from apps.analytics.api import router as analytics_router
from apps.catalog.api import router as catalog_router
from apps.datasets.api import router as datasets_router
from apps.moderation.api import router as moderation_router
from apps.users.api import notification_router
from apps.users.api import router as users_router

api = NinjaAPI(
    title="Argus API",
    version="1.0.0",
    description="API RESTful para partilha e certificação de datasets de sensores de robótica (ModSI)",
    urls_namespace="api-v1",
)

api.add_router('/catalog', catalog_router)
api.add_router('/datasets', datasets_router)
api.add_router('/access', access_router)
api.add_router('/moderation', moderation_router)
api.add_router('/analytics', analytics_router)
api.add_router('/users', users_router)
api.add_router('/notifications', notification_router)


@api.get("/health", tags=["Infraestrutura"])
def health_check(request):
    """Endpoint de verificação de integridade da API."""
    return {
        "status": "ok",
        "service": "Argus API",
        "version": "1.0.0"
    }

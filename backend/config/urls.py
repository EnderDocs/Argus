from django.contrib import admin
from django.urls import include, path

from .api import api
from .auth_views import FrontendLoginView, FrontendSignupView, frontend_inactive_view

urlpatterns = [
    path('admin/', admin.site.urls),
    path('accounts/login/', FrontendLoginView.as_view(), name='account_login'),
    path('accounts/signup/', FrontendSignupView.as_view(), name='account_signup'),
    path('accounts/inactive/', frontend_inactive_view, name='account_inactive'),
    path('accounts/', include('allauth.urls')),
    path('api/v1/', api.urls),
]

from urllib.parse import urlencode

from allauth.account.views import LoginView, SignupView
from django.shortcuts import redirect


def _login_page_redirect(request, extra: dict | None = None):
    params = {}
    next_url = request.GET.get('next')
    if next_url:
        params['next'] = next_url
    if extra:
        params.update(extra)
    destination = '/login/'
    if params:
        destination = f'{destination}?{urlencode(params)}'
    return redirect(destination)


class FrontendLoginView(LoginView):
    def get(self, request, *args, **kwargs):
        return _login_page_redirect(request)


class FrontendSignupView(SignupView):
    def get(self, request, *args, **kwargs):
        return _login_page_redirect(request)


def frontend_inactive_view(request):
    return _login_page_redirect(request, {'error': 'inactive'})

from urllib.parse import urlencode

from allauth.account.views import LoginView, SignupView
from django.shortcuts import redirect


def _login_page_redirect(request):
    next_url = request.GET.get('next')
    destination = '/login/'
    if next_url:
        destination = f'{destination}?{urlencode({"next": next_url})}'
    return redirect(destination)


class FrontendLoginView(LoginView):
    def get(self, request, *args, **kwargs):
        return _login_page_redirect(request)


class FrontendSignupView(SignupView):
    def get(self, request, *args, **kwargs):
        return _login_page_redirect(request)

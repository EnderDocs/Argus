from allauth.account.adapter import DefaultAccountAdapter
from allauth.socialaccount.adapter import DefaultSocialAccountAdapter


class AccountAdapter(DefaultAccountAdapter):
    """Liga o allauth ao modelo `users` (email como identificador, sem username)."""

    def populate_username(self, request, user):
        # O modelo não tem username; o email é o USERNAME_FIELD.
        return

    def save_user(self, request, user, form, commit=True):
        user = super().save_user(request, user, form, commit=False)
        data = form.cleaned_data
        user.nome = data.get('nome') or data.get('email', '').split('@')[0]
        user.affiliation = (data.get('affiliation') or '').strip() or None
        if commit:
            user.save()
        return user


class SocialAccountAdapter(DefaultSocialAccountAdapter):
    """Cria utilizadores locais a partir de GitHub/Google com o papel inicial Investigador."""

    def populate_user(self, request, sociallogin, data):
        user = super().populate_user(request, sociallogin, data)
        user.nome = data.get('name') or data.get('username') or data.get('email', '').split('@')[0]
        user.role = 'investigador'
        return user

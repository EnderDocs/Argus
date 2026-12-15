from django import forms


class SignupForm(forms.Form):
    """Campo extra do registo, ligado via ACCOUNT_SIGNUP_FORM_CLASS."""

    nome = forms.CharField(label='Nome', max_length=150)
    terms = forms.BooleanField(
        label='Aceito os Termos e a Política de Privacidade',
        required=True,
    )
    newsletter = forms.BooleanField(
        label='Quero receber novidades por e-mail',
        required=False,
    )

    def signup(self, request, user):
        user.nome = self.cleaned_data['nome']
        user.save(update_fields=['nome'])

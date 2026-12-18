import json

import pytest
from django.test import Client

from apps.users.models import User


def authenticated_client(email):
    client = Client(HTTP_HOST='localhost')
    client.force_login(User.objects.get(email=email))
    return client


@pytest.mark.django_db
def test_me(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.get('/api/v1/users/me')
    assert response.status_code == 200
    assert response.json()['roles'] == ['investigador']


@pytest.mark.django_db
def test_update_profile(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.patch(
        '/api/v1/users/me',
        data=json.dumps({'nome': 'Ana Atualizada', 'affiliation': 'FEUP'}),
        content_type='application/json',
    )
    assert response.status_code == 200
    assert response.json()['nome'] == 'Ana Atualizada'


@pytest.mark.django_db
def test_admin_lists_users(db):
    client = authenticated_client('admin@argus.isep.ipp.pt')
    response = client.get('/api/v1/users')
    assert response.status_code == 200
    assert len(response.json()) >= 9


@pytest.mark.django_db
def test_investigator_cannot_list_users(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.get('/api/v1/users')
    assert response.status_code == 403


@pytest.mark.django_db
def test_admin_updates_roles(db):
    client = authenticated_client('admin@argus.isep.ipp.pt')
    response = client.patch(
        '/api/v1/users/4',
        data=json.dumps({'roles': ['investigador', 'contribuidor']}),
        content_type='application/json',
    )
    assert response.status_code == 200
    assert set(response.json()['roles']) == {'investigador', 'contribuidor'}


@pytest.mark.django_db
def test_admin_cannot_change_own_roles(db):
    admin = User.objects.get(email='admin@argus.isep.ipp.pt')
    client = authenticated_client(admin.email)
    response = client.patch(
        f'/api/v1/users/{admin.user_id}',
        data=json.dumps({'roles': ['investigador']}),
        content_type='application/json',
    )
    assert response.status_code == 403


@pytest.mark.django_db
def test_admin_anonymizes_user_without_deleting_related_datasets(db):
    admin = User.objects.get(email='admin@argus.isep.ipp.pt')
    target = User.objects.get(email='rui.contribuidor@isep.ipp.pt')
    client = authenticated_client(admin.email)

    response = client.delete(f'/api/v1/users/{target.user_id}')

    assert response.status_code == 200
    target.refresh_from_db()
    assert target.nome == 'Conta eliminada'
    assert target.email == f'deleted-{target.user_id}@deleted.argus.local'
    assert target.affiliation is None
    assert target.flags == 'banido'
    assert not target.has_usable_password()
    assert target.datasets.count() > 0


@pytest.mark.django_db
def test_admin_cannot_anonymize_own_account(db):
    admin = User.objects.get(email='admin@argus.isep.ipp.pt')
    response = authenticated_client(admin.email).delete(f'/api/v1/users/{admin.user_id}')
    assert response.status_code == 403


@pytest.mark.django_db
def test_notifications(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.get('/api/v1/notifications?since=2020-01-01T00:00:00Z')
    assert response.status_code == 200
    assert isinstance(response.json(), list)


@pytest.mark.django_db
def test_authenticated_user_directory_does_not_expose_emails(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.get('/api/v1/users/directory?q=Rui')
    assert response.status_code == 200
    assert response.json()
    assert all('email' not in item for item in response.json())


@pytest.mark.django_db
def test_legacy_auth_pages_redirect_to_combined_frontend_login(db):
    client = Client(HTTP_HOST='localhost')
    login_response = client.get('/accounts/login/')
    signup_response = client.get('/accounts/signup/?next=%2Fdatasets%2F')
    assert login_response.status_code == 302
    assert login_response['Location'] == '/login/'
    assert signup_response.status_code == 302
    assert signup_response['Location'] == '/login/?next=%2Fdatasets%2F'


@pytest.mark.django_db
def test_signup_creates_investigator_with_profile_data(db):
    client = Client(HTTP_HOST='localhost')
    response = client.post('/accounts/signup/', {
        'nome': 'Novo Investigador',
        'email': 'novo.investigador@example.test',
        'affiliation': 'Laboratório Argus',
        'password1': 'Valid-Argus-Password-8421',
        'password2': 'Valid-Argus-Password-8421',
        'terms': 'on',
    })
    assert response.status_code == 302
    user = User.objects.get(email='novo.investigador@example.test')
    assert user.roles == {'investigador'}
    assert user.affiliation == 'Laboratório Argus'



@pytest.mark.django_db
def test_social_oauth_login_redirects_with_forwarded_callback_host(settings):
    settings.SOCIALACCOUNT_PROVIDERS['github']['APP']['client_id'] = 'gh-test-id'
    settings.SOCIALACCOUNT_PROVIDERS['github']['APP']['secret'] = 'gh-test-secret'
    settings.SOCIALACCOUNT_PROVIDERS['google']['APP']['client_id'] = 'gg-test-id'
    settings.SOCIALACCOUNT_PROVIDERS['google']['APP']['secret'] = 'gg-test-secret'

    client = Client()
    gh = client.get('/accounts/github/login/', HTTP_X_FORWARDED_HOST='localhost:5173')
    assert gh.status_code == 302
    assert 'github.com/login/oauth/authorize' in gh['Location']
    assert 'localhost%3A5173%2Faccounts%2Fgithub%2Flogin%2Fcallback%2F' in gh['Location']
    assert 'prompt=select_account' in gh['Location']

    gg = client.get('/accounts/google/login/', HTTP_X_FORWARDED_HOST='localhost:5173')
    assert gg.status_code == 302
    assert 'accounts.google.com/o/oauth2/v2/auth' in gg['Location']
    assert 'localhost%3A5173%2Faccounts%2Fgoogle%2Flogin%2Fcallback%2F' in gg['Location']
    assert 'prompt=select_account' in gg['Location']

import json

import pytest
from apps.users.models import User
from django.test import Client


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
def test_notifications(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.get('/api/v1/users/notifications?since=2020-01-01T00:00:00Z')
    assert response.status_code == 200
    assert isinstance(response.json(), list)

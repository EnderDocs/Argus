import pytest
from apps.users.models import User
from django.test import Client


def authenticated_client(email):
    client = Client(HTTP_HOST='localhost')
    client.force_login(User.objects.get(email=email))
    return client


@pytest.mark.django_db
def test_admin_dashboard(db):
    client = authenticated_client('admin@argus.isep.ipp.pt')
    response = client.get('/api/v1/analytics/admin')
    assert response.status_code == 200
    body = response.json()
    assert body['total_users'] >= 9
    assert body['total_datasets'] >= 12


@pytest.mark.django_db
def test_moderator_can_read_admin_dashboard(db):
    client = authenticated_client('ines.moderadora@argus.isep.ipp.pt')
    response = client.get('/api/v1/analytics/admin')
    assert response.status_code == 200


@pytest.mark.django_db
def test_contributor_dashboard(db):
    client = authenticated_client('rui.contribuidor@isep.ipp.pt')
    response = client.get('/api/v1/analytics/contributor')
    assert response.status_code == 200

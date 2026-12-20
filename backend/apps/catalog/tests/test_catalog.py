import json

import pytest
from django.test import Client

from apps.datasets.models import Tag
from apps.users.models import User


@pytest.fixture
def client(db):
    return Client(HTTP_HOST='localhost')


def test_catalog_lists_seed_datasets(client):
    response = client.get('/api/v1/catalog/datasets')
    assert response.status_code == 200
    body = response.json()
    assert body['total'] >= 11
    assert body['items']


def test_catalog_filters_by_visibility(client):
    response = client.get('/api/v1/catalog/datasets?visibility=publico')
    assert response.status_code == 200
    assert all(item['visibility'] == 'publico' for item in response.json()['items'])


def test_catalog_detail_contains_technical_data(client):
    response = client.get('/api/v1/catalog/datasets/1')
    assert response.status_code == 200
    body = response.json()
    assert body['name']
    assert 'sensors' in body
    assert 'tags' in body
    assert 'reviews' in body


def test_private_dataset_does_not_expose_preview_to_visitors(client):
    response = client.get('/api/v1/catalog/datasets/4')
    assert response.status_code == 200
    assert response.json()['preview_json'] is None
    assert response.json()['preview_restricted'] is True
    preview = client.get('/api/v1/datasets/4/preview')
    assert preview.status_code == 403


def test_catalog_filters_by_price(client):
    free = client.get('/api/v1/catalog/datasets?price_type=free')
    paid = client.get('/api/v1/catalog/datasets?price_type=paid')
    assert free.status_code == paid.status_code == 200
    assert all(item['price'] == 0 for item in free.json()['items'])
    assert all(item['price'] > 0 for item in paid.json()['items'])


def test_rankings(client):
    response = client.get('/api/v1/catalog/rankings?by=rating')
    assert response.status_code == 200
    assert response.json()


def test_tags(client):
    response = client.get('/api/v1/catalog/tags')
    assert response.status_code == 200
    assert any(tag['name'] == 'imu' for tag in response.json())


@pytest.mark.django_db
def test_admin_can_manage_tags(db):
    client = Client(HTTP_HOST='localhost')
    client.force_login(User.objects.get(email='admin@argus.isep.ipp.pt'))
    created = client.post(
        '/api/v1/catalog/tags',
        data=json.dumps({'name': 'wireframe-test'}),
        content_type='application/json',
    )
    assert created.status_code == 200
    tag_id = created.json()['tag_id']

    updated = client.patch(
        f'/api/v1/catalog/tags/{tag_id}',
        data=json.dumps({'name': 'wireframe-renamed'}),
        content_type='application/json',
    )
    assert updated.status_code == 200
    assert updated.json()['name'] == 'wireframe-renamed'

    deleted = client.delete(f'/api/v1/catalog/tags/{tag_id}')
    assert deleted.status_code == 200
    assert not Tag.objects.filter(tag_id=tag_id).exists()


@pytest.mark.django_db
def test_non_admin_cannot_manage_tags(db):
    client = Client(HTTP_HOST='localhost')
    client.force_login(User.objects.get(email='ana.investigadora@fe.up.pt'))
    response = client.post(
        '/api/v1/catalog/tags',
        data=json.dumps({'name': 'unauthorized'}),
        content_type='application/json',
    )
    assert response.status_code == 403


@pytest.mark.django_db
def test_authenticated_catalog_includes_user_state(db):
    client = Client(HTTP_HOST='localhost')
    client.force_login(User.objects.get(email='ana.investigadora@fe.up.pt'))

    # Ana descarregou e avaliou o dataset 1 (rating=1)
    detail_1 = client.get('/api/v1/catalog/datasets/1').json()
    assert detail_1['user_downloaded'] is True
    assert detail_1['user_reviewed'] is True
    assert detail_1['user_review_rating'] == 1

    # Ana tem acesso aprovado no dataset 3 e rejeitado no dataset 8
    detail_3 = client.get('/api/v1/catalog/datasets/3').json()
    assert detail_3['user_access_status'] == 'aprovado'
    detail_8 = client.get('/api/v1/catalog/datasets/8').json()
    assert detail_8['user_access_status'] == 'rejeitado'

    # Listagem inclui estado do utilizador
    listing = client.get('/api/v1/catalog/datasets').json()['items']
    ds1 = next(item for item in listing if item['dataset_id'] == 1)
    assert ds1['user_downloaded'] is True
    assert ds1['user_reviewed'] is True

    # Dono vê estado da certificação pendente no dataset 3 (Rui)
    owner_client = Client(HTTP_HOST='localhost')
    owner_client.force_login(User.objects.get(email='rui.contribuidor@isep.ipp.pt'))
    detail_3_owner = owner_client.get('/api/v1/catalog/datasets/3').json()
    assert detail_3_owner['user_certification_status'] == 'pendente'

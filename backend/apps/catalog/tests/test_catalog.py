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

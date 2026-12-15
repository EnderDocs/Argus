import pytest
from django.test import Client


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


def test_rankings(client):
    response = client.get('/api/v1/catalog/rankings?by=rating')
    assert response.status_code == 200
    assert response.json()


def test_tags(client):
    response = client.get('/api/v1/catalog/tags')
    assert response.status_code == 200
    assert any(tag['name'] == 'imu' for tag in response.json())

import json

import pytest
from apps.datasets.models import Dataset
from apps.users.models import User
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import Client

GOOD_CSV = b'timestamp,ax,ay\n0.00,0.1,0.2\n0.01,0.1,0.2\n0.02,0.1,0.2\n'


@pytest.fixture
def contributor(db):
    return User.objects.get(email='rui.contribuidor@isep.ipp.pt')


@pytest.fixture
def client(contributor):
    c = Client(HTTP_HOST='localhost')
    c.force_login(contributor)
    return c


def _upload(client, data=GOOD_CSV, name='imu.csv'):
    return client.post(
        '/api/v1/datasets/upload',
        {'file': SimpleUploadedFile(name, data, content_type='text/csv')},
    )


def _payload(token, **overrides):
    payload = {
        'name': 'Teste Upload CSV',
        'description': 'x' * 120,
        'dataset_version': 'v1.0',
        'visibility': 'publico',
        'price': 0,
        'sample_rate': 100,
        'device_model': 'TurtleBot4',
        'connection': 'wired',
        'tags': ['imu'],
        'sensors': [{'model': 'Xsens MTi-3', 'position': 'Centro', 'details': 'IMU'}],
        'upload_token': token,
    }
    payload.update(overrides)
    return payload


def test_upload_valid_csv_returns_token_and_preview(client):
    response = _upload(client)
    assert response.status_code == 200
    body = response.json()
    assert body['valid'] is True
    assert body['token']
    assert body['preview_json']['total_rows'] == 3
    assert body['quality'] == 1.0


def test_upload_invalid_csv_has_no_token(client):
    response = _upload(client, b'timestamp,ax\n0.00,1\n0.00,2\n')
    body = response.json()
    assert body['valid'] is False
    assert body['token'] is None
    assert body['errors'][0]['line'] == 3


def test_create_dataset_moves_file_and_persists(client, contributor, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    token = _upload(client).json()['token']

    response = client.post(
        '/api/v1/datasets',
        data=json.dumps(_payload(token)),
        content_type='application/json',
    )
    assert response.status_code == 200
    body = response.json()
    assert body['file_path'] == f'storage/datasets/{contributor.user_id}/{body["dataset_id"]}/imu.csv'
    assert (tmp_path / body['file_path'].removeprefix('storage/')).is_file()

    dataset = Dataset.objects.get(dataset_id=body['dataset_id'])
    assert dataset.sensors.count() == 1
    assert dataset.preview_json['total_rows'] == 3
    assert body['preview_json']['columns'] == ['timestamp', 'ax', 'ay']


def test_preview_endpoint_returns_persisted_preview(client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    token = _upload(client).json()['token']
    dataset_id = client.post(
        '/api/v1/datasets',
        data=json.dumps(_payload(token)),
        content_type='application/json',
    ).json()['dataset_id']

    response = client.get(f'/api/v1/datasets/{dataset_id}/preview')
    assert response.status_code == 200
    assert response.json()['preview_json']['total_rows'] == 3


def test_preview_endpoint_regenerates_when_missing(client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    token = _upload(client).json()['token']
    dataset_id = client.post(
        '/api/v1/datasets',
        data=json.dumps(_payload(token)),
        content_type='application/json',
    ).json()['dataset_id']
    Dataset.objects.filter(dataset_id=dataset_id).update(preview_json=None)

    response = client.get(f'/api/v1/datasets/{dataset_id}/preview')
    assert response.status_code == 200
    assert response.json()['preview_json']['total_rows'] == 3
    assert Dataset.objects.get(dataset_id=dataset_id).preview_json is not None


def test_public_dataset_cannot_have_price(client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    token = _upload(client).json()['token']
    response = client.post(
        '/api/v1/datasets',
        data=json.dumps(_payload(token, price=5)),
        content_type='application/json',
    )
    assert response.status_code == 400


def test_upload_token_cannot_be_reused(client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    token = _upload(client).json()['token']
    payload = _payload(token)
    assert client.post(
        '/api/v1/datasets', data=json.dumps(payload), content_type='application/json'
    ).status_code == 200
    assert client.post(
        '/api/v1/datasets', data=json.dumps(payload), content_type='application/json'
    ).status_code == 400


def test_non_contributor_cannot_upload(db):
    c = Client(HTTP_HOST='localhost')
    c.force_login(User.objects.get(email='ana.investigadora@fe.up.pt'))
    assert _upload(c).status_code == 403


def test_anonymous_cannot_upload(db):
    assert _upload(Client(HTTP_HOST='localhost')).status_code == 401

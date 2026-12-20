import json

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import Client

from apps.datasets.models import Dataset
from apps.users.models import User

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


def test_draft_save_resume_update_and_delete_preserves_staged_csv(client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    upload = _upload(client).json()
    payload = {
        'step': 3,
        'metadata': {
            'name': 'Rascunho de investigação',
            'dataset_version': 'v2.0',
            'description': 'd' * 120,
            'visibility': 'privado',
            'price': '4.50',
            'sample_rate': '100',
            'device_model': 'TurtleBot4',
            'connection': 'wireless',
            'tags': 'imu, lidar',
        },
        'sensors': [{'model': 'IMU', 'position': 'frontal', 'details': 'ax, ay'}],
        'upload_token': upload['token'],
        'real_data': True,
        'accept_requests': True,
    }
    created = client.post(
        '/api/v1/datasets/drafts', data=json.dumps(payload), content_type='application/json'
    )
    assert created.status_code == 200
    draft_id = created.json()['draft_id']

    listed = client.get('/api/v1/datasets/drafts')
    assert listed.status_code == 200
    assert listed.json()[0]['draft_id'] == draft_id
    assert listed.json()[0]['upload']['filename'] == 'imu.csv'
    assert listed.json()[0]['upload']['valid'] is True

    resumed = client.get(f'/api/v1/datasets/drafts/{draft_id}')
    assert resumed.status_code == 200
    assert resumed.json()['metadata']['name'] == 'Rascunho de investigação'
    assert resumed.json()['step'] == 3

    retained_upload = client.put(
        f'/api/v1/datasets/drafts/{draft_id}',
        data=json.dumps({**payload, 'upload_token': upload['token']}),
        content_type='application/json',
    )
    assert retained_upload.status_code == 200
    assert (tmp_path / 'staging' / '3' / f"{upload['token']}.csv").exists()
    assert (tmp_path / 'staging' / '3' / f"{upload['token']}.json").exists()

    without_upload = {**payload, 'upload_token': None}
    updated_without_upload = client.put(
        f'/api/v1/datasets/drafts/{draft_id}',
        data=json.dumps(without_upload), content_type='application/json',
    )
    assert updated_without_upload.status_code == 200
    assert not (tmp_path / 'staging' / '3' / f"{upload['token']}.csv").exists()
    assert not (tmp_path / 'staging' / '3' / f"{upload['token']}.json").exists()

    payload['draft_id'] = draft_id
    payload['upload_token'] = None
    payload['step'] = 4
    payload['metadata']['name'] = 'Rascunho atualizado'
    updated = client.put(
        f'/api/v1/datasets/drafts/{draft_id}',
        data=json.dumps(payload), content_type='application/json',
    )
    assert updated.status_code == 200
    assert updated.json()['metadata']['name'] == 'Rascunho atualizado'

    deleted = client.delete(f'/api/v1/datasets/drafts/{draft_id}')
    assert deleted.status_code == 200
    assert client.get(f'/api/v1/datasets/drafts/{draft_id}').status_code == 404
    assert client.get('/api/v1/datasets/drafts').json() == []
    contributor_id = User.objects.get(email='rui.contribuidor@isep.ipp.pt').user_id
    assert not (tmp_path / 'staging' / str(contributor_id) / f"{upload['token']}.csv").exists()


def test_user_cannot_read_another_contributors_draft(client, db, settings, tmp_path):
    from apps.datasets import drafts

    settings.MEDIA_ROOT = tmp_path
    owner_id = User.objects.get(email='rui.contribuidor@isep.ipp.pt').user_id
    draft = drafts.save_draft(owner_id, None, {
        'step': 1, 'metadata': {}, 'sensors': [], 'upload_token': None,
        'real_data': False, 'accept_requests': False, 'updated_at': '2026-01-01T00:00:00+00:00',
    })
    response = Client(HTTP_HOST='localhost').get(f"/api/v1/datasets/drafts/{draft['draft_id']}")
    assert response.status_code == 401
    other = User.objects.get(email='ana.investigadora@fe.up.pt')
    authenticated = Client(HTTP_HOST='localhost')
    authenticated.force_login(other)
    assert authenticated.get(f"/api/v1/datasets/drafts/{draft['draft_id']}").status_code == 403


def test_contributor_can_fetch_owned_dataset_for_prefilled_version(client, contributor):
    response = client.get('/api/v1/datasets/1/edit')
    assert response.status_code == 200
    body = response.json()
    assert body['dataset_id'] == 1
    assert body['name']
    assert body['description']
    assert body['sensors']
    assert body['tags']

    other = Client(HTTP_HOST='localhost')
    other.force_login(User.objects.get(email='ana.investigadora@fe.up.pt'))
    assert other.get('/api/v1/datasets/1/edit').status_code == 403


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

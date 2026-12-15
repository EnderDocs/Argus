import json

import pytest

from apps.access.models import DatasetAccess, Download
from apps.datasets.models import Dataset
from apps.users.models import User

pytestmark = pytest.mark.django_db
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import Client


@pytest.fixture
def investigator(db):
    return User.objects.get(email='ana.investigadora@fe.up.pt')


def client_for(user):
    client = Client(HTTP_HOST='localhost')
    client.force_login(user)
    return client


def test_public_dataset_rejects_access_request(investigator):
    client = client_for(investigator)
    response = client.post(
        '/api/v1/access/datasets/1',
        {'justification': 'Justificação válida'},
    )
    assert response.status_code == 400


def test_free_private_access_request():
    investigator = User.objects.get(email='carlos.robotica@ua.pt')
    client = client_for(investigator)
    response = client.post(
        '/api/v1/access/datasets/3',
        {'justification': 'Investigação académica'},
    )
    assert response.status_code == 200
    assert response.json()['status'] == 'pendente'


def test_paid_private_access_requires_proof(investigator):
    client = client_for(investigator)
    response = client.post(
        '/api/v1/access/datasets/4',
        {'justification': 'Investigação industrial'},
    )
    assert response.status_code == 400


def test_paid_private_access_accepts_valid_pdf(investigator):
    client = client_for(investigator)
    pdf = b'%PDF-1.4\n1 0 obj\n<<>>\nendobj\nxref\n0 1\n0000000000 65535 f \ntrailer\n<<>>\nstartxref\n0\n%%EOF\n'
    response = client.post(
        '/api/v1/access/datasets/4',
        {
            'justification': 'Investigação industrial',
            'proof': SimpleUploadedFile('comprovativo.pdf', pdf, content_type='application/pdf'),
        },
    )
    assert response.status_code == 200
    assert response.json()['status'] == 'em_validacao'


def test_duplicate_free_request_is_conflict():
    investigator = User.objects.get(email='carlos.robotica@ua.pt')
    client = client_for(investigator)
    payload = {'justification': 'Primeiro pedido'}
    assert client.post('/api/v1/access/datasets/3', payload).status_code == 200
    assert client.post('/api/v1/access/datasets/3', payload).status_code == 409


def test_contributor_decides_free_access_permanently():
    investigator = User.objects.get(email='carlos.robotica@ua.pt')
    dataset = Dataset.objects.get(dataset_id=3)
    access = DatasetAccess.objects.create(
        dataset=dataset, user=investigator, status='pendente',
        justification='Teste',
    )
    contributor = User.objects.get(email='rui.contribuidor@isep.ipp.pt')
    client = client_for(contributor)
    response = client.post(
        f'/api/v1/access/{access.access_id}/decision',
        data=json.dumps({'decision': 'aprovado', 'decision_note': 'Acesso aprovado'}),
        content_type='application/json',
    )
    assert response.status_code == 200
    access.refresh_from_db()
    assert access.status == 'aprovado'
    assert access.decided_by_id == contributor.user_id
    assert access.decision_note


def test_contributor_lists_only_owned_free_private_requests():
    contributor = User.objects.get(email='rui.contribuidor@isep.ipp.pt')
    response = client_for(contributor).get('/api/v1/access/contributor')
    assert response.status_code == 200
    assert all(item['price'] == 0 for item in response.json())
    assert all(item['status'] in {'pendente', 'aprovado', 'rejeitado'} for item in response.json())


def test_paid_decision_requires_moderator(investigator):
    dataset = Dataset.objects.get(dataset_id=4)
    access = DatasetAccess.objects.create(
        dataset=dataset, user=investigator, status='em_validacao',
        justification='Teste', proof_path='storage/payments/4/test.pdf',
    )
    contributor = User.objects.get(email='rui.contribuidor@isep.ipp.pt')
    client = client_for(contributor)
    response = client.post(
        f'/api/v1/access/{access.access_id}/decision',
        data=json.dumps({'decision': 'aprovado', 'decision_note': 'Teste'}),
        content_type='application/json',
    )
    assert response.status_code == 403


def test_public_download_records_event(investigator, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    dataset = Dataset.objects.get(dataset_id=1)
    file_path = tmp_path / 'datasets' / '3' / '1' / 'sample.csv'
    file_path.parent.mkdir(parents=True)
    file_path.write_text('timestamp,ax\n0,1\n', encoding='utf-8')
    dataset.file_path = 'storage/datasets/3/1/sample.csv'
    dataset.save(update_fields=['file_path'])

    client = client_for(investigator)
    response = client.get('/api/v1/access/datasets/1/download')
    assert response.status_code == 200
    assert Download.objects.filter(dataset=dataset, user=investigator).exists()

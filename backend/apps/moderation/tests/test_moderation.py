import json

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import Client

from apps.access.models import Download
from apps.datasets.models import Dataset
from apps.moderation.models import Message, Review
from apps.users.models import User


def authenticated_client(email):
    client = Client(HTTP_HOST='localhost')
    client.force_login(User.objects.get(email=email))
    return client


@pytest.mark.django_db
def test_reviewer_requires_download(db):
    user = User.objects.get(email='ana.investigadora@fe.up.pt')
    Review.objects.filter(dataset_id=11, user=user).delete()
    client = authenticated_client(user.email)
    response = client.post(
        '/api/v1/moderation/datasets/11/reviews',
        data=json.dumps({'rating': 1, 'comment': 'Bom'}),
        content_type='application/json',
    )
    assert response.status_code == 403


@pytest.mark.django_db
def test_reviewer_can_review_downloaded_dataset(db):
    user = User.objects.get(email='ana.investigadora@fe.up.pt')
    dataset = Dataset.objects.get(dataset_id=1)
    Review.objects.filter(dataset=dataset, user=user).delete()
    Download.objects.create(dataset=dataset, user=user)
    client = authenticated_client(user.email)
    response = client.post(
        '/api/v1/moderation/datasets/1/reviews',
        data=json.dumps({'rating': 1, 'comment': 'Bom'}),
        content_type='application/json',
    )
    assert response.status_code == 200
    assert Review.objects.filter(dataset=dataset, user=user).count() == 1


@pytest.mark.django_db
def test_report_creation(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.post(
        '/api/v1/moderation/reports',
        data=json.dumps({
            'dataset_id': 1,
            'category': 'metadados_incorretos',
            'description': 'Metadados inconsistentes',
        }),
        content_type='application/json',
    )
    assert response.status_code == 200


@pytest.mark.django_db
def test_moderator_lists_reports(db):
    client = authenticated_client('ines.moderadora@argus.isep.ipp.pt')
    response = client.get('/api/v1/moderation/reports')
    assert response.status_code == 200
    assert isinstance(response.json(), list)


@pytest.mark.django_db
def test_contributor_requests_certification(db, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    client = authenticated_client('rui.contribuidor@isep.ipp.pt')
    response = client.post(
        '/api/v1/moderation/datasets/1/certifications',
        {
            'robot_desc': 'TurtleBot4 real',
            'env_desc': 'Laboratório ISEP',
            'real_robot': 'true',
            'not_simulated': 'true',
            'evidence': SimpleUploadedFile('setup.png', b'png evidence', content_type='image/png'),
        },
    )
    assert response.status_code in (200, 409)


@pytest.mark.django_db
def test_moderator_lists_certifications(db):
    client = authenticated_client('ines.moderadora@argus.isep.ipp.pt')
    response = client.get('/api/v1/moderation/certifications')
    assert response.status_code == 200


@pytest.mark.django_db
def test_message_round_trip(db):
    client = authenticated_client('ana.investigadora@fe.up.pt')
    response = client.post(
        '/api/v1/moderation/messages',
        data=json.dumps({
            'receiver_id': 3,
            'dataset_id': 1,
            'body': 'Olá, podes confirmar os dados?',
        }),
        content_type='application/json',
    )
    assert response.status_code == 200


@pytest.mark.django_db
def test_message_cannot_reply_to_a_different_conversation(db):
    sender = User.objects.get(email='ana.investigadora@fe.up.pt')
    other = User.objects.get(email='rui.contribuidor@isep.ipp.pt')
    third = User.objects.get(email='carlos.robotica@ua.pt')
    parent = Message.objects.create(sender=sender, receiver=other, body='Thread original')
    client = authenticated_client(sender.email)
    response = client.post(
        '/api/v1/moderation/messages',
        data=json.dumps({
            'receiver_id': third.user_id,
            'parent_id': parent.message_id,
            'body': 'Resposta a outra pessoa',
        }),
        content_type='application/json',
    )
    assert response.status_code == 400

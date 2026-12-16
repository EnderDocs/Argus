"""Testes de integração completos de Controllers/APIs cobrindo todas as USs (V1-A4) e RNs."""

from __future__ import annotations

import json

import pytest
from django.test import Client

from apps.users.models import User


def _login_client(email: str) -> Client:
    c = Client()
    user = User.objects.get(email=email)
    c.force_login(user)
    return c


@pytest.mark.django_db
def test_v5_auth_providers_password_reset_and_inactive_redirect():
    c = Client()
    res = c.get('/api/v1/users/auth-providers')
    assert res.status_code == 200
    assert set(res.json().keys()) == {'github', 'google'}

    res_reset = c.post(
        '/api/v1/users/password-reset',
        data=json.dumps({'email': 'ana.investigadora@fe.up.pt'}),
        content_type='application/json',
    )
    assert res_reset.status_code == 200
    assert res_reset.json()['success'] is True

    res_inactive = c.get('/accounts/inactive/')
    assert res_inactive.status_code == 302
    assert '/login/?error=inactive' in res_inactive['Location']


@pytest.mark.django_db
def test_c_contributor_dashboard_has_exact_distinct_counts_and_per_row_metrics():
    c = _login_client('rui.contribuidor@isep.ipp.pt')
    res = c.get('/api/v1/analytics/contributor')
    assert res.status_code == 200
    data = res.json()
    # Rui tem exatamente 6 datasets no seed (sem inflação cartesiana)
    assert data['total_datasets'] == 6
    assert data['published_datasets'] == 6
    assert data['downloads'] == 9
    assert len(data['datasets']) == 6
    by_id = {d['dataset_id']: d for d in data['datasets']}
    assert by_id[1]['downloads'] == 5
    assert by_id[1]['avg_rating'] == 1.0


@pytest.mark.django_db
def test_catalog_tags_and_contributor_profile_return_real_counts():
    c = Client()
    tags_res = c.get('/api/v1/catalog/tags')
    assert tags_res.status_code == 200
    tags = {t['name']: t['dataset_count'] for t in tags_res.json()}
    assert tags['imu'] >= 8
    assert tags['indoor'] >= 5

    prof_res = c.get('/api/v1/catalog/contributors/3')
    assert prof_res.status_code == 200
    ds_map = {d['dataset_id']: d for d in prof_res.json()['datasets']}
    assert ds_map[1]['sensor_count'] == 2


@pytest.mark.django_db
def test_m1_m2_m3_m4_m8_moderation_full_workflow_and_history(settings, tmp_path):
    settings.AUDIT_LOG_DIR = tmp_path
    mod = _login_client('ines.moderadora@argus.isep.ipp.pt')

    # M1: aprovar certificação #3 com nota obrigatória
    bad_cert = mod.post(
        '/api/v1/moderation/certifications/3/decision',
        data=json.dumps({'decision': 'aprovado', 'decision_note': ''}),
        content_type='application/json',
    )
    assert bad_cert.status_code == 400

    ok_cert = mod.post(
        '/api/v1/moderation/certifications/3/decision',
        data=json.dumps({'decision': 'aprovado', 'decision_note': 'Setup verificado.'}),
        content_type='application/json',
    )
    assert ok_cert.status_code == 200

    hist_certs = mod.get('/api/v1/moderation/certifications?include_decided=true').json()
    assert any(c['cert_id'] == 3 and c['status'] == 'aprovado' for c in hist_certs)

    # M2: aprovar comprovativo pago #2 + histórico
    ok_pay = mod.post(
        '/api/v1/access/2/decision',
        data=json.dumps({'decision': 'aprovado', 'decision_note': 'Comprovativo OK.'}),
        content_type='application/json',
    )
    assert ok_pay.status_code == 200
    hist_pay = mod.get('/api/v1/access/pending?include_decided=true').json()
    assert any(p['access_id'] == 2 and p['status'] == 'aprovado' for p in hist_pay)

    # M3 + SYS-4: resolver report #1 com unpublish=True (esconde dataset #5 sem apagar)
    ok_rep = mod.post(
        '/api/v1/moderation/reports/1/decision',
        data=json.dumps({'decision': 'resolvido', 'resolution_note': 'Escondido para revisão', 'unpublish': True}),
        content_type='application/json',
    )
    assert ok_rep.status_code == 200
    hist_reps = mod.get('/api/v1/moderation/reports?include_closed=true').json()
    assert any(r['report_id'] == 1 and r['status'] == 'resolvido' for r in hist_reps)
    assert mod.get('/api/v1/catalog/datasets/5').status_code == 404

    # M4 (RN-15): ocultar review #1 e confirmar que moderador a continua a ver com hidden=True
    ok_rev = mod.post(
        '/api/v1/moderation/reviews/1/visibility',
        data=json.dumps({'hidden': True}),
        content_type='application/json',
    )
    assert ok_rev.status_code == 200
    assert ok_rev.json()['hidden'] is True

    # M8 (RN-25): sinalizar utilizador #4 (adiciona 'sinalizado' sem suspender)
    ok_flag = mod.post('/api/v1/moderation/users/4/flag', data='{}', content_type='application/json')
    assert ok_flag.status_code == 200
    assert 'sinalizado' in ok_flag.json()['flags']
    assert 'suspenso' not in ok_flag.json()['flags']


@pytest.mark.django_db
def test_a1_a2_a3_a4_admin_self_suspend_blocked_storage_and_audit_log(settings, tmp_path):
    settings.AUDIT_LOG_DIR = tmp_path
    admin = _login_client('admin@argus.isep.ipp.pt')

    # Admin não pode suspender a própria conta
    res_self = admin.patch(
        '/api/v1/users/1',
        data=json.dumps({'flags': ['suspenso']}),
        content_type='application/json',
    )
    assert res_self.status_code == 403

    # A2: atribuir múltiplos roles acumuláveis à Ana (#4)
    res_roles = admin.patch(
        '/api/v1/users/4',
        data=json.dumps({'roles': ['investigador', 'contribuidor']}),
        content_type='application/json',
    )
    assert res_roles.status_code == 200
    assert set(res_roles.json()['roles']) == {'investigador', 'contribuidor'}

    # A4: analytics inclui storage_bytes real + audit log devolve linhas gravadas
    res_dash = admin.get('/api/v1/analytics/admin')
    assert res_dash.status_code == 200
    assert isinstance(res_dash.json()['storage_bytes'], int)

    res_audit = admin.get('/api/v1/users/audit/log')
    assert res_audit.status_code == 200
    assert len(res_audit.json()['lines']) >= 1


@pytest.mark.django_db
def test_investigator_delete_account_soft_deletes_and_preserves_datasets(settings, tmp_path):
    settings.AUDIT_LOG_DIR = tmp_path
    c = _login_client('rui.contribuidor@isep.ipp.pt')
    res = c.delete('/api/v1/users/me')
    assert res.status_code == 200
    rui = User.objects.get(user_id=3)
    assert 'banido' in rui.flag_set
    assert rui.nome == 'Conta eliminada'
    # Datasets preservados na BD mas escondidos do catálogo público (RN-19)
    assert Client().get('/api/v1/catalog/datasets/1').status_code == 404

"""Testes de integridade da Base de Dados: 11 tabelas, CHECKs, Trigger, Coluna Gerada, Vistas e Transações."""

from __future__ import annotations

import pytest
from django.db import IntegrityError, OperationalError, connection, transaction


@pytest.mark.django_db
def test_schema_has_exact_11_domain_tables():
    expected = {
        'users',
        'datasets',
        'dataset_sensors',
        'tags',
        'dataset_tags',
        'dataset_access',
        'downloads',
        'reviews',
        'reports',
        'certifications',
        'messages',
    }
    with connection.cursor() as cur:
        cur.execute(
            "SELECT table_name FROM information_schema.tables "
            "WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE'"
        )
        tables = {row[0] for row in cur.fetchall()}
    assert expected.issubset(tables)


@pytest.mark.django_db
def test_all_5_sql_views_exist_and_query_cleanly():
    views = [
        'vw_dataset_catalog',
        'vw_moderation_queue',
        'vw_admin_dashboard',
        'vw_role_distribution',
        'vw_monthly_downloads',
    ]
    with connection.cursor() as cur:
        for view in views:
            cur.execute(f'SELECT * FROM {view} LIMIT 5')
            cur.fetchall()


@pytest.mark.django_db
def test_trigger_blocks_access_request_on_public_dataset():
    with pytest.raises((OperationalError, IntegrityError)):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "INSERT INTO dataset_access (dataset_id, user_id, status, justification) "
                    "VALUES (1, 4, 'pendente', 'Tentativa em dataset público')"
                )


@pytest.mark.django_db
def test_check_public_dataset_cannot_have_positive_price():
    with pytest.raises((OperationalError, IntegrityError)):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "INSERT INTO datasets (owner_id, name, description, visibility, status, price, file_path) "
                    "VALUES (3, 'Invalido', 'desc', 'publico', 'publicado', 10.00, 'storage/datasets/3/x.csv')"
                )


@pytest.mark.django_db
def test_check_review_rating_scale_minus1_to_plus1():
    with pytest.raises((OperationalError, IntegrityError)):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "INSERT INTO reviews (dataset_id, user_id, rating, comment) "
                    "VALUES (7, 4, 5, 'Rating fora da escala')"
                )


@pytest.mark.django_db
def test_check_report_requires_dataset_or_target_user():
    with pytest.raises((OperationalError, IntegrityError)):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "INSERT INTO reports (reporter_id, dataset_id, target_user_id, category, description) "
                    "VALUES (4, NULL, NULL, 'dados_falsos', 'Sem alvo')"
                )


@pytest.mark.django_db
def test_check_message_cannot_be_sent_to_self():
    with pytest.raises((OperationalError, IntegrityError)):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "INSERT INTO messages (sender_id, receiver_id, body) "
                    "VALUES (4, 4, 'Mensagem para mim próprio')"
                )


@pytest.mark.django_db
def test_check_access_decision_requires_non_empty_note():
    with pytest.raises((OperationalError, IntegrityError)):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "UPDATE dataset_access SET status = 'aprovado', decision_note = '   ' "
                    "WHERE access_id = 3"
                )


@pytest.mark.django_db
def test_generated_column_prevents_two_pending_certifications_for_same_dataset():
    # Dataset 3 já tem cert_id=3 em estado 'pendente' no seed
    with pytest.raises(IntegrityError):
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "INSERT INTO certifications (dataset_id, status, robot_desc, env_desc) "
                    "VALUES (3, 'pendente', 'Robo duplicado', 'Env duplicado')"
                )


@pytest.mark.django_db
def test_atomic_transaction_rollback_preserves_state():
    with connection.cursor() as cur:
        cur.execute("SELECT status FROM certifications WHERE cert_id = 3")
        before = cur.fetchone()[0]
    assert before == 'pendente'

    try:
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute(
                    "UPDATE certifications SET status='aprovado', decided_by=2, "
                    "decided_at=NOW(), decision_note='Teste rollback' WHERE cert_id = 3"
                )
            raise RuntimeError('Simular falha a meio da transação')
    except RuntimeError:
        pass

    with connection.cursor() as cur:
        cur.execute("SELECT status FROM certifications WHERE cert_id = 3")
        after = cur.fetchone()[0]
    assert after == 'pendente'

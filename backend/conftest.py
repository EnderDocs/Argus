"""Configuração de testes: BD de teste criada a partir dos ficheiros SQL de db/."""

from __future__ import annotations

import getpass
import os
from pathlib import Path

import pytest
from django.core.management import call_command
from django.db import connections

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DB_DIR = PROJECT_ROOT / 'db'
LOCAL_DB_SOCKET = PROJECT_ROOT / '.run' / 'mariadb.sock'


def _connect_admin(MySQLdb, db):
    root_socket = os.getenv('DB_ROOT_SOCKET', str(LOCAL_DB_SOCKET))
    if Path(root_socket).exists():
        return MySQLdb.connect(
            unix_socket=root_socket,
            user=os.getenv('DB_ROOT_USER') or getpass.getuser(),
            charset='utf8mb4',
            autocommit=True,
        )
    return MySQLdb.connect(
        host=db['HOST'],
        port=int(db['PORT']),
        user=os.getenv('DB_ROOT_USER', 'root'),
        password=os.getenv('MYSQL_ROOT_PASSWORD', ''),
        charset='utf8mb4',
        autocommit=True,
    )


def _split_sql(text: str) -> list[str]:
    """Divide um ficheiro SQL em statements, respeitando DELIMITER."""
    statements: list[str] = []
    delimiter = ';'
    buffer: list[str] = []

    for line in text.splitlines():
        stripped = line.strip()
        if stripped.upper().startswith('DELIMITER '):
            delimiter = stripped.split(None, 1)[1]
            continue
        buffer.append(line)
        if stripped.endswith(delimiter):
            stmt = '\n'.join(buffer).strip()
            if stmt:
                statements.append(stmt[: -len(delimiter)].strip())
            buffer = []

    remainder = '\n'.join(buffer).strip()
    if remainder:
        statements.append(remainder)
    return statements


def _execute_sql_file(cursor, path: Path) -> None:
    for statement in _split_sql(path.read_text(encoding='utf-8')):
        cursor.execute(statement)


@pytest.fixture(scope='session')
def django_db_setup(django_db_blocker):
    """Cria `test_<DB_NAME>`, carrega schema/views/seed e corre as migrações Django."""
    from django.conf import settings

    db = settings.DATABASES['default']
    test_db = f'test_{db["NAME"]}'
    import MySQLdb

    with django_db_blocker.unblock():
        root = _connect_admin(MySQLdb, db)
        try:
            with root.cursor() as cursor:
                cursor.execute(f'DROP DATABASE IF EXISTS `{test_db}`')
                cursor.execute(
                    f'CREATE DATABASE `{test_db}` '
                    'CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci'
                )
                grant_host = db['HOST'] if Path(
                    os.getenv('DB_ROOT_SOCKET', str(LOCAL_DB_SOCKET))
                ).exists() else '%'
                cursor.execute(
                    f'GRANT ALL PRIVILEGES ON `{test_db}`.* TO %s@%s',
                    [db['USER'], grant_host],
                )
        finally:
            root.close()

        settings.DATABASES['default']['NAME'] = test_db
        connections.close_all()

        connection = connections['default']
        with connection.cursor() as cursor:
            _execute_sql_file(cursor, DB_DIR / 'schema.sql')
            _execute_sql_file(cursor, DB_DIR / 'views.sql')
            _execute_sql_file(cursor, DB_DIR / 'seed.sql')

        call_command('migrate', verbosity=0, interactive=False)

    yield

    with django_db_blocker.unblock():
        connections.close_all()
        root = _connect_admin(MySQLdb, db)
        try:
            with root.cursor() as cursor:
                cursor.execute(f'DROP DATABASE IF EXISTS `{test_db}`')
        finally:
            root.close()


@pytest.fixture(autouse=True)
def _isolated_storage(settings, tmp_path):
    """Isola storage/ e logs/ dos testes."""
    settings.MEDIA_ROOT = tmp_path / 'storage'
    settings.AUDIT_LOG_DIR = tmp_path / 'logs'

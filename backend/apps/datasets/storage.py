"""Resolução de caminhos de storage (root único: storage/)."""

from __future__ import annotations

import json
import re
import secrets
from pathlib import Path

from django.conf import settings

STAGING_DIR = 'staging'


def storage_root() -> Path:
    return Path(settings.MEDIA_ROOT)


def resolve(rel_path: str) -> Path:
    """Converte o caminho guardado na BD (storage/...) em caminho absoluto."""
    rel = rel_path.removeprefix('storage/').lstrip('/')
    return storage_root() / rel


def dataset_rel_path(user_id: int, dataset_id: int, filename: str) -> str:
    return f'storage/datasets/{user_id}/{dataset_id}/{filename}'


def staging_rel_path(user_id: int, token: str) -> str:
    return f'storage/{STAGING_DIR}/{user_id}/{token}.csv'


def _validate_token(token: str) -> str:
    if not isinstance(token, str) or not re.fullmatch(r'[A-Za-z0-9_-]{20,}', token):
        raise ValueError('Token de upload inválido')
    return token


def staging_meta_path(user_id: int, token: str) -> Path:
    return storage_root() / STAGING_DIR / str(user_id) / f'{_validate_token(token)}.json'


def new_token() -> str:
    return secrets.token_urlsafe(16)


def write_staging(user_id: int, token: str, filename: str, data: bytes, meta: dict) -> None:
    path = resolve(staging_rel_path(user_id, token))
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    staging_meta_path(user_id, token).write_text(
        json.dumps({'filename': filename, **meta}, ensure_ascii=False), encoding='utf-8'
    )


def read_staging_meta(user_id: int, token: str) -> dict | None:
    try:
        meta_path = staging_meta_path(user_id, token)
    except ValueError:
        return None
    if not meta_path.is_file():
        return None
    try:
        return json.loads(meta_path.read_text(encoding='utf-8'))
    except (OSError, json.JSONDecodeError):
        return None


def delete_staging(user_id: int, token: str) -> None:
    staging_rel = staging_rel_path(user_id, token)
    resolve(staging_rel).unlink(missing_ok=True)
    staging_meta_path(user_id, token).unlink(missing_ok=True)


def promote_staging(user_id: int, token: str, dataset_id: int) -> tuple[str, dict]:
    """Move o CSV validado de staging para o caminho definitivo do dataset."""
    meta = read_staging_meta(user_id, token)
    if meta is None:
        raise FileNotFoundError('Upload não encontrado ou expirado')
    src = resolve(staging_rel_path(user_id, token))
    if not src.is_file():
        raise FileNotFoundError('Ficheiro em staging não encontrado')

    filename = Path(meta['filename']).name
    rel = dataset_rel_path(user_id, dataset_id, filename)
    dest = resolve(rel)
    dest.parent.mkdir(parents=True, exist_ok=True)
    src.replace(dest)
    staging_meta_path(user_id, token).unlink(missing_ok=True)
    return rel, meta

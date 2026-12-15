"""Resolução de caminhos de storage (root único: storage/)."""

from __future__ import annotations

import json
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


def staging_meta_path(user_id: int, token: str) -> Path:
    return storage_root() / STAGING_DIR / str(user_id) / f'{token}.json'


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
    meta_path = staging_meta_path(user_id, token)
    if not meta_path.is_file():
        return None
    return json.loads(meta_path.read_text(encoding='utf-8'))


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

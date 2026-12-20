"""Persistência em ficheiros dos rascunhos de submissão de datasets."""

from __future__ import annotations

import json
import re
import secrets
from pathlib import Path

from django.conf import settings

DRAFT_ID_PATTERN = re.compile(r'^[a-f0-9]{32}$')


def _draft_directory(user_id: int) -> Path:
    return Path(settings.MEDIA_ROOT) / 'staging' / str(user_id) / 'drafts'


def _draft_path(user_id: int, draft_id: str) -> Path | None:
    if not isinstance(draft_id, str) or not DRAFT_ID_PATTERN.fullmatch(draft_id):
        return None
    return _draft_directory(user_id) / f'{draft_id}.json'


def list_drafts(user_id: int) -> list[dict]:
    directory = _draft_directory(user_id)
    if not directory.is_dir():
        return []
    drafts = []
    for path in directory.glob('*.json'):
        try:
            draft = json.loads(path.read_text(encoding='utf-8'))
        except (OSError, json.JSONDecodeError):
            continue
        if isinstance(draft, dict) and DRAFT_ID_PATTERN.fullmatch(path.stem):
            drafts.append({'draft_id': path.stem, **draft})
    return sorted(drafts, key=lambda item: item.get('updated_at', ''), reverse=True)


def get_draft(user_id: int, draft_id: str) -> dict | None:
    path = _draft_path(user_id, draft_id)
    if path is None:
        return None
    try:
        draft = json.loads(path.read_text(encoding='utf-8'))
    except (OSError, json.JSONDecodeError):
        return None
    return {'draft_id': draft_id, **draft} if isinstance(draft, dict) else None


def save_draft(user_id: int, draft_id: str | None, draft: dict) -> dict:
    if draft_id is not None and _draft_path(user_id, draft_id) is None:
        raise ValueError('Identificador de rascunho inválido')
    draft_id = draft_id or secrets.token_hex(16)
    path = _draft_path(user_id, draft_id)
    assert path is not None
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix('.tmp')
    temporary.write_text(json.dumps(draft, ensure_ascii=False), encoding='utf-8')
    temporary.replace(path)
    return {'draft_id': draft_id, **draft}


def delete_draft(user_id: int, draft_id: str) -> bool:
    path = _draft_path(user_id, draft_id)
    if path is None or not path.is_file():
        return False
    path.unlink()
    return True

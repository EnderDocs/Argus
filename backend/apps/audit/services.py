"""Auditoria append-only em logs/YYYY_MM_DD.log (RN-18)."""

from __future__ import annotations

from datetime import UTC, datetime

from django.conf import settings


def log_action(actor: str, action: str, detail: str = '') -> None:
    """Escreve uma linha no ficheiro diário de auditoria."""
    now = datetime.now(UTC)
    log_dir = settings.AUDIT_LOG_DIR
    log_dir.mkdir(parents=True, exist_ok=True)
    line = f'{now.isoformat()} | {actor} | {action} | {detail}\n'
    with open(log_dir / f'{now:%Y_%m_%d}.log', 'a', encoding='utf-8') as fh:
        fh.write(line)

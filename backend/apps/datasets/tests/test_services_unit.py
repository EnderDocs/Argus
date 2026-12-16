"""Testes unitários de serviços e modelos de domínio: Audit, Proofs, Storage e User."""

from __future__ import annotations

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from ninja.errors import HttpError

from apps.access.proofs import MAX_PROOF_BYTES, validate_proof
from apps.audit.services import log_action
from apps.datasets import storage
from apps.users.models import User


def test_audit_log_appends_daily_file_format(settings, tmp_path):
    settings.AUDIT_LOG_DIR = tmp_path
    log_action('admin@argus.isep.ipp.pt', 'utilizador_atualizado', 'user_id=4')
    log_action('ines.moderadora@argus.isep.ipp.pt', 'certificacao_aprovado', 'cert_id=3')

    files = list(tmp_path.glob('*.log'))
    assert len(files) == 1
    lines = files[0].read_text(encoding='utf-8').splitlines()
    assert len(lines) == 2
    assert 'admin@argus.isep.ipp.pt | utilizador_atualizado | user_id=4' in lines[0]
    assert 'ines.moderadora@argus.isep.ipp.pt | certificacao_aprovado | cert_id=3' in lines[1]


def test_validate_proof_accepts_valid_pdf_png_jpg():
    import struct, zlib

    pdf_bytes = b'%PDF-1.4\n1 0 obj<<>>endobj\ntrailer<<>>\n%%EOF\n'
    pdf = SimpleUploadedFile('recibo.pdf', pdf_bytes, content_type='application/pdf')
    ext, content = validate_proof(pdf)
    assert ext == '.pdf'
    assert content.startswith(b'%PDF-')

    def _chunk(ctype: bytes, data: bytes) -> bytes:
        c = ctype + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xFFFFFFFF)

    ihdr = struct.pack('>IIBBBBB', 1, 1, 8, 2, 0, 0, 0)
    idat = zlib.compress(b'\x00\x00\x00\x00')
    png_bytes = b'\x89PNG\r\n\x1a\n' + _chunk(b'IHDR', ihdr) + _chunk(b'IDAT', idat) + _chunk(b'IEND', b'')
    png = SimpleUploadedFile('recibo.png', png_bytes, content_type='image/png')
    ext, _ = validate_proof(png)
    assert ext == '.png'

    # Minimal valid JPEG: SOI + APP0 + SOF0 (1x1) + SOS + EOI
    jpg_bytes = (
        b'\xff\xd8'
        b'\xff\xe0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00'
        b'\xff\xc0\x00\x0b\x08\x00\x01\x00\x01\x01\x01\x11\x00'
        b'\xff\xda\x00\x08\x01\x01\x00\x00\x3f\x00\x7f'
        b'\xff\xd9'
    )
    jpg = SimpleUploadedFile('recibo.jpg', jpg_bytes, content_type='image/jpeg')
    ext, _ = validate_proof(jpg)
    assert ext == '.jpg'


def test_validate_proof_rejects_bad_extension_or_magic_bytes():
    txt = SimpleUploadedFile('malicioso.exe', b'MZ...', content_type='application/octet-stream')
    with pytest.raises(HttpError) as exc:
        validate_proof(txt)
    assert exc.value.status_code == 400

    fake_pdf = SimpleUploadedFile('falso.pdf', b'not a real pdf', content_type='application/pdf')
    with pytest.raises(HttpError) as exc2:
        validate_proof(fake_pdf)
    assert exc2.value.status_code == 400


def test_validate_proof_rejects_oversized_file():
    big = SimpleUploadedFile('grande.pdf', b'%PDF-' + b'0' * (MAX_PROOF_BYTES + 10))
    with pytest.raises(HttpError) as exc:
        validate_proof(big)
    assert exc.value.status_code == 413


def test_storage_staging_roundtrip_and_single_use(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    token = storage.new_token()
    storage.write_staging(3, token, 'dados.csv', b'timestamp,ax\n0.0,1.0\n', {'quality': 0.99})

    meta = storage.read_staging_meta(3, token)
    assert meta is not None
    assert meta['quality'] == 0.99

    rel, _ = storage.promote_staging(3, token, 42)
    assert rel.startswith('storage/datasets/3/42/')
    assert storage.resolve(rel).is_file()
    # Token é de uso único
    assert storage.read_staging_meta(3, token) is None


def test_user_roles_and_suspension_helpers():
    u = User(user_id=99, nome='Teste', email='t@t.pt', role='investigador,contribuidor', flags='verificado')
    assert u.roles == {'investigador', 'contribuidor'}
    assert u.has_role('contribuidor')
    assert not u.has_role('admin')
    assert not u.is_suspended

    u.flags = 'verificado,suspenso'
    assert u.is_suspended
    assert not u.is_active

    u.flags = 'banido'
    assert u.is_suspended
    assert not u.is_active

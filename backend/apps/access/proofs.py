"""Validação estrutural de comprovativos sem confiar no nome ou MIME."""

import re
import struct
import zlib
from pathlib import Path

from ninja.errors import HttpError

MAX_PROOF_BYTES = 2 * 1024 * 1024
PROOF_EXTENSIONS = {'.pdf', '.png', '.jpg', '.jpeg'}


def _valid_pdf(data):
    if not re.match(rb'%PDF-(?:1\.[0-7]|2\.0)\b', data):
        return False
    return bool(re.search(rb'%%EOF\s*$', data.rstrip()))


def _valid_png(data):
    if not data.startswith(b'\x89PNG\r\n\x1a\n'):
        return False
    pos, chunks, compressed = 8, [], bytearray()
    try:
        while pos + 12 <= len(data):
            size = struct.unpack_from('>I', data, pos)[0]
            end = pos + 12 + size
            if end > len(data):
                return False
            kind = data[pos + 4:pos + 8]
            content = data[pos + 8:pos + 8 + size]
            crc = struct.unpack_from('>I', data, pos + 8 + size)[0]
            if zlib.crc32(kind + content) != crc:
                return False
            chunks.append(kind)
            if kind == b'IHDR':
                if len(chunks) != 1 or size != 13:
                    return False
                width, height = struct.unpack_from('>II', content)
                if not width or not height or width * height > 25_000_000:
                    return False
            elif kind == b'IDAT':
                compressed.extend(content)
            elif kind == b'IEND':
                if size or end != len(data) or not compressed:
                    return False
                decoder = zlib.decompressobj()
                decoder.decompress(compressed, 100_000_001)
                return decoder.eof and not decoder.unused_data and not decoder.unconsumed_tail
            pos = end
    except (ValueError, struct.error, zlib.error):
        return False
    return False


def _valid_jpeg(data):
    if not data.startswith(b'\xff\xd8') or not data.endswith(b'\xff\xd9'):
        return False
    pos, frame, scan = 2, False, False
    while pos < len(data) - 1:
        if data[pos] != 0xff:
            return False
        while pos < len(data) and data[pos] == 0xff:
            pos += 1
        if pos >= len(data):
            return False
        marker = data[pos]
        pos += 1
        if marker == 0xd9:
            return frame and scan and pos == len(data)
        if marker in (0xd8, 0x00) or 0xd0 <= marker <= 0xd7:
            return False
        if marker == 0x01:
            continue
        if pos + 2 > len(data):
            return False
        length = int.from_bytes(data[pos:pos + 2], 'big')
        if length < 2 or pos + length > len(data):
            return False
        if marker in (0xc0, 0xc1, 0xc2, 0xc3, 0xc5, 0xc6, 0xc7, 0xc9, 0xca, 0xcb, 0xcd, 0xce, 0xcf):
            if length < 8 or not int.from_bytes(data[pos + 3:pos + 5], 'big') or not int.from_bytes(data[pos + 5:pos + 7], 'big'):
                return False
            frame = True
        pos += length
        if marker == 0xda:
            if not frame or length < 6:
                return False
            scan = True
            while pos < len(data) - 1:
                if data[pos] != 0xff:
                    pos += 1
                elif data[pos + 1] == 0x00 or 0xd0 <= data[pos + 1] <= 0xd7:
                    pos += 2
                else:
                    break
    return False


def validate_proof(upload):
    extension = Path(upload.name).suffix.lower()
    if extension not in PROOF_EXTENSIONS:
        raise HttpError(400, 'Comprovativo tem de ser PDF, PNG ou JPG')
    if upload.size > MAX_PROOF_BYTES:
        raise HttpError(413, 'O comprovativo excede 2 MB')
    data = upload.read(MAX_PROOF_BYTES + 1)
    if len(data) > MAX_PROOF_BYTES:
        raise HttpError(413, 'O comprovativo excede 2 MB')
    valid = {'.pdf': _valid_pdf, '.png': _valid_png, '.jpg': _valid_jpeg, '.jpeg': _valid_jpeg}
    if not valid[extension](data):
        raise HttpError(400, 'Comprovativo inválido ou corrompido')
    return extension, data

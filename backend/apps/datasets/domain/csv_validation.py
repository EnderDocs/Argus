"""Validação de CSV (SYS-1) e geração de preview_json.

Regras bloqueantes (RN-04, RN-05):
  - ficheiro em UTF-8;
  - separador vírgula;
  - primeira coluna chamada `timestamp` com valores estritamente crescentes.

Avisos não bloqueantes (reduzem a nota Q):
  - lacunas temporais, saturação de sinal, valores omissos.
"""

from __future__ import annotations

import csv
import io
import math
from dataclasses import dataclass, field
from datetime import datetime
from itertools import pairwise

from .quality import compute_quality

MAX_PREVIEW_ROWS = 50
MAX_ERRORS = 20
GAP_FACTOR = 5.0


@dataclass(frozen=True)
class CsvError:
    line: int
    column: str | None
    message: str


@dataclass
class CsvReport:
    valid: bool
    errors: list[CsvError] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    columns: list[str] = field(default_factory=list)
    total_rows: int = 0
    preview: dict = field(default_factory=dict)
    metrics: dict = field(default_factory=dict)
    quality: float = 0.0


def _parse_timestamp(raw: str) -> float | None:
    raw = raw.strip()
    if not raw:
        return None
    try:
        value = float(raw)
        return value if math.isfinite(value) else None
    except ValueError:
        pass
    try:
        return datetime.fromisoformat(raw).timestamp()
    except ValueError:
        return None


def _fail(errors: list[CsvError], columns: list[str] | None = None) -> CsvReport:
    return CsvReport(valid=False, errors=errors, columns=columns or [])


def validate_csv(data: bytes, declared_sample_rate: float | None = None) -> CsvReport:
    """Valida o CSV em memória e devolve erros, avisos, preview e nota Q."""
    try:
        text = data.decode('utf-8-sig')
    except UnicodeDecodeError as exc:
        line = data[: exc.start].count(b'\n') + 1
        return _fail([CsvError(line, None, 'Ficheiro não está codificado em UTF-8')])

    reader = csv.reader(io.StringIO(text, newline=''))
    try:
        header = [h.strip() for h in next(reader)]
    except StopIteration:
        return _fail([CsvError(1, None, 'Ficheiro vazio')])

    if len(header) == 1 and ';' in header[0]:
        return _fail(
            [CsvError(1, None, 'Separador inválido: usar vírgula (,)')], header
        )

    if not header or header[0].lower() != 'timestamp':
        return _fail(
            [
                CsvError(
                    1,
                    header[0] if header else None,
                    "A primeira coluna tem de se chamar 'timestamp'",
                )
            ],
            header,
        )

    errors: list[CsvError] = []
    timestamps: list[float] = []
    numeric_cols = header[1:]
    col_values: dict[str, list[float]] = {c: [] for c in numeric_cols}
    preview_rows: list[list[str]] = []
    missing_cells = 0
    total_cells = 0
    total_rows = 0

    for row in reader:
        if not row or all(not cell.strip() for cell in row):
            continue
        total_rows += 1
        line = reader.line_num

        if len(row) != len(header):
            if len(errors) < MAX_ERRORS:
                errors.append(
                    CsvError(
                        line,
                        None,
                        f'Esperadas {len(header)} colunas, encontradas {len(row)}',
                    )
                )
            continue

        ts = _parse_timestamp(row[0])
        if ts is None:
            if len(errors) < MAX_ERRORS:
                errors.append(CsvError(line, 'timestamp', 'Timestamp inválido'))
        else:
            if timestamps and ts <= timestamps[-1] and len(errors) < MAX_ERRORS:
                errors.append(
                    CsvError(
                        line,
                        'timestamp',
                        'Timestamp não é estritamente crescente',
                    )
                )
            timestamps.append(ts)

        for idx, col in enumerate(numeric_cols, start=1):
            raw = row[idx].strip()
            total_cells += 1
            if raw == '':
                missing_cells += 1
                continue
            try:
                value = float(raw)
                if not math.isfinite(value):
                    raise ValueError
                col_values[col].append(value)
            except ValueError:
                if len(errors) < MAX_ERRORS:
                    errors.append(CsvError(line, col, 'Valor numérico inválido'))

        if len(preview_rows) < MAX_PREVIEW_ROWS:
            preview_rows.append(row)

    if total_rows == 0:
        errors.append(CsvError(2, None, 'O ficheiro não tem linhas de dados'))

    gaps = 0
    gap_ratio = 0.0
    actual_rate: float | None = None
    rate_deviation = 0.0
    if len(timestamps) >= 2:
        deltas = [b - a for a, b in pairwise(timestamps)]
        positive = [d for d in deltas if d > 0]
        step = min(positive) if positive else 0.0
        if step > 0:
            actual_rate = 1.0 / step
            gaps = sum(1 for d in deltas if d > GAP_FACTOR * step)
            gap_ratio = gaps / len(deltas)
        if declared_sample_rate and declared_sample_rate > 0 and actual_rate:
            rate_deviation = (
                abs(actual_rate - declared_sample_rate) / declared_sample_rate
            )

    sat_hits = 0
    sat_total = 0
    for values in col_values.values():
        if len(values) < 2:
            continue
        lo, hi = min(values), max(values)
        if hi <= lo:
            continue
        sat_total += len(values)
        sat_hits += sum(1 for v in values if v == lo or v == hi)
    saturation = sat_hits / sat_total if sat_total else 0.0
    missing = missing_cells / total_cells if total_cells else 0.0

    warnings: list[str] = []
    if gaps:
        warnings.append(f'{gaps} lacuna(s) temporal(is) detetada(s)')
    if saturation > 0:
        warnings.append(f'Saturação de sinal em {saturation:.1%} das amostras')
    if missing > 0:
        warnings.append(f'{missing:.1%} de células vazias')

    metrics = {
        'rows': total_rows,
        'columns': len(header),
        'rate_deviation': round(rate_deviation, 4),
        'gaps_detected': gaps,
        'gap_ratio': round(gap_ratio, 4),
        'signal_saturation': round(saturation, 4),
        'missing_values': round(missing, 4),
        'actual_sample_rate': round(actual_rate, 3) if actual_rate else None,
    }

    valid = not errors
    preview = {
        'columns': header,
        'rows': preview_rows,
        'total_rows': total_rows,
        'truncated': total_rows > len(preview_rows),
    }

    return CsvReport(
        valid=valid,
        errors=errors,
        warnings=warnings,
        columns=header,
        total_rows=total_rows,
        preview=preview,
        metrics=metrics,
        quality=compute_quality(
            rate_deviation=rate_deviation,
            gap_ratio=gap_ratio,
            signal_saturation=saturation,
            missing_values=missing,
        ),
    )


def build_preview(path) -> dict:
    """Regenera o preview_json a partir do CSV guardado em storage."""
    with open(path, encoding='utf-8-sig', newline='') as fh:
        reader = csv.reader(fh)
        try:
            header = [h.strip() for h in next(reader)]
        except StopIteration:
            return {'columns': [], 'rows': [], 'total_rows': 0, 'truncated': False}
        rows: list[list[str]] = []
        total = 0
        for row in reader:
            if not row or all(not cell.strip() for cell in row):
                continue
            total += 1
            if len(rows) < MAX_PREVIEW_ROWS:
                rows.append(row)
    return {
        'columns': header,
        'rows': rows,
        'total_rows': total,
        'truncated': total > len(rows),
    }

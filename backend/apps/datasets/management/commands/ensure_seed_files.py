"""Gera ficheiros CSV realistas em falta para os datasets do seed (idempotente)."""

from __future__ import annotations

import math

from django.core.management.base import BaseCommand

from apps.datasets import storage
from apps.datasets.domain.csv_validation import build_preview
from apps.datasets.models import Dataset


def _generate_csv_bytes(dataset: Dataset) -> bytes:
    rate = float(dataset.sample_rate or 100.0)
    dt = 1.0 / max(rate, 1.0)
    seed = int(dataset.dataset_id) * 1.37
    rows = 120

    lines = ['timestamp,ax,ay,az,gx,gy,gz']
    for i in range(rows):
        t = i * dt
        ax = 0.15 * math.sin(2.0 * math.pi * 1.2 * t + seed) + 0.02 * math.cos(7.0 * t)
        ay = 0.12 * math.cos(2.0 * math.pi * 0.9 * t + seed * 0.5)
        az = 9.81 + 0.08 * math.sin(2.0 * math.pi * 2.5 * t + seed)
        gx = 0.05 * math.sin(2.0 * math.pi * 0.7 * t + seed)
        gy = 0.04 * math.cos(2.0 * math.pi * 0.6 * t + seed)
        gz = 0.10 * math.sin(2.0 * math.pi * 0.3 * t)
        lines.append(
            f'{t:.4f},{ax:.4f},{ay:.4f},{az:.4f},{gx:.4f},{gy:.4f},{gz:.4f}'
        )
    return ('\n'.join(lines) + '\n').encode('utf-8')


class Command(BaseCommand):
    help = 'Garante que todos os datasets na BD têm ficheiro CSV em storage/ e preview_json preenchido.'

    def handle(self, *args, **options):
        created = 0
        previews = 0
        for dataset in Dataset.objects.all().order_by('dataset_id'):
            if not dataset.file_path:
                continue
            path = storage.resolve(dataset.file_path)
            if not path.is_file():
                path.parent.mkdir(parents=True, exist_ok=True)
                raw = _generate_csv_bytes(dataset)
                path.write_bytes(raw)
                created += 1
            else:
                raw = path.read_bytes()

            if not dataset.preview_json:
                preview = build_preview(path)
                dataset.preview_json = preview
                dataset.save(update_fields=['preview_json'])
                previews += 1

        self.stdout.write(
            self.style.SUCCESS(
                f'ensure_seed_files: {created} CSV(s) criados, {previews} preview_json gerados.'
            )
        )

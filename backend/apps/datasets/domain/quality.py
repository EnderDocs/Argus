"""Nota de Qualidade Técnica (Q) — ver docs/use_cases/modelacao_casos_de_uso.md §4.2."""

WEIGHTS = {
    'rate_deviation': 0.35,
    'gap_ratio': 0.25,
    'signal_saturation': 0.20,
    'missing_values': 0.20,
}


def compute_quality(
    rate_deviation: float = 0.0,
    gap_ratio: float = 0.0,
    signal_saturation: float = 0.0,
    missing_values: float = 0.0,
) -> float:
    """Q em [0.00, 1.00]; 1.00 = série perfeita, 0.00 = pior caso."""
    penalty = (
        WEIGHTS['rate_deviation'] * min(max(rate_deviation, 0.0), 1.0)
        + WEIGHTS['gap_ratio'] * min(max(gap_ratio, 0.0), 1.0)
        + WEIGHTS['signal_saturation'] * min(max(signal_saturation, 0.0), 1.0)
        + WEIGHTS['missing_values'] * min(max(missing_values, 0.0), 1.0)
    )
    return round(max(0.0, 1.0 - penalty), 2)

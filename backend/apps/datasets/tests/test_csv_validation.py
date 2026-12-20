from apps.datasets.domain.csv_validation import validate_csv


def test_valid_csv():
    data = b'timestamp,ax,ay\n0.00,0.1,0.2\n0.01,0.1,0.2\n0.02,0.1,0.2\n'
    report = validate_csv(data, declared_sample_rate=100)
    assert report.valid
    assert report.errors == []
    assert report.total_rows == 3
    assert report.columns == ['timestamp', 'ax', 'ay']
    assert report.preview['rows'][0] == ['0.00', '0.1', '0.2']
    assert report.quality == 1.0


def test_non_utf8_is_blocking():
    data = 'timestamp,ax\n0.00,1\n'.encode('latin-1') + b'\xe9'
    report = validate_csv(data)
    assert not report.valid
    assert report.errors[0].message == 'Ficheiro não está codificado em UTF-8'


def test_semicolon_separator_is_blocking():
    report = validate_csv(b'timestamp;ax\n0.00;1\n')
    assert not report.valid
    assert 'Separador inválido' in report.errors[0].message


def test_missing_timestamp_column_is_blocking():
    report = validate_csv(b'time,ax\n0.00,1\n')
    assert not report.valid
    assert report.errors[0].column == 'time'


def test_non_increasing_timestamp_is_blocking():
    report = validate_csv(b'timestamp,ax\n0.00,1\n0.00,2\n')
    assert not report.valid
    assert report.errors[0].line == 3
    assert report.errors[0].column == 'timestamp'


def test_non_finite_timestamp_is_blocking():
    report = validate_csv(b'timestamp,ax\nnan,1\n0.01,2\n')
    assert not report.valid
    assert report.errors[0].column == 'timestamp'
    assert report.errors[0].message == 'Timestamp inválido'


def test_non_finite_sensor_value_is_blocking():
    report = validate_csv(b'timestamp,ax\n0.00,1e999\n0.01,2\n')
    assert not report.valid
    assert report.errors[0].column == 'ax'
    assert report.errors[0].message == 'Valor numérico inválido'


def test_non_numeric_value_reports_line_and_column():
    report = validate_csv(b'timestamp,ax\n0.00,abc\n')
    assert not report.valid
    assert report.errors[0].line == 2
    assert report.errors[0].column == 'ax'


def test_gaps_and_missing_values_reduce_quality():
    data = b'timestamp,ax\n0.00,1\n0.01,\n0.50,2\n'
    report = validate_csv(data)
    assert report.valid
    assert report.metrics['gaps_detected'] == 1
    assert report.metrics['missing_values'] > 0
    assert report.quality < 1.0
    assert report.warnings

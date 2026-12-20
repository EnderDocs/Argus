from ninja import Schema
from pydantic import Field


class SensorIn(Schema):
    model: str
    position: str
    details: str | None = None


class DatasetCreateIn(Schema):
    draft_id: str | None = None
    name: str
    description: str
    dataset_version: str = 'v1.0'
    visibility: str = 'publico'
    price: float = 0.0
    sample_rate: float | None = None
    device_model: str | None = None
    connection: str = 'wired'
    tags: list[str] = Field(default_factory=list)
    sensors: list[SensorIn] = Field(default_factory=list)
    upload_token: str


class CsvErrorOut(Schema):
    line: int
    column: str | None
    message: str


class DatasetDraftIn(Schema):
    draft_id: str | None = None
    dataset_id: int | None = None
    step: int = 1
    metadata: dict[str, str]
    sensors: list[SensorIn] = Field(default_factory=list)
    upload_token: str | None = None
    real_data: bool = False
    accept_requests: bool = False


class UploadValidationOut(Schema):
    token: str | None
    filename: str
    size: int
    valid: bool
    errors: list[CsvErrorOut]
    warnings: list[str]
    columns: list[str]
    total_rows: int
    preview_json: dict
    quality: float
    metrics: dict


class DatasetOut(Schema):
    dataset_id: int
    name: str
    dataset_version: str
    visibility: str
    status: str
    price: float
    sample_rate: float | None
    device_model: str | None
    connection: str
    file_path: str
    preview_json: dict | None = None
    quality: float | None = None

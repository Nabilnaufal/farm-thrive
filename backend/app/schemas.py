from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, field_validator


class UserRegistrationRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    name: str = Field(min_length=2, max_length=80)
    email: str = Field(min_length=5, max_length=254)
    password: str = Field(min_length=8, max_length=128)

    @field_validator('email')
    @classmethod
    def normalize_email(cls, value: str) -> str:
        normalized = value.strip().lower()
        if normalized.count('@') != 1 or normalized.startswith('@'):
            raise ValueError('Email tidak valid.')
        return normalized


class LoginRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    email: str = Field(min_length=5, max_length=254)
    password: str = Field(min_length=8, max_length=128)

    @field_validator('email')
    @classmethod
    def normalize_email(cls, value: str) -> str:
        normalized = value.strip().lower()
        if normalized.count('@') != 1 or normalized.startswith('@'):
            raise ValueError('Email tidak valid.')
        return normalized


class EmailOtpVerificationRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    email: str = Field(min_length=5, max_length=254)
    token: str = Field(min_length=6, max_length=8)

    @field_validator('email')
    @classmethod
    def normalize_email(cls, value: str) -> str:
        normalized = value.strip().lower()
        if normalized.count('@') != 1 or normalized.startswith('@'):
            raise ValueError('Email tidak valid.')
        return normalized

    @field_validator('token')
    @classmethod
    def validate_token(cls, value: str) -> str:
        token = value.strip()
        if not token.isdigit():
            raise ValueError('Kode verifikasi harus berupa angka.')
        return token


class TokenRefreshRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    refresh_token: str = Field(min_length=10)


class MeasurementRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    device_id: str = Field(min_length=1, max_length=80)
    field_name: str = Field(min_length=1, max_length=120)
    target_crop: str = Field(default='Jagung', min_length=2, max_length=80)
    measured_at: datetime
    ph: float
    moisture: float
    temperature: float
    nitrogen: float
    phosphorus: float
    potassium: float
    ec: float | None = None
    rainfall: float | None = Field(default=None, ge=0, le=2000)


class ChecklistUpdateRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    completed: list[int] = Field(default_factory=list, max_length=20)


class ProfileUpdateRequest(BaseModel):
    model_config = ConfigDict(extra='forbid')

    name: str | None = Field(default=None, min_length=2, max_length=80)
    field_name: str | None = Field(default=None, min_length=1, max_length=120)
    field_area: str | None = Field(default=None, max_length=80)
    field_location: str | None = Field(default=None, max_length=160)
    field_crop: str | None = Field(default=None, max_length=80)
    soil_type: str | None = Field(default=None, max_length=80)

from __future__ import annotations

import os
from dataclasses import asdict

from fastapi import Depends, FastAPI, HTTPException, Query, Response, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from fastapi.middleware.cors import CORSMiddleware

from .domain import MeasurementInput, MeasurementValidationError, SoilAnalysisEngine
from .repository import (
    SupabaseConfigurationError,
    SupabaseError,
    SupabaseRepository,
)
from .schemas import (
    ChecklistUpdateRequest,
    EmailOtpVerificationRequest,
    LoginRequest,
    MeasurementRequest,
    ProfileUpdateRequest,
    TokenRefreshRequest,
    UserRegistrationRequest,
)


cors_origins = [
    origin.strip()
    for origin in os.getenv('SOILSENSE_CORS_ORIGINS', '*').split(',')
    if origin.strip()
]
try:
    repository: SupabaseRepository | None = SupabaseRepository.from_environment()
    supabase_configuration_error: str | None = None
except SupabaseConfigurationError as error:
    repository = None
    supabase_configuration_error = str(error)
engine = SoilAnalysisEngine()
bearer_scheme = HTTPBearer(auto_error=False)

app = FastAPI(
    title='SoilSense API',
    version='1.0.0',
    description='API pengukuran dan analisis kondisi tanah berbasis aturan ahli.',
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins if cors_origins else ['*'],
    allow_credentials=False,
    allow_methods=['GET', 'POST', 'PATCH', 'DELETE', 'OPTIONS'],
    allow_headers=['*'],
)


@app.get('/')
def root() -> dict[str, str]:
    return {
        'name': 'SoilSense API',
        'status': 'ok',
        'health': '/health',
        'docs': '/docs',
    }


@app.get('/health')
def health() -> dict[str, str]:
    return {
        'status': 'ok' if repository is not None else 'configuration_required',
        'storage': 'supabase',
    }


def _repository() -> SupabaseRepository:
    if repository is None:
        raise HTTPException(
            status_code=503,
            detail=supabase_configuration_error or 'Supabase belum dikonfigurasi.',
        )
    return repository


def current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
) -> dict:
    if credentials is None or credentials.scheme.lower() != 'bearer':
        raise HTTPException(status_code=401, detail='Autentikasi diperlukan.')
    try:
        return _repository().get_authenticated_user(credentials.credentials)
    except SupabaseError as error:
        raise HTTPException(status_code=401, detail=str(error)) from error


def _auth_response(session: dict) -> dict:
    access_token = session.get('access_token')
    refresh_token = session.get('refresh_token')
    user = session['user']
    if not access_token:
        return {
            'requires_email_confirmation': True,
            'message': 'Akun dibuat. Buka email Anda untuk konfirmasi, lalu masuk.',
            'user': user,
        }
    res = {
        'access_token': access_token,
        'token_type': 'bearer',
        'expires_in': session.get('expires_in'),
        'user': user,
    }
    if refresh_token:
        res['refresh_token'] = refresh_token
    return res


@app.post('/api/v1/auth/register', status_code=status.HTTP_201_CREATED)
def register(request: UserRegistrationRequest) -> dict:
    try:
        session = _repository().register(
            name=request.name.strip(), email=request.email, password=request.password,
        )
        return _auth_response(session)
    except SupabaseError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error


@app.post('/api/v1/auth/login')
def login(request: LoginRequest) -> dict:
    try:
        session = _repository().login(email=request.email, password=request.password)
        return _auth_response(session)
    except SupabaseError as error:
        raise HTTPException(status_code=401, detail=str(error)) from error


@app.post('/api/v1/auth/refresh')
def refresh_token(request: TokenRefreshRequest) -> dict:
    try:
        session = _repository().refresh_session(request.refresh_token)
        return _auth_response(session)
    except SupabaseError as error:
        raise HTTPException(status_code=401, detail='Refresh token tidak valid atau kedaluwarsa.') from error


@app.post('/api/v1/auth/verify-email')
def verify_email(request: EmailOtpVerificationRequest) -> dict:
    try:
        session = _repository().verify_email_otp(
            email=request.email, token=request.token,
        )
        return _auth_response(session)
    except SupabaseError as error:
        raise HTTPException(
            status_code=400,
            detail='Kode verifikasi salah, kedaluwarsa, atau sudah digunakan.',
        ) from error


@app.get('/api/v1/auth/me')
def me(user: dict = Depends(current_user)) -> dict:
    return {'id': user['id'], 'name': user['name'], 'email': user['email']}


def _measurement_and_analysis(
    request: MeasurementRequest, *, user_id: str,
) -> tuple[MeasurementInput, dict]:
    measurement = MeasurementInput(
        ph=request.ph,
        moisture=request.moisture,
        temperature=request.temperature,
        nitrogen=request.nitrogen,
        phosphorus=request.phosphorus,
        potassium=request.potassium,
        ec=request.ec,
        rainfall=request.rainfall,
    )
    try:
        analysis = engine.analyze(measurement, target_crop=request.target_crop)
    except MeasurementValidationError as error:
        raise HTTPException(status_code=422, detail=str(error)) from error

    field_profile = _repository().get_profile(user_id=user_id)
    analysis['field_context'] = {
        'field_name': request.field_name,
        'field_area': field_profile.get('field_area', ''),
        'field_location': field_profile.get('field_location', ''),
        'field_crop': analysis['target_crop'],
        'soil_type': field_profile.get('soil_type', ''),
        'note': (
            'Target tanaman dari profil lahan digunakan untuk menentukan '
            'rentang parameter pH dan hara. Luas, lokasi, serta jenis tanah '
            'dicatat sebagai konteks dan perlu divalidasi bersama ahli setempat.'
        ),
    }

    return measurement, analysis


@app.post('/api/v1/measurements', status_code=201)
def create_measurement(
    request: MeasurementRequest, user: dict = Depends(current_user),
) -> dict:
    measurement, analysis = _measurement_and_analysis(request, user_id=user['id'])
    return _repository().save(
        user_id=user['id'],
        device_id=request.device_id,
        field_name=request.field_name,
        measured_at=request.measured_at.isoformat(),
        payload={**asdict(measurement), 'target_crop': request.target_crop},
        analysis=analysis,
    )


@app.patch('/api/v1/measurements/{measurement_id}')
def update_measurement(
    measurement_id: int,
    request: MeasurementRequest,
    user: dict = Depends(current_user),
) -> dict:
    measurement, analysis = _measurement_and_analysis(request, user_id=user['id'])
    updated = _repository().update_measurement(
        measurement_id,
        user_id=user['id'],
        device_id=request.device_id,
        field_name=request.field_name,
        measured_at=request.measured_at.isoformat(),
        payload={**asdict(measurement), 'target_crop': request.target_crop},
        analysis=analysis,
    )
    if updated is None:
        raise HTTPException(status_code=404, detail='Pengukuran tidak ditemukan.')
    return updated


@app.patch('/api/v1/measurements/{measurement_id}/checklist')
def update_measurement_checklist(
    measurement_id: int,
    request: ChecklistUpdateRequest,
    user: dict = Depends(current_user),
) -> dict:
    completed = sorted({item for item in request.completed if 0 <= item <= 4})
    measurement = _repository().update_checklist(
        measurement_id, user_id=user['id'], completed=completed,
    )
    if measurement is None:
        raise HTTPException(status_code=404, detail='Pengukuran tidak ditemukan.')
    return measurement


@app.get('/api/v1/measurements')
def list_measurements(
    limit: int = Query(default=20, ge=1, le=100), user: dict = Depends(current_user),
) -> list[dict]:
    return _repository().list(user_id=user['id'], limit=limit)


@app.get('/api/v1/measurements/{measurement_id}')
def get_measurement(measurement_id: int, user: dict = Depends(current_user)) -> dict:
    measurement = _repository().get(measurement_id, user_id=user['id'])
    if measurement is None:
        raise HTTPException(status_code=404, detail='Pengukuran tidak ditemukan.')
    return measurement


@app.delete('/api/v1/measurements/{measurement_id}', status_code=status.HTTP_204_NO_CONTENT)
def delete_measurement(
    measurement_id: int, user: dict = Depends(current_user),
) -> Response:
    measurement = _repository().get(measurement_id, user_id=user['id'])
    if measurement is None:
        raise HTTPException(status_code=404, detail='Pengukuran tidak ditemukan.')
    _repository().delete(measurement_id, user_id=user['id'])
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@app.get('/api/v1/profile')
def profile(user: dict = Depends(current_user)) -> dict:
    return _repository().get_profile(user_id=user['id'])


@app.patch('/api/v1/profile')
def update_profile(
    request: ProfileUpdateRequest, user: dict = Depends(current_user),
) -> dict:
    values = request.model_dump(exclude_none=True)
    if not values:
        return _repository().get_profile(user_id=user['id'])
    return _repository().update_profile(user_id=user['id'], values=values)


@app.get('/api/v1/dashboard')
def dashboard(user: dict = Depends(current_user)) -> dict:
    latest = _repository().latest(user_id=user['id'])
    return {
        'device': {
            'id': latest['device_id'] if latest else None,
            'status': 'connected' if latest else 'unknown',
        },
        'latest_measurement': latest,
        # Grafik perkembangan harus memakai riwayat aktual tiap lahan, bukan
        # hanya sepuluh data dashboard terbaru dari seluruh lahan.
        'history': _repository().list(user_id=user['id'], limit=100),
    }

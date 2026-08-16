from __future__ import annotations

import os
from contextlib import asynccontextmanager
from dataclasses import asdict
from pathlib import Path

from fastapi import Depends, FastAPI, HTTPException, Query, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from fastapi.middleware.cors import CORSMiddleware

from .domain import MeasurementInput, MeasurementValidationError, SoilAnalysisEngine
from .repository import MeasurementRepository
from .schemas import LoginRequest, MeasurementRequest, UserRegistrationRequest
from .security import PasswordService, TokenService, TokenValidationError


database_path = os.getenv(
    'SOILSENSE_DATABASE_PATH',
    str(Path(__file__).resolve().parents[1] / 'data' / 'soilsense.db'),
)
cors_origins = [
    origin.strip()
    for origin in os.getenv('SOILSENSE_CORS_ORIGINS', '*').split(',')
    if origin.strip()
]
repository = MeasurementRepository(database_path)
engine = SoilAnalysisEngine()
password_service = PasswordService()
token_service = TokenService()
bearer_scheme = HTTPBearer(auto_error=False)

# Vercel's serverless runtime may not issue an ASGI lifespan event for every
# cold start. Initialise its temporary SQLite location eagerly when deployed.
if os.getenv('VERCEL'):
    repository.initialize()


@asynccontextmanager
async def lifespan(_: FastAPI):
    repository.initialize()
    yield


app = FastAPI(
    title='SoilSense API',
    version='1.0.0',
    description='API pengukuran dan analisis kondisi tanah berbasis aturan ahli.',
    lifespan=lifespan,
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins,
    allow_credentials=False,
    allow_methods=['GET', 'POST'],
    allow_headers=['Authorization', 'Content-Type'],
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
    return {'status': 'ok'}


def current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
) -> dict:
    if credentials is None or credentials.scheme.lower() != 'bearer':
        raise HTTPException(status_code=401, detail='Autentikasi diperlukan.')
    try:
        user_id = token_service.verify(credentials.credentials)
    except TokenValidationError as error:
        raise HTTPException(status_code=401, detail=str(error)) from error
    user = repository.get_user(user_id)
    if user is None:
        raise HTTPException(status_code=401, detail='Sesi tidak valid.')
    return user


def _auth_response(user: dict) -> dict:
    token, expires_at = token_service.create(user['id'])
    return {
        'access_token': token,
        'token_type': 'bearer',
        'expires_at': expires_at,
        'user': {'id': user['id'], 'name': user['name'], 'email': user['email']},
    }


@app.post('/api/v1/auth/register', status_code=status.HTTP_201_CREATED)
def register(request: UserRegistrationRequest) -> dict:
    if repository.get_user_by_email(request.email) is not None:
        raise HTTPException(status_code=409, detail='Email sudah terdaftar.')
    user = repository.create_user(
        name=request.name.strip(),
        email=request.email,
        password_hash=password_service.hash(request.password),
    )
    return _auth_response(user)


@app.post('/api/v1/auth/login')
def login(request: LoginRequest) -> dict:
    user = repository.get_user_by_email(request.email)
    if user is None or not password_service.verify(request.password, user['password_hash']):
        raise HTTPException(status_code=401, detail='Email atau kata sandi salah.')
    return _auth_response(user)


@app.get('/api/v1/auth/me')
def me(user: dict = Depends(current_user)) -> dict:
    return {'id': user['id'], 'name': user['name'], 'email': user['email']}


@app.post('/api/v1/measurements', status_code=201)
def create_measurement(
    request: MeasurementRequest, user: dict = Depends(current_user),
) -> dict:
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

    return repository.save(
        user_id=user['id'],
        device_id=request.device_id,
        field_name=request.field_name,
        measured_at=request.measured_at.isoformat(),
        payload={**asdict(measurement), 'target_crop': request.target_crop},
        analysis=analysis,
    )


@app.get('/api/v1/measurements')
def list_measurements(
    limit: int = Query(default=20, ge=1, le=100), user: dict = Depends(current_user),
) -> list[dict]:
    return repository.list(user_id=user['id'], limit=limit)


@app.get('/api/v1/measurements/{measurement_id}')
def get_measurement(measurement_id: int, user: dict = Depends(current_user)) -> dict:
    measurement = repository.get(measurement_id, user_id=user['id'])
    if measurement is None:
        raise HTTPException(status_code=404, detail='Pengukuran tidak ditemukan.')
    return measurement


@app.get('/api/v1/dashboard')
def dashboard(user: dict = Depends(current_user)) -> dict:
    latest = repository.latest(user_id=user['id'])
    return {
        'device': {
            'id': latest['device_id'] if latest else None,
            'status': 'connected' if latest else 'unknown',
        },
        'latest_measurement': latest,
        'history': repository.list(user_id=user['id'], limit=10),
    }

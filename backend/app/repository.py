"""Supabase-backed persistence and authentication gateway."""

from __future__ import annotations

import json
import os
from datetime import UTC, datetime
from typing import Any, Callable
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen


class SupabaseError(RuntimeError):
    """Raised when Supabase rejects a request or cannot be reached."""


class SupabaseConfigurationError(SupabaseError):
    """Raised when the server's Supabase credentials are absent."""


HttpTransport = Callable[[Request], tuple[int, Any]]


class SupabaseRepository:
    """Keeps application data in Supabase Auth and PostgreSQL.

    The secret key is used only on the FastAPI server. Flutter receives a user
    access token and never receives privileged database credentials.
    """

    def __init__(
        self,
        *,
        project_url: str,
        publishable_key: str,
        secret_key: str,
        transport: HttpTransport | None = None,
    ) -> None:
        self._project_url = project_url.rstrip('/')
        self._publishable_key = publishable_key
        self._secret_key = secret_key
        self._transport = transport or _urlopen_transport

    @classmethod
    def from_environment(cls) -> 'SupabaseRepository':
        project_url = os.getenv('SUPABASE_URL', '').strip()
        publishable_key = os.getenv('SUPABASE_PUBLISHABLE_KEY', '').strip()
        secret_key = os.getenv('SUPABASE_SECRET_KEY', '').strip()
        missing = [
            name for name, value in (
                ('SUPABASE_URL', project_url),
                ('SUPABASE_PUBLISHABLE_KEY', publishable_key),
                ('SUPABASE_SECRET_KEY', secret_key),
            ) if not value
        ]
        if missing:
            raise SupabaseConfigurationError(
                f'Environment variable Supabase belum diatur: {", ".join(missing)}.',
            )
        return cls(
            project_url=project_url,
            publishable_key=publishable_key,
            secret_key=secret_key,
        )

    def register(self, *, name: str, email: str, password: str) -> dict[str, Any]:
        response = self._request(
            'POST',
            '/auth/v1/signup',
            key=self._publishable_key,
            payload={
                'email': email,
                'password': password,
                'data': {'name': name},
            },
        )
        return self._auth_response(response)

    def login(self, *, email: str, password: str) -> dict[str, Any]:
        response = self._request(
            'POST',
            '/auth/v1/token?grant_type=password',
            key=self._publishable_key,
            payload={'email': email, 'password': password},
        )
        return self._auth_response(response)

    def verify_email_otp(self, *, email: str, token: str) -> dict[str, Any]:
        response = self._request(
            'POST',
            '/auth/v1/verify',
            key=self._publishable_key,
            payload={'email': email, 'token': token, 'type': 'email'},
        )
        return self._auth_response(response)

    def refresh_session(self, refresh_token: str) -> dict[str, Any]:
        response = self._request(
            'POST',
            '/auth/v1/token?grant_type=refresh_token',
            key=self._publishable_key,
            payload={'refresh_token': refresh_token},
        )
        return self._auth_response(response)


    def get_authenticated_user(self, access_token: str) -> dict[str, Any]:
        user = self._request(
            'GET',
            '/auth/v1/user',
            key=self._publishable_key,
            bearer_token=access_token,
        )
        if not isinstance(user, dict) or not user.get('id'):
            raise SupabaseError('Sesi Supabase tidak valid.')
        metadata = user.get('user_metadata')
        name = metadata.get('name') if isinstance(metadata, dict) else None
        return {
            'id': str(user['id']),
            'name': str(name or user.get('email') or 'Pengguna'),
            'email': str(user.get('email') or ''),
        }

    def save(
        self,
        *,
        user_id: str,
        device_id: str,
        field_name: str,
        measured_at: str,
        payload: dict[str, Any],
        analysis: dict[str, Any],
        checklist: list[int] | None = None,
    ) -> dict[str, Any]:
        rows = self._request(
            'POST',
            '/rest/v1/measurements',
            key=self._secret_key,
            payload={
                'user_id': user_id,
                'device_id': device_id,
                'field_name': field_name,
                'measured_at': measured_at,
                'payload': payload,
                'analysis': analysis,
                'checklist': checklist or [2, 3],
            },
            headers={'Prefer': 'return=representation'},
        )
        if not isinstance(rows, list) or not rows:
            raise SupabaseError('Supabase tidak mengembalikan pengukuran yang disimpan.')
        return self._row_to_dict(rows[0])

    def get(self, measurement_id: int, *, user_id: str) -> dict[str, Any] | None:
        rows = self._measurements(
            {'id': f'eq.{measurement_id}', 'user_id': f'eq.{user_id}', 'limit': '1'},
        )
        return self._row_to_dict(rows[0]) if rows else None

    def update_checklist(
        self, measurement_id: int, *, user_id: str, completed: list[int],
    ) -> dict[str, Any] | None:
        rows = self._request(
            'PATCH',
            f'/rest/v1/measurements?id=eq.{measurement_id}&user_id=eq.{user_id}',
            key=self._secret_key,
            payload={'checklist': completed},
            headers={'Prefer': 'return=representation'},
        )
        return self._row_to_dict(rows[0]) if isinstance(rows, list) and rows else None

    def update_measurement(
        self,
        measurement_id: int,
        *,
        user_id: str,
        device_id: str,
        field_name: str,
        measured_at: str,
        payload: dict[str, Any],
        analysis: dict[str, Any],
    ) -> dict[str, Any] | None:
        """Replace sensor data and its derived analysis for one owned record."""
        rows = self._request(
            'PATCH',
            f'/rest/v1/measurements?id=eq.{measurement_id}&user_id=eq.{user_id}',
            key=self._secret_key,
            payload={
                'device_id': device_id,
                'field_name': field_name,
                'measured_at': measured_at,
                'payload': payload,
                'analysis': analysis,
            },
            headers={'Prefer': 'return=representation'},
        )
        return self._row_to_dict(rows[0]) if isinstance(rows, list) and rows else None

    def delete(self, measurement_id: int, *, user_id: str) -> bool:
        self._request(
            'DELETE',
            f'/rest/v1/measurements?id=eq.{measurement_id}&user_id=eq.{user_id}',
            key=self._secret_key,
        )
        return True

    def get_profile(self, *, user_id: str) -> dict[str, Any]:
        rows = self._request(
            'GET',
            f'/rest/v1/profiles?id=eq.{user_id}&limit=1',
            key=self._secret_key,
        )
        if isinstance(rows, list) and rows:
            return rows[0]
        return {'id': user_id, 'name': 'Pengguna'}

    def update_profile(self, *, user_id: str, values: dict[str, Any]) -> dict[str, Any]:
        rows = self._request(
            'PATCH',
            f'/rest/v1/profiles?id=eq.{user_id}',
            key=self._secret_key,
            payload=values,
            headers={'Prefer': 'return=representation'},
        )
        if isinstance(rows, list) and rows:
            return rows[0]
        rows = self._request(
            'POST',
            '/rest/v1/profiles',
            key=self._secret_key,
            payload={'id': user_id, **values},
            headers={'Prefer': 'return=representation'},
        )
        if isinstance(rows, list) and rows:
            return rows[0]
        raise SupabaseError('Profil tidak dapat diperbarui.')

    def list(self, *, user_id: str, limit: int = 20) -> list[dict[str, Any]]:
        rows = self._measurements({
            'user_id': f'eq.{user_id}',
            'order': 'measured_at.desc,id.desc',
            'limit': str(limit),
        })
        return [self._row_to_dict(row) for row in rows]

    def latest(self, *, user_id: str) -> dict[str, Any] | None:
        records = self.list(user_id=user_id, limit=1)
        return records[0] if records else None

    def _measurements(self, parameters: dict[str, str]) -> list[dict[str, Any]]:
        query = urlencode(parameters)
        response = self._request(
            'GET',
            f'/rest/v1/measurements?{query}',
            key=self._secret_key,
        )
        if not isinstance(response, list):
            raise SupabaseError('Respons data pengukuran dari Supabase tidak valid.')
        return [row for row in response if isinstance(row, dict)]

    def _auth_response(self, response: Any) -> dict[str, Any]:
        if not isinstance(response, dict):
            raise SupabaseError('Respons autentikasi dari Supabase tidak valid.')
        user = response.get('user')
        # The SDK response is normally {user, session}; tolerate the raw user
        # shape as well so minor Auth API response changes do not break signup.
        if not isinstance(user, dict):
            nested = response.get('data')
            if isinstance(nested, dict) and isinstance(nested.get('user'), dict):
                user = nested['user']
            elif response.get('id'):
                user = response
        if not isinstance(user, dict) or not user.get('id'):
            raise SupabaseError(
                'Supabase tidak mengembalikan pengguna. Email mungkin sudah '
                'terdaftar atau konfigurasi Auth belum selesai.',
            )
        metadata = user.get('user_metadata')
        name = metadata.get('name') if isinstance(metadata, dict) else None
        return {
            'access_token': response.get('access_token'),
            'refresh_token': response.get('refresh_token'),
            'expires_in': response.get('expires_in'),
            'user': {
                'id': str(user['id']),
                'name': str(name or user.get('email') or 'Pengguna'),
                'email': str(user.get('email') or ''),
            },
        }

    def _request(
        self,
        method: str,
        path: str,
        *,
        key: str,
        payload: dict[str, Any] | None = None,
        bearer_token: str | None = None,
        headers: dict[str, str] | None = None,
    ) -> Any:
        request_headers = {
            'apikey': key,
            'Accept': 'application/json',
            **(headers or {}),
        }
        if bearer_token:
            request_headers['Authorization'] = f'Bearer {bearer_token}'
        elif key == self._secret_key:
            request_headers['Authorization'] = f'Bearer {key}'
        data = None
        if payload is not None:
            request_headers['Content-Type'] = 'application/json'
            data = json.dumps(payload, separators=(',', ':')).encode('utf-8')
        request = Request(
            f'{self._project_url}{path}', data=data, headers=request_headers, method=method,
        )
        try:
            _, response = self._transport(request)
            return response
        except HTTPError as error:
            raise SupabaseError(_read_error(error)) from error
        except URLError as error:
            raise SupabaseError('Tidak dapat terhubung ke layanan Supabase.') from error

    @staticmethod
    def _row_to_dict(row: dict[str, Any]) -> dict[str, Any]:
        checklist = row.get('checklist')
        return {
            'id': row.get('id'),
            'device_id': row.get('device_id'),
            'field_name': row.get('field_name'),
            'measured_at': row.get('measured_at'),
            'measurement': row.get('payload') or {},
            'analysis': row.get('analysis') or {},
            'checklist': [2, 3] if checklist is None else checklist,
            'created_at': row.get('created_at') or datetime.now(UTC).isoformat(),
        }


def _urlopen_transport(request: Request) -> tuple[int, Any]:
    with urlopen(request, timeout=10) as response:  # noqa: S310 - configured by operator.
        content = response.read().decode('utf-8')
        return response.status, json.loads(content) if content else None


def _read_error(error: HTTPError) -> str:
    try:
        payload = json.loads(error.read().decode('utf-8'))
        if isinstance(payload, dict):
            return str(payload.get('msg') or payload.get('message') or payload.get('error_description') or 'Permintaan ke Supabase ditolak.')
    except (json.JSONDecodeError, UnicodeDecodeError):
        pass
    return 'Permintaan ke Supabase ditolak.'

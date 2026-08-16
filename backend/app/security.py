from __future__ import annotations

import base64
import hashlib
import hmac
import json
import os
import secrets
import time
from typing import Any


class TokenValidationError(ValueError):
    """Raised for missing, forged, expired, or malformed access tokens."""


class PasswordService:
    """Password hashing using Python's memory-hard scrypt implementation."""

    _algorithm = 'scrypt'
    _n = 16384
    _r = 8
    _p = 1

    def hash(self, password: str) -> str:
        salt = secrets.token_bytes(16)
        derived_key = hashlib.scrypt(
            password.encode('utf-8'), salt=salt, n=self._n, r=self._r, p=self._p,
        )
        return '$'.join((
            self._algorithm,
            str(self._n),
            str(self._r),
            str(self._p),
            _encode(salt),
            _encode(derived_key),
        ))

    def verify(self, password: str, stored_hash: str) -> bool:
        try:
            algorithm, n, r, p, encoded_salt, encoded_hash = stored_hash.split('$')
            if algorithm != self._algorithm:
                return False
            expected = hashlib.scrypt(
                password.encode('utf-8'),
                salt=_decode(encoded_salt), n=int(n), r=int(r), p=int(p),
            )
            return hmac.compare_digest(expected, _decode(encoded_hash))
        except (ValueError, TypeError):
            return False


class TokenService:
    """Minimal signed JWT access token service using only Python stdlib."""

    def __init__(self, secret: str | None = None, expires_in_seconds: int = 86400) -> None:
        configured_secret = secret or os.getenv('SOILSENSE_JWT_SECRET')
        if not configured_secret and os.getenv('SOILSENSE_ENV', 'development') == 'production':
            raise RuntimeError('SOILSENSE_JWT_SECRET wajib diatur pada production.')
        self._secret = (configured_secret or 'development-only-change-this-secret').encode('utf-8')
        self._expires_in_seconds = expires_in_seconds

    def create(self, user_id: int) -> tuple[str, int]:
        now = int(time.time())
        expires_at = now + self._expires_in_seconds
        header = _encode_json({'alg': 'HS256', 'typ': 'JWT'})
        payload = _encode_json({'sub': str(user_id), 'iat': now, 'exp': expires_at})
        signed_part = f'{header}.{payload}'
        signature = hmac.new(
            self._secret, signed_part.encode('ascii'), hashlib.sha256,
        ).digest()
        return f'{signed_part}.{_encode(signature)}', expires_at

    def verify(self, token: str) -> int:
        try:
            header, payload, signature = token.split('.')
            signed_part = f'{header}.{payload}'
            expected_signature = hmac.new(
                self._secret, signed_part.encode('ascii'), hashlib.sha256,
            ).digest()
            if not hmac.compare_digest(expected_signature, _decode(signature)):
                raise TokenValidationError('Token tidak valid.')
            claims = json.loads(_decode(payload))
            if claims['exp'] <= int(time.time()):
                raise TokenValidationError('Sesi telah berakhir.')
            return int(claims['sub'])
        except (KeyError, TypeError, ValueError, json.JSONDecodeError) as error:
            if isinstance(error, TokenValidationError):
                raise
            raise TokenValidationError('Token tidak valid.') from error


def _encode(value: bytes) -> str:
    return base64.urlsafe_b64encode(value).rstrip(b'=').decode('ascii')


def _decode(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + '=' * (-len(value) % 4))


def _encode_json(value: dict[str, Any]) -> str:
    return _encode(json.dumps(value, separators=(',', ':')).encode('utf-8'))

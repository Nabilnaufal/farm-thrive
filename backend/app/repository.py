from __future__ import annotations

import json
import sqlite3
from contextlib import contextmanager
from datetime import UTC, datetime
from pathlib import Path
from typing import Any


class MeasurementRepository:
    def __init__(self, database_path: str) -> None:
        self._database_path = database_path

    def initialize(self) -> None:
        Path(self._database_path).parent.mkdir(parents=True, exist_ok=True)
        with self._connection() as connection:
            connection.execute(
                '''
                CREATE TABLE IF NOT EXISTS measurements (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER,
                    device_id TEXT NOT NULL,
                    field_name TEXT NOT NULL,
                    measured_at TEXT NOT NULL,
                    payload_json TEXT NOT NULL,
                    analysis_json TEXT NOT NULL,
                    created_at TEXT NOT NULL
                )
                ''',
            )
            connection.execute(
                '''
                CREATE TABLE IF NOT EXISTS users (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    name TEXT NOT NULL,
                    email TEXT NOT NULL UNIQUE,
                    password_hash TEXT NOT NULL,
                    created_at TEXT NOT NULL
                )
                ''',
            )
            columns = {
                row['name']
                for row in connection.execute('PRAGMA table_info(measurements)')
            }
            if 'user_id' not in columns:
                connection.execute('ALTER TABLE measurements ADD COLUMN user_id INTEGER')

    def create_user(
        self, *, name: str, email: str, password_hash: str,
    ) -> dict[str, Any]:
        created_at = datetime.now(UTC).isoformat()
        with self._connection() as connection:
            cursor = connection.execute(
                '''
                INSERT INTO users (name, email, password_hash, created_at)
                VALUES (?, ?, ?, ?)
                ''',
                (name, email, password_hash, created_at),
            )
            user_id = cursor.lastrowid
        return self.get_user(user_id)

    def get_user(self, user_id: int) -> dict[str, Any] | None:
        with self._connection() as connection:
            row = connection.execute('SELECT * FROM users WHERE id = ?', (user_id,)).fetchone()
        return self._user_row_to_dict(row) if row else None

    def get_user_by_email(self, email: str) -> dict[str, Any] | None:
        with self._connection() as connection:
            row = connection.execute('SELECT * FROM users WHERE email = ?', (email,)).fetchone()
        return self._user_row_to_dict(row) if row else None

    def save(self, *, user_id: int, device_id: str, field_name: str, measured_at: str,
             payload: dict[str, Any], analysis: dict[str, Any]) -> dict[str, Any]:
        created_at = datetime.now(UTC).isoformat()
        with self._connection() as connection:
            cursor = connection.execute(
                '''
                INSERT INTO measurements
                (user_id, device_id, field_name, measured_at, payload_json, analysis_json, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                ''',
                (user_id, device_id, field_name, measured_at, json.dumps(payload),
                 json.dumps(analysis), created_at),
            )
            row_id = cursor.lastrowid
        return self.get(row_id, user_id=user_id)

    def get(self, measurement_id: int, *, user_id: int) -> dict[str, Any] | None:
        with self._connection() as connection:
            row = connection.execute(
                'SELECT * FROM measurements WHERE id = ? AND user_id = ?',
                (measurement_id, user_id),
            ).fetchone()
        return self._row_to_dict(row) if row else None

    def list(self, *, user_id: int, limit: int = 20) -> list[dict[str, Any]]:
        with self._connection() as connection:
            rows = connection.execute(
                '''
                SELECT * FROM measurements
                WHERE user_id = ?
                ORDER BY measured_at DESC, id DESC LIMIT ?
                ''',
                (user_id, limit),
            ).fetchall()
        return [self._row_to_dict(row) for row in rows]

    def latest(self, *, user_id: int) -> dict[str, Any] | None:
        records = self.list(user_id=user_id, limit=1)
        return records[0] if records else None

    def _connect(self) -> sqlite3.Connection:
        connection = sqlite3.connect(self._database_path)
        connection.row_factory = sqlite3.Row
        return connection

    @contextmanager
    def _connection(self):
        connection = self._connect()
        try:
            yield connection
            connection.commit()
        finally:
            connection.close()

    @staticmethod
    def _row_to_dict(row: sqlite3.Row) -> dict[str, Any]:
        return {
            'id': row['id'],
            'device_id': row['device_id'],
            'field_name': row['field_name'],
            'measured_at': row['measured_at'],
            'measurement': json.loads(row['payload_json']),
            'analysis': json.loads(row['analysis_json']),
            'created_at': row['created_at'],
        }

    @staticmethod
    def _user_row_to_dict(row: sqlite3.Row) -> dict[str, Any]:
        return {
            'id': row['id'],
            'name': row['name'],
            'email': row['email'],
            'password_hash': row['password_hash'],
            'created_at': row['created_at'],
        }

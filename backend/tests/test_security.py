import tempfile
import unittest
from pathlib import Path

from app.domain import MeasurementInput, SoilAnalysisEngine
from app.repository import MeasurementRepository
from app.security import PasswordService, TokenService, TokenValidationError


class SecurityTest(unittest.TestCase):
    def test_password_hash_cannot_be_verified_by_wrong_password(self) -> None:
        service = PasswordService()
        stored_hash = service.hash('kata-sandi-aman')

        self.assertTrue(service.verify('kata-sandi-aman', stored_hash))
        self.assertFalse(service.verify('kata-sandi-salah', stored_hash))

    def test_forged_token_is_rejected(self) -> None:
        service = TokenService(secret='test-secret')
        token, _ = service.create(user_id=12)

        self.assertEqual(service.verify(token), 12)
        with self.assertRaises(TokenValidationError):
            service.verify(f'{token}x')

    def test_measurements_are_scoped_to_their_owner(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            repository = MeasurementRepository(str(Path(directory) / 'test.db'))
            repository.initialize()
            password_service = PasswordService()
            first_user = repository.create_user(
                name='Ayu',
                email='ayu@example.com',
                password_hash=password_service.hash('kata-sandi-aman'),
            )
            second_user = repository.create_user(
                name='Budi',
                email='budi@example.com',
                password_hash=password_service.hash('kata-sandi-aman'),
            )
            analysis = SoilAnalysisEngine().analyze(
                MeasurementInput(6, 48, 29, 50, 30, 40),
            )
            record = repository.save(
                user_id=first_user['id'],
                device_id='SOIL-001',
                field_name='Lahan A',
                measured_at='2026-08-15T14:35:00+07:00',
                payload={'ph': 6},
                analysis=analysis,
            )

            self.assertEqual(len(repository.list(user_id=first_user['id'])), 1)
            self.assertEqual(repository.list(user_id=second_user['id']), [])
            self.assertIsNone(repository.get(record['id'], user_id=second_user['id']))


if __name__ == '__main__':
    unittest.main()

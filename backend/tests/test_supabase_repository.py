import json
import unittest
from urllib.request import Request

from app.repository import SupabaseRepository


class SupabaseRepositoryTest(unittest.TestCase):
    def test_auth_response_and_measurement_mapping(self) -> None:
        requests: list[Request] = []

        def transport(request: Request):
            requests.append(request)
            if request.full_url.endswith('/auth/v1/token?grant_type=password'):
                return 200, {
                    'access_token': 'supabase-token',
                    'expires_in': 3600,
                    'user': {
                        'id': 'user-1',
                        'email': 'ayu@example.com',
                        'user_metadata': {'name': 'Ayu'},
                    },
                }
            if '/rest/v1/measurements?' in request.full_url:
                return 200, [{
                    'id': 7,
                    'device_id': 'SOIL-001',
                    'field_name': 'Lahan A',
                    'measured_at': '2026-08-15T07:35:00+00:00',
                    'payload': {'ph': 6.0},
                    'analysis': {'soil_score': 100},
                    'created_at': '2026-08-15T07:35:00+00:00',
                }]
            raise AssertionError(request.full_url)

        repository = SupabaseRepository(
            project_url='https://example.supabase.co',
            publishable_key='sb_publishable_test',
            secret_key='sb_secret_test',
            transport=transport,
        )

        session = repository.login(email='ayu@example.com', password='kata-sandi-aman')
        measurement = repository.list(user_id='user-1', limit=20)[0]

        self.assertEqual(session['access_token'], 'supabase-token')
        self.assertEqual(session['user']['name'], 'Ayu')
        self.assertEqual(measurement['id'], 7)
        self.assertEqual(measurement['measurement']['ph'], 6.0)
        self.assertEqual(len(requests), 2)

    def test_save_sends_json_payload_and_secret_authorization(self) -> None:
        captured: list[Request] = []

        def transport(request: Request):
            captured.append(request)
            return 201, [{
                'id': 9,
                'device_id': 'SOIL-001',
                'field_name': 'Lahan A',
                'measured_at': '2026-08-15T07:35:00+00:00',
                'payload': {'ph': 6.0},
                'analysis': {'soil_score': 100},
                'created_at': '2026-08-15T07:35:00+00:00',
            }]

        repository = SupabaseRepository(
            project_url='https://example.supabase.co',
            publishable_key='sb_publishable_test',
            secret_key='sb_secret_test',
            transport=transport,
        )
        saved = repository.save(
            user_id='user-1',
            device_id='SOIL-001',
            field_name='Lahan A',
            measured_at='2026-08-15T07:35:00+00:00',
            payload={'ph': 6.0},
            analysis={'soil_score': 100},
        )

        self.assertEqual(saved['id'], 9)
        self.assertEqual(captured[0].headers['Apikey'], 'sb_secret_test')
        self.assertEqual(
            json.loads(captured[0].data.decode('utf-8'))['user_id'], 'user-1',
        )

    def test_update_measurement_replaces_data_for_the_owned_record(self) -> None:
        captured: list[Request] = []

        def transport(request: Request):
            captured.append(request)
            return 200, [{
                'id': 9,
                'device_id': 'SOIL-001',
                'field_name': 'Lahan A',
                'measured_at': '2026-08-16T08:00:00+00:00',
                'payload': {'ph': 6.2},
                'analysis': {'soil_score': 92},
            }]

        repository = SupabaseRepository(
            project_url='https://example.supabase.co',
            publishable_key='sb_publishable_test',
            secret_key='sb_secret_test',
            transport=transport,
        )
        updated = repository.update_measurement(
            9,
            user_id='user-1',
            device_id='SOIL-001',
            field_name='Lahan A',
            measured_at='2026-08-16T08:00:00+00:00',
            payload={'ph': 6.2},
            analysis={'soil_score': 92},
        )

        self.assertEqual(updated['measurement']['ph'], 6.2)
        self.assertEqual(captured[0].get_method(), 'PATCH')
        self.assertIn('id=eq.9', captured[0].full_url)
        self.assertIn('user_id=eq.user-1', captured[0].full_url)
        self.assertEqual(
            json.loads(captured[0].data.decode('utf-8'))['analysis']['soil_score'],
            92,
        )

    def test_verify_email_otp_uses_email_flow(self) -> None:
        captured: list[Request] = []

        def transport(request: Request):
            captured.append(request)
            return 200, {
                'access_token': 'verified-token',
                'expires_in': 3600,
                'user': {
                    'id': 'user-1',
                    'email': 'ayu@example.com',
                    'user_metadata': {'name': 'Ayu'},
                },
            }

        repository = SupabaseRepository(
            project_url='https://example.supabase.co',
            publishable_key='sb_publishable_test',
            secret_key='sb_secret_test',
            transport=transport,
        )

        session = repository.verify_email_otp(
            email='ayu@example.com', token='123456',
        )

        self.assertEqual(session['access_token'], 'verified-token')
        self.assertTrue(captured[0].full_url.endswith('/auth/v1/verify'))
        self.assertEqual(
            json.loads(captured[0].data.decode('utf-8')),
            {'email': 'ayu@example.com', 'token': '123456', 'type': 'email'},
        )


if __name__ == '__main__':
    unittest.main()

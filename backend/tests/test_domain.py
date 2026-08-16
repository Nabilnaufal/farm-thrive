import unittest

from app.domain import MeasurementInput, MeasurementValidationError, SoilAnalysisEngine


class SoilAnalysisEngineTest(unittest.TestCase):
    def setUp(self) -> None:
        self.engine = SoilAnalysisEngine()

    def test_optimal_measurement_is_ready_to_plant(self) -> None:
        analysis = self.engine.analyze(
            MeasurementInput(
                ph=6.0,
                moisture=48,
                temperature=29,
                nitrogen=50,
                phosphorus=30,
                potassium=40,
                ec=0.8,
            ),
        )

        self.assertEqual(analysis['soil_score'], 100)
        self.assertEqual(analysis['condition']['label'], 'Siap Ditanami')
        self.assertEqual(analysis['recommendations'], [])
        self.assertEqual(analysis['analysis_method'], 'expert_knowledge_rules_v1')

    def test_low_nitrogen_creates_a_traceable_recommendation(self) -> None:
        analysis = self.engine.analyze(
            MeasurementInput(
                ph=5.4,
                moisture=48,
                temperature=29,
                nitrogen=24,
                phosphorus=32,
                potassium=18,
            ),
        )

        nitrogen = next(
            item for item in analysis['parameters'] if item['key'] == 'nitrogen'
        )
        recommendation = next(
            item
            for item in analysis['recommendations']
            if item['basis']['parameter'] == 'Nitrogen'
        )
        self.assertEqual(nitrogen['status'], 'Rendah')
        self.assertEqual(recommendation['priority'], 'Tinggi')
        self.assertEqual(recommendation['basis']['actual_value'], 24)

    def test_impossible_sensor_value_is_rejected(self) -> None:
        with self.assertRaises(MeasurementValidationError):
            self.engine.analyze(
                MeasurementInput(
                    ph=20,
                    moisture=48,
                    temperature=29,
                    nitrogen=50,
                    phosphorus=30,
                    potassium=40,
                ),
            )

    def test_target_crop_changes_the_parameter_targets_and_score(self) -> None:
        measurement = MeasurementInput(
            ph=6.2,
            moisture=45,
            temperature=29,
            nitrogen=50,
            phosphorus=30,
            potassium=40,
            ec=0.8,
        )

        rice = self.engine.analyze(measurement, target_crop='Padi')
        maize = self.engine.analyze(measurement, target_crop='Jagung')

        rice_moisture = next(
            item for item in rice['parameters'] if item['key'] == 'moisture'
        )
        maize_moisture = next(
            item for item in maize['parameters'] if item['key'] == 'moisture'
        )
        self.assertEqual(rice['target_crop'], 'Padi')
        self.assertEqual(rice_moisture['status'], 'Rendah')
        self.assertEqual(maize_moisture['status'], 'Optimal')
        self.assertNotEqual(rice['soil_score'], maize['soil_score'])


if __name__ == '__main__':
    unittest.main()

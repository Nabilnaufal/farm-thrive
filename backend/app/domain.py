from __future__ import annotations

from dataclasses import dataclass
from math import isfinite
from typing import Any

from .ml.crop_model import crop_model


class MeasurementValidationError(ValueError):
    """Raised when a sensor payload cannot be safely analysed."""


@dataclass(frozen=True)
class MeasurementInput:
    ph: float
    moisture: float
    temperature: float
    nitrogen: float
    phosphorus: float
    potassium: float
    ec: float | None = None
    rainfall: float | None = None


@dataclass(frozen=True)
class ParameterSpec:
    key: str
    label: str
    unit: str
    minimum: float
    maximum: float
    target_minimum: float
    target_maximum: float
    weight: float


@dataclass(frozen=True)
class CropProfile:
    name: str
    targets: dict[str, tuple[float, float]]
    note: str


PARAMETER_SPECS = (
    ParameterSpec('ph', 'pH', '', 0, 14, 5.5, 6.5, 20),
    ParameterSpec('moisture', 'Kelembapan', '%', 0, 100, 30, 60, 15),
    ParameterSpec('temperature', 'Suhu', '°C', -10, 70, 24, 32, 10),
    ParameterSpec('nitrogen', 'Nitrogen', 'mg/kg', 0, 2000, 40, 60, 17),
    ParameterSpec('phosphorus', 'Fosfor', 'mg/kg', 0, 2000, 20, 40, 17),
    ParameterSpec('potassium', 'Kalium', 'mg/kg', 0, 2000, 30, 50, 17),
    ParameterSpec('ec', 'EC', 'mS/cm', 0, 20, 0.2, 1.2, 4),
)


# Initial reference profiles. The sensor's mg/kg calibration and each profile
# must be reviewed by a local agronomist before production use.
CROP_PROFILES = {
    'Padi': CropProfile(
        name='Padi',
        targets={
            'ph': (5.5, 6.5), 'moisture': (60, 85), 'temperature': (24, 32),
            'nitrogen': (40, 60), 'phosphorus': (20, 40), 'potassium': (30, 50),
            'ec': (0.2, 1.2),
        },
        note='Profil awal padi; sesuaikan dengan sistem sawah, varietas, dan pengelolaan air.',
    ),
    'Jagung': CropProfile(
        name='Jagung',
        targets={
            'ph': (5.8, 7.0), 'moisture': (40, 60), 'temperature': (20, 30),
            'nitrogen': (45, 70), 'phosphorus': (25, 45), 'potassium': (35, 55),
            'ec': (0.2, 1.2),
        },
        note='Profil awal jagung; sesuaikan dengan varietas, tekstur tanah, dan musim tanam.',
    ),
    'Cabai': CropProfile(
        name='Cabai',
        targets={
            'ph': (6.0, 6.8), 'moisture': (50, 70), 'temperature': (22, 30),
            'nitrogen': (45, 65), 'phosphorus': (25, 45), 'potassium': (40, 60),
            'ec': (0.8, 2.0),
        },
        note='Profil awal cabai; verifikasi EC dan kebutuhan hara terhadap metode budidaya lokal.',
    ),
    'Tomat': CropProfile(
        name='Tomat',
        targets={
            'ph': (5.5, 7.0), 'moisture': (50, 70), 'temperature': (20, 30),
            'nitrogen': (40, 60), 'phosphorus': (25, 45), 'potassium': (40, 60),
            'ec': (0.8, 2.0),
        },
        note='Profil awal tomat; kebutuhan aktual bergantung fase vegetatif atau pembuahan.',
    ),
    'Kedelai': CropProfile(
        name='Kedelai',
        targets={
            'ph': (6.0, 7.0), 'moisture': (35, 60), 'temperature': (20, 30),
            'nitrogen': (30, 50), 'phosphorus': (25, 45), 'potassium': (35, 55),
            'ec': (0.2, 1.5),
        },
        note='Profil awal kedelai; evaluasi juga inokulasi rhizobium dan riwayat tanaman legum.',
    ),
    'Sayuran': CropProfile(
        name='Sayuran',
        targets={
            'ph': (5.5, 7.0), 'moisture': (45, 65), 'temperature': (20, 30),
            'nitrogen': (40, 60), 'phosphorus': (25, 45), 'potassium': (35, 55),
            'ec': (0.5, 1.8),
        },
        note='Profil awal sayuran umum; pilih profil spesifik komoditas saat tersedia.',
    ),
}


class SoilAnalysisEngine:
    """Deterministic analysis with reviewed soil-range rules.

    The service deliberately does not present its result as ML output. A trained
    model can later replace this implementation behind the same interface.
    """

    method = 'expert_knowledge_rules_v1'

    def analyze(self, measurement: MeasurementInput, *, target_crop: str = 'Jagung') -> dict[str, Any]:
        self._validate(measurement)
        profile = CROP_PROFILES.get(target_crop)
        if profile is None:
            raise MeasurementValidationError('Tanaman target tidak didukung.')
        parameters = [
            self._parameter_result(
                spec, getattr(measurement, spec.key), profile.targets[spec.key],
            )
            for spec in PARAMETER_SPECS
            if getattr(measurement, spec.key) is not None
        ]
        score = self._soil_score(parameters)
        ml_crop_recommendation = self._ml_crop_recommendation(measurement)
        return {
            'analysis_method': self.method,
            'target_crop': profile.name,
            'crop_profile': {
                'validation_status': 'needs_local_expert_validation',
                'note': profile.note,
            },
            'soil_score': score,
            'condition': self._condition_for(score),
            'data_completeness': round(len(parameters) / len(PARAMETER_SPECS) * 100),
            'parameters': parameters,
            'recommendations': self._recommendations(parameters),
            'crop_compatibility': self._crop_compatibility(measurement),
            'ml_crop_recommendation': ml_crop_recommendation,
            'expert_note': (
                'Rekomendasi disusun dari rentang parameter yang telah ditetapkan '
                'dan perlu disesuaikan oleh ahli setempat dengan jenis tanaman, '
                'riwayat lahan, serta hasil uji laboratorium.'
            ),
        }

    def _validate(self, measurement: MeasurementInput) -> None:
        for spec in PARAMETER_SPECS:
            value = getattr(measurement, spec.key)
            if value is None and spec.key == 'ec':
                continue
            if value is None or not isfinite(value):
                raise MeasurementValidationError(
                    f'Nilai {spec.label} harus berupa angka yang valid.',
                )
            if not spec.minimum <= value <= spec.maximum:
                raise MeasurementValidationError(
                    f'Nilai {spec.label} harus berada pada rentang '
                    f'{spec.minimum}–{spec.maximum} {spec.unit}.',
                )
        if measurement.rainfall is not None and (
            not isfinite(measurement.rainfall) or not 0 <= measurement.rainfall <= 2000
        ):
            raise MeasurementValidationError(
                'Nilai curah hujan harus berada pada rentang 0–2000 mm.',
            )

    @staticmethod
    def _parameter_result(
        spec: ParameterSpec, value: float, target: tuple[float, float],
    ) -> dict[str, Any]:
        target_minimum, target_maximum = target
        if value < target_minimum:
            status, direction, distance = 'Rendah', 'low', target_minimum - value
        elif value > target_maximum:
            status, direction, distance = 'Tinggi', 'high', value - target_maximum
        else:
            status, direction, distance = 'Optimal', 'optimal', 0

        target_width = target_maximum - target_minimum
        component_score = max(0, round(100 * (1 - distance / target_width)))
        return {
            'key': spec.key,
            'name': spec.label,
            'value': value,
            'unit': spec.unit,
            'status': status,
            'direction': direction,
            'score': component_score,
            'recommended_range': f'{target_minimum:g}–{target_maximum:g} {spec.unit}'.strip(),
            'weight': spec.weight,
        }

    @staticmethod
    def _soil_score(parameters: list[dict[str, Any]]) -> int:
        total_weight = sum(parameter['weight'] for parameter in parameters)
        weighted_score = sum(
            parameter['score'] * parameter['weight'] for parameter in parameters
        )
        return round(weighted_score / total_weight)

    @staticmethod
    def _condition_for(score: int) -> dict[str, str]:
        if score >= 80:
            return {
                'label': 'Siap Ditanami',
                'level': 'good',
                'description': 'Parameter utama berada pada kondisi yang mendukung penanaman.',
            }
        if score >= 60:
            return {
                'label': 'Perlu Perbaikan',
                'level': 'moderate',
                'description': 'Beberapa parameter perlu ditangani sebelum penanaman.',
            }
        return {
            'label': 'Belum Siap Ditanami',
            'level': 'critical',
            'description': 'Perbaikan kondisi tanah perlu diprioritaskan sebelum penanaman.',
        }

    @staticmethod
    def _recommendations(parameters: list[dict[str, Any]]) -> list[dict[str, Any]]:
        guidance = {
            ('ph', 'low'): ('Perbaiki kondisi pH tanah', 'Pertimbangkan bahan pembenah tanah sesuai rekomendasi ahli dan kondisi lahan.'),
            ('ph', 'high'): ('Turunkan kondisi pH tanah', 'Konsultasikan pilihan pembenah tanah dan strategi pengelolaan lahan kepada ahli setempat.'),
            ('moisture', 'low'): ('Tingkatkan kelembapan tanah', 'Evaluasi irigasi, mulsa, dan waktu penyiraman sesuai kebutuhan tanaman.'),
            ('moisture', 'high'): ('Kurangi kelembapan berlebih', 'Periksa drainase lahan untuk mencegah genangan dan gangguan akar.'),
            ('temperature', 'low'): ('Pantau suhu tanah yang rendah', 'Sesuaikan waktu tanam dan perlindungan permukaan tanah dengan kondisi setempat.'),
            ('temperature', 'high'): ('Kurangi stres suhu tanah', 'Pertimbangkan penutup tanah dan pengaturan waktu irigasi sesuai arahan ahli.'),
            ('nitrogen', 'low'): ('Tingkatkan kandungan nitrogen', 'Gunakan sumber nitrogen sesuai dosis, jenis tanaman, dan rekomendasi ahli.'),
            ('nitrogen', 'high'): ('Kendalikan kandungan nitrogen', 'Tunda penambahan nitrogen dan evaluasi risiko pencucian unsur hara.'),
            ('phosphorus', 'low'): ('Tingkatkan kandungan fosfor', 'Tentukan sumber fosfor dan dosisnya berdasarkan kebutuhan tanaman serta arahan ahli.'),
            ('phosphorus', 'high'): ('Pantau kelebihan fosfor', 'Hindari penambahan fosfor sementara dan evaluasi kembali rencana pemupukan.'),
            ('potassium', 'low'): ('Tingkatkan kandungan kalium', 'Gunakan sumber kalium secara bertahap sesuai kebutuhan tanaman dan rekomendasi ahli.'),
            ('potassium', 'high'): ('Pantau kelebihan kalium', 'Tinjau kembali pemberian kalium agar keseimbangan unsur hara tetap terjaga.'),
            ('ec', 'low'): ('Pantau nilai EC rendah', 'Periksa kecukupan nutrisi dan lakukan verifikasi dengan kondisi lahan atau uji laboratorium.'),
            ('ec', 'high'): ('Pantau nilai EC tinggi', 'Evaluasi potensi akumulasi garam dan strategi pengelolaan air bersama ahli setempat.'),
        }
        results = []
        for parameter in parameters:
            if parameter['direction'] == 'optimal':
                continue
            title, action = guidance[(parameter['key'], parameter['direction'])]
            relation = 'di bawah' if parameter['direction'] == 'low' else 'di atas'
            results.append({
                'priority': 'Tinggi' if parameter['score'] < 60 else 'Sedang',
                'title': title,
                'reason': (
                    f"{parameter['name']} terukur {parameter['value']:g} {parameter['unit']} "
                    f"dan berada {relation} rentang {parameter['recommended_range']}."
                ).replace('  ', ' ').strip(),
                'action': action,
                'basis': {
                    'parameter': parameter['name'],
                    'actual_value': parameter['value'],
                    'target_range': parameter['recommended_range'],
                    'rule': 'Rentang parameter tervalidasi pada basis pengetahuan ahli.',
                },
            })
        return sorted(results, key=lambda item: item['priority'] != 'Tinggi')

    @staticmethod
    def _ml_crop_recommendation(measurement: MeasurementInput) -> dict[str, Any]:
        if crop_model is None:
            return {
                'status': 'unavailable',
                'message': 'Model rekomendasi tanaman belum tersedia di server.',
            }
        return crop_model.predict(
            nitrogen=measurement.nitrogen,
            phosphorus=measurement.phosphorus,
            potassium=measurement.potassium,
            temperature=measurement.temperature,
            moisture=measurement.moisture,
            ph=measurement.ph,
            rainfall=measurement.rainfall,
        )

    def _crop_compatibility(self, measurement: MeasurementInput) -> list[dict[str, Any]]:
        results = []
        for profile in CROP_PROFILES.values():
            parameters = [
                self._parameter_result(
                    spec, getattr(measurement, spec.key), profile.targets[spec.key],
                )
                for spec in PARAMETER_SPECS
                if getattr(measurement, spec.key) is not None
            ]
            score = self._soil_score(parameters)
            limiting = [item['name'] for item in parameters if item['score'] < 60]
            results.append({
                'name': profile.name,
                'suitability_score': score,
                'note': (
                    'Perbaiki parameter pembatas terlebih dahulu.'
                    if limiting else 'Parameter utama mendukung persiapan tanam.'
                ),
                'limiting_parameters': limiting,
                'profile_note': profile.note,
            })
        return results

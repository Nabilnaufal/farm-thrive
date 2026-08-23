from __future__ import annotations

import json
import math
import os
from pathlib import Path
from typing import Any


FEATURES = ('nitrogen', 'phosphorus', 'potassium', 'temperature', 'moisture', 'ph', 'rainfall')


class CropRecommendationModel:
    """Small, serialised nearest-centroid classifier for crop suggestions.

    The model is trained from the local CSV files by ``training/train_crop_model.py``.
    It is intentionally used only as a crop suggestion signal; soil remediation
    recommendations continue to come from the reviewed expert rules.
    """

    def __init__(self, payload: dict[str, Any]) -> None:
        self.version = str(payload.get('version', 'baseline-centroid-v1'))
        self.sources = list(payload.get('sources', []))
        self.reference_range_method = str(
            payload.get('reference_range_method', 'unavailable'),
        )
        self._scale = {
            key: max(float(value), 1e-6)
            for key, value in payload.get('scale', {}).items()
        }
        self._classes = payload.get('classes', {})

    def reference_ranges(self, label: str) -> dict[str, tuple[float, float]] | None:
        """Return dataset-derived parameter intervals for a trained crop class."""
        item = self._classes.get(label)
        raw_ranges = item.get('reference_ranges') if isinstance(item, dict) else None
        if not isinstance(raw_ranges, dict):
            return None
        try:
            ranges = {
                key: (float(raw_ranges[key][0]), float(raw_ranges[key][1]))
                for key in FEATURES
            }
        except (KeyError, IndexError, TypeError, ValueError):
            return None
        return ranges if all(minimum < maximum for minimum, maximum in ranges.values()) else None

    @classmethod
    def load_default(cls) -> CropRecommendationModel | None:
        configured_path = os.getenv('SOILSENSE_CROP_MODEL_PATH')
        path = Path(configured_path) if configured_path else Path(__file__).with_name('crop_model.json')
        try:
            return cls(json.loads(path.read_text(encoding='utf-8')))
        except (FileNotFoundError, json.JSONDecodeError, OSError):
            return None

    def predict(
        self,
        *,
        nitrogen: float,
        phosphorus: float,
        potassium: float,
        temperature: float,
        moisture: float,
        ph: float,
        rainfall: float | None = None,
        limit: int = 3,
    ) -> dict[str, Any]:
        values = {
            'nitrogen': nitrogen,
            'phosphorus': phosphorus,
            'potassium': potassium,
            'temperature': temperature,
            'moisture': moisture,
            'ph': ph,
            # Rainfall is optional in the current device payload. A neutral
            # reference keeps the prediction useful until that sensor exists.
            'rainfall': 100.0 if rainfall is None else rainfall,
        }
        distances: list[tuple[float, str, dict[str, Any]]] = []
        for label, item in self._classes.items():
            centroid = item.get('centroid', {})
            distance = math.sqrt(sum(
                ((values[key] - float(centroid[key])) / self._scale.get(key, 1.0)) ** 2
                for key in FEATURES
            ))
            distances.append((distance, label, item))
        distances.sort(key=lambda result: result[0])
        if not distances:
            return {'status': 'unavailable', 'model_version': self.version}

        weights = [math.exp(-distance) for distance, _, _ in distances]
        total_weight = sum(weights) or 1.0
        predictions = []
        for (distance, label, item), weight in zip(distances[:limit], weights[:limit]):
            predictions.append({
                'crop': item.get('display_name', label),
                'label': label,
                'confidence': round(weight / total_weight * 100, 1),
                'distance': round(distance, 3),
                'training_samples': item.get('samples', 0),
            })
        return {
            'status': 'ready',
            'model_version': self.version,
            'predicted_crop': predictions[0]['crop'],
            'confidence': predictions[0]['confidence'],
            'predictions': predictions,
            'training_sources': self.sources,
        }


crop_model = CropRecommendationModel.load_default()

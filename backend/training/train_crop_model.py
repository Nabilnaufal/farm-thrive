"""Train the SoilSense crop baseline from the supplied CSV datasets.

Usage from the backend directory:
    python training/train_crop_model.py

The output is a compact JSON model so the API can run without numpy/pandas at
runtime. This is a baseline classifier, not a substitute for field validation.
"""

from __future__ import annotations

import csv
import json
import math
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / 'backend' / 'app' / 'ml' / 'crop_model.json'
FEATURES = ('nitrogen', 'phosphorus', 'potassium', 'temperature', 'moisture', 'ph', 'rainfall')

DISPLAY_NAMES = {
    'rice': 'Padi', 'maize': 'Jagung', 'tomato': 'Tomat', 'potato': 'Kentang',
    'sugarcane': 'Tebu', 'wheat': 'Gandum', 'apple': 'Apel', 'banana': 'Pisang',
    'blackgram': 'Kacang hitam', 'chickpea': 'Kacang arab', 'coconut': 'Kelapa',
    'coffee': 'Kopi', 'cotton': 'Kapas', 'grapes': 'Anggur', 'jute': 'Rami',
    'kidneybeans': 'Kacang merah', 'lentil': 'Lentil', 'mango': 'Mangga',
    'mothbeans': 'Kacang moth', 'mungbean': 'Kacang hijau', 'muskmelon': 'Melon',
    'orange': 'Jeruk', 'papaya': 'Pepaya', 'pigeonpeas': 'Kacang gude',
    'pomegranate': 'Delima', 'watermelon': 'Semangka',
}


def rows_from(path: Path):
    with path.open(newline='', encoding='utf-8-sig') as source:
        for row in csv.DictReader(source):
            try:
                if 'N' in row:
                    values = {
                        'nitrogen': float(row['N']),
                        'phosphorus': float(row['P']),
                        'potassium': float(row['K']),
                        'temperature': float(row['temperature']),
                        'moisture': float(row.get('humidity') or row.get('soil_moisture')),
                        'ph': float(row['ph']),
                        'rainfall': float(row['rainfall']),
                    }
                    label = row['label'].strip().lower()
                else:
                    values = {
                        'nitrogen': float(row['Nitrogen']),
                        'phosphorus': float(row['Phosphorus']),
                        'potassium': float(row['Potassium']),
                        'temperature': float(row['Temperature']),
                        'moisture': float(row['Humidity']),
                        'ph': float(row['pH_Value']),
                        'rainfall': float(row['Rainfall']),
                    }
                    label = row['Crop'].strip().lower()
                if all(math.isfinite(values[key]) for key in FEATURES):
                    yield label, values
            except (KeyError, TypeError, ValueError):
                continue


def percentile(values: list[float], fraction: float) -> float:
    """Calculate an interpolated percentile without a numeric dependency."""
    ordered = sorted(values)
    position = (len(ordered) - 1) * fraction
    lower = int(position)
    upper = min(lower + 1, len(ordered) - 1)
    remainder = position - lower
    return ordered[lower] + (ordered[upper] - ordered[lower]) * remainder


def main() -> None:
    datasets = [
        ROOT / 'assets' / 'datasets' / 'Crop_recommendation.csv',
        ROOT / 'assets' / 'datasets' / 'sensor_Crop_Dataset (1).csv',
    ]
    grouped: dict[str, list[dict[str, float]]] = defaultdict(list)
    for dataset in datasets:
        for label, values in rows_from(dataset):
            grouped[label].append(values)

    all_values = [values for rows in grouped.values() for values in rows]
    means = {
        key: sum(row[key] for row in all_values) / len(all_values)
        for key in FEATURES
    }
    scale = {
        key: max(math.sqrt(sum((row[key] - means[key]) ** 2 for row in all_values) / len(all_values)), 1.0)
        for key in FEATURES
    }
    classes = {}
    for label, rows in sorted(grouped.items()):
        classes[label] = {
            'display_name': DISPLAY_NAMES.get(label, label.title()),
            'samples': len(rows),
            'centroid': {
                key: round(sum(row[key] for row in rows) / len(rows), 6)
                for key in FEATURES
            },
            # The middle 50% of the training samples becomes the reference
            # interval for parameter analysis, rather than a hard-coded range.
            'reference_ranges': {
                key: [
                    round(percentile([row[key] for row in rows], .25), 6),
                    round(percentile([row[key] for row in rows], .75), 6),
                ]
                for key in FEATURES
            },
        }
    payload = {
        'version': 'baseline-centroid-v1',
        'sources': [str(path.relative_to(ROOT)) for path in datasets],
        'features': list(FEATURES),
        'reference_range_method': 'training_data_p25_p75',
        'scale': scale,
        'classes': classes,
    }
    OUTPUT.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding='utf-8')
    print(f'Wrote {OUTPUT} ({sum(item["samples"] for item in classes.values())} rows, {len(classes)} crops)')


if __name__ == '__main__':
    main()

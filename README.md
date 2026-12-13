<h1 align="center">SoilSense</h1>

<p align="center">
  <img src="./assets/icon-logo/logo_nobg.png" alt="SoilSense" width="180">
</p>

<p align="center">
  A Flutter app for measuring and analyzing soil conditions, backed by a FastAPI service and a crop recommendation model.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/App-Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Language-Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white">
  <img alt="FastAPI" src="https://img.shields.io/badge/API-FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white">
  <img alt="Python" src="https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white">
  <img alt="Supabase" src="https://img.shields.io/badge/Backend-Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white">
  <img alt="PostgreSQL" src="https://img.shields.io/badge/Database-PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white">
  <img alt="Vercel" src="https://img.shields.io/badge/Deploy-Vercel-000000?style=for-the-badge&logo=vercel&logoColor=white">
</p>

## Overview

SoilSense (repository name **farm-thrive**) measures soil parameters and turns them into practical guidance. The Flutter app collects readings manually or from a sensor, sends them to a FastAPI backend, and displays an analysis with a crop recommendation.

The backend validates each reading, stores it in Supabase (PostgreSQL), and compares pH, moisture, temperature, N, P, and K against percentile ranges from the training dataset. Recommendations currently cover rice, corn, and tomato. Suggested actions are guidance only; field validation is still required.

## Features

- Manual measurement input while IoT hardware is not connected.
- Sensor-ready input path for a future device adapter.
- Soil analysis based on the 25th–75th percentile ranges of the training data.
- Crop recommendation with a JSON centroid model.
- Measurement history and dashboard data.
- Supabase authentication and PostgreSQL storage with row-level security.
- Secure token storage in the Flutter app.
- Retraining script for the crop model.

## Tech Stack

| Layer | Technology | Purpose |
| --- | --- | --- |
| Mobile app | [Flutter](https://flutter.dev/) + [Dart](https://dart.dev/) | Measurement form, dashboard, and history |
| State | [GetX](https://pub.dev/packages/get) | State management and navigation |
| Secure storage | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | Session tokens |
| API | [FastAPI](https://fastapi.tiangolo.com/) + [Uvicorn](https://www.uvicorn.org/) | Validation, analysis, and persistence |
| Database | [Supabase](https://supabase.com/) PostgreSQL | Measurements, auth, and row-level security |
| ML | Custom JSON centroid model | Crop recommendation and reference ranges |
| Deployment | [Vercel](https://vercel.com/) | Public HTTPS API |

## Project Structure

```text
.
|-- lib/                    # Flutter application
|-- api/index.py            # Vercel entry point for the FastAPI app
|-- assets/
|   |-- datasets/           # Training datasets
|   `-- icon-logo/          # App logo and launcher icon
|-- backend/
|   |-- app/                # FastAPI application, domain logic, repository, schemas
|   |-- app/ml/             # Crop model and reference ranges
|   |-- training/           # Model training script
|   |-- tests/              # Backend tests
|   `-- README.md           # Backend setup, API reference, and deployment notes
|-- supabase/migrations/    # Schema and row-level security
`-- README.md
```

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.11 or newer.
- Python 3.11+ for the backend.
- A [Supabase](https://supabase.com/) project with PostgreSQL.
- A [Vercel](https://vercel.com/) account for the public API.

## Run the Backend Locally

```bash
cd backend
python -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Interactive API documentation is available at `http://localhost:8000/docs`.

Copy `backend/.env.example` to `backend/.env` and fill in the Supabase values before starting the server. Apply `supabase/migrations/20260817000000_farm_thrive.sql` in the Supabase SQL editor.

## Run the Flutter App

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

For the Android emulator, use `http://10.0.2.2:8000` to reach the backend on the host machine.

## Build a Standalone APK

The backend must be reachable over a public HTTPS URL:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://your-api.example \
  --dart-define=MANUAL_SENSOR_INPUT=true
```

`MANUAL_SENSOR_INPUT=true` keeps the manual measurement form available while IoT hardware is unavailable. After the sensor adapter is connected, set it to `false` and switch the measurement controller to the device data source.

## Environment Variables

| Variable | Description |
| --- | --- |
| `API_BASE_URL` | Public backend URL used by the Flutter app |
| `MANUAL_SENSOR_INPUT` | Enables the manual input form until the sensor adapter is ready |
| `SOILSENSE_CORS_ORIGINS` | Allowed CORS origins for the API |
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_PUBLISHABLE_KEY` | Supabase publishable key |
| `SUPABASE_SECRET_KEY` | Supabase secret key; backend only, never ship it in the app or commit it |

## Deploy the Backend

1. Create the database objects with `supabase/migrations/20260817000000_farm_thrive.sql`.
2. Import the project into Vercel.
3. Set `SOILSENSE_CORS_ORIGINS`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and `SUPABASE_SECRET_KEY` in the Vercel environment.
4. Deploy, then pass the resulting HTTPS URL as `API_BASE_URL` when building the APK.

Detailed backend notes, payload examples, and the API reference are in [backend/README.md](backend/README.md).

## Retrain the Crop Model

```bash
cd backend
.venv/bin/python training/train_crop_model.py
```

The script reads the datasets in `assets/datasets` and updates `backend/app/ml/crop_model.json` with new centroids and percentile ranges.

## Notes

- Reference ranges must be validated against crop variety, sensor calibration, season, and local laboratory results.
- Suggested actions do not prescribe fertilizer doses.
- Keep the Supabase secret key out of Git and out of the Flutter bundle.

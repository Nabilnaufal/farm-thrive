# SoilSense

Aplikasi Flutter SoilSense untuk pengukuran dan analisis kondisi tanah.

## Build APK mandiri

Backend harus sudah memiliki URL HTTPS publik. Build release dengan URL tersebut:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://alamat-api-anda.example \
  --dart-define=MANUAL_SENSOR_INPUT=true
```

`MANUAL_SENSOR_INPUT=true` wajib dipakai selama perangkat IoT belum tersedia,
agar form input dummy tetap muncul di aplikasi. Saat adapter sensor sudah siap,
ubah nilainya menjadi `false` setelah sumber data sensor dihubungkan.

Input manual aktif sementara perangkat IoT belum tersedia. Setelah adapter sensor
siap, gunakan `MANUAL_SENSOR_INPUT=false` dan sambungkan sumber data sensor pada
controller pengukuran. Panduan deployment backend tersedia di [backend/README.md](backend/README.md).

## Deploy backend di Vercel

Backend memakai Supabase Auth dan PostgreSQL. Jalankan migrasi
`supabase/migrations/20260817000000_farm_thrive.sql` di SQL Editor Supabase,
lalu set environment variables berikut di Vercel:

```text
SOILSENSE_CORS_ORIGINS=*
SUPABASE_URL=https://project-ref.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
SUPABASE_SECRET_KEY=sb_secret_xxx
```

`SUPABASE_SECRET_KEY` hanya untuk backend Vercel dan tidak boleh masuk Git atau
aplikasi Flutter. Setelah deployment, gunakan URL Vercel saat build APK.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

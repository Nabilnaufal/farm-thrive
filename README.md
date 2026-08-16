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

## Deploy backend gratis

Konfigurasi deployment sudah tersedia di [render.yaml](render.yaml). Langkah
umumnya: buat akun Render, pilih **New → Blueprint**, hubungkan repository ini,
pilih `render.yaml`, lalu isi `SOILSENSE_CORS_ORIGINS` dengan `*` untuk uji awal
atau origin aplikasi yang sebenarnya. Setelah service aktif, salin URL HTTPS
Render ke perintah build APK pada bagian sebelumnya.

Free tier dapat tidur saat tidak digunakan dan filesystem service bersifat
sementara, sehingga SQLite pada layanan gratis dapat kehilangan data saat
restart/redeploy. Gunakan ini untuk demo atau uji coba. Untuk penggunaan nyata,
pindahkan database ke database terkelola dan paket berbayar setelah aplikasi
mulai dipakai.

Render dapat meminta metode pembayaran untuk verifikasi workspace baru. Pastikan
service tetap memakai plan `free`, tidak menambahkan persistent disk, dan tidak
membuat database berbayar. Free instance tidak otomatis menjadi berbayar, tetapi
Render dapat mengenakan biaya penggunaan tambahan bila payment method tersedia
dan batas penggunaan terlampaui; tanpa payment method, layanan biasanya
dinonaktifkan saat batas tercapai.

## Alternatif Vercel Hobby

Jika Render meminta kartu, backend juga sudah memiliki entrypoint Vercel di
`app.py`. Hubungkan repository ini ke Vercel sebagai project Python dan set
environment variables berikut:

```text
SOILSENSE_ENV=production
SOILSENSE_JWT_SECRET=<rahasia-acak>
SOILSENSE_CORS_ORIGINS=*
SOILSENSE_DATABASE_PATH=/tmp/soilsense.db
```

Vercel Hobby cocok untuk demo/pengujian. Fungsi FastAPI bersifat serverless dan
SQLite di `/tmp` tidak permanen. Setelah deployment, gunakan URL Vercel saat
build APK. Dokumentasi resmi: [FastAPI di Vercel](https://vercel.com/docs/frameworks/backend/fastapi).

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

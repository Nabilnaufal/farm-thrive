# SoilSense backend

API ini menerima hasil sensor atau input form sementara, memvalidasinya, menyimpan data ke Supabase Auth/PostgreSQL, dan menjalankan analisis kondisi tanah. Rentang pembanding pH, kelembapan, suhu, N, P, dan K diambil dari persentil 25–75 data pelatihan untuk tanaman yang dipilih (`training_data_reference_ranges_v1`). Saran perbaikan dipicu oleh parameter yang berada di luar rentang tersebut dan tidak menetapkan dosis pupuk otomatis.

Saat ini dataset memiliki kelas yang cocok dengan pilihan aplikasi untuk Padi,
Jagung, dan Tomat. Ketiga tanaman tersebut menggunakan rentang hasil pelatihan;
Cabai, Kedelai, dan kategori Sayuran belum ditampilkan sebagai target sampai data
pelatihannya tersedia. Rentang tetap perlu divalidasi terhadap varietas, kalibrasi
sensor, musim, dan hasil uji laboratorium di lokasi setempat.

## Jalankan lokal

```bash
cd backend
python -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Perintah ini tidak memerlukan aktivasi virtual environment sehingga aman dipakai
di Bash, Zsh, maupun Fish. Jika ingin mengaktifkannya di Fish, gunakan
`source .venv/bin/activate.fish` (bukan `activate`).

Dokumentasi interaktif tersedia di `http://localhost:8000/docs`.

Set environment variables dari `backend/.env.example` sebelum menjalankan
backend lokal. Schema dan Row Level Security tersedia di
`supabase/migrations/20260817000000_farm_thrive.sql`.

## Model rekomendasi tanaman

Model baseline tersimpan di `backend/app/ml/crop_model.json`. Untuk melatih ulang
setelah dataset diperbarui:

```bash
cd backend
.venv/bin/python training/train_crop_model.py
```

Selain centroid untuk rekomendasi tanaman, output model menyimpan persentil 25–75
per parameter dan per kelas tanaman. Rentang inilah yang dipakai analisis tanah.
Saran tindakannya tetap bersifat panduan dan harus divalidasi di lapangan.

## Hubungkan Flutter

Setelah API online, gunakan URL HTTPS publik yang dapat dijangkau oleh target Flutter.
Untuk emulator Android:

```bash
flutter run --dart-define=API_BASE_URL=https://alamat-api-anda.example
```

Untuk pengembangan lokal emulator Android, `10.0.2.2` menunjuk ke backend pada
komputer. Untuk APK mandiri gunakan URL HTTPS publik saat build release.

Untuk desktop/web di komputer yang sama, gunakan `http://localhost:8000`.
Tombol **Simpan Pengukuran** dan **Analisis Tanah** akan mengirim hasil ukur
ke API, kemudian memuat ulang dashboard, analisis, dan riwayat dari backend.

## API utama

- `GET /health` — pemeriksaan layanan.
- `POST /api/v1/measurements` — validasi, analisis, dan simpan satu pengukuran.
- `PATCH /api/v1/measurements/{id}` — ukur ulang, hitung ulang analisis, dan perbarui satu pengukuran milik pengguna.
- `GET /api/v1/measurements` — riwayat pengukuran terbaru.
- `GET /api/v1/measurements/{id}` — detail pengukuran dan analisisnya.
- `GET /api/v1/dashboard` — data terbaru dan riwayat untuk dashboard Flutter.

Setelah Vercel terhubung ke environment Supabase, masukkan URL service tersebut
ketika build APK:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://alamat-api-anda.example
```

Selama perangkat IoT belum tersedia, input manual aktif secara default. Setelah
adapter sensor siap, build APK dengan `--dart-define=MANUAL_SENSOR_INPUT=false`
dan ganti sumber data pada controller ke adapter perangkat.

Contoh payload pengukuran:

```json
{
  "device_id": "SOIL-001",
  "field_name": "Tanah Lahan A",
  "target_crop": "Jagung",
  "measured_at": "2026-08-15T14:35:00+07:00",
  "ph": 5.4,
  "moisture": 48,
  "temperature": 29,
  "nitrogen": 24,
  "phosphorus": 32,
  "potassium": 18,
  "ec": 0.8,
  "rainfall": 100
}
```

## Verifikasi tanpa dependensi web

```bash
cd backend
PYTHONPATH=. python -m unittest discover -s tests -v
```

## Catatan produksi

Sebelum deployment: tetapkan origin CORS yang eksplisit, pastikan RLS aktif,
jangan pernah memasukkan `SUPABASE_SECRET_KEY` ke aplikasi Flutter, dan
versi-kan rentang aturan dengan persetujuan ahli tanah lokal.

Untuk Flutter Web, header autentikasi sudah diizinkan. Di lingkungan produksi,
batasi origin CORS secara eksplisit, misalnya:

```bash
SOILSENSE_CORS_ORIGINS=https://app.contoh.id uvicorn app.main:app
```

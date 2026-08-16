# SoilSense backend

API ini menerima hasil sensor atau input dummy sementara, memvalidasinya, menyimpan data dalam SQLite, dan menjalankan analisis kondisi tanah. Rekomendasi perbaikan dihasilkan oleh aturan berbasis pengetahuan ahli yang dapat ditinjau (`expert_knowledge_rules_v1`), bukan oleh model AI yang mengarang dosis pupuk. Model baseline rekomendasi tanaman dilatih dari dataset lokal dan berjalan di backend.

Sebelum pengukuran, pengguna memilih tanaman target. Backend menyesuaikan rentang
pH, kelembapan, suhu, N, P, K, dan EC untuk Padi, Jagung, Cabai, Tomat, Kedelai,
atau Sayuran. Profil ini adalah konfigurasi referensi awal dan harus divalidasi
serta disesuaikan oleh ahli pertanian setempat terhadap varietas, metode kalibrasi
sensor, musim, dan kondisi lahan; aplikasi tidak menetapkan dosis pupuk otomatis.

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

Database lokal yang dipakai adalah SQLite pada `backend/data/soilsense.db`.
Tabel `users` menyimpan akun (kata sandi di-hash menggunakan scrypt), sedangkan
tabel `measurements` menyimpan data ukur dan hasil analisis milik masing-masing
akun.

## Model rekomendasi tanaman

Model baseline tersimpan di `backend/app/ml/crop_model.json`. Untuk melatih ulang
setelah dataset diperbarui:

```bash
cd backend
.venv/bin/python training/train_crop_model.py
```

Model ini hanya memberikan sinyal rekomendasi tanaman. Rekomendasi perbaikan
tanah tetap berasal dari rentang aturan ahli dan harus divalidasi di lapangan.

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
- `GET /api/v1/measurements` — riwayat pengukuran terbaru.
- `GET /api/v1/measurements/{id}` — detail pengukuran dan analisisnya.
- `GET /api/v1/dashboard` — data terbaru dan riwayat untuk dashboard Flutter.

File `render.yaml` dan `backend/Dockerfile` disediakan untuk deployment backend
ke Render atau layanan container sejenis. Setelah deploy, masukkan URL service
tersebut ketika build APK:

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

Sebelum deployment: tetapkan origin CORS yang eksplisit, tambahkan autentikasi per pengguna/perangkat, migrasikan SQLite ke database terkelola bila dibutuhkan, dan versi-kan rentang aturan dengan persetujuan ahli tanah lokal.

Untuk Flutter Web, header autentikasi sudah diizinkan. Di lingkungan produksi,
batasi origin CORS secara eksplisit, misalnya:

```bash
SOILSENSE_CORS_ORIGINS=https://app.contoh.id uvicorn app.main:app
```

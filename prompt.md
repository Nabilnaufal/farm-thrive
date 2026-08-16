# SoilSense — Mobile App IoT & Machine Learning untuk Analisis Kesuburan Tanah

Design a modern mobile application called **SoilSense**, an IoT and Machine Learning based soil fertility monitoring application for farmers and agricultural field workers.

The application connects to a portable soil measurement device powered by ESP32 and multiple soil sensors. The device measures soil parameters such as pH, soil moisture, temperature, Nitrogen (N), Phosphorus (P), Potassium (K), EC, and other available parameters.

The mobile application receives measurement data from the IoT device through an API/backend and presents the results in a simple, understandable, and visually appealing way.

The application uses **Flutter with GetX state management** on the mobile side.

The Machine Learning model and recommendation engine run outside the mobile application. Flutter only communicates with the backend/API, displays measurements, manages application state, and visualizes analysis results.

---

## 1. CORE CONCEPT

The main purpose of the application is not simply to display sensor readings.

The application should help users answer:

> "Apakah tanah ini sudah siap ditanami?"

and:

> "Apa yang perlu dilakukan agar kondisi tanah menjadi lebih baik?"

The system workflow:

Sensor Device
→ ESP32
→ Soil Measurement Data
→ Backend/API
→ Machine Learning Analysis
→ Soil Condition Classification
→ Expert Knowledge Base
→ Agricultural Recommendation
→ Flutter Mobile Application

The Machine Learning model analyzes the sensor data and identifies soil conditions.

The recommendation system uses validated agricultural knowledge provided by soil/agriculture experts to determine appropriate actions.

Do NOT make the AI appear as if it independently invents fertilizer recommendations.

Recommendations should be presented as **expert-validated recommendations based on measured soil conditions**.

---

# 2. DESIGN STYLE

Create a clean, modern, trustworthy agricultural technology interface.

Visual direction:

* Modern agricultural technology
* Minimalist
* Professional but friendly
* Easy to understand for farmers
* Not overly futuristic
* Avoid excessive gradients
* Avoid complicated dashboards
* Use cards and clear information hierarchy
* Large readable typography
* Rounded corners
* Subtle shadows
* Clean spacing
* Accessible contrast
* Simple icons

Suggested visual identity:

Primary:

* Natural green

Secondary:

* Dark green
* Soft earthy beige
* White
* Neutral gray

Status colors:

* Green = Good / Optimal
* Yellow = Moderate / Needs Attention
* Red = Poor / Critical
* Blue = Information
* Gray = Unknown / Not measured

Use agricultural visual cues subtly:

* Soil
* Leaves
* Crops
* Water
* Temperature
* Scientific measurement

Do not make the interface look like a generic farming app.

It should feel like a **professional IoT + Machine Learning agricultural monitoring platform**.

---

# 3. MAIN NAVIGATION

Use a bottom navigation bar with 5 main sections:

1. Beranda
2. Pengukuran
3. Analisis
4. Riwayat
5. Profil

Use simple modern icons.

---

# 4. BERANDA / DASHBOARD

The home screen should immediately communicate the current condition of the soil.

Header:

"Selamat datang 👋"

Subtext:

"Pantau dan tingkatkan kondisi tanah Anda."

Show the currently connected device.

Example:

┌─────────────────────────────┐
│ ● Perangkat Terhubung       │
│ SOIL-001                     │
│ Siap melakukan pengukuran   │
└─────────────────────────────┘

Then show the latest soil condition.

Large status card:

"KONDISI TANAH"

Score:

"72 / 100"

Status:

"Perlu Perbaikan"

Description:

"Beberapa parameter tanah masih membutuhkan perhatian sebelum digunakan untuk penanaman."

Show a circular progress indicator.

---

## Parameter Overview

Show 4–6 compact cards:

pH
5.4
Rendah

Moisture
48%
Optimal

Nitrogen
24
Rendah

Phosphorus
32
Sedang

Potassium
41
Optimal

Temperature
29°C
Normal

Each card should have:

* Icon
* Parameter name
* Value
* Unit
* Status indicator

---

## Quick Actions

Show large quick action buttons:

"Mulai Pengukuran"

"Hubungkan Perangkat"

"Lihat Analisis"

---

## Latest Recommendation

Show the most important recommendation.

Example:

"Prioritas Utama"

"Perbaiki kondisi pH tanah"

"Nilai pH saat ini berada di bawah rentang yang direkomendasikan."

Button:

"Lihat Detail"

---

# 5. PENGUKURAN

This is the main screen for connecting and measuring soil.

Title:

"Pengukuran Tanah"

Top device status:

"SOIL-001"

"● Terhubung"

Button:

"Hubungkan Perangkat"

---

## Device Connection State

Create different UI states.

Disconnected:

"Perangkat belum terhubung"

Button:

"Hubungkan Perangkat"

Connecting:

"Menghubungkan ke perangkat..."

Connected:

"Perangkat siap digunakan"

"SOIL-001"

"Signal: Strong"

---

# 6. MEASUREMENT PROCESS

After the device is connected, show:

"Siapkan Pengukuran"

Instructions:

1. Masukkan sensor ke dalam tanah.
2. Pastikan sensor berada pada kedalaman yang sesuai.
3. Tunggu hingga pembacaan stabil.
4. Tekan mulai pengukuran.

Button:

"Mulai Pengukuran"

---

## Measuring State

Create a visually engaging but simple measurement screen.

Title:

"Sedang Mengukur..."

Large animated soil/sensor illustration.

Show live values:

pH
5.42

Moisture
38%

Temperature
29.4°C

N
24

P
12

K
18

Progress:

"Menstabilkan sensor..."

"68%"

Do not overload the screen.

---

# 7. MEASUREMENT RESULT

After measurement completes:

Title:

"Pengukuran Selesai ✓"

Show timestamp:

"14 Agustus 2026 • 14:35"

Show all measured parameters.

Use a clean grid/card layout.

Example:

pH
5.42
Rendah

Moisture
38%
Optimal

Nitrogen
24 mg/kg
Rendah

Phosphorus
12 mg/kg
Sedang

Potassium
18 mg/kg
Rendah

Temperature
29.4°C
Normal

Button:

"Analisis Tanah"

Secondary:

"Simpan Pengukuran"

---

# 8. ANALISIS MACHINE LEARNING

This is one of the most important screens.

Title:

"Analisis Tanah"

Before the result appears, show:

"AI sedang menganalisis kondisi tanah..."

Steps:

✓ Data sensor diterima
✓ Data divalidasi
✓ Parameter dianalisis
● Menentukan kondisi tanah
○ Membuat rekomendasi

After analysis:

"Kondisi Tanah"

Large score:

"62 / 100"

Status:

"Perlu Perbaikan"

Confidence information can be displayed carefully:

"Keyakinan model: 91%"

Add a small info icon explaining:

"Nilai ini menunjukkan tingkat keyakinan model terhadap hasil klasifikasi, bukan persentase kesuburan tanah."

---

# 9. SOIL CONDITION BREAKDOWN

Show a detailed analysis.

Title:

"Analisis Parameter"

Each parameter gets:

Parameter
Current value
Recommended range
Status
Visual indicator

Example:

pH
5.4
Recommended: 5.5–6.5
↓ Rendah

Nitrogen
24 mg/kg
Recommended: 40–60 mg/kg
↓ Rendah

Phosphorus
32 mg/kg
Recommended: 20–40 mg/kg
✓ Optimal

Potassium
18 mg/kg
Recommended: 30–50 mg/kg
↓ Rendah

Moisture
38%
Recommended: 30–60%
✓ Optimal

---

# 10. RECOMMENDATION SCREEN

This is the most important feature of the application.

Title:

"Rekomendasi Perbaikan"

Subtitle:

"Berdasarkan hasil pengukuran dan pengetahuan ahli pertanian."

Show recommendations by priority.

## Priority 1 — High

"Perbaiki kondisi pH"

Why:

"Nilai pH tanah berada di bawah rentang yang direkomendasikan."

Action:

"Pertimbangkan penggunaan bahan pembenah tanah sesuai rekomendasi ahli dan kondisi lahan."

Show:

Prioritas Tinggi

---

## Priority 2 — High

"Perbaiki kandungan Nitrogen"

Why:

"Kandungan nitrogen terdeteksi berada pada kategori rendah."

Action:

"Gunakan sumber nitrogen sesuai dosis dan jenis tanaman yang akan dibudidayakan."

---

## Priority 3 — Medium

"Perbaiki kandungan Kalium"

Why:

"Kandungan kalium berada pada kategori rendah."

Action:

"Lakukan pemupukan kalium sesuai kebutuhan tanaman dan rekomendasi ahli."

---

# 11. RECOMMENDATION DETAIL

When the user taps a recommendation, open a detail page.

Show:

"Perbaikan pH Tanah"

Status:

"Prioritas Tinggi"

Why it matters:

"pH memengaruhi ketersediaan unsur hara dan kemampuan tanaman menyerap nutrisi."

Current condition:

"pH: 5.4"

Target:

"Rentang target: sesuai rekomendasi tanaman dan kondisi tanah."

Recommended action:

Explain the action in simple language.

Important disclaimer:

"Rekomendasi ini merupakan panduan berbasis hasil pengukuran dan pengetahuan ahli. Dosis dan tindakan akhir perlu disesuaikan dengan jenis tanaman, kondisi lahan, dan rekomendasi tenaga ahli."

---

# 12. CROP RECOMMENDATION

Add a feature:

"Rekomendasi Tanaman"

The user can select a target crop.

Example:

Pilih tanaman:

* Padi
* Jagung
* Cabai
* Tomat
* Kedelai
* Sayuran
* Custom

After selecting:

"Apakah tanah ini sesuai untuk tanaman tersebut?"

Example:

🌱 Jagung

Compatibility:

"78% — Cukup Sesuai"

Show:

✓ Moisture sesuai
✓ Phosphorus cukup
⚠ pH perlu diperbaiki
⚠ Nitrogen perlu ditingkatkan

Then:

"Yang perlu diperbaiki sebelum menanam"

---

# 13. BEFORE PLANTING CHECKLIST

Create a useful checklist:

"Persiapan Sebelum Menanam"

Example:

☐ Koreksi pH
☐ Perbaiki Nitrogen
☑ Kondisi kelembapan sesuai
☑ Phosphorus mencukupi
☐ Lakukan pengukuran ulang

Show progress:

"2 dari 5 langkah selesai"

This should help farmers understand what needs to be done.

---

# 14. HISTORY

Title:

"Riwayat Pengukuran"

Display measurements grouped by date.

Example:

14 Agustus 2026

"Tanah Lahan A"

Score:
62 / 100

Status:
Perlu Perbaikan

pH 5.4
N 24
P 32
K 18

---

13 Agustus 2026

"Tanah Lahan A"

Score:
54 / 100

Status:
Perlu Perbaikan

Allow users to tap a history item.

---

# 15. SOIL PROGRESS

When multiple measurements exist, show a trend chart.

Example:

"Perkembangan Kondisi Tanah"

Line chart:

Measurement 1 → 54
Measurement 2 → 62
Measurement 3 → 71

Also allow parameter trends:

pH
Nitrogen
Phosphorus
Potassium
Moisture

This allows farmers to see whether soil treatment is improving the land.

---

# 16. LAND / FIELD MANAGEMENT

Add a section for managing agricultural locations.

Menu:

"Lahan Saya"

Users can create:

"Lahan A"

Information:

* Nama lahan
* Lokasi
* Luas
* Jenis tanah
* Tanaman yang direncanakan
* Catatan

Example:

"Lahan Sawah 01"

2,000 m²

Desa Tanjung Pura

Tanaman:

Padi

Latest soil score:

72 / 100

---

# 17. DEVICE MANAGEMENT

Create:

"Perangkat Saya"

Display:

SOIL-001

Status:

Connected

Battery:

82%

Signal:

Strong

Last measurement:

14:35

Buttons:

"Test Sensor"

"Kalibrasi"

"Detail Perangkat"

"Disconnect"

---

# 18. PROFILE

Profile screen:

"Profil"

User:

Nama Pengguna

Role:

Petani / Pengguna

Sections:

Akun

* Informasi Profil
* Preferensi
* Notifikasi

Perangkat

* Perangkat Saya
* Kalibrasi Sensor

Aplikasi

* Tentang SoilSense
* Panduan Penggunaan
* Bantuan
* Kebijakan Privasi

---

# 19. NOTIFICATION SYSTEM

Create notifications for important events.

Examples:

"Pengukuran selesai"

"Analisis tanah telah selesai."

"Perlu perhatian"

"Nilai pH pada Lahan A berada di bawah rentang yang direkomendasikan."

"Pengukuran ulang"

"Sudah waktunya melakukan pengukuran ulang untuk melihat perkembangan tanah."

---

# 20. EMPTY STATES

Design useful empty states.

No device:

"Belum ada perangkat"

"Hubungkan perangkat IoT untuk mulai melakukan pengukuran."

Button:

"Hubungkan Perangkat"

No measurement:

"Belum ada pengukuran"

"Mulai pengukuran pertama untuk mengetahui kondisi tanah Anda."

No history:

"Belum ada riwayat"

---

# 21. ERROR STATES

Create friendly error screens.

Sensor error:

"Sensor tidak memberikan pembacaan yang stabil."

Actions:

"Coba Lagi"

"Periksa Sensor"

Connection error:

"Tidak dapat terhubung ke perangkat."

Actions:

"Coba Lagi"

"Panduan Koneksi"

API error:

"Analisis belum dapat dilakukan."

"Data pengukuran tersimpan dan dapat dianalisis kembali ketika koneksi tersedia."

---

# 22. ONBOARDING

Create 3 onboarding screens.

Screen 1:

"Kenali Kondisi Tanah"

"Ukur parameter penting tanah menggunakan perangkat IoT."

Screen 2:

"Analisis Lebih Cerdas"

"Machine Learning membantu mengidentifikasi kondisi tanah berdasarkan data pengukuran."

Screen 3:

"Ambil Tindakan"

"Dapatkan rekomendasi perbaikan berdasarkan pengetahuan ahli pertanian."

CTA:

"Mulai"

---

# 23. APP INFORMATION ARCHITECTURE

Use this navigation hierarchy:

Beranda
├── Kondisi Tanah
├── Parameter
├── Rekomendasi Utama
└── Quick Actions

Pengukuran
├── Hubungkan Perangkat
├── Live Measurement
├── Measurement Result
└── Analyze

Analisis
├── Soil Score
├── Parameter Analysis
├── ML Result
├── Recommendations
├── Recommendation Detail
├── Crop Compatibility
└── Before Planting Checklist

Riwayat
├── Measurement History
├── Measurement Detail
└── Soil Progress

Profil
├── Profile
├── My Fields
├── My Devices
├── Notifications
├── Help
└── About

---

# 24. IMPORTANT UX PRINCIPLE

The application must NOT expose overly technical ML terminology to ordinary farmers.

Instead of:

"Random Forest Classification Probability"

Display:

"Hasil Analisis"

Instead of:

"Feature importance"

Display:

"Parameter yang paling memengaruhi kondisi tanah"

Instead of:

"Prediction"

Display:

"Perkiraan kondisi tanah"

Technical details can be available through an optional "Detail Analisis" section.

---

# 25. EXPERT KNOWLEDGE TRANSPARENCY

Every recommendation should optionally have:

"Dasar Rekomendasi"

Show:

* Parameter yang terdeteksi bermasalah
* Kondisi aktual
* Kondisi target
* Dasar rekomendasi
* Catatan ahli

Example:

"Rekomendasi ini disusun berdasarkan parameter pH, Nitrogen, dan Kalium serta divalidasi menggunakan pengetahuan ahli pertanian."

This creates trust and makes the application feel scientifically grounded.

---

# 26. OVERALL UI FLOW

Create the complete user journey:

Onboarding
↓
Dashboard
↓
Connect IoT Device
↓
Prepare Soil Measurement
↓
Live Measurement
↓
Measurement Result
↓
Machine Learning Analysis
↓
Soil Condition Score
↓
Parameter Analysis
↓
Expert-Based Recommendation
↓
Crop Compatibility
↓
Before Planting Checklist
↓
Follow-up Measurement
↓
Soil Progress

---

# 27. IMPORTANT DATA MODEL CONCEPT

The UI should be designed around these conceptual entities:

User

Device

Field

Measurement

SoilAnalysis

SoilParameter

Recommendation

Crop

MeasurementHistory

ExpertKnowledge

Do not expose database terminology in the UI.

---

# 28. MOBILE DESIGN REQUIREMENTS

Design for Android mobile first.

Target screen:

390 × 844 px

Use:

* 8px spacing system
* 16–20px horizontal padding
* Large touch targets
* Bottom navigation
* Sticky primary actions when appropriate
* Scrollable cards
* Clear typography hierarchy
* Responsive layouts

The interface should work well outdoors where users may be standing in agricultural fields.

Therefore:

* Use large text
* High contrast
* Clear icons
* Avoid tiny labels
* Avoid overly dense tables
* Use simple language

---

# 29. IMPORTANT VISUAL COMPONENTS

Create reusable components:

* SoilStatusCard
* SoilScoreCard
* ParameterCard
* MeasurementCard
* DeviceStatusCard
* RecommendationCard
* PriorityBadge
* CropCompatibilityCard
* ProgressCard
* MeasurementChart
* DeviceConnectionCard
* EmptyState
* ErrorState
* BottomNavigation
* PrimaryButton
* SecondaryButton

---

# 30. FINAL DESIGN DIRECTION

The final application should feel like:

"Google Fit + modern agricultural technology + professional IoT dashboard"

but much simpler and more farmer-friendly.

The application should communicate three things immediately:

1. **Bagaimana kondisi tanah saya?**
2. **Apa masalah utama tanah saya?**
3. **Apa yang harus saya lakukan selanjutnya?**

The most important screen is not the raw sensor dashboard.

The most important screen is the **Soil Analysis + Recommendation screen**.

Prioritize clarity, trust, simplicity, and actionable recommendations over decorative visuals.

Create all screens as a cohesive mobile design system with consistent typography, spacing, iconography, cards, buttons, status colors, and navigation.

note: buat desainya yang bagus, jangan pakai emoticon keyboard..lebih baik pakai icon atau bisa juga kamu overide dengan icon yg lebih bagus misalnya material icon atau font awesome atau apa la..yg penting bagus dan profesional di flutter mobile apps

ohya kau boleh pakai library dari pub.dev kok biar ga buat semuanya dari awal banget
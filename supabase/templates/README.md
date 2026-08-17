# Template email Supabase

Buka **Authentication → Emails → Confirm signup** di dashboard Supabase, lalu
salin isi `confirmation.html` ke editor HTML. Gunakan subjek:

```text
Konfirmasi akun Farm Thrive
```

Template ini memakai variabel resmi Supabase `{{ .Token }}` dan
`{{ .Data.name }}`. Kode OTP dimasukkan pengguna langsung di aplikasi Farm
Thrive, sehingga tidak perlu membuka tautan konfirmasi di browser.

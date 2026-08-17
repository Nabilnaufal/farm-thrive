# Template email Supabase

Buka **Authentication → Emails → Confirm signup** di dashboard Supabase, lalu
salin isi `confirmation.html` ke editor HTML. Gunakan subjek:

```text
Konfirmasi akun Farm Thrive
```

Template ini memakai variabel resmi Supabase `{{ .ConfirmationURL }}` dan
`{{ .Data.name }}`. `ConfirmationURL` wajib dipertahankan agar tombol email
tetap berfungsi.

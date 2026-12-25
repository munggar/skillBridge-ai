# SkillBridge AI

Aplikasi Flutter dengan Supabase Auth, PostgreSQL, Storage, Realtime dan lima Edge Function. Mode debug tanpa konfigurasi menyediakan prototipe lokal.

**Mulai dari [panduan rilis backend dan pemeriksaan kesiapan](docs/PUBLIC_RELEASE.md).** Rilis publik masih memerlukan domain HTTPS, SMTP dan lowongan terverifikasi.

## Menjalankan mode terhubung

Simpan hanya SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY dalam .env mengikuti .env.example. Jalankan perintah ini dari direktori proyek.

```powershell
flutter pub get
flutter run -d chrome --web-port=3000 --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true
```

Untuk demo lokal tanpa akun Supabase gunakan `flutter run -d chrome` dalam mode debug. Secara default build release mewajibkan konfigurasi backend. Jangan sertakan SMTP, service role atau kunci AI dalam konfigurasi Flutter.

## Pemeriksaan

```powershell
flutter analyze
flutter test
node --test tool/catalog.test.mjs tool/release_auth.test.mjs
powershell -NoProfile -File tool/check_release.ps1
```

- [Penyiapan Supabase](README_SUPABASE_SETUP.md)
- [Audit backend sebelumnya](docs/BACKEND_AUDIT_2026-12-25.md)
- [Audit UX dan simulasi juri](docs/UX_AUDIT_JUDGE.md)
- [Pemetaan Figma ke Flutter](docs/FIGMA_FLUTTER_MAP.md)

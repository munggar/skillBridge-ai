# Menyiapkan Supabase SkillBridge AI

Untuk deployment aktif dan batas rilis publik lihat [panduan rilis](docs/PUBLIC_RELEASE.md). Ikuti panduan tersebut untuk email dan OTP.

## Yang diperlukan

- Flutter dan Dart sesuai `pubspec.yaml`.
- Supabase CLI untuk migrasi dan Edge Functions.
- Satu project Supabase. Aplikasi memakai Supabase Auth, PostgreSQL, Storage, Realtime, dan Edge Functions.
- Groq API key hanya jika fitur AI akan dipakai.

## 1. Buat project Supabase

1. Buat project di [Supabase Dashboard](https://supabase.com/dashboard).
2. Buka **Project Settings → API** dan salin Project URL serta **Publishable key**. Publishable key memang digunakan di Flutter; jangan menyalin `service_role` key.
3. Salin `.env.example` menjadi `.env`, kemudian isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY`.
4. Tambahkan `.env` ke konfigurasi run lokal. File itu sudah masuk `.gitignore`.

## 2. Migrasi database lokal

```powershell
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
```

Untuk menguji seluruh migrasi dari database lokal kosong:

```powershell
supabase start
supabase db reset
supabase test db
```

Migrasi awal membuat seluruh tabel, index, constraints, trigger, RLS, private storage bucket, dan publication notifikasi. Lihat [docs/DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md).

## 3. Konfigurasi Groq di server

Masukkan secret melalui dashboard **Edge Functions → Secrets** atau CLI berikut. Ganti placeholder dengan nilai milik Anda; jangan commit nilainya.

```powershell
supabase secrets set AI_PROVIDER=groq AI_MODEL=qwen/qwen3.8-27b AI_BASE_URL=https://api.groq.com/openai/v1 AI_API_KEY=YOUR_GROQ_API_KEY
```

Model ID `qwen/qwen3.8-27b` tercatat sebagai model Groq yang mendukung tool use dan JSON mode pada dokumentasi saat pengerjaan. [Rujukan model Groq](https://console.groq.com/docs/model/qwen/qwen3.8-27b)

Tanpa `AI_API_KEY`, autentikasi, profil, goals, skills, peluang, lamaran, dan notifikasi non-AI tetap dapat dipakai. AI mengembalikan pesan konfigurasi yang aman tanpa membocorkan secret.

## 4. Deploy Edge Functions

```powershell
supabase functions deploy ai-health
supabase functions deploy skill-analysis
supabase functions deploy career-agent
supabase functions deploy agent-action
supabase functions deploy application-status
```

## 5. Jalankan Flutter

```powershell
flutter pub get
flutter run -d chrome --web-port=3000 --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true
```

Untuk Android/iOS, gunakan opsi `--dart-define-from-file=.env` yang sama. Publishable key bukan secret; semua izin data tetap harus diproteksi oleh RLS.

## Email, callback dan data peluang

- Aktifkan email confirmation di Supabase Auth. Sesuaikan Site URL dan redirect URL dengan domain web/deep link aplikasi Anda.
- Bucket `private-documents` hanya dapat diakses pemilik folder `{user_id}/...`; file privat dibagikan melalui signed URL yang kedaluwarsa.
- Database sengaja tidak diisi lowongan contoh. Admin dapat memasukkan data dari penyedia yang sah melalui proses ingestion backend; hanya status `published` yang terlihat pengguna.
- Hak admin berasal dari `app_metadata.role` yang hanya diatur lewat server/admin Supabase. Jangan isi dari Flutter atau `user_metadata`.

## Status proyek terhubung

Proyek skillbridge-ai sudah menerima empat migrasi dan lima fungsi. Untuk menjalankan aplikasi yang ada, gunakan langkah 5 dengan berkas .env berisi URL dan publishable key saja. Tanpa definisi build, mode debug membuka demo lokal. Secara default mode release mewajibkan backend. REQUIRE_BACKEND=true mencegah fallback jika konfigurasi tidak lengkap.

Site URL yang diaudit adalah http://localhost:3000 dan panjang OTP email adalah delapan digit. Tautan pemulihan PKCE perlu dibuka di browser asal. Tambahkan origin HTTPS yang sebenarnya ke daftar redirect saat hosting ditentukan. Jangan menimpa konfigurasi remote dengan seluruh konfigurasi lokal untuk mengganti satu nilai.

Lihat [laporan audit dan prosedur pengujian](docs/BACKEND_AUDIT_2026-12-25.md). Contoh SQL di supabase/tests/demo_opportunity.sql hanya untuk lingkungan lokal. Gunakan Table Editor dengan akses admin untuk menerbitkan data yang sudah diperiksa.

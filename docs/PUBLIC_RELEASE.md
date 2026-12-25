# SkillBridge AI · Rilis backend

25 Desember 2026 · Proyek Supabase `skillbridge-ai` · Checkpoint lokal sebelum perubahan `3abd269`

## Keputusan rilis

**Tahan peluncuran umum.** Backend terhubung dan paket Flutter Web sudah dibangun. Admin dapat menguji aplikasi secara terbatas. Belum ada domain publik atau SMTP khusus. [SMTP bawaan Supabase](https://supabase.com/docs/guides/auth/auth-smtp) membatasi penerima ke anggota tim proyek. Kode uji dari API admin tidak membuktikan pengiriman ke kotak masuk publik.

Hasil [pemeriksaan baca-saja](../tool/check_release.ps1) saat ini 10 dari 15 syarat terpenuhi. Skrip keluar dengan kode 1 jika suatu syarat belum terpenuhi.

| Syarat tertunda | Kondisi | Tindakan |
|---|---|---|
| Alamat publik | Site URL masih http://localhost:3000 | Pasang bundle di root domain HTTPS. |
| URL pengalihan | Daftar tambahan kosong | Tambahkan URL HTTPS persis termasuk garis miring terakhir. |
| Email publik | SMTP khusus nonaktif | Verifikasi domain pengirim, pasang SMTP dan uji penerimaan. |
| Panjang sandi | Server 6 karakter, aplikasi 8 | Konfigurasi rilis menegakkan minimal 8 di server dan mempertahankan kebijakan yang lebih ketat. |
| Lowongan | Katalog aktif kosong | Verifikasi sumber lalu tinjau dan terbitkan draf yang sah. |

## Yang sudah dipasang

- Empat migrasi terpasang. [Migrasi 00200](../supabase/migrations/20261225000200_public_readiness.sql) menambahkan indeks, pemeriksaan kesesuaian tujuan dan transaksi penyimpanan Kiko. [Migrasi 00300](../supabase/migrations/20261225000300_turn_contract.sql) memperketat kontrak input dan mengatasi peringatan tipe JSONB. Tidak ada penghapusan data pengguna. Jangan mengulang migrasi lama secara manual.
- Kelima fungsi aktif versi 3 dengan verifikasi JWT. `career-agent` hanya membaca asesmen dan roadmap untuk tujuan aktif. Pertanyaan, jawaban dan usulan ditulis bersama. Kegagalan penyimpanan membatalkan transaksi. Penggunaan model dan audit pemanggilan alat tetap dicatat terpisah.
- Persetujuan roadmap terkunci pada tujuan asal. Pergantian tujuan sebelum persetujuan membuat permintaan ditolak dengan kode `goal_changed`. Tolak usulan lama dan buat ulang. Server tetap membatasi panggilan RPC internal ke service role dan memeriksa kepemilikan.
- [Batas permintaan](../supabase/functions/_shared/limits.ts) memeriksa maksimal 32.000 byte, memvalidasi usulan dan menggabungkan pemeriksaan kesehatan bersamaan. Hasil pemeriksaan positif bertahan 60 detik per worker. Riwayat dan jawaban pengguna tidak disimpan dalam cache bersama. Pembatasan per pengguna tetap aktif. HTTP 429 memberikan petunjuk tunggu 60 detik. Kuota penyedia dapat memerlukan waktu lebih lama.
- 19 tabel publik mengaktifkan RLS. Bucket CV privat dibatasi 20 MB. Tidak ada pelonggaran kebijakan akses. Android memperoleh izin internet di manifes utama. Flutter meminta HTTPS dan kunci `sb_publishable_`. Build release tanpa konfigurasi gagal secara default agar tidak diam-diam masuk demo.
- Dua [templat OTP](../supabase/templates/) dan [pengaturan lokal](../supabase/config.toml) siap dipakai. Konfigurasi Auth jarak jauh dan layanan pengirim belum diubah.

## Urutan aktivasi

### 1. Hosting

Paket lokal `build/skillbridge-web.zip` berisi hasil build release. Ekstrak di root hosting HTTPS dengan `index.html` di tingkat teratas. Jangan unggah folder proyek, berkas .env atau direktori supabase. Untuk uji awal gunakan hosting yang aksesnya dibatasi. Jalankan ulang build bila konfigurasi atau kode Flutter berubah.

```powershell
powershell -NoProfile -File tool/build_web.ps1
```

Skrip hanya menerima dua nilai publik di .env. Pemeriksaan paket memblokir pola kunci rahasia tertentu dan mengecualikan source map. Ini bukan pemeriksaan semua kemungkinan kebocoran. Gunakan [URL pengalihan produksi](https://supabase.com/docs/guides/auth/redirect-urls) yang cocok dengan origin aplikasi. Hosting subfolder tidak disediakan skrip ini.

### 2. Email dan Auth

Siapkan akun pengirim khusus aplikasi. Ikuti instruksi penyedia untuk verifikasi domain dan DNS. Pastikan alamat pengirim dapat mengirim email transaksional. Gunakan Node 22.13 atau lebih baru, Supabase CLI 3.8 dan PowerShell.

```powershell
if (!(Test-Path .env.release)) { Copy-Item .env.release.example .env.release }
```

Isi [contoh pengaturan server](../.env.release.example) melalui salinan lokal. PUBLIC_SITE_URL berisi origin HTTPS, SMTP_HOST berisi nama host, SMTP_PORT berisi 465, 587 atau 2525 sesuai penyedia. Isi SMTP_USER, SMTP_PASS, SMTP_ADMIN_EMAIL, SMTP_SENDER_NAME dan EMAILS_PER_HOUR sesuai kuota pengirim. Rahasia berisi tanda pagar atau spasi perlu dikutip sesuai sintaks berkas env. Jangan masukkan .env.release ke Flutter atau commit. Gunakan secret manager untuk menyediakan SUPABASE_ACCESS_TOKEN kepada proses operator.

```powershell
node --env-file=.env.release tool/release_auth.mjs --check
```

Sebelum menerapkan, salin pengaturan Auth lama ke penyimpanan operator yang terlindungi. Periksa daftar redirect, kebijakan pendaftaran dan templat saat ini. Skrip mengganti daftar redirect dengan satu alamat publik persis, mengaktifkan pendaftaran email dengan verifikasi, mengatur kuota dan memasang templat OTP untuk konfirmasi serta pemulihan. Tinjau dulu jika ada klien lain yang membutuhkan alamat pengalihan tambahan. Perintah berikut hanya untuk operator setelah domain dan SMTP siap.

```powershell
node --env-file=.env.release tool/release_auth.mjs --apply ljiugudlxckokjokgsag
node --env-file=.env.release tool/release_auth.mjs --verify
powershell -NoProfile -File tool/check_release.ps1
```

Skrip memakai [Management API](https://supabase.com/docs/reference/api/v1-update-auth-service-config) dan [templat Supabase](https://supabase.com/docs/guides/auth/auth-email-templates). Verifikasi membaca ulang pengaturan selain sandi SMTP. Jika akses API manajemen tidak tersedia, konfigurasi yang sama dapat diterapkan lewat Dashboard Auth. Hindari mendorong seluruh config lokal yang masih menunjuk localhost.

Uji dengan alamat yang dikendalikan tim penguji di luar anggota proyek. Daftar, periksa spam, masukkan kode 8 digit, masuk lagi setelah menutup browser, minta pemulihan, uji kode salah dan kode baru, lalu masuk dengan sandi baru. Jangan mengirim OTP atau sandi melalui chat. Jika pengiriman gagal, batasi peluncuran dan kembalikan pengaturan lama memakai Dashboard. Pertahankan konfirmasi email.

### 3. Katalog lowongan

Gunakan hanya sumber yang boleh ditampilkan. Siapkan array JSON berisi 1 sampai 500 rekaman nyata di `build/jobs.json`. Setiap rekaman berisi `title`, `company`, `description`, `location`, `employment_type` (internship, full_time, contract atau project), `source_name`, `source_reference`, `source_url` HTTPS, `expires_at` ISO 8601 dengan zona waktu dan `requirements` berupa daftar nama keterampilan. Referensi harus unik per sumber.

```powershell
node tool/catalog.mjs build/jobs.json
```

[Importir](../tool/catalog.mjs) menghasilkan `build/catalog-drafts.sql` tanpa mengirim maupun menerbitkan data. Cocokkan JSON dengan sumber resmi. Setelah diperiksa, jalankan SQL di SQL Editor proyek yang benar. Impor berulang melewati kombinasi sumber dan referensi yang sudah ada. Tinjau hasil di Table Editor, isi published_at dan ubah status menjadi published hanya setelah persetujuan pengelola. Gunakan closed jika ditarik. Filter tanggal server menyembunyikan data kedaluwarsa. Validasi format URL tidak membuktikan keaslian pemberi kerja.

### 4. Pemeriksaan operasional

- Pastikan pencadangan dan pemulihan database serta Storage sudah diuji sebelum mengandalkan layanan untuk data pengguna. Siapkan batas biaya, pemantauan 401, 429, 5xx, kuota email, Groq, volume dokumen, serta penanganan insiden. Uji beban hanya di staging terisolasi.
- Tentukan kebijakan data CV, persetujuan pemrosesan AI, masa simpan, permintaan penghapusan akun dan kanal bantuan. Aplikasi belum menyediakan alur penghapusan mandiri menyeluruh. Pengiriman lamaran ke perusahaan tetap dilakukan oleh pengguna.
- Sebelum distribusi Android, tetapkan application ID milik pengelola, signing key rilis dan uji perangkat fisik. Gradle proyek masih menggunakan debug signing. Paket web ini tidak mencakup APK, AAB atau rilis iOS.
- Jika perlu membatalkan perubahan fungsi, gunakan sumber checkpoint sebelumnya di direktori terpisah dan deploy versi fungsi yang sudah diverifikasi. Biarkan indeks dan RPC tambahan tetap ada sampai migrasi koreksi ditinjau. Jangan menjalankan reset database pada layanan aktif.

## Bukti pengujian

| Pengujian | Hasil |
|---|---|
| Flutter | Analyze bersih, 63 tes lulus dan integrasi demo Chrome lulus. Build web release terhubung berhasil. ZIP memiliki index.html, main.dart.js dan flutter_bootstrap.js tanpa .env atau .map. |
| PostgreSQL | Empat migrasi lulus di PGlite dengan skema Auth dan Storage tiruan. Pengujian mencakup rollback, kepemilikan, perubahan tujuan saat meninjau, dan impor draf berulang. Lint remote bersih hingga tingkat peringatan. |
| Edge Functions | Pemeriksaan tipe kelima fungsi dan 8 tes Deno lulus. Termasuk batas byte, respons model, kegagalan layanan 503 dan cache kesehatan. |
| Utilitas | 6 tes Node lulus untuk konfigurasi, penolakan target salah, penanganan respons API dan validasi impor. SMTP khusus belum diuji langsung. |
| Akun terisolasi pada proyek aktif | Tes dua pengguna, RLS, riwayat lamaran, dokumen privat, AI, penolakan, revisi, versi lama, persetujuan paralel, progres dan pembatasan berhasil. Tes awal simpan peluang mendapat 403. Waktu publikasi data uji kini berasal dari waktu akun di server dan keterlihatan diperiksa pada kedua identitas. Tidak ada perubahan RLS. |
| Klien Flutter terhubung | Tes layanan sempat gagal tanpa rincian saat build lain berjalan. Pengulangan terpisah lulus. Penyebab awal belum terbukti. |
| OTP | Kode delapan digit yang dibuat API admin diterima untuk pendaftaran dan pemulihan. Login dengan password baru berhasil. Pengiriman melalui SMTP eksternal belum diuji. |
| Pembersihan | Pemeriksaan akhir menemukan nol akun uji sb-audit, nol lowongan DEMO-AUDIT dan nol penghitung AI tanpa akun. |

Perintah reproduksi lokal berikut tidak membutuhkan kredensial SMTP. PGlite dijalankan dalam build agar tidak menambah dependensi aplikasi Flutter.

```powershell
flutter analyze
flutter test
node --test tool/catalog.test.mjs tool/release_auth.test.mjs
npm install --prefix build/pg-check --ignore-scripts --no-audit --no-fund @electric-sql/pglite@0.6.4
node supabase/tests/agent_transaction.mjs
npx --yes deno test --node-modules-dir=none --no-lock --allow-env supabase/tests/ai_test.ts supabase/tests/request_test.ts
supabase config validate
supabase db lint --remote --schema public --fail-on warning
```

Pengujian aktif yang sudah dilakukan menggunakan `supabase/tests/live.mjs` dengan opsi `--live`, kemudian `--live --flutter` dan `--live --otp`. Skrip memerlukan hak administrator, membuat akun sementara, memakai kuota layanan dan menghapus data uji. Jangan menjalankannya otomatis pada produksi. Hasil pengujian ini belum mengukur kapasitas penggunaan massal.

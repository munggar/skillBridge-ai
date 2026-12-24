# SkillBridge AI · Audit backend dan hasil perbaikan

25 Desember 2026 · Proyek Supabase `skillbridge-ai` · `ljiugudlxckokjokgsag`

## 1. Temuan dan status

**PASS** berarti pemeriksaan yang disebutkan berhasil. **FAIL** menandakan kegagalan yang diamati. **NOT TESTED** menandakan belum ada bukti untuk skenario tersebut. Hasil tes layanan dipisahkan dari pengujian layar. Tidak ada pengujian pada isi akun pengguna yang sudah ada.

| Sebelum | Temuan | Perbaikan dan bukti | Sesudah |
|---|---|---|---|
| FAIL | GET profil menghasilkan HTTP 403 dengan SQLSTATE 42501. Seluruh tabel publik tidak memiliki grant SELECT untuk authenticated. Policy RLS sendiri tidak memberikan hak tabel. | Migrasi memberi grant spesifik, RLS dipertahankan. Pengguna A membaca profil sendiri dan B tidak bisa memperbaruinya. | PASS |
| FAIL | service_role tidak memiliki INSERT pada ai_conversations. Chat mengembalikan 400 request_failed. | Grant dan pemeriksaan hasil query. Percakapan, konteks, panggilan alat dan respons akhir tersimpan. | PASS |
| FAIL | ai-health mengembalikan 502 saat mengecek metadata model. Pemeriksaan lama tidak menguji chat. Penyebab spesifik 502 lama tidak terekam. | Permintaan chat JSON ke Groq berhasil untuk qwen/qwen3.8-27b. Model dan Secrets tidak diubah. | PASS |
| FAIL | Profil dan tujuan ditunggu bersama. Satu exception mengosongkan dasbor. | Pemuatan independen dan coba ulang. Tes menyuntikkan kegagalan izin pada tujuan sambil memastikan profil tetap terlihat. | PASS |
| FAIL | Konfigurasi lokal memakai port 5000 dan masukan verifikasi dibatasi enam digit. Remote memakai localhost port 3000 dan OTP delapan digit. | Konfigurasi lokal sesuai server, kotak verifikasi terhubung mendukung kode delapan digit. CLI config validate berhasil. | PASS |
| FAIL | Status lamaran, riwayat dan persetujuan ditulis dalam beberapa permintaan. Status submitted bisa dicatat tanpa bukti. | RPC transaksional membatasi transisi dan memerlukan CV privat serta bukti untuk status eksternal. Uji paralel hanya membuat satu roadmap. | PASS |
| FAIL | Beberapa rute terhubung masih menuju data Nadia, misi lokal dan halaman aktivitas statis. | Rute profil, aktivitas, bukti, persetujuan dan roadmap diarahkan ke layanan terhubung. Mode demo tetap tersedia jika build tidak diberi konfigurasi. | PASS untuk pemetaan kode dan tes terpilih |
| FAIL | Uji awal Realtime tidak menerima perubahan dalam 25 detik. | Subscription memakai filter pemilik, sinkronisasi awal dan saat tersambung, serta pemeriksaan cadangan setiap 45 detik. Uji Flutter menunggu status subscribed dan menerima perubahan sebelum batas 30 detik. | PASS |
| PASS | Tidak ditemukan profil yatim, trigger auth_user_profile dan FK profiles.id sudah ada. Tabel opportunities kosong. | Tidak membuat trigger profil kedua, tidak menerbitkan data dummy untuk pengguna. | PASS |

## 2. Pemetaan aktual

Schema diperiksa melalui Supabase CLI pada proyek terhubung. Terdapat 19 tabel publik dengan RLS, 29 policy termasuk Storage, dan 18 tabel yang dapat dibaca authenticated sesuai policy. Tabel penghitung batas AI tetap privat.

| Halaman atau proses | Tabel atau bucket | Layanan atau endpoint | Status |
|---|---|---|---|
| Daftar, sesi, pemulihan | auth.users, profiles | AuthService, trigger auth_user_profile | PASS melalui tautan uji yang dibuat admin, login, refresh, pemulihan dan logout |
| Profil | profiles | ProfileService.getMine dan updateMine | PASS |
| Tujuan karier | career_goals | CareerGoalService.list dan set_active_goal | PASS |
| Input keterampilan | user_skills | SkillsService.mine dan save | PASS |
| Katalog | skills_catalog | SkillsService.catalog | NOT TESTED untuk pengisian katalog |
| CV dan sertifikat | private-documents | StorageService, Storage API | PASS untuk upload PDF, isolasi dan penghapusan berkas uji |
| Avatar publik | avatars | StorageService.uploadAvatar | NOT TESTED |
| Analisis dan gap | skill_assessments, skill_assessment_items | skill-analysis, store_analysis, history | PASS untuk JSON Groq dan nested select |
| Roadmap dan progres | roadmaps, roadmap_milestones | career-agent, agent-action, RoadmapService | PASS |
| Lowongan dan favorit | opportunities, saved_opportunities | SupabaseOpportunityRepository, OpportunityService | PASS untuk fixture DEMO terisolasi |
| Draf dan pelacakan | applications, application_events | SupabaseApplicationRepository, application-status, record_application | PASS |
| Kiko | ai_conversations, ai_messages | CareerAgentService, career-agent | PASS |
| Persetujuan | ai_action_requests, audit_logs | agent-action, decide_action | PASS |
| Kesehatan dan konsumsi | ai_usage, ai_rate_buckets | ai-health, consume_ai_rate_limit | PASS |
| Aktivitas | notifications | NotificationService.list, watch dan markRead | PASS |

## 3. Perubahan database dan Edge Functions

**PASS** pada pemeriksaan skema remote dan lima fungsi versi 2 berstatus ACTIVE dengan verifikasi JWT tetap aktif. Tidak ada reset, penghapusan tabel, penggantian model atau rotasi secret. Migrasi awal tetap utuh.

- `supabase/migrations/20261225000100_access_workflows.sql` menambahkan grant, batas kolom, pembatasan publikasi, policy draf, trigger notifikasi dan fungsi transaksi. Penggantian tujuan aktif memakai advisory lock per akun. Operasi lain mengunci baris yang bersangkutan. Hanya service_role yang bisa mengeksekusi RPC internal. Authenticated bisa memanggil set_active_goal untuk diri sendiri.
- `supabase/config.toml` menyelaraskan port lokal dan panjang OTP. Tidak ada config push ke remote.
- `supabase/functions/_shared/http.ts`, `errors.ts` dan `ai.ts` memvalidasi pengguna, membatasi permintaan, memeriksa jawaban serta mengklasifikasikan kegagalan. Log berisi nama fungsi, ID permintaan, ID internal pengguna, hasil, alat, status, penyedia dan durasi. Payload, isi dokumen, kata sandi, kunci dan token tidak ditulis oleh logger.
- `supabase/functions/ai-health/index.ts` meminta JSON sederhana dari chat. `skill-analysis/index.ts` membaca tujuan aktif dan bukti yang tersimpan. Hanya ringkasan yang dikirim ke model. File sertifikat tidak dianalisis sebagai gambar atau PDF.
- `supabase/functions/career-agent/index.ts` mengambil konteks pengguna, potongan riwayat, asesmen serta roadmap. Maksimal lima putaran. Alat baca memakai konteks pengguna. Usulan perubahan tersimpan sebelum persetujuan. Hasil alat kembali ke model untuk respons akhir. Kegagalan tidak diganti dengan jawaban contoh.
- `supabase/functions/agent-action/index.ts` memerlukan versi updated_at. Status pending_approval atau edited menjadi approved sebelum eksekusi. Keputusan reject, expired, failed dan executed disimpan. Permintaan approve yang diulang mengembalikan hasil sebelumnya. Persetujuan versi lama ditolak, termasuk setelah edit.
- `supabase/functions/application-status/index.ts` mencatat ready_to_submit sebagai draf yang sudah disetujui. Pengguna mencatat submitted dan perkembangan berikutnya dengan referensi bukti. Referensi ini pernyataan pengguna, tanpa verifikasi otomatis dari perusahaan. Aplikasi tidak mengirim lamaran.

## 4. Flutter dan alur

**PASS** untuk analisis statis, tes otomatis dan putaran layanan dengan akun sementara. **NOT TESTED** untuk seluruh kombinasi interaksi layar produksi.

- `lib/main.dart`, `lib/profile_setup_screen.dart`, `lib/skillbridge_flow_screens.dart` dan `lib/skillbridge_route_names.dart` menangani sesi, pemulihan, logout, autentikasi, tujuan, navigasi dan formulir. Profil disimpan sebelum pilihan tujuan. Tujuan aktif dilanjutkan ke input bukti, analisis, gap dan roadmap.
- `lib/features/backend/` mencakup backend_config.dart, backend_services.dart, connected_backend_screens.dart dan supabase_workflow_repositories.dart. Ada pencegahan fallback saat REQUIRE_BACKEND aktif, pembacaan ulang profil, status parsial, penyimpanan bukti dan riwayat. Pencarian mengambil halaman per 100 baris, lalu mengurutkan hasil dari kecocokan nama keterampilan serta judul tujuan. Persamaan nama ini sederhana dan tidak menghitung sinonim.
- `lib/features/agent/presentation/demo_service_screens.dart` memisahkan Kiko lokal dan terhubung. Status awal memeriksa koneksi. Layar memulihkan percakapan paling baru dan daftar tindakan tertunda milik akun. Percakapan lama disimpan, tetapi belum ada pemilih semua percakapan.
- `lib/features/applications/domain/application.dart`, `lib/features/applications/presentation/application_workflow_screens.dart` dan `lib/features/opportunities/presentation/opportunity_workflow_screens.dart` menangani CV, surat, lampiran, draf, review, persetujuan, bukti status, alasan kecocokan, filter dan favorit.
- Pembaruan desain inkremental menyentuh `lib/initial_evidence_review_screen.dart`, `lib/features/shared/` (orbit_navigation, orbit_session, product_workflow_store, workflow_widgets), `lib/features/orbit_screens.dart`, `lib/features/missions/presentation/mission_workflow_screens.dart`, `assets/orbit/` dan `pubspec.yaml`. Lihat [pemetaan desain](FIGMA_FLUTTER_MAP.md). Fitur prototipe seperti pangkat robot, berbagi portofolio dan simulasi misi tidak ditampilkan sebagai hasil produksi.

## 5. Pengujian

| Status | Bukti dan batas pengujian |
|---|---|
| PASS | `flutter analyze` tanpa temuan dan `flutter test` dengan 48 tes. `test/connected_workflow_test.dart` mencakup kegagalan parsial, retry dan ukuran 320×568, 768×1024, 1440×900, riwayat chat saat provider gagal, serta pemetaan error. |
| PASS | `integration_test/app_flow_test.dart` melalui ChromeDriver untuk orientasi demo, Kiko, profil, aktivitas, notifikasi, riwayat bukti. |
| PASS | `flutter build web --release --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true` berhasil. Build memerlukan URL dan publishable key. |
| PASS | `supabase db lint --remote --schema public --fail-on error` tanpa kesalahan. Pemeriksaan RLS dan CRUD lewat Data API dengan dua identitas sementara. FK nested berhasil dibaca. |
| PASS | `deno check` pada lima fungsi dan lima tes di `supabase/tests/ai_test.ts` untuk provider 401, 429, 503, model tidak ditemukan dan payload tidak valid. Kegagalan provider di tes ini disimulasikan. |
| PASS | `supabase/tests/live.mjs --live` menguji Auth dengan tautan admin, recovery, isolasi, CRUD, file PDF, chat dengan get_user_skills, analisis, pembuatan roadmap, edit, reject, persetujuan paralel, aksi kedaluwarsa, gagal dan terlarang, riwayat, progres serta notifikasi. Batas per akun terbukti lewat opsi --rate dengan 15 izin dan HTTP 429 setelahnya. |
| PASS | `supabase/tests/flutter_live_test.dart` lewat opsi --flutter memakai klien Dart asli, pemulihan sesi dalam proses, upsert, query bersarang, Realtime, chat, analisis, roadmap dan penyimpanan progres. |
| NOT TESTED | Pengiriman email SMTP nyata, penerimaan di kotak masuk, callback domain hosting, pembukaan tautan lintas perangkat, pemulihan sesi setelah browser ditutup, klik manual seluruh alur produksi, serta perangkat Android fisik. |
| NOT TESTED | Suite pgTAP lokal `supabase/tests/database/rls.test.sql` memerlukan lingkungan Supabase lokal dengan Docker. Pengujian isolasi live dilakukan terpisah. |
| NOT TESTED | Impor massal lowongan pihak ketiga, pengiriman lamaran ke perusahaan, OCR sertifikat, pemberian pangkat resmi, pembuatan PDF dan publikasi portofolio. Tidak tersedia integrasi produksi untuk operasi ini. |
| NOT TESTED | Kesesuaian visual setiap frame Figma terbaru karena koneksi meminta autentikasi ulang. Golden Flutter adalah acuan regresi internal. |

**PASS** pada verifikasi akhir pembersihan. Jumlah akun dan profil kembali ke angka awal. Tidak tersisa akun uji, lowongan uji, file PDF uji atau penghitung yatim. Satu pengulangan tes layanan Flutter menghasilkan HTTP 429. Pengulangan berikutnya lulus tanpa perubahan model atau konfigurasi. Log lama tidak cukup untuk membedakan pembatasan penyedia dan layanan pada kejadian tersebut.

**PASS** untuk peluncuran Chrome pada http://localhost:3000. Server lokal mengembalikan HTTP 200 dan log Flutter mengonfirmasi inisialisasi Supabase selesai. Bundle rilis berisi alamat proyek yang benar. Pemeriksaan pola tidak menemukan kunci sb_secret atau Groq di main.dart.js.

## 6. Menjalankan ulang

Gunakan PowerShell di direktori proyek. Isi .env hanya dengan SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY. File ini diabaikan Git. Jangan menaruh AI_API_KEY atau service_role di file tersebut.

```powershell
flutter run -d chrome --web-port=3000 --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true
flutter analyze
flutter test
flutter build web --release --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true
npx --yes deno test --node-modules-dir=none --no-lock --allow-env supabase/tests/ai_test.ts
supabase db lint --remote --schema public --fail-on error
```

Untuk ChromeDriver yang sudah aktif di port 4458 gunakan `flutter drive -d chrome --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart --driver-port=4458`.

Tes live berikut **membuat data sementara dan memakai kuota**. Jalankan hanya dengan otorisasi admin proyek tersebut. Skrip memeriksa URL tujuan, mengambil kredensial administratif melalui CLI di proses Node, lalu menggunakan akun sementara. Klien Flutter tidak menerima kunci admin. Pembersihan dalam blok finally dibatasi pada file, pengguna dan lowongan pengujian yang dibuat saat itu. Baris audit anonim dapat dipertahankan oleh foreign key ON DELETE SET NULL.

```powershell
node --env-file=.env supabase/tests/live.mjs --live
node --env-file=.env supabase/tests/live.mjs --live --flutter
node --env-file=.env supabase/tests/live.mjs --live --rate
```

## 7. Pengelolaan lowongan dan konfigurasi lanjutan

**PASS** untuk pengujian publikasi terisolasi dan pembatasan data. **NOT TESTED** untuk sumber eksternal. Gunakan akun admin tepercaya atau Table Editor untuk mengimpor data yang sudah diverifikasi sebagai draft. Isi title, company, description, employment_type, location, source_name, source_url, source_reference, requirements dalam bentuk array objek dengan name, published_at dan expires_at jika tersedia. Periksa sumber, tanggal dan syarat sebelum memilih published. Untuk menutup, gunakan closed. Admin dikelola melalui app_metadata di server. Data uji lokal berlabel DEMO tersedia di `supabase/tests/demo_opportunity.sql` dan tidak dimasukkan dalam migrasi.

Konfigurasi remote saat audit memakai `http://localhost:3000`. Tambahkan origin hosting yang benar ke daftar redirect setelah domain tersedia. Hindari menyalin semua konfigurasi lokal ke produksi. Periksa kuota dan pembatasan Groq di akun penyedia jika chat mengembalikan 429. Respons 429 juga bisa berasal dari batas per pengguna SkillBridge. Jangan otomatis mengulang tindakan kritis setelah timeout. Muat ulang status usulan terlebih dahulu.


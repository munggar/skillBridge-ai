# Comprehensive Product Audit — SkillBridge AI

**Tanggal:** 25 Desember 2026  
**Repository:** [munggar/skillBridge-ai](https://github.com/munggar/skillBridge-ai)  
**Baseline:** `main` pada commit `93fe56232a7e289959a01d296d1fd692d8d1fd97`  
**Working branch:** `codex/careful-product-audit-20261225`

## Ringkasan

Audit mencocokkan dokumentasi proyek dengan implementasi Flutter, Supabase, PostgreSQL, dan lima Edge Functions pada baseline di atas. Perbaikan source code pada branch ini berfokus pada konsistensi gutter halaman dan sistem spacing bersama.

Tidak ada perubahan terhadap warna, tipografi, rute bisnis, schema, migration, RLS, Edge Function, kredensial, atau data Supabase.

**Batas verifikasi:** inspeksi source dilakukan melalui GitHub. Checkout lokal dan toolchain Flutter/Deno tidak tersedia dalam sesi audit ini. Karena itu, `flutter analyze`, `flutter test`, Deno tests, build web, serta inspeksi visual runtime belum dijalankan ulang. Tes token spacing sudah ditambahkan tetapi belum dieksekusi.

## 1. UI/UX — margin, padding, dan gap

### Temuan
- Sebagian besar halaman memakai gutter 24 px, sementara Profile Setup sudah memakai 16 px pada lebar di bawah 360 logical pixels.
- Pola responsive tersebut belum diterapkan konsisten ke Sign Up, Initial Evidence Review, layar berbasis `_Screen`, `WorkflowScaffold`, Orbit Header, dan footer aksi.
- Spacing pada beberapa komponen bersama masih berupa angka literal sehingga perubahan global membutuhkan edit di beberapa tempat.

### Perbaikan source code
- Menambahkan `lib/features/shared/design_tokens.dart` dengan skala 4, 8, 12, 16, 20, 24, 32, dan 40 px.
- Menyatukan aturan gutter halaman: **16 px pada lebar di bawah 360 px; 24 px mulai 360 px**. Ini mempertahankan breakpoint Profile Setup yang sudah ada.
- Menggunakan helper gutter di `WorkflowScaffold`, `WorkflowBottomAction`, `_Screen`, Splash, Onboarding, Sign Up, Profile Setup, Initial Evidence Review, Orbit Header, dialog pangkat, dan navigasi.
- Memindahkan beberapa nilai komponen bersama ke token semantik: card inset, field label gap, navigation inset, dan status inset.
- Menambahkan `test/design_tokens_test.dart` untuk menguji skala dan breakpoint.

### Dampak yang diharapkan
- Pada lebar 320–359 px, konten mendapatkan ruang horizontal 16 px secara konsisten di alur utama.
- Pada lebar 360 px ke atas, gutter tetap 24 px sehingga ukuran 390 px dan layout tablet/desktop tidak berubah akibat breakpoint baru.
- Perubahan ini tidak mengubah proses bisnis, API, atau data.

**Status:** FIXED pada source code; NEEDS MANUAL VERIFICATION melalui widget/golden tests dan screenshot runtime.

## 2. Frontend flow dan navigasi

Inspeksi mencakup:
- `lib/main.dart`: pemilihan store demo/terhubung, inisialisasi backend, listener sign-out, dan pemulihan password.
- `lib/skillbridge_flow_screens.dart`: route guard, route mapping, onboarding, home, career goal, skill analysis, dan navigasi.
- `lib/features/shared/orbit_navigation.dart`: lima tab utama dan perilaku push/replace.
- `lib/features/backend/connected_backend_screens.dart`: dashboard terhubung, input bukti, upload dokumen, profil, dan privacy toggle.
- `lib/features/agent/presentation/demo_service_screens.dart`: pemulihan percakapan, conversation ID, retry, dan approval Kiko.
- Workflow peluang, lamaran, dan roadmap.

| Area | Status inspeksi statis | Catatan |
|---|---|---|
| Route guard | PASS | Protected routes mengarahkan pengguna tanpa sesi ke Login ketika AuthService aktif. |
| Navigasi utama | PASS | Lima tab tetap Beranda, Roadmap, Tanya Kiko, Peluang, dan Profil. |
| Pemulihan sesi | PASS | Listener signed-out dan password recovery tersedia; runtime lintas perangkat belum diuji ulang. |
| Kiko conversation | PASS | Conversation ID dipakai kembali; restore mengelompokkan pesan pada conversation terbaru. |
| Human approval | PASS | UI memisahkan usulan, edit, approve, dan reject. Status akhir berasal dari backend. |
| Route detail misi saat authenticated | NEEDS FOLLOW-UP | Route `missionDetail` saat AuthService aktif saat ini mengembalikan RoadmapScreen dan mengabaikan `missionId`. Layar roadmap terhubung saat ini mengubah progres milestone langsung, tetapi belum menawarkan detail misi terhubung. |
| Keseluruhan user journey | NEEDS MANUAL VERIFICATION | Belum ada browser runtime atau screenshot baru dari sesi ini. |

## 3. Backend dan pemrosesan data

### Authentication dan Edge Functions
- `AuthService` menggunakan Supabase Auth untuk sign-up, password sign-in, OTP signup, recovery OTP, update password, resend, dan sign-out.
- Validasi OTP di klien menggunakan 8 digit.
- `supabase/config.toml` mencantumkan `verify_jwt = true` untuk `ai-health`, `career-agent`, `agent-action`, `skill-analysis`, dan `application-status`.
- `supabase/functions/_shared/http.ts` memverifikasi Bearer token melalui `auth.getUser`, membangun client ter-scope pengguna, membatasi body request, dan mengembalikan request ID tanpa menampilkan exception mentah.
- `limits.ts` membatasi request hingga 32.000 byte dan memvalidasi proposal aksi.
- `ai.ts` menjaga Groq API key di environment server, membatasi request provider dengan timeout 25 detik, dan memetakan kegagalan provider ke error code.

### Database, RLS, dan integritas
- Migration mendokumentasikan tabel profil, tujuan, keterampilan, analisis, roadmap, peluang, lamaran, percakapan, aksi AI, notifikasi, usage, dan audit.
- Policy peluang pada migration `20261225000100_access_workflows.sql` membatasi pembacaan pengguna pada status published, waktu publikasi yang sudah tiba, dan peluang yang belum kedaluwarsa. Query Flutter/Kiko memakai client ter-scope pengguna sehingga tetap tunduk pada RLS.
- Bucket `private-documents` bersifat privat, dibatasi 20 MB dan MIME yang diizinkan. Path upload memakai prefix user ID.
- `record_application` mengunci baris milik pengguna, memvalidasi transisi status, dan mewajibkan surat serta CV privat saat status menjadi `ready_to_submit`. Perubahan status setelah pengiriman memerlukan referensi bukti.
- `decide_action` memeriksa pemilik, status, masa berlaku, versi `updated_at`, lalu mencatat keputusan dan hasil. Aksi tulis hanya diproses setelah keputusan pengguna.
- `NotificationService.watch` memakai filter `user_id`, reload setelah subscribe, rekonsiliasi berkala, dan menghapus channel saat stream dibatalkan.
- `ai-health` memanggil shared handler dengan flag AI aktif. Jalur ini juga mengonsumsi slot `consume_ai_rate_limit`, sehingga pemeriksaan kesehatan dari layar Kiko berpotensi memakai slot yang sama dengan permintaan chat/analisis. Ini perlu diputuskan: apakah probe memang dibebankan ke kuota pengguna atau perlu bucket health-check terpisah. Tidak diubah karena probe tetap mengirim permintaan ke penyedia AI dan dapat menimbulkan biaya.

### Keputusan terhadap backend
Tidak ada migration, RLS policy, SQL function, atau Edge Function yang diubah. Inspeksi statis menemukan kontrol-kontrol di atas sudah diterapkan pada jalur yang ditinjau. Mengubah backend tanpa kegagalan yang dapat direproduksi berisiko merusak integritas data.

**Status:** PASS untuk inspeksi source pada kontrol yang disebutkan; NOT TESTED untuk eksekusi aktual terhadap Supabase dan Groq pada sesi ini.

## 4. Error handling, loading, dan state

Source inspection menemukan:
- Error Auth, PostgREST, FunctionException, validasi, batas request, tujuan karier, dan status aksi dipetakan ke pesan pengguna.
- Sejumlah operasi mempunyai guard loading dan pemeriksaan `mounted`.
- Layar terhubung memakai snackbar untuk beberapa feedback operasi.
- Realtime notification mempunyai fallback reload berkala.

Injeksi gangguan jaringan, timeout, double submission, keyboard, dan notifikasi belum diuji ulang secara runtime.

**Status:** PASS untuk inspeksi statis; NEEDS MANUAL VERIFICATION.

## 5. Security dan public release

Tidak ada konfigurasi atau data Supabase remote yang diubah.

Dokumen `docs/PUBLIC_RELEASE.md` pada baseline masih mencatat penghambat peluncuran publik:
- Site URL dan redirect harus berpindah dari localhost ke origin HTTPS produksi.
- SMTP khusus belum dikonfigurasi dan email ke inbox publik belum diverifikasi.
- Panjang password server yang diaudit masih lebih rendah daripada minimum 8 karakter pada klien.
- Katalog peluang aktif dan terverifikasi masih kosong.
- Android release masih menggunakan debug signing dan application ID contoh; perangkat fisik dan distribusi iOS belum diverifikasi.

Temuan tersebut merupakan pekerjaan konfigurasi rilis dan operasional, bukan perubahan yang aman untuk diterapkan tanpa domain, SMTP, signing key, dan persetujuan operator.

## 6. File yang berubah

| File | Perubahan |
|---|---|
| `lib/features/shared/design_tokens.dart` | Token spacing dan helper gutter responsif. |
| `lib/features/shared/workflow_widgets.dart` | Gutter scaffold/footer dan token untuk card, field, status. |
| `lib/features/shared/orbit_navigation.dart` | Gutter header, gap navigasi, dan inset dialog. |
| `lib/skillbridge_flow_screens.dart` | Gutter responsif untuk screen utama dan onboarding; menghilangkan padding horizontal ganda pada CTA Splash. |
| `lib/profile_setup_screen.dart` | Header dan konten memakai helper yang sama. |
| `lib/sign_up_screen.dart` | Header dan form memakai gutter responsif. |
| `lib/initial_evidence_review_screen.dart` | Gutter konten responsif. |
| `test/design_tokens_test.dart` | Tes skala spacing dan breakpoint. |
| `.github/workflows/branch-validation.yml` | Workflow Flutter analyzer, tes, Web release build dengan public dummy config, dan Node utility tests. Workflow file sudah terdaftar aktif, tetapi belum ada run yang teramati pada commit branch ini. |
| `docs/COMPREHENSIVE_PRODUCT_AUDIT.md` | Laporan audit dan batas verifikasi. |

## 7. Hasil pengujian

| Pemeriksaan | Status |
|---|---|
| Inspeksi source code | PASS untuk temuan yang dilaporkan. |
| Source contract check | PASS: 13/13 pemeriksaan statis atas file branch (token skala, breakpoint, pemakaian helper, layout footer/header, dan import halaman). Ini bukan Flutter runtime test. |
| Tes token spacing | ADDED, NOT RUN. Toolchain Flutter/Dart tidak tersedia pada runner percakapan. |
| `flutter analyze` | BLOCKED: Flutter/Dart tidak terpasang; terminal juga tidak dapat mengunduh SDK dari GitHub. |
| `flutter test` | BLOCKED: Flutter/Dart tidak terpasang. Unit test spacing dan suite lengkap belum dieksekusi. |
| Deno/type checks dan SQL tests | BLOCKED: Deno, Supabase CLI, PostgreSQL client, dan container runtime tidak tersedia. |
| Flutter Web release build | BLOCKED: Flutter tidak terpasang. Workflow CI ditambahkan di branch, tetapi GitHub tidak mengembalikan workflow run untuk commit ini. |
| Node utility tests | NOT RUN: source repository tidak dapat di-checkout pada terminal karena DNS ke GitHub tidak tersedia. |
| Golden screenshot dan ukuran layar 320–1920 px | NEEDS MANUAL VERIFICATION; belum tersedia Flutter/browser runtime. |
| Live Supabase/Groq integration | NOT RUN: tidak ada `SUPABASE_URL`, publishable key, service-role access, atau Supabase CLI/PowerShell dalam lingkungan ini. Harness live membuat akun/fixture uji dan menghapusnya, jadi perlu dijalankan secara sengaja pada project staging terisolasi, bukan diasumsikan aman pada data produksi. |

Pada sesi eksekusi 25 Desember 2026, environment diperiksa langsung: `flutter`, `dart`, `deno`, `supabase`, `psql`, `docker`, dan `podman` tidak ditemukan; environment variable bernama `SUPABASE_*` juga tidak tersedia. `git clone` dari GitHub gagal karena DNS/network tidak dapat menjangkau host. GitHub Actions melaporkan workflow file branch berstatus active, tetapi `fetch_commit_workflow_runs` untuk commit branch mengembalikan daftar kosong. Karena itu tidak ada hasil CI yang dapat diklaim.

Ke-13 pemeriksaan source contract yang dapat dijalankan terhadap file di GitHub lulus. Pemeriksaan tersebut hanya memastikan token, breakpoint, referensi helper, dan struktur source; tidak membuktikan kode Dart dapat dikompilasi atau widget tampil benar.

Dokumentasi audit sebelumnya mencatat hasil pengujian pada baseline terdahulu. Hasil tersebut tidak dianggap sebagai pengujian ulang terhadap commit branch ini.

## 8. Perintah verifikasi lokal

Jalankan dari checkout branch ini:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build web --release --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true
```

Ambil screenshot pada lebar 320, 360, 390, 430, 768, 1024, 1440, dan 1920 px. Periksa header, form, footer, bottom navigation, dialog, dan Kiko composer. Perbarui golden hanya setelah hasil visual diperiksa.

Tidak ada perubahan produksi Supabase yang diterapkan oleh audit ini.

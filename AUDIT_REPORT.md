# SkillBridge AI — audit awal navigasi & tipografi

Tanggal audit: 16 Desember 2026  
Flutter project: `skillbridge_flutter`  
Figma: `SkillBridge AI - UI Design System & Prototype`, Page 1

Audit ini merekam keadaan sebelum perbaikan. Figma prototype dibaca melalui figmcp; file desain tidak diubah.

## Cakupan kode yang ada

- Layar Flutter yang diimplementasikan: **1**, `ProfileSetupScreen`.
- Definisi router/rute bernama: **0**. `MaterialApp.home` langsung menampilkan Profile Setup.
- Bottom navigation: **tidak ada** pada kode layar. Yang ada hanya home-indicator dekoratif, sesuai frame Profile Setup.
- Tab: **tidak ada**.
- Tombol kembali: `Navigator.pop` hanya jika `canPop`; pada root tidak ada aksi.
- CTA utama: validasi lokal lalu menampilkan snackbar; tidak berpindah layar.
- Tinjau bukti awal: membuka bottom sheet berisi ringkasan yang sama; tidak membuka halaman bukti.
- Kontrol lain: empat `TextField`, menu pilihan lokal lewat bottom sheet, dua grup `InkWell` pilihan segmen, pilihan bidang karier, tombol tinjau, tombol lanjut, dan gesture tap untuk menutup keyboard.
- Dialog: tidak ada. Modal: dua bottom sheet lokal untuk ringkasan bukti dan menu pilihan.
- External URL: tidak ada pada Flutter yang sekarang.

## Perilaku layar Profile Setup

| Sumber | Elemen | Tujuan/tindakan Figma | Perilaku Flutter sebelum perbaikan | Status audit |
|---|---|---|---|---|
| Profile Setup `3:115` | Kembali `3:328` | Navigasi ke Sign up `3:103` | `pop()` bila ada halaman sebelumnya; tidak melakukan apa-apa di root | Salah/tidak lengkap |
| Profile Setup `3:115` | Tinjau bukti awal `184:16` | Navigasi ke Initial Evidence Review `184:18` | Membuka bottom sheet ringkasan | Salah |
| Profile Setup `3:115` | Lanjut ke bukti awal `3:333` | Navigasi ke Initial Evidence Review `184:18` | Validasi lalu snackbar; tidak navigasi | Salah |
| Profile Setup `3:115` | Mahasiswa / Lulusan baru | Mengubah variable Figma `Profile/Segment` | Memperbarui `_audience` | Sebagian sesuai |
| Profile Setup `3:115` | Alih karier / Profesional | Mengubah variable `Profile/Segment` yang sama | Memperbarui `_careerStage` terpisah | Salah: state dapat bertentangan |
| Profile Setup `3:115` | Enam bidang karier | Mengubah pilihan, warna, daftar skill, dan visibilitas input manual | Mengubah domain; rekomendasi untuk beberapa domain berasal dari daftar lokal berbeda | Sebagian sesuai; mapping perlu dicocokkan |
| Profile Setup `3:115` | Isian nama/institusi/program/status | Input lokal | Input lokal; menu pilihan juga lokal | Berfungsi lokal, belum menyimpan atau mengirim data |

## Alur prototype yang berhasil dibaca

Prototype Figma memiliki 391 interaksi pada Page 1. Beberapa jalur onboarding yang relevan:

| Sumber | Kontrol | Tujuan Figma |
|---|---|---|
| Splash `3:91` | Mulai perjalanan | Onboarding `3:97` |
| Onboarding `3:97` | Buat akun | Sign up `3:103` |
| Sign up `3:103` | Daftar & lanjut | Email Verification `138:37` |
| Login `3:109` | Masuk ke demo | Profile Setup `3:115` |
| Profile Setup `3:115` | Lanjut / Tinjau bukti awal | Initial Evidence Review `184:18` |
| Initial Evidence Review `184:18` | Simpan bukti dan lanjut | Career Goal Selection `3:121` |
| Career Goal Selection `3:121` | Pilih Frontend Engineer | Skill Analysis `3:128` |

Navigasi utama prototype mengarah ke Beranda `3:2`, Roadmap `3:140`, Peluang `3:171`, Aktivitas `3:214`, dan Profil & Privacy `3:220`. **Kelima tujuan ini belum berupa layar atau tab Flutter di project saat audit.** Perilaku tersebut tidak bisa dinyatakan telah diperbaiki tanpa implementasi layar tujuan.

## Tipografi sebelum perbaikan

- Font lokal sudah tersedia: Alegreya Sans Medium/Bold dan Fanwood Text Regular; font family terdaftar di `pubspec.yaml`.
- `ThemeData` memakai Fanwood Text sebagai default. `_ui` memakai Alegreya Sans dan `_body` Fanwood Text.
- Ukuran UI dibuat langsung dari angka Figma tanpa faktor responsif, MediaQuery text scale override, `FittedBox`, `AutoSizeText`, atau `Transform.scale`.
- Hirarki yang ada: hero 39 px; banyak label/teks kartu 12 px; isi 13 px; input 14 px; CTA 14 px; sheet 16 px.
- Flutter tidak menonaktifkan text scaling OS. Namun isi 12–14 px yang dipakai luas berada di bawah baseline keterbacaan task ini.
- Terdapat fixed-height `Stack`/kartu; pembesaran teks dapat memotong konten jika tinggi wadah tidak ikut diubah.

## Rencana koreksi

1. Terapkan kembali tujuan prototype untuk aksi Profile Setup dengan navigasi yang tidak menggandakan halaman.
2. Satukan pilihan segmen sesuai variable Figma.
3. Naikkan ukuran teks per peran, menjaga hero 39 px, mempertahankan text scaling OS, dan membiarkan konten/form menggulir.
4. Tambahkan tes untuk aksi, state pilihan, text scale, ukuran layar, dan overflow.
5. Catat tujuan prototype yang belum punya layar Flutter sebagai pekerjaan lanjutan, bukan mengarahkannya ke tujuan tebakan.

## Hasil perbaikan dan verifikasi

Bagian atas mencatat baseline sebelum perubahan. Hasil berikut adalah keadaan sesudah perbaikan.

### Navigasi dan kontrol

- Ditambahkan `SignUpScreen` dan `InitialEvidenceReviewScreen` berdasarkan frame Figma yang menjadi tujuan langsung dari kontrol Profile Setup.
- CTA utama dan CTA bukti awal kini membuka `Initial Evidence Review`; tombol kembali Profile Setup membuka `Sign up`.
- Tombol kembali di Review kembali ke Profile Setup. Aksi berikutnya memperbarui state dua contoh bukti sebagai “belum diverifikasi”, lalu menunjukkan node Career Goal Selection yang belum tersedia.
- Tab Review menampilkan ikon SVG asli dari ekspor Figma dan target node yang benar. Karena lima destination screen tidak ada dalam proyek, tap memberi pesan jelas dan tidak mengklaim sudah berpindah.
- State `Mahasiswa`, `Lulusan baru`, `Alih karier`, dan `Profesional` sekarang tunggal, sesuai variable `Profile/Segment`.
- Skill suggestions telah dicocokkan kembali dengan isi variable prototype. Pilihan institusi/program contoh yang dibuat Flutter tanpa interaksi Figma telah dihapus; semuanya kini dapat diketik. Tidak ada penyimpanan backend.
- Detail per tombol dan status yang belum terselesaikan: [`NAVIGATION_AUDIT.md`](NAVIGATION_AUDIT.md).

### Tipografi dan responsive layout

| Peran teks | Sebelum | Sesudah |
|---|---:|---:|
| Hero Profile Setup | 39 px | 39 px |
| Intro/body utama | 13 px | 16 px |
| Input | 14 px | 16 px |
| Label form/kontrol | 12 px | 16 px (choice labels 14 px) |
| CTA | 14 px | 16 px |
| Keterangan sekunder | 12–13 px | 14 px |

Font Alegreya Sans dan Fanwood Text tetap memakai berkas lokal. Scaling OS tidak dibatasi. Fixed-position text stacks pada form diganti dengan kolom konten yang dapat membungkus dan menggulir, sehingga ruang bertambah saat teks besar. `ThemeData` kini memberi ukuran default body 16 px dan label 14–16 px. Screenshot menunjukkan sebagian konten Profile Setup berada di bawah fold pada 390×844; pengguna menggulir form seperti dimaksudkan layar yang panjang.

### Screenshot dan perbandingan desain

Screenshot hasil Flutter Test dengan font lokal tersedia pada `screenshots/profile_setup_390.png`, `screenshots/sign_up_390.png`, dan `screenshots/initial_evidence_review_390.png`. Profile Setup dibandingkan secara visual dengan ekspor frame Figma 390×844. Hero, palet, bentuk kartu, tombol bawah, status/header, konten, dan ikon utama dipertahankan. Perbedaan yang disengaja: isi dan label lebih besar dari ukuran asli Figma, kartu bertambah tinggi dan chip dapat membungkus; akibatnya lebih sedikit form terlihat tanpa scroll. Review dan Sign up dibangun dari spesifikasi/frame Figma untuk tujuan navigasi langsung, tetapi belum dilakukan perbandingan pixel-per-pixel otomatis.

Verifier `figmcp verify_code` dicoba untuk render/diff otomatis, tetapi test harness-nya membentuk path `.dart_tool/figmcp_check.json` tanpa drive separator/spasi Windows (`C:SMT 5...`) dan gagal sebelum merender. Karena itu tidak ada klaim pixel-perfect atau skor pixel-diff.

### Hasil tes

- `flutter pub get`: berhasil.
- `flutter analyze`: **No issues found**.
- `flutter test`: **semua 16 tes berhasil**, termasuk golden screenshot, CTA/back, shared segment, pemetaan semua domain, kelima tab, state bukti lokal, dan tombol Sign up yang menuju layar belum tersedia.
- `flutter build web --release`: berhasil pada build akhir.
- Viewport otomatis: 360×800, 390×844, dan 430×932 tanpa layout exception; text scaling 1.5 diuji pada 360×800.

### Batasan yang masih tersisa

- Splash sampai Profile Setup secara penuh belum menjadi jalur aplikasi Flutter karena Splash, Onboarding, Login, dan Email Verification belum ada. Dari layar yang diimplementasikan, navigasi yang dituju Figma langsung telah dikerjakan.
- Lima tab utama, Career Goal Selection, Login, Onboarding dari Sign up, dan Email Verification tetap belum memiliki destination screen. Lihat matriks navigasi untuk node ID dan statusnya.
- Tidak ada backend atau persistensi. Status bukti awal hanya disimpan di state halaman selama sesi widget.
- Verifikasi visual untuk frame baru dilakukan secara manual lewat ekspor Figma dan screenshot; pembandingan otomatis diblokir oleh path Windows pada verifier.

## Kelanjutan implementasi layar Figma · 16 Desember 2026

Tahap ini menuntaskan sembilan destination utama yang tercatat belum tersedia pada audit: Login, Email Verification, Career Goal Selection, Skill Analysis, Beranda, Roadmap, Peluang, Aktivitas, dan Profil & Privacy. Splash dan Onboarding ditambahkan sebagai layar pengantar agar jalur signup dapat dimulai dari entry point. Skill Gap Analysis ditambahkan sebagai layar pendukung yang memang menjadi tujuan tombol Skill Analysis sebelum Roadmap.

### Perilaku yang sekarang berjalan

- Router bernama menghubungkan Splash → Onboarding → Sign up / Login → Email Verification → Profile Setup → Initial Evidence Review → Career Goal → Skill Analysis → Skill Gap Analysis → Roadmap.
- Lima tab utama sekarang membuka destination masing-masing. Tombol kembali dan state aktif pada bottom navigation berfungsi.
- Filter `Semua`, `Magang`, dan `Penuh waktu` mengganti kategori; kategori penuh waktu menunjukkan empty state dan jalur kembali ke Magang.
- Career Goal memperbarui pilihan peran secara lokal; Skill Analysis membuka/menutup rincian bukti; Activity Center menyediakan riwayat, status menunggu izin, jeda, dan empty state; Profile & Privacy mengubah izin/jeda serta meminta konfirmasi sebelum reset contoh.
- Semua teks status menyebut data simulasi. Tidak ada login nyata, pengiriman lamaran, pemanggilan model AI, atau penyimpanan server.
- Routing dipisahkan dari nama route agar layar lama tidak membuat import melingkar.

### Batas perubahan layar yang telah lulus

`lib/profile_setup_screen.dart` tidak diubah pada tahap ini. `lib/initial_evidence_review_screen.dart` hanya mendapat perubahan import dan callback untuk meneruskan bukti serta membuka tab yang telah tersedia; susunan, konten, dan aset visualnya dipertahankan. Golden lama kedua layar tetap lulus.

### Verifikasi akhir tahap ini

- `flutter pub get`: berhasil.
- `flutter analyze`: **No issues found**.
- `flutter test`: **24 tes lulus**, mencakup golden lama dan baru, alur signup hingga dashboard, login demo, navigasi lima tab, filter, pemilihan peran, rincian bukti, state Activity Center, Profile & Privacy, viewport 360×800 dan 430×932, serta pembesaran teks 1.3× pada layar baru.
- `flutter build web --release`: berhasil.
- Screenshot Flutter 390×844 untuk sembilan layar utama dan tiga layar pendukung disimpan di folder `screenshots/`. Perbandingan visual dengan sembilan ekspor Figma juga tersedia sebagai `screenshots/figma_flutter_comparison.png`.
- Screenshot mengonfirmasi struktur dan palet Figma, tetapi masih ada perbedaan pada ukuran/pecahan baris teks, tinggi kartu, kepadatan konten, dan posisi vertikal beberapa blok. Tidak dinyatakan pixel-perfect.

## Phase 2 · alur produk lokal

Implementasi lanjutan menambahkan pencarian peluang, detail, Skill Match, persiapan lamaran, pusat persetujuan, pelacakan lamaran, dan detail misi. Data sampel diberi label lokal; kontrak repository/service disiapkan untuk integrasi nyata berikutnya. Tidak ada AI, pencarian eksternal, unggah dokumen, atau pengiriman lamaran yang disimulasikan sebagai layanan nyata.

### Alur yang dapat diuji

- Peluang → pencarian/filter (jenis, lokasi, kategori, tersimpan) → detail → kecocokan bukti → draf lokal → approval human-in-the-loop → status Ready to submit lokal → tracking.
- Misi → detail dan kriteria bukti → approve/edit/reject usulan secara terpisah → mulai misi hanya setelah approve → kirim catatan bukti → klaim selesai pengguna secara terpisah.
- Keputusan approve, edit, dan reject tersimpan pada approval repository lokal. Status employer lanjutan ditolak kecuali ada referensi bukti eksternal.
- Skill Match menyatakan bukti pendukung/sebagian/belum ada, menampilkan sumber artefak, dan tidak menghitung skor kompetensi terverifikasi atau peluang diterima.
- Agent service merupakan interface typed tanpa stub rekomendasi. Activity Center menunjukkan service belum terhubung; contoh audit hanya ilustratif.

### Batasan yang tersisa

- Forgot Password, notifikasi, dan riwayat bukti independen belum menjadi layar terpisah.
- Backend/database, autentikasi nyata, CareerBridge Agent, pencarian peluang live, unggah berkas, pengiriman lamaran, dan integrasi status employer memerlukan layanan serta kredensial nyata.
- 33 widget/unit/golden tests pass, termasuk flow approval aplikasi (edit, approve), penolakan misi, empty/invalid states, dan viewport 360×800, 390×844, 430×932.
- `flutter analyze`: **No issues found**.
- `flutter test`: **33 passed**.
- `flutter build web --release`: **berhasil** (`build/web`). Build memberi peringatan standar tree-shaking Material Icons dan dry-run wasm; hasil web release tetap berhasil.
- `flutter pub get`: berhasil; dependency kompatibel yang lebih baru tersedia tetapi tidak di-upgrade.
- Screenshot Phase 2 390×844 untuk Search, Opportunity Detail, Skill Match, Application Assistant, Application Approval, Tracking kosong/siap, Mission Detail, dan Mission Approval tersimpan di `screenshots/phase2/` dan menjadi golden test.
- Tidak ada klaim pixel-perfect; frame alur baru mengikuti token warna, font, komponen, dan aset navigasi yang ada, tetapi tidak seluruh layar memiliki padanan Figma langsung atau perbandingan piksel otomatis.

## Phase 3 · pelengkapan alur demo dan palet biru Figma

Rujukan terbaru tetap file Figma SkillBridge AI yang sama. Palet aplikasi kini mengikuti frame prototype biru: canvas `#F5F8FE`, ink `#102349`, primary `#164ABA`, muted `#405576`, soft `#E7F0FF`, dan line `#D1DEEF`. Aksen hijau/beige pada layar awal, navigasi, form, dan workflow diganti dengan token biru. Status bahaya/peringatan tetap memakai warna semantik masing-masing.

Layar notifikasi (`202:102`), riwayat bukti (`202:102`), pemulihan akun (`138:14`), dan percakapan CareerBridge (`741:1345`) kini dapat dibuka. Onboarding juga menampilkan jalur **Demo Nadia · tanpa daftar** seperti frame Figma. CareerBridge memakai mock service deterministik lokal dengan loading, error/retry, dan dialog Edit/Setujui/Tolak. Aksi usulan hanya berubah setelah keputusan pengguna. Auth demo memvalidasi login contoh, pendaftaran, dan kode verifikasi; tidak ada email yang dikirim.

Golden diperbarui untuk palet biru dan waktu fixture yang deterministik. Verifikasi akhir tahap ini: `flutter analyze` bersih, `flutter test` lulus 39 tes, integration test browser lulus lewat `flutter drive` dengan ChromeDriver, dan `flutter run -d chrome` berhasil. Runtime Chrome dibuka pada port 5150.

Batas yang tersisa: data mock tetap in-memory, font masih memakai font lokal project yang ada, dan belum dilakukan pixel diff otomatis untuk semua frame prototype. Interaksi lanjutan yang ditambahkan pada halaman eksplorasi/arsip Figma di luar prototype produk belum dipetakan menjadi layar aplikasi terpisah.

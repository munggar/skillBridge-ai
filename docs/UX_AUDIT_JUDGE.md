# SkillBridge AI · Audit UX dan simulasi juri

25 Desember 2026 · Flutter · Titik pemulihan Git `0a64fbd`

Audit ini memakai simulasi peran, pengujian otomatis dan inspeksi visual oleh pengembang. Nilai merupakan penilaian heuristik pascaperbaikan pada skala 1–10. Belum ada peserta uji atau juri independen. Akun, riwayat latihan dan lowongan bertanda DEMO hanya digunakan untuk pengujian. Tidak ada lamaran yang dikirim kepada perusahaan.

## A. Judge Assessment

| Dimensi | Nilai | Dasar penilaian |
|---|---:|---|
| Masalah yang diselesaikan | 8 | Sejak layar awal mahasiswa tahu bahwa pengalaman kuliah dapat menjadi bahan untuk menentukan prioritas belajar dan mencari kerja. |
| Keunikan | 7 | Alur dari bukti ke latihan dan peluang dalam satu tempat menarik. Manfaat dibanding alternatif belum diukur bersama pengguna. |
| Hubungan masalah dan fitur | 8 | Tujuan aktif mengarahkan analisis. Beranda menawarkan langkah berikutnya menurut kelengkapan data. |
| Agentic AI | 8 | Menanyakan keterampilan memanggil `get_user_skills`. Antarmuka memperlihatkan langkah Kiko dan hasil yang sesuai dengan profil uji. |
| Kendali manusia | 8 | Perubahan ditinjau, dapat direvisi dan harus dikonfirmasi. Usulan lama dibatasi versi serta masa berlaku. |
| Alur pengembangan karier | 7 | Hasil terhubung ke latihan dan bukti, tetapi relevansi pekerjaan nyata memerlukan katalog terverifikasi. |
| Interaksi | 8 | Arah tindakan, validasi, pemulihan dan pembatalan lebih jelas. Perlu diuji dengan mahasiswa yang belum pernah melihat produk. |
| Visual | 7 | Warna biru, aset Orbit dan hierarki judul konsisten pada sampel. Kesamaan dengan semua frame terbaru belum dapat dinilai. |
| Umpan balik | 8 | Status AI, revisi, progres, privasi dan pengiriman manual dijelaskan pada saat dibutuhkan. |
| Kesiapan demonstrasi | 7 | Alur lokal dapat diulang. Mode terhubung tetap dipengaruhi jaringan, kuota AI dan isi katalog. |

**Demonstrasi yang paling informatif** dimulai dari akun uji dengan satu bukti Flutter dan target Frontend Engineer. Minta Kiko memeriksa keterampilan, tunjukkan jejak pembacaan, lalu buat usulan roadmap. Ubah satu latihan dan perlihatkan bahwa revisi masih menunggu keputusan. Setelah persetujuan, buka roadmap, tandai selesai dan urungkan. Untuk demo lamaran gunakan data simulasi berlabel jelas.

## B. First-Time User Assessment

| Perjalanan | Kebingungan awal | Hasil setelah perbaikan |
|---|---|---|
| A · Kesan pertama | Arti peta karier dan manfaat AI belum terlihat. | Onboarding menjelaskan pilihan pekerjaan, contoh proyek dan kendali atas usulan. |
| B · Daftar dan profil | Pesan kesalahan jauh dari kolomnya. Profil kosong terasa wajib diisi seluruhnya. | Kesalahan mengikuti kolom, sandi dapat ditinjau, verifikasi menjelaskan tautan dan kode, kolom opsional diberi petunjuk. |
| C · Tujuan dan keterampilan | Pengguna baru bisa mencoba AI sebelum memilih tujuan atau memberi bukti. Membuka kesenjangan dapat memicu permintaan. | Beranda memberi satu tindakan utama. Tersedia contoh bukti, arti level, pratinjau input dan keputusan untuk memulai analisis. |
| D · Roadmap | Tidak jelas latihan mana yang dikerjakan lebih dahulu dan apakah progres dapat dibatalkan. | Tampil prioritas, jumlah selesai, target latihan, aksi centang, buka kembali dan urungkan. |
| E · Peluang | Hasil filter kosong terlihat seperti seluruh katalog kosong. | Ada pemulihan untuk masing-masing kondisi, jenis peluang dan akses pencarian serta tersimpan. |
| F · Pelacakan | Status berbahasa Inggris dapat membuat persetujuan disangka pengiriman. | Pengguna memeriksa dokumen, menyetujui draf, mengirim secara mandiri lalu mencatat bukti dan melihat riwayat. |
| G · Kiko | Tidak jelas data yang dibaca, efek persetujuan atau apakah revisi langsung dijalankan. | Pertanyaan contoh, riwayat alat yang dipakai, pratinjau perubahan dan konfirmasi terpisah. |
| H · Profil dan aktivitas | Status teknis sulit dipahami dan detail dapat terlihat saat membuka notifikasi. | Kategori, status dan waktu lokal disertai pengaturan untuk menyembunyikan detail di kedua daftar. |

## C. UX Issues

Nomor berkas mengacu ke bagian D. Prioritas menunjukkan dampak sebelum perbaikan.

| Prioritas | Komponen dan tindakan | Penyebab dan dampak | Perbaikan dan cara memeriksa | Berkas |
|---|---|---|---|---|
| Critical | Buka kesenjangan tanpa riwayat | Pembuatan analisis menyatu dengan pembacaan. Permintaan AI bisa berjalan tanpa pilihan eksplisit. | Pisahkan pembacaan dan pembuatan. Buka halaman kosong, pastikan jumlah panggilan tetap nol hingga tombol mulai ditekan. | 1, 3 |
| Critical | Setujui atau revisi usulan Kiko | Parameter dan dampak sulit diperiksa sehingga pengguna bisa menyetujui perubahan yang keliru. | Tampilkan sasaran, dampak dan revisi. Batalkan konfirmasi, edit, periksa versi, lalu uji setuju dan tolak secara terpisah. | 3, 4 |
| Critical | Setujui draf | Kata ready dan submitted rentan tertukar, berisiko melewatkan pengiriman. | Jelaskan pengiriman manual. Pastikan draf disetujui belum terkirim dan pencatatan pengiriman meminta referensi. | 6 |
| High | Masuk dengan akun baru | Enam pilihan bersaing dan istilah server muncul di beranda. | Periksa akun kosong, tujuan saja, lalu tujuan dengan keterampilan. Tombol utama harus berubah. | 1, 3 |
| High | Isi profil saat jaringan gagal | Kegagalan memuat terkesan seperti formulir kosong. | Muat ulang sebelum melanjutkan. Pastikan data lama tidak tertimpa nilai kosong. | 2 |
| High | Pilih tujuan dan isi bukti | Level sulit diperkirakan dan persyaratan kurang terlihat. | Periksa petunjuk level 1–5 dan contoh relevan, pilih kembali tujuan aktif, periksa tidak ada duplikasi. | 1, 3 |
| High | Bandingkan hasil AI dengan isian sendiri | Kiko dapat membacakan level profil 3 sementara analisis bukti memberi 2. Tanpa sumber, nilai terkesan berubah sendiri. | Beri label terpisah untuk penilaian mandiri dan estimasi AI. Uji pasangan skor dan kondisi bukti kurang. | 1, 4 |
| High | Buka roadmap kosong | Tombol pembuatan muncul tanpa prasyarat, prioritas belum jelas. | Coba tanpa tujuan atau keterampilan. Setelah ada roadmap, centang latihan dan urungkan. | 1, 3 |
| High | Kirim pertanyaan saat layanan terganggu | Status dan jawaban sulit dibedakan, percobaan ulang berisiko menggandakan tampilan. | Simulasikan timeout dan 429. Ulangi satu pertanyaan dan periksa satu gelembung pengguna serta riwayat lama. | 3, 4 |
| High | Kembali setelah masuk | Riwayat navigasi dapat membawa pengguna kembali ke formulir autentikasi. | Bersihkan tumpukan saat login berhasil, uji akses rute terlindungi setelah sesi berakhir. | 1 |
| Medium | Kirim formulir tidak valid | Pesan terasa terlepas dari input. | Coba nama kosong dan email tidak valid. Pastikan kolom yang sesuai ditandai. | 1, 2 |
| Medium | Filter lowongan atau buka daftar tersimpan | Katalog kosong dan hasil nihil punya pesan sama. Status simpan dapat tertinggal. | Hapus filter, kembali dari detail dan periksa ikon simpan. | 1, 5 |
| Medium | Baca riwayat aktivitas | Nilai status basis data muncul langsung. Detail pribadi sulit disembunyikan. | Ubah sakelar privasi, buka Aktivitas dan Notifikasi, periksa judul dan isi. | 3, 4, 6 |
| Medium | Baca jawaban AI pada layar kecil | Tabel Markdown melipat ke beberapa baris sehingga nilai dan judul sulit dipasangkan. | Format tabel sederhana sebagai pasangan nama dan nilai. Uji jawaban baru dan setelah refresh. | 4 |
| Low | Ketik sambil membuka navigasi atau perbesar teks | Tinggi tombol tetap dan bilah bawah mengurangi ruang baca. | Gunakan tinggi minimum dan sembunyikan bilah saat papan ketik aktif. Periksa lebar 320 dan skala teks 130%. | 1, 7 |

## D. Implemented Improvements

Semua perubahan dilakukan pada proyek yang ada. Tidak ada migrasi baru, perubahan RLS, perubahan dependensi, atau penyuntingan file Figma pada tahap UX.

1. [Alur layar Flutter](../lib/skillbridge_flow_screens.dart) menangani onboarding, login, verifikasi, tujuan, analisis, kesenjangan, progres, navigasi dan kondisi kosong.
2. [Pendaftaran](../lib/sign_up_screen.dart) dan [profil awal](../lib/profile_setup_screen.dart) memperjelas validasi, petunjuk dan pemulihan formulir.
3. [Layar terhubung](../lib/features/backend/connected_backend_screens.dart) dan [layanan klien](../lib/features/backend/backend_services.dart) membaca kesiapan akun, bukti, sasaran tindakan, jejak alat, status dan pilihan privasi di profil.
4. [Kiko dan notifikasi](../lib/features/agent/presentation/demo_service_screens.dart) dan [peninjauan tindakan](../lib/features/agent/presentation/agent_review.dart) menyajikan konteks, revisi dan keputusan. Mode demo menyimpan teks revisi selama layar aktif. Mode terhubung memakai operasi persetujuan yang sudah tersedia di server.
5. [Jenis peluang](../lib/features/opportunities/domain/opportunity.dart), [pencarian dan detail](../lib/features/opportunities/presentation/opportunity_workflow_screens.dart) dan [pemetaan data](../lib/features/backend/supabase_workflow_repositories.dart) menyelaraskan jenis pekerjaan, reset filter dan tanggal publikasi.
6. [Status lamaran](../lib/features/applications/domain/application.dart) dan [alur lamaran](../lib/features/applications/presentation/application_workflow_screens.dart) menjelaskan lampiran, batas berkas, persetujuan, pencatatan manual dan riwayat.
7. [Widget bersama](../lib/features/shared/workflow_widgets.dart) menyesuaikan tombol dan navigasi dengan ruang yang tersedia.
8. [Tes perjalanan UX](../test/ux_journey_test.dart), [alur terhubung](../test/connected_workflow_test.dart), [alur produk](../test/product_workflows_test.dart) dan [integrasi Chrome](../integration_test/app_flow_test.dart) mencakup perubahan ini. Referensi render Flutter yang berubah disimpan di `screenshots/` dan `test/goldens/`.

## E. Retest Results

| Pemeriksaan | Hasil dan batas pengamatan |
|---|---|
| Eksekusi lokal | Web release berhasil dibangun. Aplikasi juga dijalankan dengan `flutter run -d chrome --no-pub --web-port=3000 --web-hostname=127.0.0.1 --dart-define-from-file=.env --dart-define=REQUIRE_BACKEND=true`. Pemeriksaan localhost menghasilkan HTTP 200. |
| Analisis statis | `flutter analyze` selesai tanpa temuan. |
| Unit, widget dan regresi visual | `flutter test` lulus 61 tes, termasuk 13 kasus di `test/ux_journey_test.dart`. Tiga kelompok golden diuji kembali setelah perubahan teks, navigasi dan status ditinjau. |
| Integrasi browser | `flutter drive -d chrome --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart --driver-port=4458` lulus. Alur demo membuka onboarding, memasukkan pertanyaan ke Kiko, memeriksa balasan, kembali ke profil, membuka aktivitas, notifikasi dan riwayat bukti. |
| Chrome terhubung | Flutter Web release di localhost diuji dengan klik dan input ChromeDriver pada 390 × 844. Formulir kosong dan email salah ditolak. Login, perubahan tindakan beranda, kondisi kosong, analisis, percakapan, navigasi, pilihan privasi dan refresh diperiksa dengan akun sementara. |
| Kiko | Pertanyaan tentang keterampilan menghasilkan jejak alat dan data sesuai profil. Setelah refresh, riwayat dan jejak tetap tampil. Tabel sederhana diubah menjadi baris berlabel. Saat profil mencatat 3/5 dan AI mengestimasi 2/5, tes memastikan kedua sumber ditampilkan terpisah. |
| Prasyarat dan pemulihan | Widget terisolasi menguji tanpa tujuan, tanpa keterampilan, 70 keterampilan, layanan lambat, kegagalan AI 503, timeout, batas 429, coba lagi, sesi berakhir, katalog kosong, hasil nihil, revisi, batal, setuju, tolak, kedaluwarsa dan pembatalan progres. Gangguan jaringan disimulasikan melalui layanan uji. Koneksi perangkat pengguna tetap aktif. |
| Ukuran dan aksesibilitas | Sampel 320 × 568, 390 × 844, 768 × 1024 dan 1440 × 900, termasuk analisis dengan skala teks 130% pada lebar 320. Diperiksa melalui tes layout, tangkapan layar dan label aksi. Belum ada sesi TalkBack atau VoiceOver. |
| Flutter dengan Supabase | `node --env-file=.env supabase/tests/live.mjs --live --flutter` lulus saat diulang. Percobaan awal gagal tanpa rincian yang dapat dipastikan. Mencakup pemulihan sesi, profil, tujuan, keterampilan, simpan peluang, draf, notifikasi realtime, analisis, persetujuan roadmap dan progres. |
| Dua akun Supabase | `node --env-file=.env supabase/tests/live.mjs --live` memeriksa pembatasan antar akun, lampiran uji, draf, bukti, riwayat, respons AI dan keputusan. Uji pertama terhenti dengan 429. Pengulangan lulus termasuk pemulihan sandi, pembatasan permintaan dan isolasi akun. Pada pengulangan, usulan tertunda tidak mengubah roadmap, revisi lama ditolak, persetujuan bersamaan menghasilkan satu eksekusi, penolakan tidak menyimpan peluang dan usulan kedaluwarsa tidak berjalan. |

**Lingkungan uji.** Pengujian terhubung memakai proyek Supabase aktif yang berlabel production, dengan akun uji terpisah. Skrip layanan Flutter menerbitkan lowongan sementara berlabel DEMO selama pengujian sehingga entri itu dapat muncul di katalog saat tes berlangsung. Setelah pembersihan, pemeriksaan baca-saja menemukan 0 akun berpola `sb-audit-…@example.com` dan 0 peluang dengan sumber `DEMO-AUDIT`. Tidak ada perubahan skema atau kebijakan akses. Data simulasi lokal tetap dibedakan dari mode terhubung.

### Bukti pengamatan

Tangkapan layar berikut berasal dari sesi Chrome lokal dengan data uji. Perbandingan memakai beberapa putaran pengujian, sehingga teks jawaban AI dapat berbeda. Semua gambar di bawah merupakan render Flutter.

| Alur | Sebelum | Sesudah |
|---|---|---|
| Formulir | [Kesalahan di bawah formulir](ux/badEmail.png) | [Kesalahan di kolom email](ux/afterEmail.png) |
| Beranda | [Pilihan awal](ux/oldHome.png) | [Akun baru](ux/startHome.png) · [Setelah tujuan dan bukti](ux/newGoalHome.png) |
| Kiko | [Tampilan awal](ux/oldKiko.png) | [Petunjuk dan pertanyaan](ux/newKiko.png) |
| Respons AI | [Tabel mentah](ux/kikoTool.png) | [Baris berlabel](ux/replyFinal.png) · [Setelah refresh](ux/refreshFinal.png) |
| Perjalanan karier | [Orientasi](ux/afterOnboard.png) | [Prasyarat roadmap](ux/roadFinal.png) · [Pratinjau analisis](ux/analysisFinal.png) · [Peluang kosong](ux/oppFinal.png) · [Aktivitas privat](ux/privateFinal.png) |

### Simulasi terakhir dari akun kosong

1. Dari [beranda](ux/startHome.png), buka [profil awal](ux/setupLive.png), simpan nama uji dan tinjau [Frontend Engineer](ux/goalLive.png).
2. Pada [formulir keterampilan](ux/evidenceLive.png) pilih Antarmuka responsif dengan tingkat Mandiri. Masukkan contoh pembuatan formulir seluler memakai CSS Grid. Simpan lalu buka [pratinjau data](ux/prepareLive.png).
3. Klik Mulai analisis dengan Kiko. Pada [hasil](ux/scoreLive.png), profil dan estimasi AI kebetulan sama-sama 3/5. Keduanya memiliki label terpisah. [Kesenjangan](ux/gapLive.png) menampilkan tiga kebutuhan tanpa bukti lebih dahulu.
4. Di [roadmap](ux/planLive.png) minta rencana. Kiko menyiapkan [usulan empat langkah](ux/reviewLive.png). Tinjau [aksi yang tersedia](ux/reviewActions.png), buka [editor](ux/editLive.png), batalkan, lalu pilih Setujui untuk melihat [konfirmasi](ux/confirmLive.png). Tekan Kembali. [Usulan tetap terbuka](ux/cancelLive.png). Revisi, persetujuan akhir, penolakan dan progres diuji terpisah melalui widget serta layanan Supabase.

## F. Remaining Issues

- **Referensi desain.** [Figma biru](https://www.figma.com/design/vYH3nWheaQ3ppZGkGLB1Xk/SkillBridge-AI---UI-Design-System---Prototype) belum dapat dibaca ulang. Figma Desktop tidak terhubung ke plugin lokal dan MCP cloud meminta autentikasi ulang. Snapshot 15 Desember tidak digunakan sebagai acuan biru. Pemeriksaan memakai [pemetaan proyek](FIGMA_FLUTTER_MAP.md), aset Orbit, render sebelum perubahan dan golden. Kesamaan piksel, variabel dan interaksi terbaru belum terkonfirmasi.
- **Akun dan email.** Akun baru di Supabase dibuat dengan tautan verifikasi administratif untuk pengujian. Pengiriman ke kotak masuk, keterlambatan SMTP dan pemulihan melalui email pengguna nyata belum diverifikasi. Kasus profil kosong berarti profil otomatis dengan data minimal. Baris profil hilang di server memerlukan pemulihan data bila pemuatan ulang tetap gagal.
- **Lowongan.** Katalog nyata kosong pada saat pemeriksaan. Alur lamaran diuji melalui data DEMO dan layanan terhubung dengan akun sementara. SkillBridge mencatat bukti dari pengguna, tanpa mengirim lamaran atau memverifikasi keputusan perekrut secara otomatis.
- **AI dan privasi.** Kuota dan jaringan memengaruhi durasi serta keberhasilan. Estimasi model dapat berbeda dari penilaian mandiri. Privasi aktivitas hanya menyembunyikan rincian di daftar dalam aplikasi. Pengaturan ini tidak menghapus riwayat. Pangkat robot dan simulasi berbagi portofolio tetap mengikuti batas prototipe yang dicatat dalam pemetaan.
- **Validasi lanjutan.** Belum ada pengamatan pengguna independen, verifikasi fisik Android/iOS terbaru atau audit menyeluruh pembaca layar. Penilaian ini belum mengukur keberhasilan menemukan pekerjaan.

## G. Final Product Readiness

| Tujuan | Nilai | Keputusan |
|---|---:|---|
| Pengujian pengguna | 8/10 | Siap untuk uji terbimbing ringan. Ukur apakah peserta bisa menentukan langkah pertama, merevisi usulan dan menjelaskan status draf tanpa bantuan. |
| Demonstrasi kompetisi | 7/10 | Siap dengan akun uji dan katalog berlabel simulasi. Periksa koneksi, kuota dan ketersediaan layanan sebelum sesi. |
| Presentasi di hadapan juri | 8/10 | Tunjukkan pembacaan alat, pratinjau, persetujuan dan perubahan data yang dapat diperiksa. Sertakan batas kemampuan layanan. |
| Pengembangan menuju produksi | 6/10 | Dapat dilanjutkan ke pilot terbatas setelah pengujian email, katalog terkurasi dan pemeriksaan perangkat. Belum direkomendasikan untuk peluncuran publik. |


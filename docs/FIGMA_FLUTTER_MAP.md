# Pemetaan Figma ke Flutter

Rujukan: SkillBridge AI, file `vYH3nWheaQ3ppZGkGLB1Xk`, halaman `01 · Desain & Prototipe`. Node id mengacu ke frame prototype, bukan node komponen internal. Catatan sinkronisasi terakhir: 24 Desember 2026.

| Frame Figma | Layar/widget Flutter | Berkas utama |
| --- | --- | --- |
| `3:91` Splash | `SplashScreen` | `lib/skillbridge_flow_screens.dart` |
| `3:97` Onboarding | `OnboardingScreen` | `lib/skillbridge_flow_screens.dart` |
| `3:103` Sign up | `SignUpScreen` | `lib/sign_up_screen.dart` |
| `3:109` Login | `LoginScreen` | `lib/skillbridge_flow_screens.dart` |
| `3:115` Profile Setup | `ProfileSetupScreen` | `lib/profile_setup_screen.dart` |
| `184:18` Initial Evidence Review | `InitialEvidenceReviewScreen` | `lib/initial_evidence_review_screen.dart` |
| `3:121` Career Goal Selection | `CareerGoalSelectionScreen` | `lib/skillbridge_flow_screens.dart` |
| `3:128`, `3:134` Skill Analysis / Skill Gap | `SkillAnalysisScreen`, `SkillGapScreen` | `lib/skillbridge_flow_screens.dart` |
| `3:2` Dashboard | `HomeScreen` / `ConnectedHomeScreen` | `lib/skillbridge_flow_screens.dart`, `lib/features/backend/connected_backend_screens.dart` |
| `3:140`, `3:146` Roadmap / Mission Detail | `RoadmapScreen`, `MissionDetailScreen` | `lib/skillbridge_flow_screens.dart`, `lib/features/missions/presentation/mission_workflow_screens.dart` |
| `3:152`, `3:158` Approval / Edit | Mission and application approval screens | `lib/features/missions/presentation/mission_workflow_screens.dart`, `lib/features/applications/presentation/application_workflow_screens.dart` |
| `3:171`, `3:177`, `3:183`, `3:189` Opportunities / Detail | `OpportunitiesScreen`, `OpportunityDetailScreen` | `lib/skillbridge_flow_screens.dart`, `lib/features/opportunities/presentation/opportunity_workflow_screens.dart` |
| `3:195`, `3:201`, `3:207` Application flow | Application assistant, approval, tracking | `lib/features/applications/presentation/application_workflow_screens.dart` |
| `3:214`, `138:512` Activity / Notifications | `ActivityCenterScreen`, `NotificationCenterScreen` | `lib/skillbridge_flow_screens.dart`, `lib/features/agent/presentation/demo_service_screens.dart` |
| `3:220` Profile & Privacy | `ProfilePrivacyScreen` | `lib/skillbridge_flow_screens.dart` |
| `138:70`, `138:129` Agent planning / execution | `CareerBridgeScreen` and action review widgets | `lib/features/agent/presentation/demo_service_screens.dart` |
| `156:14` Recommendation Evidence | Recommendation evidence view | `lib/features/agent/presentation/demo_service_screens.dart` |
| `138:191`, `202:18`, `202:102` Evidence, AI verification, decisions | Evidence entry / verification history screens | `lib/features/agent/presentation/demo_service_screens.dart` |
| `138:356`, `138:411`, `138:459` Search, empty opportunities, application review | Opportunity search and application screens | `lib/features/opportunities/presentation/opportunity_workflow_screens.dart`, `lib/features/applications/presentation/application_workflow_screens.dart` |

## Tokens yang dipakai aplikasi

| Token Figma terbaru | Nilai | Pemakaian Flutter |
| --- | --- | --- |
| `Orbit/Canvas` | `#F5F8FE` | Latar layar |
| `Orbit/Ink` | `#102349` | Teks utama |
| `Orbit/Primary` | `#164ABA` | Aksi utama dan navigasi aktif |
| `Orbit/Muted` | `#405576` | Teks sekunder |
| `Orbit/Surface` | `#FFFFFF` | Kartu |
| `Orbit/Line` | `#D1DEEF` | Garis dan batas kartu |
| `Orbit / Judul`, `Orbit / Subjudul` | Plus Jakarta Sans Bold | Judul |
| `Orbit / Isi`, `Orbit / Navigasi`, `Orbit / Tombol` | Source Sans 3 | Isi, navigasi, dan tombol |
| `Orbit / Jam`, `Orbit / Waktu` | IBM Plex Sans Medium | Label waktu |

Tiga font tersedia di `assets/fonts` dan dideklarasikan dalam `pubspec.yaml`. Flutter memakai keluarga `PlusJakartaSans`, `SourceSans3`, dan `IBMPlexSans`.

## Perubahan yang disinkronkan

Frame `3:121` kini memakai judul “Tinjau tujuan karier”, kartu bidang dengan aksi “UBAH BIDANG”, daftar peran Pendidikan dan Bisnis, panel contoh peran, serta CTA “Buka dasbor kesiapan”. Kartu bidang membuka Profile Setup; CTA demo menuju Dashboard. Mode terhubung menyimpan tujuan lalu membuka input keterampilan agar analisis memiliki data.

Pemeriksaan terhadap komponen bersama juga menemukan selisih nyata dari variabel tipografi terkini. `_Header`, `_Eyebrow`, `_Hero`, `_Body`, `_Surface`, dan `_PrimaryButton` memakai ukuran, font isi, radius, wordmark, atau susunan tombol lama. Komponen bersama sekarang mengikuti label 12 px, judul 28 px, isi Source Sans 3 14 px, kartu radius 16 px, dan tombol primer radius 13 px dengan label tengah. Wordmark header dihilangkan karena layer tersebut disembunyikan di frame Figma. Perubahan ini berlaku pada semua layar yang menggunakan komponen bersama; fungsi navigasi tetap dipertahankan.

## Pemetaan tambahan dan batas sinkronisasi

| Frame | Widget dan file | Data |
|---|---|---|
| Navigasi bersama | OrbitNav dan OrbitHeader di lib/features/shared/orbit_navigation.dart | Beranda, Roadmap, Tanya Kiko, Peluang, Profil. Aktivitas dibuka dari profil atau Kiko. |
| 741:1345 | CareerBridgeScreen di lib/features/agent/presentation/demo_service_screens.dart | Chat, saran, pemulihan percakapan terakhir, status koneksi dan persetujuan Supabase |
| 741:1346, 789:1574, 789:1575 | OrbitScreen, showRank dan OrbitSession | Level, dialog pangkat dan tiga cek portofolio untuk prototipe. Mode terhubung menampilkan tingkat dan bukti tersimpan. |
| 916:2649–916:3017 | lib/features/orbit_screens.dart | Cabang prototipe untuk skor, koreksi, pemeriksaan, progres, editor, pratinjau dan simulasi berbagi |
| 138:70, 138:129, 138:300, 174:107, 174:171 | OrbitScreen dan mission_workflow_screens.dart | Simulasi status misi lokal. Persetujuan produksi ada di Kiko, progres ada di Roadmap. |

Aset SVG berada di assets/orbit. Area sinyal, baterai, dan indikator bawah tidak digambar ulang. Papan spesifikasi 09 dan 10 tidak mempunyai rute aplikasi. Screenshot Flutter diperbarui untuk pengujian regresi. Perbandingan visual lengkap menunggu autentikasi ulang koneksi Figma. Urutan pangkat demo dan simulasi berbagi tidak menjadi data akun Supabase.

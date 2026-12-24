// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';

void main() {
  testWidgets('registration and career setup flow reaches the main sections', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    expect(find.text('Mulai perjalanan'), findsOneWidget);
    await tester.tap(find.text('Mulai perjalanan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('langkah pertamamu.'), findsOneWidget);

    await tester.tap(find.text('Buat akun'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(2), 'skillbridge');
    await tester.enterText(find.byType(TextField).at(3), 'skillbridge');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar & lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi email.'), findsOneWidget);

    await tester.tap(find.text('Verifikasi & lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Lengkapi profilmu.'), findsOneWidget);
    await tester.tap(find.text('Lanjut ke bukti awal'));
    await tester.pumpAndSettle();
    expect(find.text('Tinjau bukti awal.'), findsOneWidget);
    await tester.tap(find.text('Lanjutkan pemeriksaan bukti'));
    await tester.pumpAndSettle();
    expect(find.text('Tinjau tujuan karier'), findsOneWidget);
    await tester.tap(find.text('Buka dasbor kesiapan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kariermu, selangkah'), findsOneWidget);
    await tester.ensureVisible(find.text('Lihat langkah berikutnya'));
    await tester.tap(find.text('Lihat langkah berikutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat kesenjangan keterampilan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yang sudah kuat'), findsOneWidget);
    await tester.ensureVisible(find.text('Buka peta karier'));
    await tester.tap(find.text('Buka peta karier'));
    await tester.pumpAndSettle();
    expect(find.text('Peta kariermu.'), findsOneWidget);

    await tester.tap(find.text('Beranda').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Kariermu, selangkah'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login demo leads into the existing profile flow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const LoginScreen(),
      ),
    );
    await tester.tap(find.text('Masuk ke demo'));
    await tester.pumpAndSettle();
    expect(find.text('Lengkapi profilmu.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('role choice and skill evidence details update locally', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const CareerGoalSelectionScreen(),
      ),
    );
    await tester.ensureVisible(find.textContaining('Perancang pembelajaran'));
    await tester.tap(
      find.textContaining('Pendidikan · Perancang pembelajaran'),
    );
    await tester.pump();
    expect(find.text('Perancang pembelajaran'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const SkillAnalysisScreen(),
      ),
    );
    await tester.ensureVisible(find.text('Lihat rincian JavaScript'));
    await tester.tap(find.text('Lihat rincian JavaScript'));
    await tester.pump();
    expect(find.textContaining('Belum ada request jaringan'), findsOneWidget);
    expect(find.text('Tutup rincian JavaScript'), findsOneWidget);
  });

  testWidgets('opportunity filters switch to the matching demo state', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const OpportunitiesScreen(initialFilter: 'Semua'),
      ),
    );
    await tester.tap(find.text('Magang'));
    await tester.pumpAndSettle();
    expect(find.text('Frontend Engineer — Internship'), findsOneWidget);

    await tester.tap(find.text('Penuh waktu'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Belum ada lowongan Penuh waktu'),
      findsAtLeastNWidgets(1),
    );
    expect(find.text('Lihat lowongan magang'), findsOneWidget);
    await tester.tap(find.text('Lihat lowongan magang'));
    await tester.pumpAndSettle();
    expect(find.text('Frontend Engineer — Internship'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'activity center exposes pending, paused, and empty demo states',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: ActivityCenterScreen()));
      expect(
        find.textContaining('Mock service hanya menjawab'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Jeda agen (simulasi)'));
      await tester.tap(find.text('Jeda agen (simulasi)'));
      await tester.pump();
      expect(find.text('Lanjutkan (simulasi)'), findsOneWidget);
      await tester.ensureVisible(find.text('Lihat keadaan kosong (demo)'));
      await tester.tap(find.text('Lihat keadaan kosong (demo)'));
      await tester.pumpAndSettle();
      expect(find.text('Tampilkan riwayat contoh'), findsOneWidget);
      expect(find.text('BELUM ADA AKTIVITAS TERBARU'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('profile privacy controls provide explicit local feedback', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const ProfilePrivacyScreen(),
      ),
    );
    await tester.ensureVisible(find.text('Tarik izin demo'));
    await tester.tap(find.text('Tarik izin demo'));
    await tester.pump();
    expect(find.textContaining('izin ditarik'), findsOneWidget);
    await tester.ensureVisible(
      find.text('Cara asisten AI SkillBridge bekerja'),
    );
    await tester.tap(find.text('Cara asisten AI SkillBridge bekerja'));
    await tester.pumpAndSettle();
    expect(find.text('Jejak kerja agen.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new Figma screens stay within phone bounds at varied sizes', (
    tester,
  ) async {
    final screens = <Widget>[
      const SplashScreen(),
      const OnboardingScreen(),
      const LoginScreen(),
      const EmailVerificationScreen(),
      const CareerGoalSelectionScreen(),
      const SkillAnalysisScreen(),
      const SkillGapScreen(),
      const HomeScreen(),
      const RoadmapScreen(),
      const OpportunitiesScreen(),
      const ActivityCenterScreen(),
      const ProfilePrivacyScreen(),
    ];
    for (final size in [const Size(360, 800), const Size(430, 932)]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      for (final screen in screens) {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: const TextScaler.linear(1.3),
              ),
              child: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$screen at $size');
      }
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}

Widget _app() => MaterialApp(
  debugShowCheckedModeBanner: false,
  initialRoute: SkillBridgeRoutes.splash,
  onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
);

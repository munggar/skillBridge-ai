// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/initial_evidence_review_screen.dart';
import 'package:skillbridge_flutter/profile_setup_screen.dart';
import 'package:skillbridge_flutter/sign_up_screen.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';

void main() {
  testWidgets('evidence review keeps its Figma section tabs visible', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: InitialEvidenceReviewScreen()),
    );
    expect(find.text('Lanjutkan pemeriksaan bukti'), findsOneWidget);
    for (final section in [
      'Beranda',
      'Roadmap',
      'Peluang',
      'Tanya Kiko',
      'Profil',
    ]) {
      expect(find.text(section), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Figma bottom navigation opens each main section', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const InitialEvidenceReviewScreen(),
      ),
    );
    const destinations = <String, String>{
      'Beranda': 'Kariermu, selangkah',
      'Roadmap': 'Peta kariermu.',
      'Peluang': 'Peluang karier.',
      'Tanya Kiko': 'Ngobrol dengan Kiko.',
      'Profil': 'Profil & privasi.',
    };
    for (final entry in destinations.entries) {
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(entry.value),
        findsOneWidget,
        reason: entry.key,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('review CTA continues to Career Goal Selection locally', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: InitialEvidenceReviewScreen(),
      ),
    );
    await tester.tap(find.text('Lanjutkan pemeriksaan bukti'));
    await tester.pumpAndSettle();
    expect(find.text('Tinjau tujuan karier'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('review back returns to Profile Setup', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProfileSetupScreen(),
      ),
    );
    await tester.tap(find.text('Lanjut ke bukti awal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Lengkapi profilmu.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile screen can be launched as an app home', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: ProfileSetupScreen()));
    expect(find.text('Lengkapi profilmu.'), findsOneWidget);
  });

  testWidgets('Sign up links open Onboarding, Login and Email Verification', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        home: const SignUpScreen(),
      ),
    );

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.textContaining('langkah pertamamu.'), findsOneWidget);

    await tester.tap(find.text('Buat akun'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sudah punya akun? Masuk'));
    await tester.tap(find.text('Sudah punya akun? Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk kembali.'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Daftar & lanjut'));

    await tester.enterText(find.byType(TextField).at(2), 'skillbridge');
    await tester.enterText(find.byType(TextField).at(3), 'skillbridge');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Daftar & lanjut'));
    await tester.tap(find.text('Daftar & lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi email.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

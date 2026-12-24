// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/initial_evidence_review_screen.dart';
import 'package:skillbridge_flutter/profile_setup_screen.dart';
import 'package:skillbridge_flutter/sign_up_screen.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fanwood = FontLoader('PlusJakartaSans')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'));
    final alegreya = FontLoader('SourceSans3')
      ..addFont(rootBundle.load('assets/fonts/SourceSans3.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([fanwood.load(), alegreya.load(), icons.load()]);
  });

  testWidgets('Profile Setup, Sign up, and evidence review render at 390x844', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <(String, Widget)>[
      ('../screenshots/profile_setup_390.png', const ProfileSetupScreen()),
      ('../screenshots/sign_up_390.png', const SignUpScreen()),
      (
        '../screenshots/initial_evidence_review_390.png',
        const InitialEvidenceReviewScreen(),
      ),
    ];

    for (final (golden, screen) in screens) {
      await tester.pumpWidget(
        MaterialApp(debugShowCheckedModeBanner: false, home: screen),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
      expect(tester.takeException(), isNull);
    }
  });
}

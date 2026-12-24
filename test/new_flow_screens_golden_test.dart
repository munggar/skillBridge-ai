// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';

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

  testWidgets('Figma continuation screens render at 390x844', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <(String, Widget)>[
      ('../screenshots/splash_390.png', const SplashScreen()),
      ('../screenshots/onboarding_390.png', const OnboardingScreen()),
      ('../screenshots/login_390.png', const LoginScreen()),
      (
        '../screenshots/email_verification_390.png',
        const EmailVerificationScreen(),
      ),
      ('../screenshots/career_goal_390.png', const CareerGoalSelectionScreen()),
      ('../screenshots/skill_analysis_390.png', const SkillAnalysisScreen()),
      ('../screenshots/skill_gap_390.png', const SkillGapScreen()),
      ('../screenshots/home_390.png', const HomeScreen()),
      ('../screenshots/roadmap_390.png', const RoadmapScreen()),
      ('../screenshots/opportunities_390.png', const OpportunitiesScreen()),
      ('../screenshots/activity_center_390.png', const ActivityCenterScreen()),
      ('../screenshots/profile_privacy_390.png', const ProfilePrivacyScreen()),
    ];

    for (final (golden, screen) in screens) {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'PlusJakartaSans',
            textTheme: const TextTheme(
              labelLarge: TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              labelMedium: TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          home: screen,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: golden);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
    }
  });
}

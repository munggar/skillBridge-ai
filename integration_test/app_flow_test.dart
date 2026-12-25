// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:skillbridge_flutter/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'demo onboarding opens agent, notifications, and evidence history',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const SkillBridgeApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai perjalanan'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Demo Nadia · tanpa daftar'));
      await tester.tap(find.text('Demo Nadia · tanpa daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Kariermu, selangkah\nlebih siap.'), findsOneWidget);

      await tester.ensureVisible(find.text('Ngobrol dengan Kiko'));
      await tester.tap(find.text('Ngobrol dengan Kiko'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ngobrol dengan Kiko.'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Bagaimana menyiapkan magang?',
      );
      await tester.tap(find.byTooltip('Kirim'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Siapkan CV dan proyek'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Aktivitas'));
      await tester.tap(find.text('Aktivitas'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Notifikasi'));
      await tester.tap(find.text('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Kabar terbaru.'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Riwayat bukti'));
      await tester.tap(find.text('Riwayat bukti'));
      await tester.pumpAndSettle();
      expect(find.text('Keputusan atas bukti.'), findsOneWidget);
    },
  );
}

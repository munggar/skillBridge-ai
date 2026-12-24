// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/profile_setup_screen.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: ProfileSetupScreen()));
  }

  testWidgets('shows the Figma profile frame and fixed primary action', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    expect(find.text('Lengkapi profilmu.'), findsOneWidget);
    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('Lanjut ke bukti awal'), findsOneWidget);
    expect(
      find.text('BUKTI AWAL').hitTestable(),
      findsNothing,
    ); // below the initial viewport
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'form fields accept input and domain selection updates mapped skills',
    (tester) async {
      await pumpAt(tester, const Size(390, 844));
      final name = find.byType(TextField).first;
      await tester.enterText(name, 'Alya Pratama');
      expect(find.text('Alya Pratama'), findsOneWidget);

      await tester.ensureVisible(find.text('Pendidikan').first);
      await tester.tap(find.text('Pendidikan').first);
      await tester.pumpAndSettle();
      expect(find.text('Pendidikan').first, findsOneWidget);
      expect(find.textContaining('Perencanaan pembelajaran'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('other career domain reveals the matching editable field', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.ensureVisible(find.text('Lainnya').first);
    await tester.tap(find.text('Lainnya').first);
    await tester.pumpAndSettle();
    expect(find.text('BIDANG KARIER KAMU'), findsOneWidget);
    expect(find.text('Contoh: Agribisnis, Hukum, Seni Musik…'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each mapped domain displays the exact Figma skill examples', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    const skills = <String, String>{
      'Teknologi': 'Pengembangan frontend',
      'Pendidikan': 'Desain instruksional',
      'Kesehatan': 'Dokumentasi klinis',
      'Bisnis': 'Strategi pemasaran',
      'Desain': 'UI/UX & riset pengguna',
    };
    for (final entry in skills.entries) {
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, entry.key));
      await tester.tap(find.widgetWithText(ChoiceChip, entry.key));
      await tester.pumpAndSettle();
      expect(find.textContaining(entry.value), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('all segment controls share the single Figma segment value', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.ensureVisible(find.text('Alih karier'));
    await tester.tap(find.text('Alih karier'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'Mahasiswa tingkat akhir'),
          )
          .selected,
      isFalse,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Alih karier'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Sudah bekerja'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Alih karier'))
          .selected,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'supports smaller and larger phone viewports without layout exceptions',
    (tester) async {
      for (final size in [
        const Size(360, 800),
        const Size(390, 844),
        const Size(430, 932),
      ]) {
        await pumpAt(tester, size);
        expect(find.text('Lengkapi profilmu.'), findsOneWidget);
        expect(find.text('Lanjut ke bukti awal'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('primary action and evidence review both open the Figma target', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.tap(find.text('Lanjut ke bukti awal'));
    await tester.pumpAndSettle();
    expect(find.text('Tinjau bukti awal.'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tinjau bukti awal'));
    await tester.tap(find.text('Tinjau bukti awal'));
    await tester.pumpAndSettle();
    expect(find.text('Tinjau bukti awal.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back action opens the exact Figma Sign up destination', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('layout respects larger system text scaling', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.5),
        ),
        child: const MaterialApp(home: ProfileSetupScreen()),
      ),
    );
    expect(find.text('Lanjut ke bukti awal'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.text('BUKTI AWAL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

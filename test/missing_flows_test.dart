// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/features/agent/presentation/demo_service_screens.dart';
import 'package:skillbridge_flutter/features/authentication/data/local_auth_repository.dart';
import 'package:skillbridge_flutter/features/shared/product_workflow_store.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';
import 'package:skillbridge_flutter/skillbridge_route_names.dart';

void main() {
  test(
    'local auth validates sign-in, registration, and verification',
    () async {
      const auth = LocalAuthRepository();
      expect(
        await auth.signIn(
          email: LocalAuthRepository.demoEmail,
          password: LocalAuthRepository.demoPassword,
        ),
        isNull,
      );
      expect(await auth.signIn(email: 'bad', password: 'wrong'), isNotNull);
      expect(
        auth.validateRegistration(
          name: '',
          email: 'nadia@example.com',
          password: 'password1',
          confirmation: 'password1',
        ),
        isNotNull,
      );
      expect(
        auth.validateRegistration(
          name: 'Nadia',
          email: 'nadia@example.com',
          password: 'password1',
          confirmation: 'different',
        ),
        isNotNull,
      );
      expect(
        auth.validateRegistration(
          name: 'Nadia',
          email: 'nadia@example.com',
          password: 'password1',
          confirmation: 'password1',
        ),
        isNull,
      );
      expect(auth.verifyEmailCode('482915'), isTrue);
      expect(auth.verifyEmailCode('000000'), isFalse);
    },
  );

  test(
    'local CareerBridge mock is deterministic and reports failures',
    () async {
      const service = LocalCareerBridgeAgentService();
      expect(
        await service.respond('Tolong bantu'),
        contains('mock service lokal'),
      );
      expect(
        await service.respond('roadmap'),
        contains('latihan integrasi API'),
      );
      expect(
        () =>
            const LocalCareerBridgeAgentService(simulateFailure: true)
                .respond('roadmap'),
        throwsA(isA<AgentServiceException>()),
      );
    },
  );

  testWidgets(
    'forgot password validates email and accepts demo recovery code',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          initialRoute: SkillBridgeRouteNames.forgotPassword,
          onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pulihkan akses akun.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.tap(find.text('Kirim kode demo'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'nadia@example.com');
      await tester.tap(find.text('Kirim kode demo'));
      await tester.pumpAndSettle();
      expect(find.text('Periksa kode demo.'), findsOneWidget);
      expect(
        find.text(
          'Kode lokal: 482915. Kode tidak dikirim melalui email atau SMS.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('agent proposal runs only after human approval', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = ProductWorkflowStore.demo();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      MaterialApp(home: CareerBridgeScreen(store: store)),
    );
    await tester.enterText(find.byType(TextField), 'Tolong bantu');
    await tester.ensureVisible(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('mock service lokal'), findsOneWidget);
    await tester.ensureVisible(find.text('Edit, setujui, atau tolak usulan'));
    await tester.tap(find.text('Edit, setujui, atau tolak usulan'));
    await tester.pumpAndSettle();
    expect(find.text('Tinjau usulan agen'), findsOneWidget);
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();
    expect(
      find.text('Usulan ditolak. Tidak ada aksi yang dijalankan.'),
      findsOneWidget,
    );
    expect(find.text('Edit, setujui, atau tolak usulan'), findsOneWidget);
  });

  testWidgets('failed agent requests show retry control', (tester) async {
    final store = ProductWorkflowStore.demo();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: CareerBridgeScreen(
          store: store,
          service: const LocalCareerBridgeAgentService(simulateFailure: true),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'roadmap');
    await tester.ensureVisible(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mock service sedang gagal'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('notification and evidence history destinations render', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: SkillBridgeRouteNames.notifications,
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kabar terbaru.'), findsOneWidget);
    await tester.tap(find.text('Skill Analysis tersedia'));
    await tester.pumpAndSettle();
    expect(find.text('Analisis keterampilan'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: SkillBridgeRouteNames.evidenceHistory,
        onGenerateRoute: SkillBridgeRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Keputusan atas bukti.'), findsOneWidget);
  });
}

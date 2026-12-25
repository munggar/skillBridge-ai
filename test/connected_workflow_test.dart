// ignore: deprecated_member_use -- Same Material library as the application.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skillbridge_flutter/features/backend/connected_backend_screens.dart';
import 'package:skillbridge_flutter/features/backend/backend_services.dart';
import 'package:skillbridge_flutter/features/agent/presentation/demo_service_screens.dart';
import 'package:skillbridge_flutter/features/shared/product_workflow_store.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';

class _UnusedClient extends Fake implements SupabaseClient {}

class _Profile extends ProfileService {
  _Profile(super.client);
  @override
  Future<Map<String, dynamic>> getMine() async => {'display_name': 'Rina'};
}

class _Goals extends CareerGoalService {
  _Goals(super.client);
  int count = 0;
  @override
  Future<List<Map<String, dynamic>>> list() async {
    if (count++ == 0) {
      throw const PostgrestException(
        message: 'private diagnostic',
        code: '42501',
      );
    }
    return [
      {'title': 'Tester', 'is_active': true},
    ];
  }
}

class _Agent extends CareerAgentService {
  _Agent(super.client);
  @override
  Future<bool> health() async => throw const FunctionException(
    status: 429,
    details: {
      'error': {'code': 'rate_limited'},
    },
  );
  @override
  Future<List<Map<String, dynamic>>> recent() async => [
    {'role': 'assistant', 'content': 'Riwayat akun', 'conversation_id': 'a'},
  ];
  @override
  Future<List<Map<String, dynamic>>> pending() async => [];
}

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(768, 1024),
    const Size(1440, 900),
  ]) {
    testWidgets('Partial failure, retry and connected layout at $size', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      final client = _UnusedClient();
      await t.pumpWidget(
        MaterialApp(
          home: ConnectedHomeScreen(
            profileService: _Profile(client),
            goalService: _Goals(client),
          ),
        ),
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.textContaining('Rina'), findsOneWidget);
      expect(find.textContaining('private diagnostic'), findsNothing);
      await t.ensureVisible(find.text('Coba lagi'));
      await t.tap(find.text('Coba lagi'));
      await t.pumpAndSettle();
      expect(find.text('Tester'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(
        const MaterialApp(home: OnboardingScreen(connected: true)),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Demo Nadia'), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('Provider failure does not erase saved chat', (t) async {
    final client = _UnusedClient();
    final store = ProductWorkflowStore.demo();
    addTearDown(store.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: CareerBridgeScreen(store: store, agentService: _Agent(client)),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('BATAS PERMINTAAN'), findsOneWidget);
    expect(find.textContaining('TERHUBUNG'), findsNothing);
    expect(find.text('Riwayat akun'), findsOneWidget);
  });
  test('Function failures are classified without server contents', () {
    for (final (status, code, label) in [
      (401, 'unauthorized', 'Sesi berakhir'),
      (503, 'key_missing', 'AI belum dikonfigurasi'),
      (503, 'provider_unavailable', 'Layanan AI tidak tersedia'),
      (500, 'unexpected', 'Permintaan gagal'),
    ]) {
      final message = backendMessage(
        FunctionException(
          status: status,
          details: {
            'error': {'code': code, 'message': 'private'},
          },
        ),
      );
      expect(message, contains(label));
      expect(message, isNot(contains('private')));
    }
  });
}

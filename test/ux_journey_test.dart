import 'dart:async';

// ignore: deprecated_member_use -- consistent with the application.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skillbridge_flutter/features/backend/auth_service.dart';
import 'package:skillbridge_flutter/features/backend/backend_services.dart';
import 'package:skillbridge_flutter/features/agent/presentation/agent_review.dart';
import 'package:skillbridge_flutter/features/agent/presentation/demo_service_screens.dart';
import 'package:skillbridge_flutter/features/shared/product_workflow_store.dart';
import 'package:skillbridge_flutter/features/opportunities/domain/opportunity.dart';
import 'package:skillbridge_flutter/features/opportunities/data/local_opportunity_repository.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';

typedef RowData = Map<String, dynamic>;

class _Client extends Fake implements SupabaseClient {}

class _SignedOut extends Fake implements AuthService {
  @override
  User? get currentUser => null;
}

class _Analysis extends SkillAnalysisService {
  _Analysis(this.data) : super(_Client());
  final CareerReadiness data;
  int calls = 0;
  final response = Completer<RowData>();
  @override
  Future<CareerReadiness> readiness() async => data;
  @override
  Future<List<RowData>> history() async => [];
  @override
  Future<RowData> create({String? careerGoalId}) async {
    expect(careerGoalId, 'goal');
    if (++calls == 1) return response.future;
    return {
      'summary': 'Latih pengujian Flutter',
      'items': [
        {'skill_name': 'Flutter 0', 'level': 2, 'feedback': 'Latih formulir'},
        {'skill_name': 'SQL', 'level': null, 'feedback': 'Tambah bukti'},
      ],
    };
  }
}

class _Roadmap extends RoadmapService {
  _Roadmap(this.data) : super(_Client());
  final CareerReadiness data;
  @override
  Future<CareerReadiness> readiness() async => data;
  @override
  Future<List<RowData>> list() async => [];
}

class _Progress extends _Roadmap {
  _Progress()
    : super(
        const CareerReadiness(
          {'title': 'Frontend'},
          [
            {'skill_name': 'Flutter'},
          ],
        ),
      );
  final statuses = <String>[];
  @override
  Future<List<RowData>> list() async => [
    {
      'title': 'Latihan',
      'roadmap_milestones': <RowData>[
        {
          'sequence': 1,
          'id': 'm1',
          'title': 'Uji formulir',
          'status': 'in_progress',
        },
      ],
    },
  ];
  @override
  Future<void> updateMilestone(String id, String status) async {
    expect(id, 'm1');
    statuses.add(status);
  }
}

class _Agent extends CareerAgentService {
  _Agent() : super(_Client());
  final actions = <String>[];
  int sends = 0;
  RowData proposal = {
    'id': 'item',
    'status': 'pending_approval',
    'updated_at': 'v1',
    'expires_at': '2099-01-01T00:00:00Z',
    'tool_name': 'generate_career_roadmap',
    'arguments': {
      'title': 'Belajar Flutter',
      'milestones': [
        {'title': 'Buat aplikasi'},
      ],
    },
  };
  @override
  Future<RowData> decideAction({
    required String actionId,
    required String decision,
    required String version,
    RowData? editedArguments,
  }) async {
    expect(version, proposal['updated_at']);
    actions.add(decision);
    proposal = {
      ...proposal,
      'status': switch (decision) {
        'edit' => 'edited',
        'approve' => 'executed',
        _ => 'rejected',
      },
      'updated_at': 'v2',
      'edited_arguments': ?editedArguments,
    };
    return {'action': proposal};
  }

  @override
  Future<bool> health() async => true;
  @override
  Future<List<RowData>> recent() async => [];
  @override
  Future<List<RowData>> pending() async => [];
  @override
  Future<RowData> send({
    required String message,
    String? conversationId,
  }) async {
    if (++sends == 1) throw TimeoutException('internal detail');
    return {
      'message': 'Ada 2 keterampilan',
      'tools': ['get_user_skills'],
    };
  }
}

class _Events extends NotificationService {
  _Events(this.hide) : super(_Client());
  final bool hide;
  @override
  Future<bool> hideDetails() async => hide;
  @override
  Future<List<RowData>> list() async => [
    {
      'type': 'application_status',
      'title': 'Status lamaran diperbarui',
      'body': 'ready_to_submit',
    },
    {'type': 'ai_action_requests', 'title': 'Tindakan Kiko · edited'},
  ];
  @override
  Stream<List<RowData>> watch({
    void Function(RealtimeSubscribeStatus)? onStatus,
  }) => const Stream.empty();
}

class _Empty extends LocalOpportunityRepository {
  @override
  Future<List<Opportunity>> search(OpportunityQuery query) async => [];
}

Future<void> tap(WidgetTester t, String text) async {
  final f = find.text(text).last;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Marking a step and undoing updates persisted progress', (
    t,
  ) async {
    final service = _Progress();
    await t.pumpWidget(
      MaterialApp(home: RoadmapScreen(roadmapService: service)),
    );
    await t.pumpAndSettle();
    final button = find.byTooltip('Tandai selesai');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.textContaining('Semua langkah selesai.'), findsOneWidget);
    await tap(t, 'Urungkan');
    expect(service.statuses, ['completed', 'in_progress']);
    expect(find.byTooltip('Tandai selesai'), findsOneWidget);
  });
  test('Tool response keeps each table value paired with its label', () {
    expect(
      chatText('**Skill** | Level\n---|---\n**Flutter** | 3\nSQL | 1'),
      'Skill · Flutter\nLevel · 3\n\nSkill · SQL\nLevel · 1',
    );
    expect(chatText('Flutter | SQL'), 'Flutter | SQL');
  });
  const goal = {'id': 'goal', 'title': 'Frontend'};
  for (final (data, label) in [
    (const CareerReadiness(null, []), 'Pilih tujuan karier'),
    (const CareerReadiness(goal, []), 'Tambah keterampilan'),
  ]) {
    testWidgets('Analysis and roadmap guide users to $label', (t) async {
      final analysis = _Analysis(data);
      for (final screen in [
        SkillAnalysisScreen(analysisService: analysis),
        RoadmapScreen(roadmapService: _Roadmap(data)),
      ]) {
        await t.pumpWidget(MaterialApp(home: screen));
        await t.pumpAndSettle();
        expect(find.text(label), findsOneWidget);
        expect(analysis.calls, 0);
      }
    });
  }
  testWidgets(
    'No implicit AI, many skills, loading, failure and explicit retry',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final a = _Analysis(
        CareerReadiness(
          goal,
          List.generate(
            70,
            (i) => {'skill_name': 'Flutter $i', 'proficiency': 3},
          ),
        ),
      );
      await t.pumpWidget(MaterialApp(home: SkillGapScreen(analysisService: a)));
      await t.pumpAndSettle();
      expect(a.calls, 0);
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: SkillAnalysisScreen(analysisService: a),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('70 keterampilan'), findsOneWidget);
      expect(a.calls, 0);
      await t.tap(find.text('Mulai analisis dengan Kiko'));
      await t.pump();
      expect(find.text('Menganalisis…'), findsOneWidget);
      expect(a.calls, 1);
      a.response.completeError(
        const FunctionException(
          status: 503,
          details: {
            'error': {'code': 'provider_unavailable'},
          },
        ),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Layanan AI tidak tersedia'), findsOneWidget);
      await tap(t, 'Coba lagi');
      expect(a.calls, 2);
      expect(find.text('Latih pengujian Flutter'), findsOneWidget);
      expect(
        find.textContaining('Penilaianmu 3/5 · Estimasi AI 2/5'),
        findsOneWidget,
      );
      expect(
        find.textContaining('SQL · Bukti belum cukup untuk dinilai'),
        findsOneWidget,
      );
    },
  );
  for (final approve in [true, false]) {
    testWidgets('Review, cancel, edit and confirm only once approve=$approve', (
      t,
    ) async {
      final a = _Agent();
      int changed = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AgentReview(
                action: a.proposal,
                service: a,
                onChanged: () => changed++,
              ),
            ),
          ),
        ),
      );
      await tap(t, 'Setujui');
      expect(a.actions, isEmpty);
      await tap(t, 'Kembali');
      expect(a.actions, isEmpty);
      await tap(t, 'Edit');
      await t.enterText(find.byType(TextFormField).first, 'Flutter dasar');
      await tap(t, 'Simpan revisi');
      expect(a.actions, ['edit']);
      expect(changed, 0);
      expect(find.text('Flutter dasar'), findsOneWidget);
      await tap(t, approve ? 'Setujui' : 'Tolak');
      expect(a.actions, ['edit']);
      await tap(t, approve ? 'Ya, setujui' : 'Ya, tolak');
      expect(a.actions, ['edit', approve ? 'approve' : 'reject']);
      expect(changed, 1);
      expect(find.text('Setujui'), findsNothing);
    });
  }
  testWidgets('Expired action cannot be submitted', (t) async {
    final a = _Agent();
    a.proposal['expires_at'] = '2000-01-01';
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AgentReview(action: a.proposal, service: a, onChanged: () {}),
        ),
      ),
    );
    expect(find.text('Setujui'), findsNothing);
    expect(find.text('Edit'), findsNothing);
  });
  testWidgets('Timeout and retry preserve one prompt and show tool receipt', (
    t,
  ) async {
    final store = ProductWorkflowStore.demo();
    addTearDown(store.dispose);
    final agent = _Agent();
    await t.pumpWidget(
      MaterialApp(
        home: CareerBridgeScreen(store: store, agentService: agent),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Apa yang tersimpan?');
    await t.tap(find.byTooltip('Kirim'));
    await t.pumpAndSettle();
    expect(find.textContaining('internal detail'), findsNothing);
    await tap(t, 'Coba lagi');
    expect(agent.sends, 2);
    expect(find.text('Apa yang tersimpan?'), findsOneWidget);
    expect(find.textContaining('Memeriksa keterampilan'), findsOneWidget);
    expect(find.text('Ada 2 keterampilan'), findsOneWidget);
  });
  for (final hide in [true, false]) {
    testWidgets('Notification details respect privacy $hide', (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: NotificationCenterScreen(notificationService: _Events(hide)),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.textContaining('siap dikirim'),
        hide ? findsNothing : findsOneWidget,
      );
      expect(
        find.textContaining('Revisi menunggu'),
        hide ? findsNothing : findsOneWidget,
      );
      expect(find.textContaining('ready_to_submit'), findsNothing);
    });
  }
  testWidgets('Expired session cannot reach tracking', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: const SizedBox(),
        onGenerateRoute: (r) =>
            SkillBridgeRoutes.onGenerateRoute(r, authService: _SignedOut()),
      ),
    );
    Navigator.pushNamed(
      t.element(find.byType(SizedBox).last),
      SkillBridgeRoutes.applicationTracking,
    );
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  testWidgets(
    'Empty catalog and unmatched filter have distinct recovery paths',
    (t) async {
      final d = ProductWorkflowStore.demo();
      final store = ProductWorkflowStore(
        opportunities: _Empty(),
        skillEvidence: d.skillEvidence,
        applications: d.applications,
        missions: d.missions,
        approvals: d.approvals,
        profileContext: d.profileContext,
        clock: d.clock,
      );
      addTearDown(d.dispose);
      addTearDown(store.dispose);
      await t.pumpWidget(
        MaterialApp(
          home: OpportunitiesScreen(
            store: store,
            connected: true,
            initialFilter: 'Kontrak / proyek',
          ),
          routes: {
            SkillBridgeRoutes.opportunities: (_) =>
                OpportunitiesScreen(store: store, connected: true),
          },
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.textContaining('Belum ada hasil untuk jenis ini'),
        findsOneWidget,
      );
      await tap(t, 'Hapus filter');
      expect(
        find.textContaining('Belum ada peluang yang diterbitkan'),
        findsOneWidget,
      );
      expect(find.text('Muat ulang'), findsOneWidget);
    },
  );
}

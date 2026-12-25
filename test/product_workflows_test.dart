// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/features/applications/domain/application.dart';
import 'package:skillbridge_flutter/features/approvals/domain/approval.dart';
import 'package:skillbridge_flutter/features/missions/domain/mission.dart';
import 'package:skillbridge_flutter/features/opportunities/data/local_opportunity_repository.dart';
import 'package:skillbridge_flutter/features/opportunities/data/local_skill_evidence_repository.dart';
import 'package:skillbridge_flutter/features/opportunities/domain/opportunity.dart';
import 'package:skillbridge_flutter/features/opportunities/domain/skill_matching_service.dart';
import 'package:skillbridge_flutter/features/missions/presentation/mission_workflow_screens.dart';
import 'package:skillbridge_flutter/features/applications/presentation/application_workflow_screens.dart';
import 'package:skillbridge_flutter/features/opportunities/presentation/opportunity_workflow_screens.dart';
import 'package:skillbridge_flutter/features/shared/product_workflow_store.dart';
import 'package:skillbridge_flutter/skillbridge_flow_screens.dart';
import 'package:skillbridge_flutter/skillbridge_route_names.dart';

void main() {
  group('local workflow repositories', () {
    test(
      'search filters by title, skill, type, location and category',
      () async {
        final repository = LocalOpportunityRepository();
        expect(
          (await repository.search(const OpportunityQuery(text: 'frontend')))
              .length,
          1,
        );
        expect(
          (await repository.search(
            const OpportunityQuery(text: 'analisis kampanye'),
          )).length,
          1,
        );
        expect(
          (await repository.search(
            const OpportunityQuery(type: OpportunityType.fullTime),
          )).length,
          1,
        );
        expect(
          (await repository.search(const OpportunityQuery(location: 'Hybrid')))
              .length,
          1,
        );
        expect(
          (await repository.search(
            const OpportunityQuery(category: 'Marketing'),
          )).length,
          1,
        );
        expect(
          (await repository.search(
            const OpportunityQuery(text: 'not-a-real-result'),
          )),
          isEmpty,
        );
      },
    );

    test(
      'skill matching only reports evidence supported by sample artifacts',
      () async {
        final opportunity = LocalOpportunityRepository.samples.first;
        final evidence = await LocalSkillEvidenceRepository()
            .listForCurrentProfile();
        final result = const SkillMatchingService().compare(
          opportunity: opportunity,
          evidence: evidence,
        );
        expect(result.first.status, SkillMatchStatus.supported);
        expect(result.first.evidence, isNotEmpty);
        expect(
          result
              .singleWhere((item) => item.requirement.name == 'Integrasi API')
              .status,
          SkillMatchStatus.missing,
        );
        expect(
          result
              .where((item) => item.status == SkillMatchStatus.missing)
              .every((item) => item.evidence.isEmpty),
          isTrue,
        );
      },
    );

    test(
      'application validation, readiness, and employer evidence boundaries',
      () async {
        final store = ProductWorkflowStore.demo(
          clock: () => DateTime(2026, 12, 16),
        );
        addTearDown(store.dispose);
        const invalid = ApplicationDraftInput(
          opportunityId: 'jadiin-frontend-intern',
          fullName: '',
          email: 'bad',
          coverLetter: '',
          cvLabel: null,
          supportingDocumentLabels: [],
        );
        expect(invalid.validate(), hasLength(4));
        await expectLater(
          store.applications.saveDraft(invalid),
          throwsFormatException,
        );
        const valid = ApplicationDraftInput(
          opportunityId: 'jadiin-frontend-intern',
          fullName: 'Nadia Putri',
          email: 'nadia@example.com',
          coverLetter: 'Draf untuk latihan saja.',
          cvLabel: 'CV contoh',
          supportingDocumentLabels: ['Portofolio contoh'],
        );
        final draft = await store.saveApplicationDraft(valid);
        expect(draft.status, ApplicationStatus.draft);
        await expectLater(
          store.applications.recordExternalStatus(
            id: draft.id,
            status: ApplicationStatus.submitted,
            evidenceReference: '',
            note: 'submitted',
          ),
          throwsArgumentError,
        );
        final ready = await store.markApplicationReady(draft.id);
        expect(ready.status, ApplicationStatus.readyToSubmit);
        await expectLater(
          store.applications.recordExternalStatus(
            id: draft.id,
            status: ApplicationStatus.submitted,
            evidenceReference: 'portal-application-id',
            note: 'Submitted by user and evidence attached',
          ),
          completes,
        );
      },
    );

    test(
      'approval edit, approve, reject preserve distinct user decisions',
      () async {
        final store = ProductWorkflowStore.demo(
          clock: () => DateTime(2026, 12, 16),
        );
        addTearDown(store.dispose);
        final edited = await store.editApproval(
          'mission-mock-api',
          'Mock API · 30 menit · satu endpoint',
        );
        expect(edited.decision, ApprovalDecision.edited);
        expect(edited.recommendation, contains('30 menit'));
        final approved = await store.approveRecommendation(edited.id);
        expect(approved.decision, ApprovalDecision.approved);
        expect(
          (await store.missions.getById('mock-api-45'))?.progress,
          MissionProgress.inProgress,
        );
        final rejected = await store.rejectApproval(
          'application-save-draft',
          reason: 'Perlu cek syarat dulu',
        );
        expect(rejected.decision, ApprovalDecision.rejected);
        expect(rejected.rejectionReason, 'Perlu cek syarat dulu');
      },
    );

    test(
      'mission approval and completion are separate; evidence is required',
      () async {
        final store = ProductWorkflowStore.demo();
        addTearDown(store.dispose);
        final mission = await store.missions.getById('mock-api-45');
        expect(mission?.progress, MissionProgress.notStarted);
        await expectLater(
          store.markMissionCompletedByUser('mock-api-45'),
          throwsStateError,
        );
        await store.approveRecommendation('mission-mock-api');
        expect(
          (await store.missions.getById('mock-api-45'))?.progress,
          MissionProgress.inProgress,
        );
        await expectLater(
          store.submitMissionEvidence(id: 'mock-api-45', note: 'short'),
          throwsFormatException,
        );
        await store.submitMissionEvidence(
          id: 'mock-api-45',
          note: 'README dan screenshot hasil latihan mock API',
        );
        final complete = await store.markMissionCompletedByUser('mock-api-45');
        expect(complete.progress, MissionProgress.completed);
      },
    );
  });

  testWidgets(
    'search result reaches Skill Match, application approval and tracking',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = ProductWorkflowStore.demo();
      addTearDown(store.dispose);
      await tester.pumpWidget(
        MaterialApp(
          initialRoute: SkillBridgeRouteNames.opportunitySearch,
          onGenerateRoute: (settings) =>
              SkillBridgeRoutes.onGenerateRoute(settings, store: store),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Frontend Engineer — Internship'), findsOneWidget);
      await tester.ensureVisible(find.text('Lihat detail peluang').first);
      await tester.tap(find.text('Lihat detail peluang').first);
      await tester.pumpAndSettle();
      // The route title is available regardless of scroll position.
      expect(find.text('Detail peluang'), findsOneWidget);
      expect(find.text('INFORMASI POSISI'), findsOneWidget);
      await tester.ensureVisible(find.text('Lihat Skill Match'));
      await tester.tap(find.text('Lihat Skill Match'));
      await tester.pumpAndSettle();
      expect(find.text('BELUM ADA BUKTI'), findsNWidgets(2));
      await tester.ensureVisible(find.text('Siapkan draf lamaran demo'));
      await tester.tap(find.text('Siapkan draf lamaran demo'));
      await tester.pumpAndSettle();
      expect(find.text('DRAF DEMO · TIDAK DIKIRIM OTOMATIS'), findsOneWidget);
      await tester.ensureVisible(find.text('Tinjau persetujuan'));
      await tester.tap(find.text('Tinjau persetujuan'));
      await tester.pumpAndSettle();
      expect(find.text('Setujui penyimpanan draf.'), findsOneWidget);
      await tester.ensureVisible(find.text('Edit usulan'));
      await tester.tap(find.text('Edit usulan'));
      await tester.pumpAndSettle();
      expect(find.text('Edit usulanmu.'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).first,
        'Simpan draf setelah saya meninjau setiap isi dan label lampiran.',
      );
      await tester.tap(find.text('Simpan & tinjau ulang'));
      await tester.pumpAndSettle();
      expect(find.text('Usulan diedit · menunggu keputusan'), findsOneWidget);
      await tester.ensureVisible(find.text('Setujui & simpan draf'));
      await tester.tap(find.text('Setujui & simpan draf'));
      await tester.pumpAndSettle();
      expect(find.text('Pelacakan lamaran.'), findsOneWidget);
      expect(find.text('DISETUJUI · SIAP DIKIRIM'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'mission approval does not finish mission; rejection is retained',
    (tester) async {
      final store = ProductWorkflowStore.demo();
      addTearDown(store.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: MissionDetailScreen(store: store, missionId: 'mock-api-45'),
          onGenerateRoute: (settings) =>
              SkillBridgeRoutes.onGenerateRoute(settings, store: store),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Menunggu persetujuan'), findsOneWidget);
      await tester.ensureVisible(find.text('Tinjau usulan misi'));
      await tester.tap(find.text('Tinjau usulan misi'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tolak usulan'));
      await tester.tap(find.text('Tolak usulan'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Jadwalkan ulang dahulu',
      );
      await tester.tap(find.text('Simpan penolakan'));
      await tester.pumpAndSettle();
      final savedDecision = await store.approvals.getById('mission-mock-api');
      expect(savedDecision?.decision, ApprovalDecision.rejected);
      expect(savedDecision?.rejectionReason, 'Jadwalkan ulang dahulu');
    },
  );

  testWidgets(
    'search empty state, invalid form, and mobile widths recover cleanly',
    (tester) async {
      final store = ProductWorkflowStore.demo();
      addTearDown(store.dispose);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final size in const [
        Size(360, 800),
        Size(390, 844),
        Size(430, 932),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(home: OpportunitySearchScreen(store: store)),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'search layout at $size',
        );
      }
      await tester.enterText(
        find.byType(TextField).first,
        'no matching opportunity',
      );
      await tester.tap(find.byTooltip('Cari'));
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada hasil'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: ApplicationAssistantScreen(
            store: store,
            opportunityId: 'jadiin-frontend-intern',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), 'not-an-email');
      await tester.tap(find.text('Tinjau persetujuan'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

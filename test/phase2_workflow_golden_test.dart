// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/features/applications/presentation/application_workflow_screens.dart';
import 'package:skillbridge_flutter/features/applications/domain/application.dart';
import 'package:skillbridge_flutter/features/missions/presentation/mission_workflow_screens.dart';
import 'package:skillbridge_flutter/features/opportunities/presentation/opportunity_workflow_screens.dart';
import 'package:skillbridge_flutter/features/shared/product_workflow_store.dart';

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

  testWidgets('Phase 2 workflow screen snapshots at 390 by 844', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> snapshot(Widget screen, String name) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF8F5EE),
            fontFamily: 'PlusJakartaSans',
          ),
          home: screen,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    }

    final store = ProductWorkflowStore.demo(
      clock: () => DateTime(2026, 12, 16, 9, 41),
    );
    addTearDown(store.dispose);
    await snapshot(
      OpportunitySearchScreen(store: store),
      'phase2_opportunity_search_390',
    );
    await snapshot(
      OpportunityDetailScreen(
        store: store,
        opportunityId: 'jadiin-frontend-intern',
      ),
      'phase2_opportunity_detail_390',
    );
    await snapshot(
      SkillMatchingScreen(
        store: store,
        opportunityId: 'jadiin-frontend-intern',
      ),
      'phase2_skill_match_390',
    );
    await snapshot(
      ApplicationAssistantScreen(
        store: store,
        opportunityId: 'jadiin-frontend-intern',
      ),
      'phase2_application_assistant_390',
    );
    await snapshot(
      MissionDetailScreen(store: store, missionId: 'mock-api-45'),
      'phase2_mission_detail_390',
    );
    await snapshot(
      MissionApprovalScreen(
        store: store,
        approvalId: 'mission-mock-api',
        missionId: 'mock-api-45',
      ),
      'phase2_mission_approval_390',
    );
    await snapshot(
      ApplicationApprovalScreen(
        store: store,
        approvalId: 'application-save-draft',
      ),
      'phase2_application_approval_390',
    );
    await snapshot(
      ApplicationTrackingScreen(store: store),
      'phase2_application_tracking_empty_390',
    );
    final application = await store.saveApplicationDraft(
      const ApplicationDraftInput(
        opportunityId: 'jadiin-frontend-intern',
        fullName: 'Nadia Putri',
        email: 'nadia@example.com',
        coverLetter: 'Contoh lokal untuk screenshot saja.',
        cvLabel: 'CV contoh lokal',
        supportingDocumentLabels: ['Portofolio contoh'],
      ),
    );
    await store.markApplicationReady(application.id);
    await snapshot(
      ApplicationTrackingScreen(store: store, applicationId: application.id),
      'phase2_application_tracking_ready_390',
    );
  });
}

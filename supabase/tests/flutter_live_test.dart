import 'dart:async';
// Only invoked by live.mjs with a one-use test identity, never by the app.
import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skillbridge_flutter/features/backend/auth_service.dart';
import 'package:skillbridge_flutter/features/backend/backend_services.dart';
import 'package:skillbridge_flutter/features/backend/supabase_workflow_repositories.dart';
import 'package:skillbridge_flutter/features/opportunities/domain/opportunity.dart';
import 'package:skillbridge_flutter/features/applications/domain/application.dart';

void main() {
  test('Flutter Supabase client round trip', () async {
    final env = Platform.environment;
    final client = SupabaseClient(
      env['SUPABASE_URL']!,
      env['SUPABASE_PUBLISHABLE_KEY']!,
    );
    addTearDown(client.dispose);
    final auth = AuthService(client);
    await auth.signIn(
      email: env['AUDIT_USER']!,
      password: env['AUDIT_PASSWORD']!,
    );
    expect(auth.currentUser?.id == env['AUDIT_UID'], true);
    final session = jsonEncode(client.auth.currentSession!.toJson());
    await client.auth.recoverSession(session);
    expect(auth.currentUser?.id == env['AUDIT_UID'], true);
    final profile = ProfileService(client);
    await profile.updateMine({'display_name': 'Flutter Test'});
    expect((await profile.getMine())['display_name'], 'Flutter Test');
    final goals = CareerGoalService(client);
    await goals.saveActive('Flutter developer', requiredSkills: ['Flutter']);
    expect((await goals.list()).where((g) => g['is_active'] == true).length, 1);
    final skills = SkillsService(client);
    await skills.save({'skill_name': 'Flutter', 'proficiency': 2});
    await skills.save({'skill_name': 'Flutter', 'proficiency': 3});
    expect((await skills.mine()).single['proficiency'], 3);
    final id = env['AUDIT_JOB']!;
    final jobs = SupabaseOpportunityRepository(client);
    await jobs.setSaved(id, true);
    expect(
      (await jobs.search(const OpportunityQuery(savedOnly: true))).single.id,
      id,
    );
    expect(
      (await OpportunityService(client).saved()).single['opportunities']['id'],
      id,
    );
    await jobs.setSaved(id, false);
    final notices = NotificationService(client);
    final ready = Completer<void>();
    final update = notices
        .watch(
          onStatus: (s) {
            stdout.writeln('Realtime state ${s.name}');
            if (s == RealtimeSubscribeStatus.subscribed && !ready.isCompleted) {
              ready.complete();
            }
          },
        )
        .firstWhere((rows) => rows.any((e) => e['type'] == 'applications'))
        .timeout(const Duration(seconds: 30))
        .then((v) => v.isNotEmpty, onError: (_) => false);
    await ready.future.timeout(const Duration(seconds: 15), onTimeout: () {});
    final applications = SupabaseApplicationRepository(client);
    final draft = ApplicationDraftInput(
      opportunityId: id,
      fullName: 'Flutter Test',
      email: env['AUDIT_USER']!,
      coverLetter: 'This is a demonstration of an application draft only.',
      cvLabel: 'DEMO',
      supportingDocumentLabels: const [],
    );
    await applications.saveDraft(draft);
    await applications.saveDraft(draft);
    expect((await applications.list()).length, 1);
    expect(
      (await ApplicationService(
        client,
      ).list()).single['application_events'].length,
      1,
    );
    final changes = await update;
    stdout.writeln('Realtime delivered $changes');
    await notices.markRead((await notices.list()).first['id']);
    expect((await notices.list()).first['read_at'], isNotNull);
    expect(await CareerAgentService(client).health(), true);
    await SkillAnalysisService(client).create();
    expect(
      (await SkillAnalysisService(
        client,
      ).history()).single['skill_assessment_items'].length,
      1,
    );
    final response = await RoadmapService(client).requestGeneration(
      'Buat roadmap dua langkah dengan generate_career_roadmap.',
    );
    final agent = CareerAgentService(client);
    expect((await agent.recent()).isNotEmpty, true);
    final req = (await agent.pending()).single;
    expect(response['pending_actions'].length, 1);
    await agent.decideAction(
      actionId: req['id'],
      decision: 'approve',
      version: req['updated_at'],
    );
    final step = (await RoadmapService(
      client,
    ).list()).single['roadmap_milestones'].first;
    await RoadmapService(client).updateMilestone(step['id'], 'completed');
    expect(
      (await RoadmapService(
        client,
      ).list()).single['roadmap_milestones'].first['status'],
      'completed',
    );
    expect(changes, true);
    expect(ready.isCompleted, true);
    await auth.signOut();
    expect(auth.currentUser, isNull);
  }, timeout: const Timeout(Duration(minutes: 4)));
}

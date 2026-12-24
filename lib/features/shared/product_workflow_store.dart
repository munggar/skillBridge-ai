import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../agent/careerbridge_agent_service.dart';
import '../applications/data/local_application_repository.dart';
import '../applications/domain/application.dart';
import '../applications/domain/application_repository.dart';
import '../approvals/data/local_approval_repository.dart';
import '../approvals/domain/approval.dart';
import '../approvals/domain/approval_repository.dart';
import '../missions/data/local_mission_repository.dart';
import '../missions/domain/mission.dart';
import '../missions/domain/mission_repository.dart';
import '../opportunities/data/local_opportunity_repository.dart';
import '../opportunities/data/local_skill_evidence_repository.dart';
import '../opportunities/domain/opportunity_repository.dart';
import '../opportunities/domain/skill_evidence_repository.dart';
import '../backend/supabase_workflow_repositories.dart';

class ProductWorkflowStore extends ChangeNotifier {
  ProductWorkflowStore({
    required this.opportunities,
    required this.skillEvidence,
    required this.applications,
    required this.missions,
    required this.approvals,
    required this.profileContext,
    required this.clock,
  });

  factory ProductWorkflowStore.demo({DateTime Function()? clock}) {
    final now = clock ?? DateTime.now;
    return ProductWorkflowStore(
      opportunities: LocalOpportunityRepository(),
      skillEvidence: LocalSkillEvidenceRepository(),
      applications: LocalApplicationRepository(clock: now),
      missions: LocalMissionRepository(),
      approvals: LocalApprovalRepository(clock: now),
      profileContext: const UserProfileContext(
        userId: 'demo-nadia',
        displayName: 'Nadia Putri',
        targetRole: 'Frontend Engineer',
        consentGranted: false,
      ),
      clock: now,
    );
  }

  factory ProductWorkflowStore.connected(
    SupabaseClient client, {
    DateTime Function()? clock,
  }) {
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('A signed-in user is required for connected mode.');
    }
    return ProductWorkflowStore(
      opportunities: SupabaseOpportunityRepository(client),
      skillEvidence: SupabaseSkillEvidenceRepository(client),
      applications: SupabaseApplicationRepository(client),
      missions: const EmptyMissionRepository(),
      approvals: const EmptyApprovalRepository(),
      profileContext: UserProfileContext(
        userId: user.id,
        displayName:
            '${user.userMetadata?['name'] ?? user.email ?? 'Pengguna'}',
        targetRole: 'Tujuan karier tersimpan di Supabase',
        consentGranted: true,
      ),
      clock: clock ?? DateTime.now,
    );
  }

  final OpportunityRepository opportunities;
  final SkillEvidenceRepository skillEvidence;
  bool get connected => applications is SupabaseApplicationRepository;
  final ApplicationRepository applications;
  final MissionRepository missions;
  final ApprovalRepository approvals;
  final UserProfileContext profileContext;
  final DateTime Function() clock;

  Future<bool> isSaved(String opportunityId) async =>
      (await opportunities.savedOpportunityIds()).contains(opportunityId);

  Future<bool> toggleSaved(String opportunityId) async {
    final saved = await isSaved(opportunityId);
    await opportunities.setSaved(opportunityId, !saved);
    notifyListeners();
    return !saved;
  }

  Future<ApplicationRecord> saveApplicationDraft(
    ApplicationDraftInput input,
  ) async {
    final result = await applications.saveDraft(input);
    notifyListeners();
    return result;
  }

  Future<ApplicationRecord> markApplicationReady(String id) async {
    final result = await applications.markReady(id);
    notifyListeners();
    return result;
  }

  Future<HumanApprovalRecord> editApproval(
    String id,
    String recommendation,
  ) async {
    final result = await approvals.edit(id, recommendation);
    notifyListeners();
    return result;
  }

  Future<HumanApprovalRecord> rejectApproval(
    String id, {
    String? reason,
  }) async {
    final result = await approvals.reject(id, reason: reason);
    notifyListeners();
    return result;
  }

  Future<HumanApprovalRecord> approveRecommendation(String id) async {
    final pending = await approvals.getById(id);
    if (pending == null) {
      throw ArgumentError.value(id, 'id', 'Approval not found');
    }
    final result = await approvals.approve(id);
    if (result.kind == ApprovalKind.mission) {
      await missions.start(result.subjectId);
    } else {
      final application = await applications.forOpportunity(result.subjectId);
      if (application != null) await applications.markReady(application.id);
    }
    notifyListeners();
    return result;
  }

  Future<CareerMission> startMission(String id) async {
    final result = await missions.start(id);
    notifyListeners();
    return result;
  }

  Future<CareerMission> submitMissionEvidence({
    required String id,
    required String note,
  }) async {
    final result = await missions.submitEvidence(id: id, note: note);
    notifyListeners();
    return result;
  }

  Future<CareerMission> markMissionCompletedByUser(String id) async {
    final result = await missions.markUserCompleted(id);
    notifyListeners();
    return result;
  }
}

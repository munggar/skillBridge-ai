import '../approvals/domain/approval.dart';
import '../missions/domain/mission.dart';
import '../opportunities/domain/opportunity.dart';

class UserProfileContext {
  const UserProfileContext({
    required this.userId,
    required this.displayName,
    required this.targetRole,
    required this.consentGranted,
  });

  final String userId;
  final String displayName;
  final String targetRole;
  final bool consentGranted;
}

class SkillContext {
  const SkillContext({required this.observations});
  final List<SkillEvidence> observations;
}

class OpportunityRequirementsContext {
  const OpportunityRequirementsContext({required this.requirements});
  final List<SkillRequirement> requirements;
}

class CareerBridgeAgentRequest {
  const CareerBridgeAgentRequest({
    required this.profile,
    required this.skills,
    required this.opportunityRequirements,
    required this.mission,
  });

  final UserProfileContext profile;
  final SkillContext skills;
  final OpportunityRequirementsContext opportunityRequirements;
  final CareerMission mission;
}

class AgentRecommendationOutput {
  const AgentRecommendationOutput({
    required this.title,
    required this.recommendation,
    required this.rationale,
    required this.evidenceReferences,
    required this.origin,
  });

  final String title;
  final String recommendation;
  final String rationale;
  final List<String> evidenceReferences;
  final RecommendationOrigin origin;
}

/// Contract only. No local stub is provided. A real implementation must be
/// configured before the app can request an AI recommendation.
abstract interface class CareerBridgeAgentService {
  Future<AgentRecommendationOutput> recommend(CareerBridgeAgentRequest request);
}

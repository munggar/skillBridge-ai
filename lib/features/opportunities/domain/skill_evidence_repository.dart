import 'opportunity.dart';

abstract interface class SkillEvidenceRepository {
  Future<List<SkillEvidence>> listForCurrentProfile();
}

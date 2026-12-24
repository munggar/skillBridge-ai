import 'opportunity.dart';

class SkillMatchingService {
  const SkillMatchingService();

  List<SkillMatchCriterion> compare({
    required Opportunity opportunity,
    required List<SkillEvidence> evidence,
  }) => opportunity.requirements
      .map((requirement) {
        final matchingEvidence = evidence
            .where(
              (item) =>
                  _normalize(item.skillName) == _normalize(requirement.name),
            )
            .toList(growable: false);
        if (matchingEvidence.isEmpty) {
          return SkillMatchCriterion(
            requirement: requirement,
            evidence: const [],
            status: SkillMatchStatus.missing,
            explanation: 'Belum ada bukti yang mendukung kebutuhan ini.',
          );
        }
        final direct = matchingEvidence.any(
          (item) => item.strength == SkillEvidenceStrength.direct,
        );
        return SkillMatchCriterion(
          requirement: requirement,
          evidence: matchingEvidence,
          status: direct
              ? SkillMatchStatus.supported
              : SkillMatchStatus.partial,
          explanation: direct
              ? 'Ada artefak yang secara langsung menunjukkan praktik ini.'
              : 'Artefak terkait, tetapi belum membuktikan praktik secara langsung.',
        );
      })
      .toList(growable: false);

  String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
}

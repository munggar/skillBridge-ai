import '../domain/opportunity.dart';
import '../domain/skill_evidence_repository.dart';

class LocalSkillEvidenceRepository implements SkillEvidenceRepository {
  static const sampleEvidence = <SkillEvidence>[
    SkillEvidence(
      id: 'landing-html',
      skillName: 'HTML, CSS, JavaScript',
      artifactTitle: 'Landing Kampus',
      dateLabel: '02 Des 2026',
      summary: 'Landing page responsif dengan HTML dan CSS.',
      strength: SkillEvidenceStrength.direct,
      isSample: true,
    ),
    SkillEvidence(
      id: 'dashboard-html',
      skillName: 'HTML, CSS, JavaScript',
      artifactTitle: 'Dashboard Kampus',
      dateLabel: '08 Des 2026',
      summary: 'Filter JavaScript berjalan pada dataset statis.',
      strength: SkillEvidenceStrength.direct,
      isSample: true,
    ),
    SkillEvidence(
      id: 'landing-responsive',
      skillName: 'UI responsif',
      artifactTitle: 'Landing Kampus',
      dateLabel: '02 Des 2026',
      summary:
          'Layout menunjukkan beberapa breakpoint; minat belum dikonfirmasi.',
      strength: SkillEvidenceStrength.related,
      isSample: true,
    ),
  ];

  @override
  Future<List<SkillEvidence>> listForCurrentProfile() async => sampleEvidence;
}

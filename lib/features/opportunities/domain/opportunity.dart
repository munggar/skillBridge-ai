enum OpportunityType { internship, fullTime, contract }

enum OpportunitySourceKind { figmaSnapshot, sampleTemplate, externalProvider }

class SkillRequirement {
  const SkillRequirement({
    required this.name,
    required this.importance,
    required this.description,
  });

  final String name;
  final String importance;
  final String description;
}

class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.company,
    required this.type,
    required this.location,
    required this.categories,
    required this.summary,
    required this.description,
    required this.responsibilities,
    required this.requirements,
    required this.qualifications,
    required this.deadline,
    required this.applicationMethod,
    required this.sourceKind,
    required this.sourceLabel,
    required this.checkedAt,
    this.sourceUrl,
  });

  final String id;
  final String title;
  final String company;
  final OpportunityType type;
  final String location;
  final Set<String> categories;
  final String summary;
  final String description;
  final List<String> responsibilities;
  final List<SkillRequirement> requirements;
  final List<String> qualifications;
  final DateTime? deadline;
  final String applicationMethod;
  final OpportunitySourceKind sourceKind;
  final String sourceLabel;
  final DateTime checkedAt;
  final String? sourceUrl;

  String get typeLabel => switch (type) {
    OpportunityType.internship => 'Magang',
    OpportunityType.fullTime => 'Penuh waktu',
    OpportunityType.contract => 'Kontrak / proyek',
  };
}

class OpportunityQuery {
  const OpportunityQuery({
    this.text = '',
    this.type,
    this.location,
    this.category,
    this.savedOnly = false,
  });

  final String text;
  final OpportunityType? type;
  final String? location;
  final String? category;
  final bool savedOnly;
}

enum SkillEvidenceStrength { direct, related }

class SkillEvidence {
  const SkillEvidence({
    required this.id,
    required this.skillName,
    required this.artifactTitle,
    required this.dateLabel,
    required this.summary,
    required this.strength,
    required this.isSample,
  });

  final String id;
  final String skillName;
  final String artifactTitle;
  final String dateLabel;
  final String summary;
  final SkillEvidenceStrength strength;
  final bool isSample;
}

class SkillMatchCriterion {
  const SkillMatchCriterion({
    required this.requirement,
    required this.evidence,
    required this.status,
    required this.explanation,
  });

  final SkillRequirement requirement;
  final List<SkillEvidence> evidence;
  final SkillMatchStatus status;
  final String explanation;
}

enum SkillMatchStatus { supported, partial, missing }

enum MissionProgress { notStarted, inProgress, evidenceSubmitted, completed }

class CareerMission {
  const CareerMission({
    required this.id,
    required this.title,
    required this.targetRole,
    required this.rationale,
    required this.description,
    required this.objectives,
    required this.requiredEvidence,
    required this.durationMinutes,
    required this.progress,
    required this.evidenceNote,
    required this.isSample,
  });

  final String id;
  final String title;
  final String targetRole;
  final String rationale;
  final String description;
  final List<String> objectives;
  final List<String> requiredEvidence;
  final int durationMinutes;
  final MissionProgress progress;
  final String? evidenceNote;
  final bool isSample;

  CareerMission copyWith({
    MissionProgress? progress,
    String? evidenceNote,
    bool clearEvidenceNote = false,
  }) => CareerMission(
    id: id,
    title: title,
    targetRole: targetRole,
    rationale: rationale,
    description: description,
    objectives: objectives,
    requiredEvidence: requiredEvidence,
    durationMinutes: durationMinutes,
    progress: progress ?? this.progress,
    evidenceNote: clearEvidenceNote ? null : evidenceNote ?? this.evidenceNote,
    isSample: isSample,
  );
}

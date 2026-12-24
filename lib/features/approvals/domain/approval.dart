enum ApprovalKind { mission, application }

enum ApprovalDecision { pending, approved, edited, rejected }

enum RecommendationOrigin { sampleFixture, agentService }

class HumanApprovalRecord {
  const HumanApprovalRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.subjectId,
    required this.recommendation,
    required this.rationale,
    required this.evidenceReferences,
    required this.origin,
    required this.decision,
    required this.updatedAt,
    this.rejectionReason,
  });

  final String id;
  final ApprovalKind kind;
  final String title;
  final String subjectId;
  final String recommendation;
  final String rationale;
  final List<String> evidenceReferences;
  final RecommendationOrigin origin;
  final ApprovalDecision decision;
  final DateTime updatedAt;
  final String? rejectionReason;

  HumanApprovalRecord copyWith({
    String? recommendation,
    ApprovalDecision? decision,
    DateTime? updatedAt,
    String? rejectionReason,
    bool clearRejectionReason = false,
  }) => HumanApprovalRecord(
    id: id,
    kind: kind,
    title: title,
    subjectId: subjectId,
    recommendation: recommendation ?? this.recommendation,
    rationale: rationale,
    evidenceReferences: evidenceReferences,
    origin: origin,
    decision: decision ?? this.decision,
    updatedAt: updatedAt ?? this.updatedAt,
    rejectionReason: clearRejectionReason
        ? null
        : rejectionReason ?? this.rejectionReason,
  );
}

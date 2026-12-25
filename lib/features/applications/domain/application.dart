enum ApplicationStatus {
  draft,
  readyToSubmit,
  submitted,
  underReview,
  interview,
  accepted,
  rejected,
  withdrawn,
}

extension ApplicationStatusLabel on ApplicationStatus {
  String get label => switch (this) {
    ApplicationStatus.draft => 'Draf',
    ApplicationStatus.readyToSubmit => 'Disetujui · siap dikirim',
    ApplicationStatus.submitted => 'Sudah dikirim',
    ApplicationStatus.underReview => 'Sedang ditinjau',
    ApplicationStatus.interview => 'Wawancara',
    ApplicationStatus.accepted => 'Diterima',
    ApplicationStatus.rejected => 'Ditolak',
    ApplicationStatus.withdrawn => 'Ditarik',
  };

  bool get requiresExternalEvidence => switch (this) {
    ApplicationStatus.draft ||
    ApplicationStatus.withdrawn ||
    ApplicationStatus.readyToSubmit => false,
    _ => true,
  };
}

class ApplicationStatusEvent {
  const ApplicationStatusEvent({
    required this.status,
    required this.recordedAt,
    required this.note,
    this.evidenceReference,
  });

  final ApplicationStatus status;
  final DateTime recordedAt;
  final String note;
  final String? evidenceReference;
}

class ApplicationRecord {
  const ApplicationRecord({
    required this.id,
    required this.opportunityId,
    required this.fullName,
    required this.email,
    required this.coverLetter,
    required this.cvLabel,
    required this.supportingDocumentLabels,
    required this.status,
    required this.history,
    required this.updatedAt,
    this.cvPath,
  });

  final String id;
  final String opportunityId;
  final String fullName;
  final String email;
  final String coverLetter;
  final String? cvLabel;
  final List<String> supportingDocumentLabels;
  final ApplicationStatus status;
  final List<ApplicationStatusEvent> history;
  final DateTime updatedAt;
  final String? cvPath;

  ApplicationRecord copyWith({
    String? fullName,
    String? email,
    String? coverLetter,
    String? cvLabel,
    List<String>? supportingDocumentLabels,
    ApplicationStatus? status,
    List<ApplicationStatusEvent>? history,
    DateTime? updatedAt,
    String? cvPath,
  }) => ApplicationRecord(
    id: id,
    opportunityId: opportunityId,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    coverLetter: coverLetter ?? this.coverLetter,
    cvLabel: cvLabel ?? this.cvLabel,
    supportingDocumentLabels:
        supportingDocumentLabels ?? this.supportingDocumentLabels,
    status: status ?? this.status,
    history: history ?? this.history,
    updatedAt: updatedAt ?? this.updatedAt,
    cvPath: cvPath ?? this.cvPath,
  );
}

class ApplicationDraftInput {
  const ApplicationDraftInput({
    this.resumePath,
    this.newAttachmentPaths = const [],
    required this.opportunityId,
    required this.fullName,
    required this.email,
    required this.coverLetter,
    required this.cvLabel,
    required this.supportingDocumentLabels,
  });

  final String opportunityId;
  final String fullName;
  final String email;
  final String coverLetter;
  final String? cvLabel;
  final List<String> supportingDocumentLabels;

  final String? resumePath;
  final List<String> newAttachmentPaths;
  List<String> validate() {
    final errors = <String>[];
    if (fullName.trim().isEmpty) errors.add('Masukkan nama lengkap.');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim())) {
      errors.add('Masukkan alamat email yang valid.');
    }
    if (coverLetter.trim().isEmpty) errors.add('Lengkapi surat pengantar.');
    if (cvLabel == null || cvLabel!.trim().isEmpty) {
      errors.add('Pilih CV untuk draf.');
    }
    return errors;
  }
}

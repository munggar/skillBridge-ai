import '../domain/application.dart';
import '../domain/application_repository.dart';

class LocalApplicationRepository implements ApplicationRepository {
  LocalApplicationRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;
  final DateTime Function() _clock;
  final Map<String, ApplicationRecord> _records = {};
  var _nextId = 1;

  @override
  Future<List<ApplicationRecord>> list() async {
    final result = _records.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(result);
  }

  @override
  Future<ApplicationRecord?> getById(String id) async => _records[id];

  @override
  Future<ApplicationRecord?> forOpportunity(String opportunityId) async {
    for (final record in _records.values) {
      if (record.opportunityId == opportunityId) return record;
    }
    return null;
  }

  @override
  Future<ApplicationRecord> saveDraft(ApplicationDraftInput input) async {
    final errors = input.validate();
    if (errors.isNotEmpty) throw FormatException(errors.join('\n'));
    final now = _clock();
    final existing = await forOpportunity(input.opportunityId);
    final record = ApplicationRecord(
      id: existing?.id ?? 'local-application-${_nextId++}',
      opportunityId: input.opportunityId,
      fullName: input.fullName.trim(),
      email: input.email.trim(),
      coverLetter: input.coverLetter.trim(),
      cvLabel: input.cvLabel,
      supportingDocumentLabels: List.unmodifiable(
        input.supportingDocumentLabels,
      ),
      status: ApplicationStatus.draft,
      history: [
        ...?existing?.history,
        ApplicationStatusEvent(
          status: ApplicationStatus.draft,
          recordedAt: now,
          note: existing == null
              ? 'Draf disimpan secara lokal. Tidak ada lamaran yang dikirim.'
              : 'Draf lokal diperbarui oleh pengguna.',
        ),
      ],
      updatedAt: now,
    );
    _records[record.id] = record;
    return record;
  }

  @override
  Future<ApplicationRecord> markReady(String id) async {
    final current = _require(id);
    if (current.fullName.trim().isEmpty ||
        current.email.trim().isEmpty ||
        current.coverLetter.trim().isEmpty ||
        (current.cvLabel?.trim().isEmpty ?? true)) {
      throw const FormatException(
        'Lengkapi informasi wajib sebelum menandai siap.',
      );
    }
    final now = _clock();
    final updated = current.copyWith(
      status: ApplicationStatus.readyToSubmit,
      updatedAt: now,
      history: [
        ...current.history,
        ApplicationStatusEvent(
          status: ApplicationStatus.readyToSubmit,
          recordedAt: now,
          note: 'Draf lengkap dan ditandai siap oleh pengguna; belum dikirim.',
        ),
      ],
    );
    _records[id] = updated;
    return updated;
  }

  @override
  Future<ApplicationRecord> recordExternalStatus({
    required String id,
    required ApplicationStatus status,
    required String evidenceReference,
    required String note,
  }) async {
    if (!status.requiresExternalEvidence || evidenceReference.trim().isEmpty) {
      throw ArgumentError(
        'Status employer requires a non-empty external evidence reference.',
      );
    }
    final current = _require(id);
    final now = _clock();
    final updated = current.copyWith(
      status: status,
      updatedAt: now,
      history: [
        ...current.history,
        ApplicationStatusEvent(
          status: status,
          recordedAt: now,
          note: note,
          evidenceReference: evidenceReference.trim(),
        ),
      ],
    );
    _records[id] = updated;
    return updated;
  }

  ApplicationRecord _require(String id) =>
      _records[id] ??
      (throw ArgumentError.value(id, 'id', 'Application not found'));
}

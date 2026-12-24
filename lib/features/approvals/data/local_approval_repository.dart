import '../domain/approval.dart';
import '../domain/approval_repository.dart';

class LocalApprovalRepository implements ApprovalRepository {
  LocalApprovalRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    final now = _clock();
    _records.addAll({
      for (final record in [
        HumanApprovalRecord(
          id: 'mission-mock-api',
          kind: ApprovalKind.mission,
          subjectId: 'mock-api-45',
          title: 'Setujui rencana belajar.',
          recommendation: 'Mock API · 45 menit · tiga skenario',
          rationale: 'Dashboard Kampus memakai data statis; belum ada bukti integrasi API.',
          evidenceReferences: const ['Dashboard Kampus · 08 Des 2026'],
          origin: RecommendationOrigin.sampleFixture,
          decision: ApprovalDecision.pending,
          updatedAt: now,
        ),
        HumanApprovalRecord(
          id: 'application-save-draft',
          kind: ApprovalKind.application,
          subjectId: 'jadiin-frontend-intern',
          title: 'Setujui penyimpanan draf.',
          recommendation:
              'Simpan surat dan daftar lampiran contoh ke pelacakan lokal.',
          rationale: 'Persetujuan ini hanya menyimpan salinan draf. Tidak mengirim email, formulir, atau kontak ke perusahaan.',
          evidenceReferences: const ['Draf lamaran lokal'],
          origin: RecommendationOrigin.sampleFixture,
          decision: ApprovalDecision.pending,
          updatedAt: now,
        ),
      ])
        record.id: record,
    });
  }

  final DateTime Function() _clock;
  final Map<String, HumanApprovalRecord> _records = {};

  @override
  Future<List<HumanApprovalRecord>> list() async =>
      List.unmodifiable(_records.values);

  @override
  Future<HumanApprovalRecord?> getById(String id) async => _records[id];

  @override
  Future<HumanApprovalRecord> edit(String id, String recommendation) async {
    if (recommendation.trim().isEmpty) {
      throw const FormatException('Isi usulan sebelum menyimpan perubahan.');
    }
    final current = _requirePending(id);
    final updated = current.copyWith(
      recommendation: recommendation.trim(),
      decision: ApprovalDecision.edited,
      updatedAt: _clock(),
      clearRejectionReason: true,
    );
    _records[id] = updated;
    return updated;
  }

  @override
  Future<HumanApprovalRecord> approve(String id) async {
    final current = _records[id];
    if (current == null ||
        current.decision == ApprovalDecision.rejected ||
        current.decision == ApprovalDecision.approved) {
      throw StateError('This approval can no longer be approved.');
    }
    final updated = current.copyWith(
      decision: ApprovalDecision.approved,
      updatedAt: _clock(),
      clearRejectionReason: true,
    );
    _records[id] = updated;
    return updated;
  }

  @override
  Future<HumanApprovalRecord> reject(String id, {String? reason}) async {
    final current = _requirePending(id);
    final updated = current.copyWith(
      decision: ApprovalDecision.rejected,
      rejectionReason: reason?.trim(),
      updatedAt: _clock(),
    );
    _records[id] = updated;
    return updated;
  }

  HumanApprovalRecord _requirePending(String id) {
    final current = _records[id];
    if (current == null ||
        current.decision == ApprovalDecision.approved ||
        current.decision == ApprovalDecision.rejected) {
      throw StateError('This approval is no longer pending.');
    }
    return current;
  }
}

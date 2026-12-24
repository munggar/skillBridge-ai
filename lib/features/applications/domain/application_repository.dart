import 'application.dart';

abstract interface class ApplicationRepository {
  Future<List<ApplicationRecord>> list();
  Future<ApplicationRecord?> getById(String id);
  Future<ApplicationRecord?> forOpportunity(String opportunityId);
  Future<ApplicationRecord> saveDraft(ApplicationDraftInput input);
  Future<ApplicationRecord> markReady(String id);

  /// Employer-originated states require an external reference supplied by a
  /// real integration or an explicitly attached user-provided record.
  Future<ApplicationRecord> recordExternalStatus({
    required String id,
    required ApplicationStatus status,
    required String evidenceReference,
    required String note,
  });
}

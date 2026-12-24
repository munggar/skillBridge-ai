import 'approval.dart';

abstract interface class ApprovalRepository {
  Future<List<HumanApprovalRecord>> list();
  Future<HumanApprovalRecord?> getById(String id);
  Future<HumanApprovalRecord> edit(String id, String recommendation);
  Future<HumanApprovalRecord> approve(String id);
  Future<HumanApprovalRecord> reject(String id, {String? reason});
}

import 'opportunity.dart';

abstract interface class OpportunityRepository {
  Future<List<Opportunity>> search(OpportunityQuery query);
  Future<Opportunity?> getById(String id);
  Future<Set<String>> savedOpportunityIds();
  Future<void> setSaved(String opportunityId, bool saved);
}

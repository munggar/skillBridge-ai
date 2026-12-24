import 'mission.dart';

abstract interface class MissionRepository {
  Future<List<CareerMission>> list();
  Future<CareerMission?> getById(String id);
  Future<CareerMission> start(String id);
  Future<CareerMission> submitEvidence({
    required String id,
    required String note,
  });
  Future<CareerMission> markUserCompleted(String id);
}

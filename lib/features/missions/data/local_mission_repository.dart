import '../domain/mission.dart';
import '../domain/mission_repository.dart';

class LocalMissionRepository implements MissionRepository {
  LocalMissionRepository() {
    _missions.addAll({for (final item in samples) item.id: item});
  }
  final Map<String, CareerMission> _missions = {};

  static const samples = <CareerMission>[
    CareerMission(
      id: 'mock-api-45',
      title: 'Latihan integrasi API',
      targetRole: 'Frontend Engineer',
      rationale: 'Dashboard Kampus (08 Des 2026) masih memakai data statis dan belum menunjukkan integrasi API.',
      description: 'Latih alur data dan state antarmuka dengan API mock. Tidak membuat request ke layanan eksternal.',
      objectives: [
        'Baca respons JSON contoh.',
        'Tangani loading, empty, success, dan error.',
        'Dokumentasikan batasan data mock.',
      ],
      requiredEvidence: [
        'Perubahan kode atau tangkapan layar.',
        'README yang menjelaskan skenario dan hasil.',
        'Catatan bahwa API masih mock.',
      ],
      durationMinutes: 45,
      progress: MissionProgress.notStarted,
      evidenceNote: null,
      isSample: true,
    ),
    CareerMission(
      id: 'json-map-25',
      title: 'Petakan JSON dan alur error',
      targetRole: 'Frontend Engineer',
      rationale:
          'Alternatif 25 menit untuk menutup gap API pada lingkup kecil.',
      description: 'Petakan struktur JSON dan rancang satu alur error tanpa mengklaim integrasi jaringan.',
      objectives: [
        'Baca skema JSON contoh.',
        'Tulis satu state error yang dapat dipulihkan.',
      ],
      requiredEvidence: [
        'Skema atau catatan pemetaan.',
        'Screenshot state error atau pengujian.',
      ],
      durationMinutes: 25,
      progress: MissionProgress.notStarted,
      evidenceNote: null,
      isSample: true,
    ),
    CareerMission(
      id: 'audit-mock-35',
      title: 'Audit dua respons API mock',
      targetRole: 'Frontend Engineer',
      rationale:
          'Alternatif 35 menit untuk membandingkan dua bentuk respons mock.',
      description: 'Audit dua respons data mock dan catat bagaimana UI akan memetakannya.',
      objectives: [
        'Bandingkan dua payload.',
        'Catat kasus kosong dan tidak valid.',
      ],
      requiredEvidence: [
        'Tabel perbandingan.',
        'Catatan penanganan data tidak valid.',
      ],
      durationMinutes: 35,
      progress: MissionProgress.notStarted,
      evidenceNote: null,
      isSample: true,
    ),
  ];

  @override
  Future<List<CareerMission>> list() async =>
      List.unmodifiable(_missions.values);
  @override
  Future<CareerMission?> getById(String id) async => _missions[id];

  @override
  Future<CareerMission> start(String id) async {
    final mission = _require(id);
    if (mission.progress == MissionProgress.completed) return mission;
    final updated = mission.copyWith(progress: MissionProgress.inProgress);
    _missions[id] = updated;
    return updated;
  }

  @override
  Future<CareerMission> submitEvidence({
    required String id,
    required String note,
  }) async {
    if (note.trim().length < 10) {
      throw const FormatException(
        'Catatan bukti harus berisi minimal 10 karakter.',
      );
    }
    final updated = _require(id).copyWith(
      progress: MissionProgress.evidenceSubmitted,
      evidenceNote: note.trim(),
    );
    _missions[id] = updated;
    return updated;
  }

  @override
  Future<CareerMission> markUserCompleted(String id) async {
    final current = _require(id);
    if (current.progress != MissionProgress.evidenceSubmitted) {
      throw StateError(
        'Submit evidence before the user may mark the mission complete.',
      );
    }
    final updated = current.copyWith(progress: MissionProgress.completed);
    _missions[id] = updated;
    return updated;
  }

  CareerMission _require(String id) =>
      _missions[id] ??
      (throw ArgumentError.value(id, 'id', 'Mission not found'));
}

import '../../shared/orbit_session.dart';

// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';

import '../domain/mission.dart';
import '../data/local_mission_repository.dart';
import '../../approvals/domain/approval.dart';
import '../../shared/product_workflow_store.dart';
import '../../shared/workflow_widgets.dart';
import '../../../skillbridge_route_names.dart';
import '../../opportunities/presentation/opportunity_workflow_screens.dart';

class MissionDetailScreen extends StatefulWidget {
  const MissionDetailScreen({
    super.key,
    required this.store,
    required this.missionId,
  });
  final ProductWorkflowStore store;
  final String missionId;
  @override
  State<MissionDetailScreen> createState() => _MissionDetailScreenState();
}

class _MissionDetailScreenState extends State<MissionDetailScreen> {
  final _evidence = TextEditingController();
  late Future<CareerMission?> _mission;
  String? _error;
  @override
  void initState() {
    super.initState();
    _mission = widget.store.missions.getById(widget.missionId);
  }

  @override
  void dispose() {
    _evidence.dispose();
    super.dispose();
  }

  Future<void> _submitEvidence() async {
    try {
      await widget.store.submitMissionEvidence(
        id: widget.missionId,
        note: _evidence.text,
      );
      final session = OrbitSession.forStore(widget.store);
      session.change(() {
        session.stage = AgentStage.finished;
        session.evidence = _evidence.text;
      });
      if (mounted) {
        setState(() {
          _error = null;
          _mission = widget.store.missions.getById(widget.missionId);
        });
      }
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  Future<void> _markComplete() async {
    await widget.store.markMissionCompletedByUser(widget.missionId);
    if (mounted) {
      setState(
        () => _mission = widget.store.missions.getById(widget.missionId),
      );
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Detail misi',
    selectedTab: 1,
    child: FutureBuilder<CareerMission?>(
      future: _mission,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const WorkflowLoadingState(message: 'Memuat detail misi…');
        }
        if (snapshot.hasError || snapshot.data == null) {
          return WorkflowErrorState(
            message: 'Misi tidak tersedia di katalog lokal.',
            onRetry: () => setState(() {
              _mission = widget.store.missions.getById(widget.missionId);
            }),
          );
        }
        final mission = snapshot.data!;
        final isPending = mission.progress == MissionProgress.notStarted;
        final submitted =
            mission.progress == MissionProgress.evidenceSubmitted ||
            mission.progress == MissionProgress.completed;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkflowEyebrow('Misi · ${mission.targetRole}'),
            const SizedBox(height: 6),
            WorkflowHero('${mission.title}.', size: 30),
            const SizedBox(height: 5),
            WorkflowBody(
              'Target · ${mission.targetRole}',
              size: 13,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: WorkflowCard(
                    color: SbColors.paleBlue,
                    padding: const EdgeInsets.all(11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.schedule_rounded, color: SbColors.indigo, size: 18),
                        const SizedBox(height: 6),
                        WorkflowNumberTicker(
                          value: mission.durationMinutes,
                          suffix: 'm',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: SbColors.ink,
                          ),
                        ),
                        const WorkflowBody('Durasi', size: 11),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: WorkflowCard(
                    padding: const EdgeInsets.all(11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.flag_outlined, color: SbColors.indigo, size: 18),
                        const SizedBox(height: 6),
                        WorkflowNumberTicker(
                          value: mission.objectives.length,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: SbColors.ink,
                          ),
                        ),
                        const WorkflowBody('Target', size: 11),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: WorkflowCard(
                    color: SbColors.paleMint,
                    padding: const EdgeInsets.all(11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.task_alt_rounded, color: SbColors.teal, size: 18),
                        const SizedBox(height: 6),
                        WorkflowNumberTicker(
                          value: mission.requiredEvidence.length,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: SbColors.ink,
                          ),
                        ),
                        const WorkflowBody('Bukti', size: 11),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            WorkflowCard(
              color: SbColors.paleBlue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowEyebrow(
                    'Alasan rekomendasi · contoh fixture',
                    color: SbColors.indigo,
                  ),
                  const SizedBox(height: 5),
                  WorkflowBody(
                    '${mission.rationale} · contoh lokal.',
                    size: 13,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WorkflowCard(
              color: SbColors.paleMint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowEyebrow(
                    'Hasil yang dapat ditinjau · ${mission.durationMinutes} menit',
                  ),
                  const SizedBox(height: 5),
                  WorkflowBody(mission.description, size: 14, maxLines: 3),
                  const SizedBox(height: 5),
                  for (final objective in mission.objectives)
                    WorkflowBody('• $objective', size: 13, maxLines: 2),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WorkflowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowEyebrow('Kriteria bukti yang diminta'),
                  const SizedBox(height: 5),
                  for (final item in mission.requiredEvidence)
                    WorkflowBody('• $item', size: 13, maxLines: 2),
                  const SizedBox(height: 5),
                  const WorkflowBody(
                    'Bukti yang dikirim tidak otomatis memverifikasi kompetensi.',
                    size: 14,
                    color: SbColors.amber,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WorkflowCard(
              color: const Color(0xFFFFF2CC),
              borderColor: const Color(0xFFE4D4A9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowEyebrow('Status misi'),
                  const SizedBox(height: 5),
                  WorkflowBody(_missionStatus(mission.progress), size: 14),
                  if (mission.evidenceNote != null) ...[
                    const SizedBox(height: 5),
                    WorkflowBody(
                      'Catatan pengguna: ${mission.evidenceNote}',
                      size: 14,
                      color: SbColors.ink,
                    ),
                  ],
                ],
              ),
            ),
            if (isPending) ...[
              const SizedBox(height: 9),
              WorkflowPrimaryButton(
                label: 'Tinjau usulan misi',
                onPressed: () => Navigator.of(context).pushNamed(
                  SkillBridgeRouteNames.missionApproval,
                  arguments: ProductRouteArgs(
                    missionId: mission.id,
                    approvalId: 'mission-mock-api',
                  ),
                ),
              ),
            ],
            if (mission.progress == MissionProgress.inProgress) ...[
              const SizedBox(height: 9),
              WorkflowTextField(
                label: 'Catatan bukti (tersimpan lokal)',
                controller: _evidence,
                maxLines: 3,
                errorText: _error,
                hintText: 'Jelaskan artefak dan hasil yang dapat ditinjau…',
              ),
              const SizedBox(height: 6),
              WorkflowPrimaryButton(
                label: 'Kirim bukti untuk ditinjau',
                onPressed: _submitEvidence,
              ),
            ],
            if (submitted) ...[
              const SizedBox(height: 9),
              WorkflowCard(
                color: SbColors.paleMint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const WorkflowEyebrow('Bukti diterima oleh demo lokal'),
                    const SizedBox(height: 5),
                    const WorkflowBody(
                      'Bukti hanya dicatat. Belum ada penilaian, verifikasi agent, atau konfirmasi employer.',
                      size: 14,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              OutlinedButton(
                onPressed: _markComplete,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  foregroundColor: SbColors.teal,
                  side: const BorderSide(color: SbColors.teal),
                ),
                child: Text(
                  mission.progress == MissionProgress.completed
                      ? 'Klaim selesai tersimpan'
                      : 'Tandai selesai atas nama saya',
                ),
              ),
              if (mission.progress == MissionProgress.completed)
                const WorkflowBody(
                  'Selesai menurut pengguna · belum diverifikasi.',
                  size: 14,
                ),
            ],
            const SizedBox(height: 10),
            const WorkflowEyebrow(
              'Alternatif yang dipersonalisasi dari gap bukti',
            ),
            const SizedBox(height: 6),
            for (final alt in LocalMissionsView.alternatives(
              widget.store,
              excludeId: mission.id,
            )) ...[
              WorkflowCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alt.title,
                      style: const TextStyle(
                        fontFamily: 'SourceSans3',
                        fontSize: 16,
                        color: SbColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    WorkflowBody(
                      '${alt.durationMinutes} menit · ${alt.rationale}',
                      size: 14,
                    ),
                    const SizedBox(height: 5),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed(
                            SkillBridgeRouteNames.missionDetail,
                            arguments: ProductRouteArgs(missionId: alt.id),
                          ),
                      child: const Text('Pilih alternatif'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
            ],
          ],
        );
      },
    ),
  );
}

abstract final class LocalMissionsView {
  static List<CareerMission> alternatives(
    ProductWorkflowStore store, {
    required String excludeId,
  }) => LocalMissionRepository.samples
      .where((mission) => mission.id != excludeId)
      .toList(growable: false);
}

class MissionApprovalScreen extends StatefulWidget {
  const MissionApprovalScreen({
    super.key,
    required this.store,
    required this.approvalId,
    required this.missionId,
  });
  final ProductWorkflowStore store;
  final String approvalId;
  final String missionId;
  @override
  State<MissionApprovalScreen> createState() => _MissionApprovalScreenState();
}

class _MissionApprovalScreenState extends State<MissionApprovalScreen> {
  late Future<dynamic> _approval;
  @override
  void initState() {
    super.initState();
    _approval = widget.store.approvals.getById(widget.approvalId);
  }

  Future<void> _edit(dynamic approval) async {
    final updated = await Navigator.of(context).pushNamed(
      SkillBridgeRouteNames.approvalEdit,
      arguments: ProductRouteArgs(
        approvalId: approval.id,
        missionId: widget.missionId,
      ),
    );
    if (mounted && updated == true) {
      setState(
        () => _approval = widget.store.approvals.getById(widget.approvalId),
      );
    }
  }

  Future<void> _reject() async {
    final reason = await showRejectionReasonDialog(context);
    if (reason == null) return;
    try {
      await widget.store.rejectApproval(widget.approvalId, reason: reason);
      if (mounted) {
        setState(
          () => _approval = widget.store.approvals.getById(widget.approvalId),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Keputusan tidak tersimpan: $error')),
        );
      }
    }
  }

  Future<void> _approve(dynamic record) async {
    try {
      await widget.store.approveRecommendation(widget.approvalId);
      final session = OrbitSession.forStore(widget.store);
      session.change(() => session.stage = AgentStage.running);
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(
          SkillBridgeRouteNames.missionDetail,
          arguments: ProductRouteArgs(missionId: record.subjectId),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Keputusan tidak tersimpan: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Persetujuan misi',
    selectedTab: 1,
    child: FutureBuilder<dynamic>(
      future: _approval,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const WorkflowLoadingState(message: 'Memuat persetujuan misi…');
        }
        final record = snapshot.data;
        if (snapshot.hasError || record == null) {
          return WorkflowErrorState(
            message: 'Usulan misi tidak ditemukan di repositori lokal.',
            onRetry: () => setState(() {
              _approval = widget.store.approvals.getById(widget.approvalId);
            }),
          );
        }
        final decided =
            record.decision == ApprovalDecision.approved ||
            record.decision == ApprovalDecision.rejected;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WorkflowEyebrow('Izin misi · rencana belajar'),
            const SizedBox(height: 6),
            const WorkflowHero('Setujui rencana belajar.', size: 30),
            const SizedBox(height: 5),
            const WorkflowBody(
              'Izin menjalankan latihan API · bukan persetujuan hasil.',
              size: 15,
            ),
            const SizedBox(height: 10),
            WorkflowCard(
              color: const Color(0xFFFFF2CC),
              borderColor: const Color(0xFFE4D4A9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (OrbitScope.maybeOf(context) != null)
                    TextButton(
                      onPressed: () => openOrbit(context, OrbitPage.schedule),
                      child: const Text('Atur jadwal latihan'),
                    ),
                  WorkflowStatus(
                    _decisionLabel(record.decision),
                    color: const Color(0xFFFFE7A3),
                    foreground: SbColors.amber,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    record.recommendation,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 22,
                      color: SbColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  WorkflowBody('Rasional: ${record.rationale}', size: 13, maxLines: 2),
                  const SizedBox(height: 3),
                  const WorkflowBody(
                    'Misi contoh · persetujuan hanya memulai simulasi lokal.',
                    size: 14,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WorkflowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowEyebrow('Batas persetujuan'),
                  const SizedBox(height: 5),
                  const WorkflowBody(
                    'Setuju membuka latihan lokal. Tidak mengirim bukti atau menghubungi perusahaan.',
                    size: 14,
                  ),
                  const SizedBox(height: 5),
                  for (final evidence in record.evidenceReferences)
                    WorkflowBody('Bukti: $evidence', size: 13, maxLines: 2),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: decided ? null : () => _edit(record),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      backgroundColor: SbColors.paleBlue,
                      foregroundColor: SbColors.indigo,
                      side: BorderSide.none,
                    ),
                    child: const Text('Edit catatan'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: decided ? null : _reject,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      backgroundColor: const Color(0xFFF8E6E0),
                      foregroundColor: SbColors.red,
                      side: BorderSide.none,
                    ),
                    child: const Text('Tolak usulan'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            WorkflowPrimaryButton(
              label: record.decision == ApprovalDecision.approved
                  ? 'Usulan disetujui'
                  : 'Setujui misi',
              onPressed: decided ? null : () => _approve(record),
            ),
            if (record.rejectionReason != null) ...[
              const SizedBox(height: 8),
              WorkflowBody(
                'Alasan penolakan: ${record.rejectionReason}',
                size: 14,
                color: SbColors.red,
              ),
            ],
          ],
        );
      },
    ),
  );
}

class ApprovalEditScreen extends StatefulWidget {
  const ApprovalEditScreen({
    super.key,
    required this.store,
    required this.approvalId,
    this.missionId,
  });
  final ProductWorkflowStore store;
  final String approvalId;
  final String? missionId;
  @override
  State<ApprovalEditScreen> createState() => _ApprovalEditScreenState();
}

class _ApprovalEditScreenState extends State<ApprovalEditScreen> {
  final _controller = TextEditingController();
  late Future<dynamic> _record;
  String? _error;
  @override
  void initState() {
    super.initState();
    _record = widget.store.approvals.getById(widget.approvalId);
    _populate();
  }

  Future<void> _populate() async {
    final item = await _record;
    if (mounted && item != null) {
      setState(() => _controller.text = item.recommendation);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      await widget.store.editApproval(widget.approvalId, _controller.text);
      if (mounted) Navigator.of(context).pop(true);
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Edit usulan',
    selectedTab: widget.missionId == null ? 5 : 1,
    footer: WorkflowBottomAction(
      label: 'Simpan & tinjau ulang',
      onPressed: _save,
    ),
    child: FutureBuilder<dynamic>(
      future: _record,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const WorkflowLoadingState(message: 'Menyiapkan revisi…');
        }
        if (snapshot.hasError || snapshot.data == null) {
          return WorkflowEmptyState(
            title: 'Usulan tidak ditemukan',
            description: 'Buka kembali pusat persetujuan.',
          );
        }
        final record = snapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkflowEyebrow(
              record.kind == ApprovalKind.mission
                  ? 'Revisi misi demo'
                  : 'Revisi rekomendasi lamaran demo',
            ),
            const SizedBox(height: 6),
            const WorkflowHero('Edit usulanmu.', size: 30),
            const SizedBox(height: 8),
            const WorkflowBody(
              'Revisi usulan contoh sebelum menyetujui.',
            ),
            const SizedBox(height: 12),
            WorkflowTextField(
              label: 'Usulan yang diedit',
              controller: _controller,
              maxLines: 4,
              hintText: 'Tuliskan perubahan yang kamu inginkan.',
              errorText: _error,
            ),
            const SizedBox(height: 8),
            WorkflowCard(
              color: SbColors.paleBlue,
              child: WorkflowBody(
                'Status saat ini: ${_decisionLabel(record.decision)}. Keputusan tersimpan sebagai revisi pengguna, bukan output agent.',
                size: 14,
              ),
            ),
          ],
        );
      },
    ),
  );
}

String _missionStatus(MissionProgress value) => switch (value) {
  MissionProgress.notStarted => 'Menunggu persetujuan',
  MissionProgress.inProgress => 'Sedang berjalan · lokal',
  MissionProgress.evidenceSubmitted =>
    'Pekerjaan selesai · bukti menunggu verifikasi',
  MissionProgress.completed => 'Selesai menurut pengguna · belum diverifikasi',
};

String _decisionLabel(ApprovalDecision value) => switch (value) {
  ApprovalDecision.pending => 'Menunggu keputusan',
  ApprovalDecision.approved => 'Disetujui pengguna',
  ApprovalDecision.edited => 'Usulan diedit · menunggu keputusan',
  ApprovalDecision.rejected => 'Ditolak pengguna',
};

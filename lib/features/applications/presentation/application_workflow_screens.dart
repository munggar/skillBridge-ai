// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../domain/application.dart';
import '../../approvals/domain/approval.dart';
import '../../opportunities/domain/opportunity.dart';
import '../../shared/product_workflow_store.dart';
import '../../shared/workflow_widgets.dart';
import '../../../skillbridge_route_names.dart';
import '../../opportunities/presentation/opportunity_workflow_screens.dart';
import '../../backend/backend_services.dart';

class ApplicationAssistantScreen extends StatefulWidget {
  const ApplicationAssistantScreen({
    super.key,
    required this.store,
    required this.opportunityId,
    this.applicationId,
    this.storageService,
  });
  final ProductWorkflowStore store;
  final String opportunityId;
  final String? applicationId;
  final StorageService? storageService;
  @override
  State<ApplicationAssistantScreen> createState() =>
      _ApplicationAssistantScreenState();
}

class _ApplicationAssistantScreenState
    extends State<ApplicationAssistantScreen> {
  final _name = TextEditingController(text: 'Nadia Putri');
  final _email = TextEditingController(text: 'nadia.putri@example.com');
  final _letter = TextEditingController(
    text: 'Halo tim Jadi-In,\n\nSaya Nadia, mahasiswa Sistem Informasi. Di proyek kampus contoh, saya membuat landing page responsif dan filter JavaScript. Saya ingin belajar integrasi API serta frontend modern.\n\nLampiran simulasi: CV dan dua proyek contoh.',
  );
  String? _cv = 'CV Nadia Putri · label contoh';
  String? _cvPath;
  final Set<String> _attachments = {
    'Landing Kampus · contoh',
    'Dashboard Kampus · contoh',
  };
  final List<String> _attachmentPaths = [];
  List<String> _errors = const [];
  bool _loading = false;
  bool _loadingRecord = false;
  bool _recordLoaded = false;
  String? _loadError;
  late final _opportunity = widget.store.opportunities.getById(
    widget.opportunityId,
  );
  bool get _connected => widget.storageService != null;

  @override
  void initState() {
    super.initState();
    if (_connected) {
      _name.text = widget.store.profileContext.displayName;
      _email.text = widget.storageService!.client.auth.currentUser?.email ?? '';
      _letter.clear();
      _cv = null;
      _attachments.clear();
    }
    if (_connected || widget.applicationId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() {
      _loadingRecord = true;
      _loadError = null;
    });
    ApplicationRecord? record;
    try {
      record = widget.applicationId == null
          ? await widget.store.applications.forOpportunity(widget.opportunityId)
          : await widget.store.applications.getById(widget.applicationId!);
      if (record != null &&
          record.status != ApplicationStatus.draft &&
          _connected) {
        if (mounted) {
          Navigator.pushReplacementNamed(
            context,
            SkillBridgeRouteNames.applicationTracking,
          );
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingRecord = false;
          _loadError = backendMessage(e);
        });
      }
      return;
    }
    if (!mounted) return;
    if (record != null) {
      _name.text = record.fullName;
      _email.text = record.email;
      _letter.text = record.coverLetter;
      _cv = record.cvLabel;
      _cvPath = record.cvPath;
      _attachments
        ..clear()
        ..addAll(record.supportingDocumentLabels);
    }
    setState(() {
      _loadingRecord = false;
      _recordLoaded = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _letter.dispose();
    super.dispose();
  }

  ApplicationDraftInput _input() => ApplicationDraftInput(
    opportunityId: widget.opportunityId,
    fullName: _name.text,
    email: _email.text,
    coverLetter: _letter.text,
    cvLabel: _cv,
    resumePath: _cvPath,
    newAttachmentPaths: List.unmodifiable(_attachmentPaths),
    supportingDocumentLabels: _attachments.toList(growable: false),
  );

  Future<void> _pickDocument({required bool resume}) async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg', 'webp'],
      );
      if (picked.isEmpty) return;
      final file = picked.first;
      if ((await file.length() ?? 0) > 20 * 1024 * 1024) {
        throw const FormatException('File terlalu besar. Batas ukuran 20 MB.');
      }
      final bytes = await file.readAsBytes();
      final mime = switch ((file.extension ?? '').toLowerCase()) {
        'pdf' => 'application/pdf',
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'application/octet-stream',
      };
      final path = await widget.storageService!.uploadPrivate(
        folder: 'applications',
        name: file.name,
        bytes: bytes,
        contentType: mime,
      );
      if (!mounted) return;
      setState(() {
        if (resume) {
          _cv = file.name;
          _cvPath = path;
        } else {
          _attachments.add(file.name);
          _attachmentPaths.add(path);
        }
      });
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File belum dapat diunggah. Coba lagi.'),
          ),
        );
      }
    }
  }

  Future<void> _requestApproval() async {
    final errors = _input().validate();
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    if (_connected && _cvPath == null) {
      setState(
        () => _errors = [
          'Unggah CV ke penyimpanan privat sebelum menyimpan draf.',
        ],
      );
      return;
    }
    setState(() {
      _loading = true;
      _errors = const [];
    });
    try {
      final record = await widget.store.saveApplicationDraft(_input());
      if (!mounted) return;
      if (_connected) {
        Navigator.of(context)
            .pushNamed(SkillBridgeRouteNames.applicationTracking);
        return;
      }
      Navigator.of(context).pushNamed(
        SkillBridgeRouteNames.applicationApproval,
        arguments: ProductRouteArgs(
          opportunityId: widget.opportunityId,
          applicationId: record.id,
          approvalId: 'application-save-draft',
        ),
      );
    } on FormatException catch (error) {
      setState(() => _errors = [error.message]);
    } catch (_) {
      setState(
        () => _errors = [
          _connected
              ? 'Draf belum tersimpan ke Supabase. Coba lagi.'
              : 'Draf lokal gagal disimpan. Data belum dikirim ke mana pun.',
        ],
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Asisten lamaran',
    selectedTab: 2,
    footer: WorkflowBottomAction(
      label: _loading
          ? 'Menyimpan draf…'
          : _connected
          ? 'Simpan dan tinjau draf'
          : 'Tinjau persetujuan',
      onPressed:
          _loading || _loadError != null || (_loadingRecord && !_recordLoaded)
          ? null
          : () {
              _requestApproval();
            },
    ),
    child: FutureBuilder<Opportunity?>(
      future: _opportunity,
      builder: (context, snapshot) {
        if (_loadError != null) {
          return WorkflowErrorState(
            message: _loadError!,
            onRetry: _loadExisting,
          );
        }
        if (_loadingRecord ||
            snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || snapshot.data == null) {
          return WorkflowErrorState(
            message: 'Detail peluang tidak tersedia untuk membuat draf.',
            onRetry: () => Navigator.of(context).pushReplacementNamed(
              SkillBridgeRouteNames.applicationAssistant,
              arguments: ProductRouteArgs(
                opportunityId: widget.opportunityId,
                applicationId: widget.applicationId,
              ),
            ),
          );
        }
        final opportunity = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkflowEyebrow(
              _connected
                  ? 'Draf lamaran · belum dikirim'
                  : 'Draf demo · tidak dikirim otomatis',
            ),
            const SizedBox(height: 6),
            const WorkflowHero('Siapkan draf.', size: 32),
            const SizedBox(height: 5),
            WorkflowBody(opportunity.title, size: 15),
            const SizedBox(height: 10),
            WorkflowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const WorkflowEyebrow('Informasi wajib'),
                  const SizedBox(height: 8),
                  WorkflowTextField(
                    label: 'Nama lengkap',
                    controller: _name,
                    errorText: _errors.firstWhereOrNull(
                      (e) => e.contains('nama lengkap'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  WorkflowTextField(
                    label: 'Email kontak',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _errors.firstWhereOrNull(
                      (e) => e.contains('email'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  WorkflowTextField(
                    label: _connected
                        ? 'Surat pengantar'
                        : 'Surat pengantar contoh',
                    controller: _letter,
                    maxLines: 5,
                    errorText: _errors.firstWhereOrNull(
                      (e) => e.contains('surat'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            WorkflowCard(
              color: SbColors.paleMint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowEyebrow(
                    _connected
                        ? 'Lampiran privat'
                        : 'Lampiran · label contoh saja',
                  ),
                  const SizedBox(height: 5),
                  WorkflowBody(
                    _connected
                        ? 'CV wajib, dokumen pendukung opsional. PDF, JPG, PNG atau WebP hingga 20 MB per file. Hanya akunmu yang bisa membukanya.'
                        : 'Pemilih berkas belum terhubung. Nama berikut hanya placeholder dan tidak melampirkan file nyata.',
                    size: 14,
                  ),
                  const SizedBox(height: 7),
                  if (_connected) ...[
                    OutlinedButton.icon(
                      onPressed: () => _pickDocument(resume: true),
                      icon: const Icon(Icons.upload_file),
                      label: Text(_cv ?? 'Unggah CV (PDF/gambar)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickDocument(resume: false),
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Tambah dokumen pendukung'),
                    ),
                    if (_attachments.isNotEmpty)
                      WorkflowBody(_attachments.join(' · '), size: 14),
                  ] else
                    ChoiceChip(
                      label: Text(_cv ?? 'Pilih label CV contoh'),
                      selected: _cv != null,
                      onSelected: (_) => setState(
                        () => _cv = _cv == null
                            ? 'CV Nadia Putri · label contoh'
                            : null,
                      ),
                    ),
                  const SizedBox(height: 5),
                  if (!_connected)
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      children: [
                        for (final label in [
                          'Landing Kampus · contoh',
                          'Dashboard Kampus · contoh',
                        ])
                          FilterChip(
                            label: Text(label),
                            selected: _attachments.contains(label),
                            onSelected: (selected) => setState(() {
                              selected
                                  ? _attachments.add(label)
                                  : _attachments.remove(label);
                            }),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            WorkflowCard(
              color: const Color(0xFFF1F5FB),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowEyebrow(
                    'Draf ditinjau oleh kamu',
                    color: SbColors.ink,
                  ),
                  const SizedBox(height: 5),
                  WorkflowBody(
                    _connected
                        ? 'Draf tersimpan ke akunmu. Menyimpan draf tidak mengirim lamaran ke perusahaan.'
                        : 'Persetujuan hanya menyimpan draf dan label lampiran di sesi lokal. Tidak ada email, formulir perusahaan, atau kontak yang dikirim.',
                    size: 14,
                  ),
                ],
              ),
            ),
            if (_errors.isNotEmpty) ...[
              const SizedBox(height: 8),
              WorkflowCard(
                color: const Color(0xFFF8E6E0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const WorkflowEyebrow(
                      'Perlu diperbaiki',
                      color: SbColors.red,
                    ),
                    const SizedBox(height: 5),
                    for (final error in _errors)
                      WorkflowBody('• $error', size: 14),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (!_connected)
              OutlinedButton(
                onPressed: () => _letter.text = 'Halo tim Jadi-In,\n\nSaya Nadia. Saya tertarik belajar frontend modern dan siap menjelaskan proyek contoh yang saya lampirkan.\n\nDraf contoh ini belum dikirim.',
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: SbColors.paleBlue,
                  foregroundColor: SbColors.indigo,
                  side: BorderSide.none,
                ),
                child: const Text('Gunakan versi ringkas'),
              ),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamed(SkillBridgeRouteNames.applicationTracking),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                foregroundColor: SbColors.indigo,
                side: BorderSide(color: SbColors.line),
              ),
              child: const Text('Lihat pelacakan lamaran'),
            ),
          ],
        );
      },
    ),
  );
}

class ApplicationApprovalScreen extends StatefulWidget {
  const ApplicationApprovalScreen({
    super.key,
    required this.store,
    this.applicationId,
    required this.approvalId,
  });
  final ProductWorkflowStore store;
  final String? applicationId;
  final String approvalId;
  @override
  State<ApplicationApprovalScreen> createState() =>
      _ApplicationApprovalScreenState();
}

class _ApplicationApprovalScreenState extends State<ApplicationApprovalScreen> {
  late Future<dynamic> _approval;
  bool _busy = false;
  bool _decisionFinal = false;
  @override
  void initState() {
    super.initState();
    _approval = widget.store.approvals.getById(widget.approvalId);
    _approval.then((record) {
      if (!mounted || record == null) return;
      setState(() {
        _decisionFinal =
            record.decision == ApprovalDecision.approved ||
            record.decision == ApprovalDecision.rejected;
      });
    });
  }

  Future<void> _approve() async {
    setState(() => _busy = true);
    try {
      final decision = await widget.store.approveRecommendation(
        widget.approvalId,
      );
      final app = await widget.store.applications.forOpportunity(
        decision.subjectId,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        SkillBridgeRouteNames.applicationTracking,
        arguments: ProductRouteArgs(applicationId: app?.id),
      );
    } catch (error) {
      if (mounted) _feedback('Persetujuan belum tersimpan: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final reason = await showRejectionReasonDialog(context);
    if (reason == null) return;
    try {
      await widget.store.rejectApproval(widget.approvalId, reason: reason);
      if (mounted) {
        _feedback(
          'Keputusan menolak disimpan lokal. Tidak ada pengiriman yang dibatalkan karena tidak ada lamaran eksternal.',
        );
      }
      if (mounted) {
        setState(() {
          _approval = widget.store.approvals.getById(widget.approvalId);
          _decisionFinal = true;
        });
      }
    } catch (error) {
      if (mounted) _feedback('Keputusan tidak dapat disimpan: $error');
    }
  }

  Future<void> _editRecommendation() async {
    final result = await Navigator.of(context).pushNamed(
      SkillBridgeRouteNames.approvalEdit,
      arguments: ProductRouteArgs(approvalId: widget.approvalId),
    );
    if (mounted && result == true) {
      setState(() {
        _approval = widget.store.approvals.getById(widget.approvalId);
        _decisionFinal = false;
      });
    }
  }

  void _feedback(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Pusat persetujuan',
    selectedTab: 3,
    footer: WorkflowBottomAction(
      label: _busy
          ? 'Menyimpan…'
          : widget.applicationId == null
          ? 'Setujui rekomendasi demo'
          : 'Setujui & simpan draf',
      onPressed: _busy || _decisionFinal
          ? null
          : () {
              _approve();
            },
    ),
    child: FutureBuilder<dynamic>(
      future: _approval,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final approval = snapshot.data;
        if (snapshot.hasError || approval == null) {
          return WorkflowErrorState(
            message: 'Persetujuan tidak ditemukan di repositori lokal.',
            onRetry: () => setState(() {
              _approval = widget.store.approvals.getById(widget.approvalId);
            }),
          );
        }
        final record = approval;
        final decided =
            record.decision != ApprovalDecision.pending &&
            record.decision != ApprovalDecision.edited;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WorkflowEyebrow('Izin lamaran · penyimpanan draf'),
            const SizedBox(height: 6),
            const WorkflowHero('Setujui penyimpanan draf.', size: 30),
            const SizedBox(height: 5),
            const WorkflowBody(
              'Frontend Engineer — Internship · Jadi-In',
              size: 15,
            ),
            const SizedBox(height: 10),
            WorkflowCard(
              color: const Color(0xFFFFF2CC),
              borderColor: const Color(0xFFE4D4A9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowStatus(
                    _decisionLabel(record.decision),
                    color: const Color(0xFFFFE7A3),
                    foreground: SbColors.amber,
                  ),
                  const SizedBox(height: 6),
                  WorkflowBody(record.recommendation, size: 15),
                  const SizedBox(height: 3),
                  const WorkflowBody(
                    'Izin menjalankan pekerjaan? Bukan persetujuan untuk mengirim lamaran.',
                    size: 14,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            WorkflowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowBody(
                    'Persetujuan ini hanya menyimpan salinan draf dan daftar lampiran ke pelacakan demo. Edit kembali ke pratinjau; Tolak membatalkan permintaan.',
                    size: 15,
                  ),
                  const SizedBox(height: 7),
                  const WorkflowBody(
                    'Penyimpanan bukan pengiriman. Tidak ada email, aplikasi, atau kontak ke perusahaan yang dikirim. Tindakan eksternal memerlukan izin terpisah.',
                    size: 14,
                  ),
                  if (record.rejectionReason case final reason?) ...[
                    const Divider(height: 18),
                    WorkflowBody(
                      'Alasan penolakan: $reason',
                      size: 14,
                      color: SbColors.red,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: decided ? null : _editRecommendation,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      backgroundColor: SbColors.paleBlue,
                      foregroundColor: SbColors.indigo,
                      side: BorderSide.none,
                    ),
                    child: const Text('Edit usulan'),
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
                    child: const Text('Tolak draf'),
                  ),
                ),
              ],
            ),
            if (widget.applicationId == null) ...[
              const SizedBox(height: 8),
              const WorkflowBody(
                'Belum ada draf aplikasi. Persetujuan berikutnya hanya menandai contoh rekomendasi, bukan menyimpan atau mengirim formulir.',
                size: 14,
              ),
            ],
          ],
        );
      },
    ),
  );
}

class ApplicationTrackingScreen extends StatelessWidget {
  const ApplicationTrackingScreen({
    super.key,
    required this.store,
    this.applicationId,
  });
  final ProductWorkflowStore store;
  final String? applicationId;

  List<ApplicationStatus> _next(ApplicationStatus status) => switch (status) {
    ApplicationStatus.readyToSubmit => [ApplicationStatus.submitted],
    ApplicationStatus.submitted => [
      ApplicationStatus.underReview,
      ApplicationStatus.interview,
      ApplicationStatus.accepted,
      ApplicationStatus.rejected,
    ],
    ApplicationStatus.underReview => [
      ApplicationStatus.interview,
      ApplicationStatus.accepted,
      ApplicationStatus.rejected,
    ],
    ApplicationStatus.interview => [
      ApplicationStatus.accepted,
      ApplicationStatus.rejected,
    ],
    _ => [],
  };
  Future<void> _review(
    BuildContext context,
    ApplicationRecord record,
    ApplicationStatus status,
  ) async {
    final proof = status.requiresExternalEvidence;
    String reference = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(proof ? 'Catat ${status.label}' : 'Setujui draf?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\n${record.fullName} · ${record.email}\n${record.cvLabel ?? ""}\n${record.supportingDocumentLabels.join(", ")}\n${record.coverLetter}\n',
                ),
                const Text(
                  'SkillBridge hanya mencatat status. Kirim lamaran sendiri melalui kanal resmi perusahaan.',
                ),
                if (proof)
                  TextField(
                    maxLength: 500,
                    onChanged: (v) => refresh(() => reference = v.trim()),
                    decoration: const InputDecoration(
                      labelText: 'Referensi email atau portal',
                      hintText: 'Contoh: nomor konfirmasi',
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: proof && reference.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: Text(proof ? 'Simpan' : 'Setujui'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || confirmed != true) return;
    try {
      if (proof) {
        await store.applications.recordExternalStatus(
          id: record.id,
          status: status,
          evidenceReference: reference,
          note: 'Dicatat oleh pengguna.',
        );
      } else {
        await store.markApplicationReady(record.id);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              proof
                  ? 'Status tersimpan · ${status.label}'
                  : 'Draf disetujui. Lamaran belum dikirim.',
            ),
          ),
        );
        Navigator.pushReplacementNamed(
          context,
          SkillBridgeRouteNames.applicationTracking,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(backendMessage(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Pelacakan lamaran',
    selectedTab: 2,
    footer: WorkflowBottomAction(
      label: 'Kembali ke peluang',
      onPressed: () =>
          Navigator.of(context)
              .pushReplacementNamed(SkillBridgeRouteNames.opportunities),
    ),
    child: FutureBuilder<List<ApplicationRecord>>(
      future: store.applications.list(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return WorkflowErrorState(
            message: 'Riwayat tidak dapat dibaca. Coba ulang.',
            onRetry: () => Navigator.of(
              context,
            ).pushReplacementNamed(SkillBridgeRouteNames.applicationTracking),
          );
        }
        final records = snapshot.data ?? const <ApplicationRecord>[];
        if (records.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WorkflowEyebrow(
                store.connected ? 'Lamaran saya' : 'Arsip demo · Jadi-In',
              ),
              const SizedBox(height: 6),
              const WorkflowHero('Lacak drafmu.', size: 32),
              const SizedBox(height: 8),
              const WorkflowEmptyState(
                title: 'Belum ada draf lamaran',
                description: 'Siapkan draf dari detail peluang. Status employer belum ditampilkan karena belum ada bukti eksternal.',
              ),
              const SizedBox(height: 10),
              WorkflowPrimaryButton(
                label: 'Cari peluang',
                onPressed: () =>
                    Navigator.of(context)
                        .pushNamed(SkillBridgeRouteNames.opportunitySearch),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkflowEyebrow(
              store.connected
                  ? 'Riwayat lamaran saya'
                  : 'Arsip lokal · status berbasis tindakan pengguna',
            ),
            const SizedBox(height: 6),
            const WorkflowHero('Pelacakan lamaran.', size: 30),
            const SizedBox(height: 8),
            for (final record in records) ...[
              FutureBuilder<Opportunity?>(
                future: store.opportunities.getById(record.opportunityId),
                builder: (context, opportunitySnapshot) {
                  final title =
                      opportunitySnapshot.data?.title ??
                      'Peluang tidak tersedia';
                  return WorkflowCard(
                    color: SbColors.paleMint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WorkflowEyebrow(record.status.label),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 21,
                            color: SbColors.ink,
                          ),
                        ),
                        const SizedBox(height: 5),
                        WorkflowBody(
                          store.connected
                              ? switch (record.status) {
                                  ApplicationStatus.draft => 'Periksa CV dan surat lamaran sebelum menyetujui draf.',
                                  ApplicationStatus.readyToSubmit => 'Belum dikirim. Kirim sendiri melalui kanal resmi perusahaan, lalu catat bukti pengiriman di sini.',
                                  _ => 'Status kamu catat sendiri berdasarkan kabar dari perusahaan.',
                                }
                              : 'Status lokal · ${record.status == ApplicationStatus.readyToSubmit ? 'siap untuk ditinjau pengguna' : 'draft disimpan'} · belum dikirim ke perusahaan.',
                          size: 14,
                        ),
                        const SizedBox(height: 7),
                        if (store.connected) ...[
                          WorkflowBody(record.coverLetter, size: 15),
                          WorkflowBody(
                            'CV · ${record.cvLabel ?? "Belum diunggah"}',
                            size: 14,
                          ),
                          if (record.status == ApplicationStatus.draft) ...[
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                SkillBridgeRouteNames.applicationAssistant,
                                arguments: ProductRouteArgs(
                                  applicationId: record.id,
                                  opportunityId: record.opportunityId,
                                ),
                              ),
                              child: const Text('Edit draf'),
                            ),
                            FilledButton(
                              onPressed: () => _review(
                                context,
                                record,
                                ApplicationStatus.readyToSubmit,
                              ),
                              child: const Text('Tinjau dan setujui draf'),
                            ),
                          ],
                          for (final next in _next(record.status))
                            OutlinedButton(
                              onPressed: () => _review(context, record, next),
                              child: Text(
                                next == ApplicationStatus.submitted
                                    ? 'Catat bukti pengiriman'
                                    : 'Catat · ${next.label}',
                              ),
                            ),
                        ],
                        if (store.connected && record.history.isNotEmpty)
                          const WorkflowEyebrow('Riwayat status'),
                        if (record.history.isNotEmpty)
                          for (final event in record.history)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: WorkflowBody(
                                '${_date(event.recordedAt)} · ${event.status.label}\n${event.note}${event.evidenceReference == null ? '' : '\nBukti: ${event.evidenceReference}'}',
                                size: 14,
                                color: SbColors.ink,
                              ),
                            ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            if (!store.connected)
              WorkflowCard(
                color: const Color(0xFFF1F5FB),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const WorkflowEyebrow(
                      'Status employer memerlukan bukti',
                      color: SbColors.ink,
                    ),
                    const SizedBox(height: 6),
                    for (final status in ApplicationStatus.values.where(
                      (s) => s.requiresExternalEvidence,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: WorkflowBody(
                          '${status.label} · belum ada bukti dari email atau portal rekrutmen.',
                          size: 14,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

String _decisionLabel(ApprovalDecision decision) => switch (decision) {
  ApprovalDecision.pending => 'Menunggu keputusan',
  ApprovalDecision.approved => 'Disetujui pengguna',
  ApprovalDecision.edited => 'Usulan diedit · menunggu keputusan',
  ApprovalDecision.rejected => 'Ditolak pengguna',
};

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'][date.month - 1]} ${date.year}';

extension _FirstWhereOrNull on List<String> {
  String? firstWhereOrNull(bool Function(String) test) {
    for (final value in this) {
      if (test(value)) return value;
    }
    return null;
  }
}

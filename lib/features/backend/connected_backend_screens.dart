import 'package:url_launcher/url_launcher.dart';

import 'auth_service.dart';

import 'package:file_picker/file_picker.dart';
// ignore: deprecated_member_use -- Match the Material ancestry of the shared scaffold.
import 'package:flutter/material.dart';

import '../../skillbridge_route_names.dart';
import '../shared/workflow_widgets.dart';
import 'backend_services.dart';

class ConnectedHomeScreen extends StatefulWidget {
  const ConnectedHomeScreen({
    super.key,
    required this.profileService,
    required this.goalService,
  });
  final ProfileService profileService;
  final CareerGoalService goalService;
  @override
  State<ConnectedHomeScreen> createState() => _ConnectedHomeScreenState();
}

class _ConnectedHomeScreenState extends State<ConnectedHomeScreen> {
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _goals = const [];
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    Future<void> part(String label, Future<void> Function() task) async {
      try {
        await task();
      } catch (e) {
        _error = [?_error, '$label · ${backendMessage(e)}'].join('\n');
      }
      if (mounted) setState(() {});
    }

    await Future.wait([
      part('Profil', () async {
        _profile = await widget.profileService.getMine();
      }),
      part('Tujuan', () async {
        _goals = await widget.goalService.list();
      }),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'SkillBridge AI',
    selectedTab: 0,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkflowEyebrow('Dasbor karier'),
        const SizedBox(height: 6),
        Text(
          'Halo, ${_profile?['display_name'] ?? 'Pengguna'}.',
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 28,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        const WorkflowBody(
          'Ringkasan ini memakai data yang tersimpan pada akun Supabase.',
          size: 15,
        ),
        if (_loading) const LinearProgressIndicator(),
        if (_error case final error?)
          WorkflowErrorState(message: error, onRetry: _load),
        ...[
          WorkflowCard(
            color: SbColors.paleBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WorkflowEyebrow('Tujuan karier aktif'),
                const SizedBox(height: 5),
                Text(
                  _goals
                          .where((goal) => goal['is_active'] == true)
                          .firstOrNull?['title']
                          ?.toString() ??
                      'Belum ada tujuan aktif',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 21,
                    color: SbColors.ink,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      SkillBridgeRouteNames.careerGoal,
                    );
                    if (mounted) _load();
                  },
                  child: const Text('Pilih tujuan karier'),
                ),
                if (_goals.isEmpty)
                  const WorkflowBody(
                    'Pilih target karier untuk mulai menyusun skill gap.',
                    size: 14,
                  ),
              ],
            ),
          ),
          WorkflowPrimaryButton(
            label: 'Kelola bukti keterampilan',
            onPressed: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.evidenceReview,
            ),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.skillAnalysis,
            ),
            child: const Text('Jalankan Skill Analysis'),
          ),
          OutlinedButton(
            onPressed: () =>
                Navigator.pushNamed(context, SkillBridgeRouteNames.roadmap),
            child: const Text('Buka roadmap tersimpan'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.opportunities,
            ),
            child: const Text('Cari peluang'),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.careerBridge,
            ),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Tanya Kiko'),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.notifications,
            ),
            child: const Text('Lihat notifikasi'),
          ),
        ],
      ],
    ),
  );
}

class ConnectedEvidenceReviewScreen extends StatefulWidget {
  const ConnectedEvidenceReviewScreen({
    super.key,
    required this.skillsService,
    required this.storageService,
  });
  final SkillsService skillsService;
  final StorageService storageService;
  @override
  State<ConnectedEvidenceReviewScreen> createState() =>
      _ConnectedEvidenceReviewScreenState();
}

class _ConnectedEvidenceReviewScreenState
    extends State<ConnectedEvidenceReviewScreen> {
  final _formKey = GlobalKey();
  final _skill = TextEditingController();
  final _description = TextEditingController();
  String? _path;
  String? _fileName;
  int _level = 3;
  bool _loading = false;
  String? _error;
  bool _saved = false;
  List<Map<String, dynamic>> _skills = const [];
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _skill.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _skills = await widget.skillsService.mine();
    } catch (_) {
      _error = 'Keterampilan belum dapat dimuat. Coba lagi.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _viewFile(String path) async {
    try {
      final url = await widget.storageService.signedUrl(path);
      if (!await launchUrl(Uri.parse(url))) {
        throw const FormatException('Dokumen tidak dapat dibuka.');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dokumen tidak dapat dibuka. Coba lagi.'),
          ),
        );
      }
    }
  }

  Future<void> _pickEvidence() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg', 'webp'],
      );
      if (result.isEmpty) return;
      final file = result.first;
      if ((await file.length() ?? 0) > 20 * 1024 * 1024) {
        throw const FormatException('Batas ukuran dokumen adalah 20 MB.');
      }
      final bytes = await file.readAsBytes();
      final mime = switch ((file.extension ?? '').toLowerCase()) {
        'pdf' => 'application/pdf',
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'application/octet-stream',
      };
      final path = await widget.storageService.uploadPrivate(
        folder: 'certificates',
        name: file.name,
        bytes: bytes,
        contentType: mime,
      );
      if (mounted) {
        setState(() {
          _path = path;
          _fileName = file.name;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Dokumen belum dapat diunggah. Pastikan format didukung dan ukuran maksimal 20 MB.',
        );
      }
    }
  }

  Future<void> _save() async {
    if (_skill.text.trim().isEmpty) {
      setState(() => _error = 'Nama skill wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _saved = false;
    });
    try {
      final old = _skills
          .where((s) => s['skill_name'] == _skill.text.trim())
          .firstOrNull;
      final evidence = <Map<String, dynamic>>[
        ...(old?['evidence'] as List? ?? []).whereType<Map<String, dynamic>>(),
      ];
      if (_description.text.trim().isNotEmpty || _path != null) {
        evidence.add({
          'title': _fileName ?? 'Catatan bukti pengguna',
          'summary': _description.text.trim(),
          if (_path != null) 'storage_path': _path,
          'date': DateTime.now().toUtc().toIso8601String(),
        });
      }
      await widget.skillsService.save({
        'skill_name': _skill.text.trim(),
        'proficiency': _level,
        'experience_months': old?['experience_months'] ?? 0,
        'evidence': evidence,
      });
      if (!mounted) return;
      _skill.clear();
      _description.clear();
      _path = null;
      _fileName = null;
      setState(() => _saved = true);
      await _load();
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = 'Skill belum tersimpan. Periksa koneksi lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Bukti keterampilan',
    onBack: () => Navigator.maybePop(context),
    selectedTab: 4,
    footer: WorkflowBottomAction(
      label: _loading ? 'Menyimpan…' : 'Simpan ke profil',
      onPressed: _loading ? null : _save,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkflowEyebrow('Data akun · privat'),
        const SizedBox(height: 6),
        const WorkflowHero('Catat skill dan buktinya.', size: 30),
        const WorkflowBody(
          'Kamu dapat menambahkan bukti sekarang atau menyimpan skill untuk dilengkapi nanti.',
          size: 15,
        ),
        const SizedBox(height: 12),
        WorkflowTextField(
          key: _formKey,
          label: 'Nama keterampilan',
          controller: _skill,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: ValueKey(_level),
          initialValue: _level,
          decoration: const InputDecoration(
            labelText: 'Tingkat keterampilan',
            border: OutlineInputBorder(),
          ),
          items: [
            for (var i = 1; i <= 5; i++)
              DropdownMenuItem(value: i, child: Text('$i dari 5')),
          ],
          onChanged: (value) => setState(() => _level = value ?? 3),
        ),
        const SizedBox(height: 8),
        WorkflowTextField(
          label: 'Catatan pengalaman atau kontribusi',
          controller: _description,
          maxLines: 4,
        ),
        OutlinedButton.icon(
          onPressed: _loading ? null : _pickEvidence,
          icon: const Icon(Icons.upload_file),
          label: Text(_fileName ?? 'Unggah sertifikat / dokumen'),
        ),
        if (_saved) const WorkflowStatus('Tersimpan'),
        if (_skills.isNotEmpty)
          OutlinedButton(
            onPressed: _loading
                ? null
                : () => Navigator.pushNamed(
                    context,
                    SkillBridgeRouteNames.skillAnalysis,
                  ),
            child: const Text('Analisis keterampilan'),
          ),
        TextButton(
          onPressed: () =>
              Navigator.pushNamed(context, SkillBridgeRouteNames.careerGoal),
          child: const Text('Pilih tujuan karier'),
        ),
        if (_error case final error?)
          WorkflowErrorState(message: error, onRetry: _load),
        const SizedBox(height: 10),
        const WorkflowEyebrow('Keterampilan tersimpan'),
        if (_skills.isEmpty && !_loading)
          const WorkflowEmptyState(
            title: 'Belum ada keterampilan',
            description: 'Tambahkan skill untuk mulai analisis.',
          ),
        for (final skill in _skills)
          WorkflowCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${skill['skill_name']}',
                  style: const TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 17,
                    color: SbColors.ink,
                  ),
                ),
                WorkflowBody(
                  'Tingkat ${skill['proficiency']} dari 5 · ${(skill['evidence'] as List? ?? const []).length} bukti',
                  size: 14,
                ),
                for (final e
                    in (skill['evidence'] as List? ?? []).whereType<Map>()) ...[
                  WorkflowBody('${e['title']} · ${e['summary'] ?? ''}'),
                  if (e['storage_path'] case final String path)
                    TextButton.icon(
                      onPressed: () => _viewFile(path),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Buka bukti privat'),
                    ),
                ],
                TextButton(
                  onPressed: () => setState(() {
                    _skill.text = skill['skill_name'];
                    _level = skill['proficiency'];
                    Scrollable.ensureVisible(
                      _formKey.currentContext!,
                      duration: const Duration(milliseconds: 300),
                    );
                    _saved = false;
                  }),
                  child: const Text('Perbarui keterampilan'),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class ConnectedProfile extends StatefulWidget {
  const ConnectedProfile({super.key, required this.auth});
  final AuthService auth;
  @override
  State<ConnectedProfile> createState() => _ConnectedProfileState();
}

class _ConnectedProfileState extends State<ConnectedProfile> {
  late Future<Map<String, dynamic>> profile = ProfileService(widget.auth.client)
      .getMine();
  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Profil',
    selectedTab: 4,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FutureBuilder(
          future: profile,
          builder: (context, s) {
            if (s.hasError) {
              return WorkflowErrorState(
                message: backendMessage(s.error!),
                onRetry: () => setState(
                  () => profile = ProfileService(widget.auth.client).getMine(),
                ),
              );
            }
            if (!s.hasData) return const LinearProgressIndicator();
            return WorkflowCard(
              color: SbColors.paleBlue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowHero(s.data!['display_name'] ?? '', size: 26),
                  WorkflowBody(s.data!['headline'] ?? ''),
                ],
              ),
            );
          },
        ),
        for (final (label, route) in const [
          ('Edit profil', SkillBridgeRouteNames.profileSetup),
          ('Tujuan karier', SkillBridgeRouteNames.careerGoal),
          (
            'Level keterampilan dan portofolio',
            SkillBridgeRouteNames.evidenceReview,
          ),
          ('Kesenjangan keterampilan', SkillBridgeRouteNames.skillGap),
          ('Pelacakan lamaran', SkillBridgeRouteNames.applicationTracking),
          ('Aktivitas', SkillBridgeRouteNames.activity),
          ('Notifikasi', SkillBridgeRouteNames.notifications),
        ])
          ListTile(
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.pushNamed(context, route);
              if (mounted) {
                setState(
                  () => profile = ProfileService(widget.auth.client).getMine(),
                );
              }
            },
          ),
        OutlinedButton(
          onPressed: () async {
            try {
              await widget.auth.signOut();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(backendMessage(e))));
              }
            }
          },
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
}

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
    this.skillsService,
    this.analysisService,
  });
  final ProfileService profileService;
  final CareerGoalService goalService;
  final SkillsService? skillsService;
  final SkillAnalysisService? analysisService;
  @override
  State<ConnectedHomeScreen> createState() => _ConnectedHomeScreenState();
}

class _ConnectedHomeScreenState extends State<ConnectedHomeScreen> {
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>>? _skills;
  List<Map<String, dynamic>> _assessments = [];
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
      if (widget.skillsService case final service?)
        part('Keterampilan', () async {
          _skills = await service.mine();
        }),
      if (widget.analysisService case final service?)
        part('Analisis', () async {
          _assessments = await service.history();
        }),
      part('Profil', () async {
        _profile = await widget.profileService.getMine();
      }),
      part('Tujuan', () async {
        _goals = await widget.goalService.list();
      }),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _visit(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final goal = _goals.where((g) => g['is_active'] == true).firstOrNull;
    final name = _profile?['display_name']?.toString().trim() ?? '';
    final count = _skills?.length ?? 0;
    final latest = _assessments
        .where((a) => a['career_goal_id'] == goal?['id'])
        .firstOrNull;
    final stale = latest != null &&
        (_skills ?? []).any(
          (skill) => (skill['updated_at'] ?? '').toString().compareTo(
            (latest['created_at'] ?? '').toString(),
          ) > 0,
        );
    final profileReady = name.isNotEmpty;
    final goalReady = goal != null;
    final skillsReady = count > 0;
    final analysisReady = latest != null && !stale;
    final completedJourney = [
      profileReady,
      goalReady,
      skillsReady,
      analysisReady,
    ].where((done) => done).length;
    final setup = _profile != null &&
        (_profile!['privacy'] as Map?)?['domain'] == null &&
        (_profile!['headline'] ?? '') == '' &&
        goal == null;
    final next = setup
        ? ('Lengkapi profil', SkillBridgeRouteNames.profileSetup)
        : goal == null
            ? ('Pilih tujuan karier', SkillBridgeRouteNames.careerGoal)
            : count == 0
                ? ('Tambah keterampilan', SkillBridgeRouteNames.evidenceReview)
                : latest == null || stale
                    ? ('Mulai analisis', SkillBridgeRouteNames.skillAnalysis)
                    : ('Lihat skill gap', SkillBridgeRouteNames.skillGap);

    Widget metric(IconData icon, int value, String label, Color tint) =>
        WorkflowCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          color: const Color(0xFFFCFDFE),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: tint, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WorkflowNumberTicker(
                      value: value,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: SbColors.ink,
                      ),
                    ),
                    WorkflowBody(label, size: 12),
                  ],
                ),
              ),
              const Icon(
                Icons.swipe_rounded,
                size: 18,
                color: Color(0xFFA3ADBB),
              ),
            ],
          ),
        );

    final actions = <(String, IconData, String)>[
      ('Keterampilan & bukti', Icons.folder_open_outlined, SkillBridgeRouteNames.evidenceReview),
      if (latest != null) ('Skill gap', Icons.insights_rounded, SkillBridgeRouteNames.skillGap),
      ('Roadmap belajar', Icons.route_rounded, SkillBridgeRouteNames.roadmap),
      ('Cari peluang', Icons.work_outline_rounded, SkillBridgeRouteNames.opportunities),
      ('Pelacakan lamaran', Icons.assignment_outlined, SkillBridgeRouteNames.applicationTracking),
      ('Aktivitas & notifikasi', Icons.notifications_none_rounded, SkillBridgeRouteNames.notifications),
      ('Tanya Kiko', Icons.auto_awesome_rounded, SkillBridgeRouteNames.careerBridge),
    ];

    return WorkflowScaffold(
      title: 'SkillBridge AI',
      selectedTab: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WorkflowEyebrow('BERANDA'),
          const SizedBox(height: 5),
          WorkflowScrambleText(
            name.isEmpty ? 'Selamat datang!' : 'Halo, $name.',
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: SbColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          if (_loading && _profile == null)
            const WorkflowLoadingState(message: 'Menyiapkan beranda…'),
          if (_error case final error?)
            WorkflowErrorState(message: error, onRetry: _load),
          WorkflowCard(
            color: const Color(0xFF20365A),
            borderColor: const Color(0xFF20365A),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const WorkflowEyebrow(
                            'TUJUAN KARIER',
                            color: Color(0xFFBFD1F3),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            goal?['title']?.toString() ??
                                (_loading ? 'Memuat tujuan…' : 'Tentukan tujuanmu'),
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 20,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Satu langkah kecil, progres nyata.',
                            style: TextStyle(
                              fontFamily: 'SourceSans3',
                              fontSize: 12,
                              color: Color(0xFFD5E0F2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    WorkflowProgressRing(
                      value: completedJourney / 4,
                      label: '$completedJourney/4',
                      color: const Color(0xFFA8C8FF),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                WorkflowPrimaryButton(
                  label: next.$1,
                  onPressed: _loading ? null : () => _visit(next.$2),
                  background: const Color(0xFF4D71C7),
                  icon: Icons.arrow_forward_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          WorkflowJourneyProgress(
            title: 'Perjalanan karier',
            subtitle: 'Tahap yang sudah kamu siapkan',
            completed: completedJourney,
            steps: const ['Profil', 'Tujuan', 'Skill', 'Analisis'],
          ),
          const SizedBox(height: 15),
          const WorkflowEyebrow('RINGKASAN'),
          const SizedBox(height: 8),
          WorkflowStackingCards(
            height: 126,
            cards: [
              metric(
                Icons.psychology_alt_outlined,
                count,
                'Skill tersimpan',
                SbColors.indigo,
              ),
              metric(
                Icons.track_changes_outlined,
                goal == null ? 0 : 1,
                'Tujuan karier',
                const Color(0xFF3C8A77),
              ),
              metric(
                Icons.insights_outlined,
                _assessments.length,
                'Analisis selesai',
                const Color(0xFF9C7845),
              ),
            ],
          ),
          const SizedBox(height: 17),
          const WorkflowEyebrow('AKSES CEPAT'),
          const SizedBox(height: 7),
          WorkflowCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 58),
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -1),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: SbColors.paleBlue,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(action.$2, color: SbColors.indigo, size: 19),
                    ),
                    title: Text(
                      action.$1,
                      style: const TextStyle(
                        fontFamily: 'SourceSans3',
                        fontWeight: FontWeight.w700,
                        color: SbColors.ink,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15,
                      color: SbColors.muted,
                    ),
                    onTap: () => _visit(action.$3),
                  ),
                ],
              ],
            ),
          ),
          if (_loading && _profile != null)
            const WorkflowLoadingState(
              message: 'Memperbarui ringkasan…',
              compact: true,
            ),
        ],
      ),
    );
  }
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
  bool _saving = false, _uploading = false, _loaded = false;
  Map<String, dynamic>? _goal;
  static const levels = [
    'Baru mengenal',
    'Dengan panduan',
    'Mandiri',
    'Mengatasi masalah sulit',
    'Membimbing orang lain',
  ];
  void _changed() {
    if (_saved && mounted) {
      setState(() => _saved = false);
    }
  }

  List<Map<String, dynamic>> _skills = const [];
  @override
  void initState() {
    super.initState();
    _skill.addListener(_changed);
    _description.addListener(_changed);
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
      _loaded = false;
      _skills = await widget.skillsService.mine();
      _loaded = true;
      final list = await CareerGoalService(widget.skillsService.client).list();
      _goal = list.where((g) => g['is_active'] == true).firstOrNull;
    } catch (_) {
      _error = _loaded
          ? 'Tujuan belum bisa dimuat. Coba lagi.'
          : 'Keterampilan belum bisa dimuat. Coba lagi.';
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
    setState(() => _uploading = true);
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
          _saved = false;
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
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  Future<void> _save() async {
    if (_skill.text.trim().isEmpty) {
      Scrollable.ensureVisible(_formKey.currentContext!);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nama keterampilan sebelum menyimpan.'),
        ),
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _saved = false;
      _saving = true;
    });
    try {
      final old = _skills
          .where(
            (s) =>
                s['skill_name'].toString().toLowerCase() ==
                _skill.text.trim().toLowerCase(),
          )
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
        'skill_name': old?['skill_name'] ?? _skill.text.trim(),
        'proficiency': _level,
        'experience_months': old?['experience_months'] ?? 0,
        'evidence': evidence,
      });
      if (!mounted) return;
      _skill.clear();
      _description.clear();
      _path = null;
      _fileName = null;
      setState(() {
        _saved = true;
        _level = 3;
      });
      await _load();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Keterampilan belum tersimpan. Periksa koneksi lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Keterampilan dan bukti',
    onBack: () => Navigator.maybePop(context),
    selectedTab: 4,
    footer: WorkflowBottomAction(
      label: _uploading
          ? 'Mengunggah bukti…'
          : _saving
          ? 'Menyimpan…'
          : _loading
          ? 'Memuat keterampilan…'
          : !_loaded
          ? 'Coba lagi'
          : _saved
          ? (_goal == null ? 'Pilih tujuan karier' : 'Analisis keterampilan')
          : 'Simpan ke profil',
      onPressed: _loading || _uploading
          ? null
          : !_loaded
          ? _load
          : _saved
          ? () => Navigator.pushNamed(
              context,
              _goal == null
                  ? SkillBridgeRouteNames.careerGoal
                  : SkillBridgeRouteNames.skillAnalysis,
            )
          : _save,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkflowEyebrow('Data akun · privat'),
        const SizedBox(height: 6),
        const WorkflowHero('Apa yang sudah kamu kuasai?', size: 30),
        const WorkflowBody(
          'Tambahkan skill dan bukti proyekmu.',
          size: 14,
        ),
        if (_loading && !_loaded)
          const WorkflowLoadingState(
            message: 'Memuat keterampilan…',
            compact: true,
          )
        else if (_saving)
          const WorkflowLoadingState(
            message: 'Menyimpan keterampilan…',
            compact: true,
          ),
        const SizedBox(height: 12),

        if (_goal != null) ...[
          WorkflowEyebrow('Contoh untuk ${_goal!['title']}'),
          Wrap(
            spacing: 6,
            children: [
              for (final name
                  in (_goal!['required_skills'] as List? ?? [])
                      .whereType<String>())
                ActionChip(
                  label: Text(name),
                  onPressed: () => _skill.text = name,
                ),
            ],
          ),
        ],
        WorkflowTextField(
          hintText: 'Misalnya JavaScript atau riset pasar',
          key: _formKey,
          label: 'Nama keterampilan',
          controller: _skill,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          isExpanded: true,
          key: ValueKey(_level),
          initialValue: _level,
          decoration: const InputDecoration(
            labelText: 'Tingkat keterampilan',
            border: OutlineInputBorder(),
          ),
          items: [
            for (var i = 1; i <= 5; i++)
              DropdownMenuItem(
                value: i,
                child: Text(
                  '$i · ${levels[i - 1]}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) => setState(() => _level = value ?? 3),
        ),
        const SizedBox(height: 8),
        WorkflowTextField(
          label: 'Kontribusimu (opsional)',
          hintText: 'Saya membuat filter pencarian dengan JavaScript.',
          controller: _description,
          maxLines: 4,
        ),
        OutlinedButton.icon(
          onPressed: _loading || _uploading ? null : _pickEvidence,
          icon: const Icon(Icons.upload_file),
          label: Text(_fileName ?? 'Unggah sertifikat / dokumen'),
        ),
        const WorkflowBody(
          'Kiko membaca catatanmu. Isi berkas privat tidak dibaca AI.',
          size: 14,
        ),
        if (_saved)
          const WorkflowStatus('Tersimpan · Tambahkan lagi atau lanjutkan'),
        if (_skills.isNotEmpty && _goal != null && !_saved)
          OutlinedButton(
            onPressed: _loading
                ? null
                : () => Navigator.pushNamed(
                    context,
                    SkillBridgeRouteNames.skillAnalysis,
                  ),
            child: const Text('Analisis keterampilan tersimpan'),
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
            description: 'Tambahkan keterampilan pertama di atas.',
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
  bool _saving = false;

  Future<void> _privacy(bool hide) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final service = ProfileService(widget.auth.client);
      final data = await service.getMine();
      final updated = await service.updateMine({
        'privacy': {...?data['privacy'] as Map?, 'hide_activity_details': hide},
      });
      if (mounted) setState(() => profile = Future.value(updated));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(backendMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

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
            if (!s.hasData) return const WorkflowLoadingState(message: 'Memuat profil…');
            return WorkflowCard(
              color: SbColors.paleBlue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: const Icon(Icons.person_rounded, size: 28, color: SbColors.indigo),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WorkflowHero(s.data!['display_name'] ?? '', size: 22),
                            WorkflowBody(s.data!['headline'] ?? 'Atur profil kariermu.', size: 13),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Sembunyikan detail aktivitas'),
                    subtitle: const Text('Tampilkan kategori dan waktu saja.'),
                    value: s.data!['privacy']?['hide_activity_details'] == true,
                    onChanged: _saving ? null : _privacy,
                  ),
                  if (_saving)
                    const WorkflowLoadingState(
                      message: 'Menyimpan pengaturan privasi…',
                      compact: true,
                    ),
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

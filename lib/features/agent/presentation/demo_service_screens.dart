import 'agent_review.dart';
import '../../applications/domain/application.dart';

import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';

import '../../shared/orbit_session.dart';

// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';

import '../../backend/auth_service.dart';
import '../../backend/backend_services.dart';
import '../../shared/workflow_widgets.dart';
import '../../shared/product_workflow_store.dart';
import '../../opportunities/presentation/opportunity_workflow_screens.dart'
    show ProductRouteArgs;
import '../../../skillbridge_route_names.dart';

/// Deterministic local service used to exercise the agent UI without a model,
/// network, account, or production credentials.
class LocalCareerBridgeAgentService {
  const LocalCareerBridgeAgentService({this.simulateFailure = false});

  final bool simulateFailure;

  Future<String> respond(String prompt) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (simulateFailure) throw const AgentServiceException();
    final normalized = prompt.toLowerCase();
    if (normalized.contains('pangkat')) {
      return 'Urutannya Belalang, Katak, Ular, lalu Elang. Ketuk lencana untuk melihat progres demo.';
    }
    if (normalized.contains('magang')) {
      return 'Siapkan CV dan proyek yang menjelaskan kontribusi serta hasil ujimu.';
    }
    if (normalized.contains('api') || normalized.contains('level')) {
      return 'Coba baca respons API di Dashboard Kampus dan catat hasil pengujianmu sebagai bukti.';
    }
    if (normalized.contains('roadmap') || normalized.contains('belajar')) {
      return 'Dari contoh profil Nadia, langkah yang bisa ditinjau adalah latihan integrasi API selama 45 menit. Dasarnya: dashboard kampus saat ini masih memakai data statis. Ini usulan simulasi, bukan analisis AI.';
    }
    if (normalized.contains('peluang') || normalized.contains('kerja')) {
      return 'Contoh lokal yang tersedia adalah Junior Frontend Engineer. Periksa sumber perusahaan sebelum memakai informasi ini; daftar tidak diperbarui secara live.';
    }
    return 'Saya bisa membantu meninjau bukti skill, langkah roadmap, atau contoh peluang. Jawaban ini berasal dari mock service lokal dan tidak menjalankan model AI.';
  }
}

class AgentServiceException implements Exception {
  const AgentServiceException();
}

class CareerBridgeScreen extends StatefulWidget {
  const CareerBridgeScreen({
    super.key,
    required this.store,
    this.service,
    this.agentService,
  });
  final ProductWorkflowStore store;
  final LocalCareerBridgeAgentService? service;
  final CareerAgentService? agentService;

  @override
  State<CareerBridgeScreen> createState() => _CareerBridgeScreenState();
}

class _CareerBridgeScreenState extends State<CareerBridgeScreen> {
  final _controller = TextEditingController();

  late final List<(String, bool)> _messages = widget.agentService == null
      ? OrbitSession.forStore(widget.store).messages
      : [];
  String _health = 'Memeriksa koneksi';
  final _trace = <int, List<String>>{};
  final _anchor = GlobalKey();
  bool _retrySend = false;
  int _checkNumber = 0;
  void _remember(int index, Object? tools) {
    if (tools is List) {
      _trace[index] = tools
          .whereType<String>()
          .map((t) => toolLabels[t])
          .whereType<String>()
          .toSet()
          .toList();
    }
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _anchor.currentContext == null) return;
      Scrollable.ensureVisible(
        _anchor.currentContext!,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.agentService != null) {
      _check();
      _restore();
    }
  }

  Future<void> _check() async {
    final check = ++_checkNumber;
    setState(() => _health = 'Memeriksa koneksi');
    try {
      final ok = await widget.agentService!.health();
      if (mounted && check == _checkNumber) {
        setState(() => _health = ok ? 'Terhubung' : 'Permintaan gagal');
      }
    } catch (e) {
      if (mounted && check == _checkNumber) {
        setState(() => _health = backendMessage(e));
      }
    }
  }

  Future<void> _restore() async {
    _retrySend = false;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.agentService!.recent();
      final pending = await widget.agentService!.pending();
      if (!mounted) return;
      setState(() {
        _pendingActions = pending;
        _conversationId = items.lastOrNull?['conversation_id'] as String?;
        _messages.clear();
        _trace.clear();
        for (final row in items.where(
          (e) => e['conversation_id'] == _conversationId,
        )) {
          _remember(_messages.length, row['metadata']?['tools']);
          _messages.add((
            row['role'] == 'assistant'
                ? chatText(row['content'])
                : row['content'] as String,
            row['role'] == 'user',
          ));
        }
      });
      if (_messages.isNotEmpty || pending.isNotEmpty) _reveal();
    } catch (e) {
      if (mounted) setState(() => _error = backendMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _loading = false;
  String? _error;
  bool _approved = false;
  String _localProposal = 'Latihan integrasi API · 45 menit';
  String? _conversationId;
  List<Map<String, dynamic>> _pendingActions = const [];
  late final LocalCareerBridgeAgentService _service =
      widget.service ?? const LocalCareerBridgeAgentService();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final prompt = _controller.text.trim();
    if (_loading) return;
    if (prompt.isEmpty || prompt.length > 4000) {
      setState(() {
        _error = 'Tulis pertanyaan dalam 1 sampai 4.000 karakter.';
        _retrySend = false;
      });
      return;
    }
    _checkNumber++;
    setState(() {
      _loading = true;
      _error = null;
      _lastPrompt = prompt;
      if (!_retrySend || _messages.lastOrNull != (prompt, true)) {
        _messages.add((prompt, true));
      }
      _retrySend = true;
      _controller.clear();
      _reveal();
    });
    try {
      String answer;
      if (widget.agentService != null) {
        final response = await widget.agentService!.send(
          message: prompt,
          conversationId: _conversationId,
        );
        _conversationId = response['conversation_id'] as String?;
        final message = response['message'] as String?;
        if (message == null || message.trim().isEmpty) {
          throw const FormatException('Jawaban Kiko kosong. Coba lagi.');
        }
        answer = chatText(message);
        _pendingActions = [
          ..._pendingActions,
          ...(response['pending_actions'] as List? ?? const [])
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item)),
        ];
        _remember(_messages.length, response['tools']);
        _health = 'Terhubung';
      } else {
        answer = await _service.respond(prompt);
      }
      if (!mounted) return;
      setState(() {
        _retrySend = false;
        _messages.add((answer, false));
        _reveal();
        _loading = false;
      });
    } on AgentServiceException {
      if (!mounted) return;
      setState(() {
        _error = 'Mock service sedang gagal. Coba lagi untuk mengulang.';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = backendMessage(e);
        _health = _error!;
        _loading = false;
      });
    }
  }

  Future<void> _reviewProposal() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tinjau usulan agen'),
        content: Text(
          '$_localProposal\n\nKeputusan ini hanya disimpan selama simulasi. Tidak ada tindakan eksternal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'reject'),
            child: const Text('Tolak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'edit'),
            child: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'approve'),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'edit') {
      var draft = _localProposal;
      final edited = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Edit usulan'),
          content: TextFormField(
            initialValue: draft,
            onChanged: (value) => draft = value,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, draft),
              child: const Text('Simpan revisi'),
            ),
          ],
        ),
      );
      if (!mounted || edited == null || edited.trim().isEmpty) return;
      setState(() {
        _approved = false;
        _localProposal = edited.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Revisi disimpan lokal dan menunggu persetujuan akhir.',
          ),
        ),
      );
    } else {
      setState(() => _approved = choice == 'approve');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            choice == 'approve'
                ? 'Usulan disetujui untuk simulasi lokal.'
                : 'Usulan ditolak. Tidak ada aksi yang dijalankan.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Kiko',
    onBack: widget.agentService == null
        ? () => Navigator.maybePop(context)
        : null,
    selectedTab: 5,
    footer: Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: TextField(
          controller: _controller,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _send(),
          decoration: InputDecoration(
            hintText: 'Tulis pesan untuk Kiko…',
            filled: true,
            fillColor: const Color(0xFFFCFDFE),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: SbColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: SbColors.teal, width: 1.4),
            ),
            suffixIcon: IconButton(
              tooltip: 'Kirim',
              onPressed: _loading ? null : _send,
              icon: const Icon(Icons.send),
            ),
          ),
        ),
      ),
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkflowEyebrow(
          widget.agentService == null
              ? 'Asisten karier · demo'
              : 'CareerBridge · $_health',
        ),
        const SizedBox(height: 6),
        const WorkflowScrambleText(
          'Ngobrol dengan Kiko.',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 27,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        if (widget.agentService == null)
          const _Notice('Mode demo · jawaban simulasi.')
        else
          const _Notice('Tanya skill, roadmap, atau peluang.'),
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE8F0FF), Color(0xFFDDEBE8)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x121D2A42),
                  blurRadius: 18,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/orbit/avatar.svg',
                width: 54,
                height: 54,
              ),
            ),
          ),
        ),
        if (widget.agentService != null)
          Wrap(
            children: [
              TextButton(
                onPressed: _health == 'Memeriksa koneksi' ? null : _check,
                child: const Text('Periksa koneksi'),
              ),
              TextButton(
                onPressed: _loading ? null : _restore,
                child: const Text('Muat ulang'),
              ),
            ],
          ),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final q in [
              if (widget.agentService != null) ...[
                'Skill apa yang sudah saya simpan?',
                'Susun roadmap belajar saya',
                'Apa peluang yang cocok?',
              ] else ...[
                'Bantu aku naik level!',
                'Apa bekal buat magang?',
                'Skill API wajib nggak?',
              ],
            ])
              ActionChip(
                label: Text(q),
                onPressed: _loading
                    ? null
                    : () {
                        _controller.text = q;
                        _send();
                      },
              ),
          ],
        ),
        Wrap(
          children: [
            for (final (name, route) in [
              ('Tinjau bukti', SkillBridgeRouteNames.evidenceReview),
              ('Aktivitas', SkillBridgeRouteNames.activity),
              ('Misi saya', SkillBridgeRouteNames.roadmap),
            ])
              TextButton(
                onPressed: () => Navigator.pushNamed(context, route),
                child: Text(name),
              ),
            if (widget.agentService == null)
              TextButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  SkillBridgeRouteNames.opportunityDetail,
                  arguments: const ProductRouteArgs(
                    opportunityId: 'jadiin-frontend-intern',
                  ),
                ),
                child: const Text('Jadi-In'),
              ),
          ],
        ),
        if (_messages.isEmpty && !_loading)
          const _Notice('Coba: “Apa langkah belajarku berikutnya?”'),
        for (final (i, message) in _messages.indexed) ...[
          if (_trace[i]?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: WorkflowBody(
                [
                  'Langkah Kiko · ${_trace[i]!.join(" · ")}',
                  if (_trace[i]!.contains(toolLabels['get_user_skills'])) 'Tingkat di profil kamu isi sendiri. Estimasi AI mengikuti bukti yang tersedia.',
                ].join('\n'),
                size: 14,
              ),
            ),
          Align(
            alignment: message.$2
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 310),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: message.$2 ? const Color(0xFFEAF1FF) : Colors.white,
                border: Border.all(color: SbColors.line.withValues(alpha: .7)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(message.$2 ? 18 : 5),
                  bottomRight: Radius.circular(message.$2 ? 5 : 18),
                ),
              ),
              child: Text(
                message.$1,
                style: const TextStyle(color: SbColors.ink, height: 1.35),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(key: _anchor, height: 1),
        if (_loading)
          WorkflowLoadingState(
            message: _retrySend
                ? 'Kiko sedang menyiapkan jawaban…'
                : 'Memuat percakapan…',
            compact: true,
          ),
        if (_error != null) ...[
          _Notice(_error!, color: const Color(0xFFFFF0E9)),
          TextButton.icon(
            onPressed: _retrySend
                ? _sendLast
                : widget.agentService == null
                ? () => setState(() => _error = null)
                : _restore,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
        if (_messages.any((item) => !item.$2)) ...[
          const SizedBox(height: 8),
          if (widget.agentService == null)
            OutlinedButton(
              onPressed: _reviewProposal,
              child: Text(
                _approved
                    ? 'Usulan disetujui'
                    : 'Edit, setujui, atau tolak usulan',
              ),
            ),
        ],
        for (final action in _pendingActions)
          AgentReview(
            key: ValueKey(
              action['updated_at'].toString() + action['id'].toString(),
            ),
            action: action,
            service: widget.agentService!,
            onChanged: _restore,
          ),
      ],
    ),
  );

  String _lastPrompt = '';
  Future<void> _sendLast() async {
    if (_messages.isNotEmpty && _messages.last.$2) {
      _lastPrompt = _messages.last.$1;
    }
    _controller.text = _lastPrompt;
    await _send();
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.authService});
  final AuthService? authService;
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController(text: 'nadia.putri@example.com');
  String? _error;
  bool _submitting = false;
  @override
  void initState() {
    super.initState();
    if (widget.authService != null) _email.clear();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Pemulihan akun',
    onBack: () => Navigator.pop(context),
    footer: WorkflowBottomAction(
      label: _submitting
          ? 'Mengirim…'
          : (widget.authService == null
                ? 'Kirim kode demo'
                : 'Kirim email pemulihan'),
      onPressed: _submitting
          ? null
          : () async {
              if (!_email.text.contains('@') || !_email.text.contains('.')) {
                setState(() => _error = 'Masukkan alamat email yang valid.');
                return;
              }
              setState(() {
                _error = null;
                _submitting = true;
              });
              try {
                if (widget.authService != null) {
                  await widget.authService!.requestPasswordReset(_email.text);
                }
              } catch (e) {
                if (mounted) {
                  setState(() {
                    _submitting = false;
                    _error = AuthService.errorMessage(
                      e,
                      'Email pemulihan tidak dapat dikirim. Coba lagi.',
                    );
                  });
                }
                return;
              }
              if (!context.mounted) return;
              setState(() => _submitting = false);
              Navigator.pushNamed(
                context,
                SkillBridgeRouteNames.recoveryCode,
                arguments: _email.text.trim(),
              );
            },
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkflowEyebrow('Akun / pemulihan'),
        const SizedBox(height: 8),
        Text(
          'Pulihkan akses akun.',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 30,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.authService == null
              ? 'Masukkan email demo untuk membuka langkah verifikasi. Tidak ada email yang dikirim.'
              : 'Masukkan email akun. Gunakan tautan atau kode dari email pemulihan.',
          style: TextStyle(color: SbColors.muted),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email',
            errorText: _error,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    ),
  );
}

class RecoveryCodeScreen extends StatefulWidget {
  const RecoveryCodeScreen({super.key, this.authService, this.email});
  final AuthService? authService;
  final String? email;
  @override
  State<RecoveryCodeScreen> createState() => _RecoveryCodeScreenState();
}

class _RecoveryCodeScreenState extends State<RecoveryCodeScreen> {
  final _code = TextEditingController(text: '482915');
  final _newPassword = TextEditingController();
  String? _error;
  bool _submitting = false;
  @override
  void initState() {
    super.initState();
    if (widget.authService != null) _code.clear();
  }

  @override
  void dispose() {
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Verifikasi pemulihan',
    onBack: () => Navigator.pop(context),
    footer: WorkflowBottomAction(
      label: _submitting
          ? 'Memverifikasi…'
          : (widget.authService == null
                ? 'Verifikasi kode'
                : 'Atur kata sandi baru'),
      onPressed: _submitting
          ? null
          : () async {
              if (widget.authService != null) {
                if (widget.authService!.currentUser == null &&
                    !AuthService.validOtp(_code.text)) {
                  setState(
                    () => _error = 'Masukkan 8 angka dari email pemulihan.',
                  );
                  return;
                }
                if (_newPassword.text.length < 8) {
                  setState(
                    () => _error = 'Kata sandi minimal delapan karakter.',
                  );
                  return;
                }
                setState(() {
                  _error = null;
                  _submitting = true;
                });
                try {
                  if (widget.authService!.currentUser != null &&
                      _code.text.isEmpty) {
                    await widget.authService!.updatePassword(_newPassword.text);
                  } else {
                    await widget.authService!.resetPasswordWithCode(
                      email: widget.email ?? '',
                      code: _code.text,
                      newPassword: _newPassword.text,
                    );
                  }
                  await widget.authService!.signOut();
                  if (!context.mounted) return;
                  return;
                } catch (e) {
                  if (mounted) {
                    setState(
                      () => _error = AuthService.errorMessage(
                        e,
                        'Kode pemulihan tidak valid atau kedaluwarsa. Coba kirim ulang.',
                      ),
                    );
                  }
                } finally {
                  if (mounted) setState(() => _submitting = false);
                }
                return;
              }
              if (_code.text.trim() != '482915') {
                setState(() => _error = 'Kode demo tidak cocok. Coba 482915.');
                return;
              }
              Navigator.popUntil(
                context,
                (route) =>
                    route.settings.name == SkillBridgeRouteNames.login ||
                    route.isFirst,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Kode demo cocok. Masuk kembali untuk melanjutkan.',
                  ),
                ),
              );
            },
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkflowEyebrow(
          widget.authService == null
              ? 'Kode pemulihan · simulasi'
              : 'Pemulihan akun',
        ),
        const SizedBox(height: 8),
        Text(
          widget.authService == null
              ? 'Periksa kode demo.'
              : 'Atur kata sandi baru.',
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 30,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        _Notice(
          widget.authService == null
              ? 'Kode lokal: 482915. Kode tidak dikirim melalui email atau SMS.'
              : widget.authService!.currentUser != null
              ? 'Tautan pemulihan terverifikasi. Pilih kata sandi baru.'
              : 'Masukkan kode pemulihan dari email ${widget.email ?? 'akun Anda'}.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _code,
          keyboardType: TextInputType.number,
          maxLength: widget.authService == null ? 6 : 8,
          decoration: InputDecoration(
            labelText: widget.authService?.currentUser != null
                ? 'Kode tidak diperlukan untuk tautan terverifikasi'
                : 'Kode verifikasi',
            errorText: _error,
            border: const OutlineInputBorder(),
          ),
        ),
        if (widget.authService != null) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _newPassword,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Kata sandi baru',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ],
    ),
  );
}

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key, this.notificationService});
  final NotificationService? notificationService;
  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _notifications = const [];
  bool _hidden = true;
  String _title(Map<String, dynamic> item) {
    final status = '${item['title']}'.split(' · ').last;
    return switch (item['type']) {
      'ai_action_requests' =>
        _hidden ? 'Kiko' : 'Kiko · ${actionStatus(status)}',
      'applications' ||
      'application_status' => _hidden ? 'Lamaran' : item['title'],
      'roadmaps' => _hidden ? 'Roadmap' : item['title'],
      'roadmap_milestones' =>
        _hidden
            ? 'Roadmap'
            : switch (status) {
                'completed' => 'Langkah selesai',
                'in_progress' => 'Langkah sedang dikerjakan',
                'pending' || 'not_started' => 'Langkah belum selesai',
                _ => 'Progres diperbarui',
              },
      'skill_assessments' => _hidden ? 'Keterampilan' : item['title'],
      _ => _hidden ? 'Aktivitas akun' : item['title'] ?? 'Notifikasi',
    };
  }

  String _detail(Map<String, dynamic> item) {
    final date = DateTime.tryParse('${item['created_at']}')?.toLocal();
    final l = MaterialLocalizations.of(context);
    final body = item['body'];
    final description = switch (item['type']) {
      'application_status' => switch (body) {
        'ready_to_submit' => ApplicationStatus.readyToSubmit.label,
        'under_review' => ApplicationStatus.underReview.label,
        _ =>
          ApplicationStatus.values
                  .where((v) => v.name == body)
                  .firstOrNull
                  ?.label ??
              'Lihat riwayat lamaran',
      },
      'roadmaps' || 'roadmap_milestones' => body ?? '',
      _ => '',
    };
    return [
      if (item['read_at'] == null) 'Baru',
      if (date != null)
        '${date.day}/${date.month}/${date.year} · ${l.formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: true)}',
      if (!_hidden && description.isNotEmpty) description,
    ].join(' · ');
  }

  @override
  void initState() {
    super.initState();
    if (widget.notificationService != null) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _stream?.cancel();
      _hidden = true;
      _hidden = await widget.notificationService!.hideDetails();
      _notifications = await widget.notificationService!.list();
      if (mounted) {
        _stream = widget.notificationService!.watch().listen(
          (rows) {
            if (mounted) setState(() => _notifications = rows);
          },
          onError: (Object e) {
            if (mounted) setState(() => _error = backendMessage(e));
          },
        );
      }
    } catch (_) {
      _error = 'Notifikasi belum dapat dimuat. Coba lagi.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  StreamSubscription<List<Map<String, dynamic>>>? _stream;
  @override
  void dispose() {
    _stream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title:
        ModalRoute.of(context)?.settings.name == SkillBridgeRouteNames.activity
        ? 'Aktivitas'
        : 'Notifikasi',
    onBack: widget.notificationService == null
        ? () => Navigator.maybePop(context)
        : null,
    selectedTab: 4,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkflowEyebrow(
          widget.notificationService == null
              ? 'TIMELINE · DEMO'
              : 'PEMBARUAN AKUN',
        ),
        const SizedBox(height: 8),
        const Text(
          'Kabar terbaru.',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 30,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.notificationService == null
              ? 'Pembaruan contoh untuk akun ini.'
              : _hidden
              ? 'Detail aktivitas disembunyikan.'
              : 'Pilih pembaruan untuk melihat detail.',
          style: const TextStyle(color: SbColors.muted),
        ),
        if (widget.notificationService != null) ...[
          if (_loading)
            const WorkflowLoadingState(
              message: 'Memuat pembaruan…',
              compact: true,
            ),
          if (_error != null)
            _Notice(
              _error!,
              actions: [
                TextButton(onPressed: _load, child: const Text('Coba lagi')),
              ],
            ),
          if (!_loading && _error == null && _notifications.isEmpty)
            const _Notice('Belum ada notifikasi.'),
          if (!_loading && _error == null)
            for (final item in _notifications)
              _NotificationTile(
                title: _title(item),
                detail: _detail(item),
                onTap: () async {
                  final id = item['id'] as String?;
                  if (id != null && item['read_at'] == null) {
                    try {
                      await widget.notificationService!.markRead(id);
                    } catch (e) {
                      if (mounted) setState(() => _error = backendMessage(e));
                      return;
                    }
                  }
                  if (!context.mounted) return;
                  await Navigator.pushNamed(context, switch (item['type']) {
                    'applications' || 'application_status' =>
                      SkillBridgeRouteNames.applicationTracking,
                    'roadmaps' ||
                    'roadmap_milestones' => SkillBridgeRouteNames.roadmap,
                    'skill_assessments' => SkillBridgeRouteNames.skillGap,
                    _ => SkillBridgeRouteNames.careerBridge,
                  });
                  if (mounted) await _load();
                },
              ),
        ] else ...[
          const SizedBox(height: 12),
          _NotificationTile(
            title: 'Tinjau rekomendasi misi',
            detail: 'Latihan API menunggu persetujuanmu.',
            onTap: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.missionApproval,
              arguments: const ProductRouteArgs(
                approvalId: 'mission-mock-api',
                missionId: 'mock-api-45',
              ),
            ),
          ),
          _NotificationTile(
            title: 'Skill Analysis tersedia',
            detail: 'Lihat bukti contoh yang dipetakan.',
            onTap: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.skillAnalysis,
            ),
          ),
          _NotificationTile(
            title: 'Aktivitas agent',
            detail: 'Buka catatan simulasi dan status izin.',
            onTap: () =>
                Navigator.pushNamed(context, SkillBridgeRouteNames.activity),
          ),
          _NotificationTile(
            title: 'Peluang baru untuk ditinjau',
            detail: 'Contoh lokal · periksa sumber sebelum bertindak.',
            onTap: () => Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.opportunitySearch,
            ),
          ),
        ],
      ],
    ),
  );
}

class EvidenceHistoryScreen extends StatelessWidget {
  const EvidenceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Riwayat bukti',
    onBack: () => Navigator.pop(context),
    selectedTab: 4,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkflowEyebrow('PORTOFOLIO'),
        const SizedBox(height: 6),
        const WorkflowHero('Status bukti.', size: 29),
        const SizedBox(height: 10),
        WorkflowCard(
          child: Column(
            children: const [
              _EvidenceStep(
                icon: Icons.upload_file_rounded,
                title: 'Pengiriman bukti',
                subtitle: 'Contoh artefak profil tersedia.',
                status: 'CONTOH',
              ),
              Divider(height: 22),
              _EvidenceStep(
                icon: Icons.fact_check_outlined,
                title: 'Pemeriksaan',
                subtitle: 'Belum ada pemeriksaan AI.',
                status: 'MENUNGGU',
              ),
              Divider(height: 22),
              _EvidenceStep(
                icon: Icons.verified_outlined,
                title: 'Persetujuan',
                subtitle: 'Keputusan tetap di tanganmu.',
                status: 'MANUAL',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const WorkflowEmptyState(
          title: 'Belum ada hasil verifikasi',
          description: 'Hasil akan tampil setelah bukti diperiksa dan kamu menyetujuinya.',
          icon: Icons.shield_outlined,
        ),
        const SizedBox(height: 10),
        WorkflowPrimaryButton(
          label: 'Kelola bukti',
          onPressed: () => Navigator.pushNamed(
            context,
            SkillBridgeRouteNames.evidenceReview,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(
            context,
            SkillBridgeRouteNames.activity,
          ),
          child: const Text('Lihat aktivitas'),
        ),
      ],
    ),
  );
}

class _EvidenceStep extends StatelessWidget {
  const _EvidenceStep({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: SbColors.paleBlue,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: SbColors.indigo),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            WorkflowBody(subtitle, size: 12),
          ],
        ),
      ),
      const SizedBox(width: 8),
      WorkflowStatus(status),
    ],
  );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final String title, detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 9),
    child: ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'SourceSans3',
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(detail),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice(
    this.text, {
    this.color = SbColors.paleMint,
    this.actions = const [],
  });
  final String text;
  final Color color;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: SbColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: const TextStyle(color: SbColors.ink, height: 1.4)),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 4, runSpacing: 4, children: actions),
        ],
      ],
    ),
  );
}

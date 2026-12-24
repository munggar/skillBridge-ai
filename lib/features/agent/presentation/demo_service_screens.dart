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
  String _health = 'Checking connection';
  @override
  void initState() {
    super.initState();
    if (widget.agentService != null) {
      _check();
      _restore();
    }
  }

  Future<void> _check() async {
    setState(() => _health = 'Checking connection');
    try {
      final ok = await widget.agentService!.health();
      if (mounted) {
        setState(() => _health = ok ? 'Connected' : 'Request failed');
      }
    } catch (e) {
      if (mounted) setState(() => _health = backendMessage(e));
    }
  }

  Future<void> _restore() async {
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
        _messages
          ..clear()
          ..addAll(
            items
                .where((e) => e['conversation_id'] == _conversationId)
                .map((m) => (m['content'] as String, m['role'] == 'user')),
          );
      });
    } catch (e) {
      if (mounted) setState(() => _error = backendMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _loading = false;
  String? _error;
  bool _approved = false;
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
    if (prompt.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _lastPrompt = prompt;
      _messages.add((prompt, true));
      _controller.clear();
    });
    try {
      String answer;
      if (widget.agentService != null) {
        final response = await widget.agentService!.send(
          message: prompt,
          conversationId: _conversationId,
        );
        _conversationId = response['conversation_id'] as String?;
        answer =
            response['message'] as String? ?? 'Respons CareerBridge kosong.';
        _pendingActions = [
          ..._pendingActions,
          ...(response['pending_actions'] as List? ?? const [])
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item)),
        ];
        _health = 'Connected';
      } else {
        answer = await _service.respond(prompt);
      }
      if (!mounted) return;
      setState(() {
        _messages.add((answer, false));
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
        _health = 'Request failed';
        _loading = false;
      });
    }
  }

  Future<void> _reviewProposal() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tinjau usulan agen'),
        content: const Text(
          'Usulan hanya akan disimpan sebagai keputusan lokal setelah kamu memilih. Tidak ada tindakan eksternal.',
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
      final editController = TextEditingController(
        text: 'Latihan integrasi API · 45 menit',
      );
      final edited = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Edit usulan'),
          content: TextField(controller: editController, autofocus: true),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, editController.text),
              child: const Text('Simpan revisi'),
            ),
          ],
        ),
      );
      editController.dispose();
      if (!mounted || edited == null || edited.trim().isEmpty) return;
      setState(() => _approved = false);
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
    onBack: () => Navigator.maybePop(context),
    selectedTab: 5,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkflowEyebrow(
          widget.agentService == null
              ? 'Asisten karier · mock service'
              : 'CareerBridge · $_health',
        ),
        const SizedBox(height: 6),
        const Text(
          'Ngobrol dengan Kiko.',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 27,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        if (widget.agentService == null)
          const _Notice(
            'Demo lokal. Jawaban deterministik, bukan hasil model AI. Tidak ada tindakan penting yang berjalan tanpa persetujuan.',
          )
        else
          const _Notice(
            'CareerBridge membaca data akunmu. Usulan yang mengubah data menunggu persetujuan sebelum dijalankan.',
          ),
        const SizedBox(height: 12),
        Center(
          child: SvgPicture.asset(
            'assets/orbit/avatar.svg',
            width: 76,
            height: 76,
          ),
        ),
        if (widget.agentService != null)
          Wrap(
            children: [
              TextButton(
                onPressed: _health == 'Checking connection' ? null : _check,
                child: const Text('Periksa koneksi'),
              ),
              TextButton(
                onPressed: _loading ? null : _restore,
                child: const Text('Muat ulang'),
              ),
            ],
          ),
        Wrap(
          spacing: 6,
          children: [
            for (final q in [
              'Bantu aku naik level!',
              'Apa bekal buat magang?',
              'Skill API wajib nggak?',
              if (widget.agentService == null) ...[
                'Cek pangkatku',
                'Lihat urutan pangkat',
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
        if (_messages.isEmpty)
          const _Notice(
            'Coba tanyakan: “Apa langkah belajar berikutnya?” atau “Tunjukkan peluang kerja”.',
          ),
        for (final message in _messages) ...[
          Align(
            alignment: message.$2
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 310),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: message.$2 ? SbColors.paleBlue : Colors.white,
                border: Border.all(color: SbColors.line),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                message.$1,
                style: const TextStyle(color: SbColors.ink, height: 1.35),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_loading) const LinearProgressIndicator(),
        if (_error != null) ...[
          _Notice(_error!, color: const Color(0xFFFFF0E9)),
          TextButton.icon(
            onPressed: _lastPrompt.isEmpty ? _restore : _sendLast,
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
          _ActionApprovalCard(
            key: ValueKey(
              action['updated_at'].toString() + action['id'].toString(),
            ),
            action: action,
            service: widget.agentService!,
            onChanged: _restore,
          ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _send(),
          decoration: InputDecoration(
            labelText: 'Tanyakan pada CareerBridge',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: 'Kirim',
              onPressed: _loading ? null : _send,
              icon: const Icon(Icons.send),
            ),
          ),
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

class _ActionApprovalCard extends StatefulWidget {
  const _ActionApprovalCard({
    super.key,
    required this.action,
    required this.service,
    required this.onChanged,
  });
  final Map<String, dynamic> action;
  final CareerAgentService service;
  final VoidCallback onChanged;
  @override
  State<_ActionApprovalCard> createState() => _ActionApprovalCardState();
}

class _ActionApprovalCardState extends State<_ActionApprovalCard> {
  bool _busy = false;
  String? _error;
  late Map<String, dynamic>? _editedArguments =
      widget.action['edited_arguments'] as Map<String, dynamic>?;
  late String _version = widget.action['updated_at'] as String;
  Future<void> _decide(String decision, [Map<String, dynamic>? edited]) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.service.decideAction(
        actionId: widget.action['id'] as String,
        version: _version,
        decision: decision,
        editedArguments: edited,
      );
      if (!mounted) return;
      if (result['requires_confirmation'] == true) {
        setState(() {
          _busy = false;
          _version = result['action']['updated_at'];
          _editedArguments = Map<String, dynamic>.from(
            (result['action'] as Map)['edited_arguments'] as Map? ?? {},
          );
        });
      } else {
        final status = result['action']['status'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == 'executed'
                  ? 'Tindakan berhasil dijalankan.'
                  : 'Usulan ditolak.',
            ),
          ),
        );
        widget.onChanged();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = backendMessage(e);
        });
      }
    }
  }

  Future<void> _edit() async {
    final arguments = Map<String, dynamic>.from(
      _editedArguments ?? widget.action['arguments'] as Map? ?? {},
    );
    final title = TextEditingController(
      text:
          (arguments['title'] ??
                  arguments['cover_letter'] ??
                  arguments['note'] ??
                  arguments['opportunity_id'] ??
                  '')
              .toString(),
    );
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit usulan'),
        content: TextField(
          controller: title,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, title.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    title.dispose();
    if (value == null || value.isEmpty || !mounted) return;
    if (arguments.containsKey('title')) {
      arguments['title'] = value;
    } else if (arguments.containsKey('cover_letter')) {
      arguments['cover_letter'] = value;
    } else if (arguments.containsKey('application_id')) {
      arguments['note'] = value;
    } else {
      arguments['opportunity_id'] = value;
    }
    await _decide('edit', arguments);
  }

  @override
  Widget build(BuildContext context) {
    final args =
        _editedArguments ?? (widget.action['arguments'] as Map? ?? const {});
    return _Notice(
      '${widget.action['tool_name']}\n${args.entries.map((entry) => '${entry.key}: ${entry.value}').join('\n')}',
      color: const Color(0xFFE7F0FF),
      actions: _busy
          ? const [CircularProgressIndicator()]
          : [
              TextButton(
                onPressed: () => _decide('reject'),
                child: const Text('Tolak'),
              ),
              TextButton(onPressed: _edit, child: const Text('Edit')),
              FilledButton(
                onPressed: () => _decide('approve'),
                child: const Text('Setujui'),
              ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
    );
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
                : 'Kirim tautan pemulihan'),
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
              } catch (_) {
                if (mounted) {
                  setState(() {
                    _submitting = false;
                    _error = 'Email pemulihan tidak dapat dikirim. Coba lagi.';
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
                } catch (_) {
                  if (mounted) {
                    setState(
                      () => _error = 'Kode pemulihan tidak valid atau kedaluwarsa. Coba kirim ulang.',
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
          maxLength: widget.authService == null ? 6 : 10,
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
    onBack: () => Navigator.pop(context),
    selectedTab: 3,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkflowEyebrow(
          widget.notificationService == null
              ? 'Pembaruan akun · simulasi'
              : 'Pembaruan akun',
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
              ? 'Empat notifikasi contoh. Pilih untuk membuka konteksnya.'
              : 'Pembaruan akun tersimpan secara aman.',
          style: const TextStyle(color: SbColors.muted),
        ),
        if (widget.notificationService != null) ...[
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            _Notice(
              _error!,
              actions: [
                TextButton(onPressed: _load, child: const Text('Coba lagi')),
              ],
            ),
          if (!_loading && _error == null && _notifications.isEmpty)
            const _Notice('Belum ada notifikasi.'),
          for (final item in _notifications)
            _NotificationTile(
              title: '${item['title'] ?? 'Notifikasi'}',
              detail: '${item['body'] ?? ''}',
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
                Navigator.pushNamed(context, switch (item['type']) {
                  'applications' || 'application_status' =>
                    SkillBridgeRouteNames.applicationTracking,
                  'roadmaps' ||
                  'roadmap_milestones' => SkillBridgeRouteNames.roadmap,
                  'skill_assessments' => SkillBridgeRouteNames.skillGap,
                  _ => SkillBridgeRouteNames.careerBridge,
                });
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
    selectedTab: 3,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkflowEyebrow('Riwayat / bukti & keputusan'),
        const SizedBox(height: 8),
        const Text(
          'Keputusan atas bukti.',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 28,
            color: SbColors.ink,
          ),
        ),
        const Text(
          'Riwayat terbaru · waktu simulasi',
          style: TextStyle(color: SbColors.muted),
        ),
        const SizedBox(height: 14),
        const _Notice(
          'PROSES PENILAIAN\n\n01  Pengiriman bukti\nContoh artefak profil tersedia.\n\n02  Pemeriksaan\nBelum ada pemeriksaan agent.\n\n03  Lampiran pendukung\nBelum ada penilaian.\n\n04  Persetujuan pengguna\nKeputusan tercatat hanya setelah kamu memilih.',
        ),
        const SizedBox(height: 12),
        const _Notice(
          'HASIL PEMERIKSAAN AGEN\n\nBelum ada keputusan AI.\nTidak ada penilaian atau verifikasi otomatis yang berjalan.',
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () =>
              Navigator.pushNamed(context, SkillBridgeRouteNames.skillAnalysis),
          child: const Text('Buka bukti di Skill Analysis'),
        ),
        OutlinedButton(
          onPressed: () =>
              Navigator.pushNamed(context, SkillBridgeRouteNames.activity),
          child: const Text('Lihat aktivitas simulasi'),
        ),
      ],
    ),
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

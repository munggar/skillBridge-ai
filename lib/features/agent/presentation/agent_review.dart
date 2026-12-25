// ignore: deprecated_member_use -- Shared Flutter Material scaffold.
import 'package:flutter/material.dart';

import '../../backend/backend_services.dart';
import '../../shared/workflow_widgets.dart';
import '../../../skillbridge_route_names.dart';

const toolLabels = <String, String>{
  'get_user_profile': 'Membaca profil',
  'get_user_skills': 'Memeriksa keterampilan',
  'get_career_goals': 'Membaca tujuan karier',
  'analyze_skill_gap': 'Membandingkan hasil analisis',
  'search_opportunities': 'Mencari peluang',
  'match_opportunities': 'Mencocokkan peluang',
  'get_user_activities': 'Memeriksa aktivitas',
  'generate_career_roadmap': 'Menyusun usulan roadmap',
  'create_application_draft': 'Menyiapkan usulan draf',
  'update_application_status': 'Mengusulkan perubahan status',
  'save_opportunity': 'Mengusulkan simpan peluang',
};

String actionStatus(String value) => switch (value) {
  'pending_approval' => 'Menunggu persetujuan',
  'edited' => 'Revisi menunggu persetujuan',
  'approved' => 'Usulan disetujui',
  'rejected' => 'Usulan ditolak',
  'failed' => 'Tindakan gagal',
  'executed' => 'Tindakan selesai',
  'expired' => 'Usulan kedaluwarsa',
  _ => 'Pembaruan Kiko',
};
String chatText(String content) {
  final parts = content.split(' · ');
  if (parts.length == 3 &&
      parts.first == 'Kiko' &&
      toolLabels.containsKey(parts[1])) {
    return '${toolLabels[parts[1]]}\n${actionStatus(parts.last)}';
  }
  // Render short Markdown tables as labelled rows, even on narrow screens.
  final lines = content
      .replaceAllMapped(RegExp(r'\*\*([^*\n]+)\*\*'), (m) => m[1]!)
      .split('\n');
  List<String> cells(String row) => row
      .trim()
      .replaceFirst(RegExp(r'^\|'), '')
      .replaceFirst(RegExp(r'\|$'), '')
      .split('|')
      .map((s) => s.trim())
      .toList();
  final out = <String>[];
  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (i + 1 < lines.length &&
        line.contains('|') &&
        lines[i + 1].contains('|')) {
      final names = cells(line);
      final divider = cells(lines[i + 1]);
      if (i + 2 < lines.length &&
          lines[i + 2].contains('|') &&
          cells(lines[i + 2]).length == names.length &&
          names.length == divider.length &&
          divider.every((c) => RegExp(r'^:?-{2,}:?$').hasMatch(c))) {
        i++;
        while (i + 1 < lines.length && lines[i + 1].contains('|')) {
          final values = cells(lines[i + 1]);
          if (values.length != names.length) break;
          i++;
          out.add(
            [
              for (int j = 0; j < names.length; j++)
                '${names[j]} · ${values[j]}',
            ].join('\n'),
          );
          if (i + 1 < lines.length && lines[i + 1].contains('|')) out.add('');
        }
        continue;
      }
    }
    out.add(
      line
          .replaceFirst(RegExp(r'^#{1,6} +'), '')
          .replaceFirst(RegExp(r'^[-*] +'), '• '),
    );
  }
  return out.join('\n');
}

class AgentReview extends StatefulWidget {
  const AgentReview({
    super.key,
    required this.action,
    required this.service,
    required this.onChanged,
  });
  final Map<String, dynamic> action;
  final CareerAgentService service;
  final VoidCallback onChanged;
  @override
  State<AgentReview> createState() => _AgentReviewState();
}

class _AgentReviewState extends State<AgentReview> {
  late Map<String, dynamic> _record = widget.action;
  String get tool => _record['tool_name'];
  Map<String, dynamic> get args => Map<String, dynamic>.from(
    _record['edited_arguments'] ?? _record['arguments'],
  );
  bool _busy = false;
  String? _error;
  String? _target;
  bool get _roadmap => tool == 'generate_career_roadmap';
  bool get _status => tool == 'update_application_status';
  bool get _save => tool == 'save_opportunity';
  bool get _pending =>
      const {'pending_approval', 'edited'}.contains(_record['status']);
  bool get _expired =>
      !(DateTime.tryParse(_record['expires_at'] ?? '')
              ?.isAfter(DateTime.now()) ??
          false);
  String get _change => args['status'] == 'withdrawn'
      ? 'Menandai lamaran ditarik'
      : 'Menandai draf siap dikirim';
  String get _title => switch (tool) {
    'generate_career_roadmap' => 'Simpan roadmap',
    'create_application_draft' => 'Buat draf lamaran',
    'update_application_status' => _change,
    'save_opportunity' => 'Simpan peluang',
    _ => 'Usulan tidak dikenali',
  };
  String get _effect => _roadmap
      ? 'Langkah ini akan ditambahkan ke Roadmap.'
      : _save
      ? 'Peluang akan masuk ke daftar tersimpan.'
      : 'Hanya pelacakan di SkillBridge yang berubah. Tidak ada pesan atau lamaran yang dikirim ke perusahaan.';
  @override
  void initState() {
    super.initState();
    if (!_roadmap) _resolve();
  }

  Future<void> _resolve() async {
    try {
      final name = await widget.service.targetName(args);
      if (mounted) {
        setState(() {
          _target = name;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = 'Tujuan usulan belum bisa diperiksa. Muat ulang sebelum menyetujui.',
        );
      }
    }
  }

  Future<void> _confirm(String decision) async {
    if (_busy) return;
    final yes = decision == 'approve';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(yes ? '$_title?' : 'Tolak usulan ini?'),
        content: SingleChildScrollView(
          child: Text(
            yes
                ? '${_target ?? args['title']}\n\n$_effect'
                : 'Usulan ditutup. Data sebelumnya tetap sama.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(yes ? 'Ya, setujui' : 'Ya, tolak'),
          ),
        ],
      ),
    );
    if (mounted && ok == true) await _decide(decision);
  }

  Future<void> _decide(String decision, [Map<String, dynamic>? edited]) async {
    if (_busy || !_pending) return;
    if (_expired) {
      setState(() => _error = 'Waktu persetujuan habis. Minta usulan baru.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.service.decideAction(
        actionId: _record['id'],
        version: _record['updated_at'],
        decision: decision,
        editedArguments: edited,
      );
      if (!mounted) return;
      final fresh = Map<String, dynamic>.from(result['action']);
      if (fresh['status'] == 'edited') {
        setState(() {
          _record = fresh;
          if (!_roadmap) _target = null;
        });
        if (!_roadmap) await _resolve();
        return;
      }
      final done = fresh['status'] == 'executed';
      if (!done && fresh['status'] != 'rejected') {
        throw const FormatException(
          'Muat ulang untuk memastikan hasil tindakan.',
        );
      }
      if (!mounted) return;
      setState(() => _record = fresh);
      final nav = Navigator.of(context);
      final route = _roadmap
          ? SkillBridgeRouteNames.roadmap
          : _save
          ? SkillBridgeRouteNames.opportunitySearch
          : SkillBridgeRouteNames.applicationTracking;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !done
                ? 'Usulan ditolak. Tidak ada perubahan.'
                : _roadmap
                ? 'Roadmap tersimpan.'
                : _save
                ? 'Peluang tersimpan.'
                : 'Pelacakan lamaran diperbarui.',
          ),
          action: done
              ? SnackBarAction(
                  label: 'Lihat',
                  onPressed: () {
                    if (nav.mounted) nav.pushNamed(route);
                  },
                )
              : null,
        ),
      );
      widget.onChanged();
    } catch (e) {
      if (mounted) setState(() => _error = backendMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit() async {
    if (_save) {
      try {
        final options = await widget.service.alternatives();
        if (!mounted) return;
        final selected = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: const Text('Pilih peluang'),
            children: [
              for (final o in options)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, o['id']),
                  child: Text('${o['title']} · ${o['company']}'),
                ),
              if (options.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada peluang lain.'),
                ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
            ],
          ),
        );
        if (mounted && selected != null && selected != args['opportunity_id']) {
          await _decide('edit', {'opportunity_id': selected});
        }
      } catch (e) {
        if (mounted) setState(() => _error = backendMessage(e));
      }
      return;
    }
    final updated = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) =>
          _EditProposal(initial: args, isRoadmap: _roadmap, isStatus: _status),
    );
    if (mounted && updated != null) await _decide('edit', updated);
  }

  @override
  Widget build(BuildContext context) {
    final steps = (args['milestones'] as List? ?? []).whereType<Map>();
    final ready =
        (_roadmap || _save || _status || tool == 'create_application_draft') &&
        (_roadmap ? steps.isNotEmpty : _target != null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: WorkflowCard(
        color: SbColors.paleBlue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkflowEyebrow(
              _expired ? 'Usulan kedaluwarsa' : actionStatus(_record['status']),
            ),
            const SizedBox(height: 8),
            WorkflowHero(_title, size: 21),
            if (_roadmap) ...[
              Text(args['title'] ?? ''),
              WorkflowBody(args['summary'] ?? '', size: 14),
              for (final (i, m) in steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    '${i + 1}. ${m['title']}\n${m['description'] ?? ""}',
                  ),
                ),
            ] else ...[
              Text(_target ?? 'Memeriksa tujuan…'),
              if (!_save)
                WorkflowBody(
                  args['cover_letter'] ?? args['note'] ?? '',
                  size: 14,
                ),
            ],
            const Divider(),
            WorkflowBody(_effect, size: 14),
            if (_error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: const TextStyle(color: SbColors.red),
                ),
              ),
            if (_expired || _error != null)
              TextButton(
                onPressed: widget.onChanged,
                child: const Text('Muat ulang usulan'),
              ),
            if (_busy)
              const WorkflowLoadingState(
                message: 'Menyimpan keputusan…',
                compact: true,
              )
            else if (_pending && !_expired) ...[
              const SizedBox(height: 10),
              WorkflowPrimaryButton(
                label: 'Setujui',
                onPressed: ready ? () => _confirm('approve') : null,
              ),
              Wrap(
                alignment: WrapAlignment.spaceEvenly,
                children: [
                  TextButton(onPressed: _edit, child: const Text('Edit')),
                  TextButton(
                    onPressed: () => _confirm('reject'),
                    child: const Text(
                      'Tolak',
                      style: TextStyle(color: SbColors.red),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditProposal extends StatefulWidget {
  const _EditProposal({
    required this.initial,
    required this.isRoadmap,
    required this.isStatus,
  });
  final Map<String, dynamic> initial;
  final bool isRoadmap, isStatus;
  @override
  State<_EditProposal> createState() => _EditProposalState();
}

class _EditProposalState extends State<_EditProposal> {
  final form = GlobalKey<FormState>();
  late final draft = Map<String, dynamic>.from(widget.initial);
  late final steps = (draft['milestones'] as List? ?? [])
      .whereType<Map>()
      .map((m) => Map<String, dynamic>.from(m))
      .toList();
  Widget _field(
    Map<String, dynamic> item,
    String key,
    String label,
    int limit, {
    bool optional = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      initialValue: item[key] ?? '',
      minLines: 1,
      maxLines: key == 'title' ? 2 : 5,
      maxLength: limit,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) => !optional && (value ?? '').trim().isEmpty
          ? 'Lengkapi bagian ini.'
          : null,
      onSaved: (v) => item[key] = v!.trim(),
    ),
  );
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit usulan'),
    scrollable: true,
    content: Form(
      key: form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Revisi akan ditinjau lagi sebelum dijalankan.'),
          if (widget.isRoadmap) ...[
            _field(draft, 'title', 'Judul roadmap', 160),
            _field(draft, 'summary', 'Ringkasan', 2000, optional: true),
            for (final (i, m) in steps.indexed) ...[
              _field(m, 'title', 'Langkah ${i + 1}', 160),
              _field(m, 'description', 'Target latihan', 1000, optional: true),
            ],
          ] else if (widget.isStatus) ...[
            DropdownButtonFormField<String>(
              initialValue: draft['status'],
              items: const [
                DropdownMenuItem(
                  value: 'ready_to_submit',
                  child: Text('Siap dikirim'),
                ),
                DropdownMenuItem(value: 'withdrawn', child: Text('Ditarik')),
              ],
              onChanged: (v) => draft['status'] = v,
            ),
            _field(draft, 'note', 'Catatan', 1000, optional: true),
          ] else
            _field(draft, 'cover_letter', 'Surat pengantar', 6000),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) return;
          form.currentState!.save();
          if (widget.isRoadmap) draft['milestones'] = steps;
          Navigator.pop(context, draft);
        },
        child: const Text('Simpan revisi'),
      ),
    ],
  );
}

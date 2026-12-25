// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../opportunities/domain/opportunity.dart';
import '../../opportunities/domain/skill_matching_service.dart';
import '../../shared/product_workflow_store.dart';
import '../../shared/workflow_widgets.dart';
import '../../../skillbridge_route_names.dart';

class ProductRouteArgs {
  const ProductRouteArgs({
    this.opportunityId,
    this.applicationId,
    this.approvalId,
    this.missionId,
    this.selectedTab = 2,
  });
  final String? opportunityId;
  final String? applicationId;
  final String? approvalId;
  final String? missionId;
  final int selectedTab;
}

class OpportunitySearchScreen extends StatefulWidget {
  const OpportunitySearchScreen({super.key, required this.store});
  final ProductWorkflowStore store;
  @override
  State<OpportunitySearchScreen> createState() =>
      _OpportunitySearchScreenState();
}

class _OpportunitySearchScreenState extends State<OpportunitySearchScreen> {
  final _searchController = TextEditingController();
  OpportunityType? _type;
  String? _location;
  String? _category;
  bool _savedOnly = false;
  late Future<List<Opportunity>> _results;

  @override
  void initState() {
    super.initState();
    _results = _search();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Opportunity>> _search() => widget.store.opportunities.search(
    OpportunityQuery(
      text: _searchController.text,
      type: _type,
      location: _location,
      category: _category,
      savedOnly: _savedOnly,
    ),
  );

  void _refresh() {
    final next = _search();
    setState(() {
      _results = next;
    });
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Cari peluang',
    selectedTab: 2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkflowEyebrow(
          widget.store.connected
              ? 'Peluang terbit'
              : 'Peluang · data contoh lokal',
        ),
        const SizedBox(height: 6),
        const WorkflowHero('Cari peluang.', size: 29),
        const SizedBox(height: 4),
        WorkflowBody(
          widget.store.connected
              ? 'Jabatan, perusahaan, atau lokasi.'
              : 'Data contoh · cek sumber sebelum melamar.',
          size: 13,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _refresh(),
          decoration: InputDecoration(
            labelText: widget.store.connected
                ? 'Jabatan, perusahaan, atau lokasi'
                : 'Jabatan, perusahaan, atau skill',
            prefixIcon: const Icon(Icons.search, color: SbColors.teal),
            suffixIcon: IconButton(
              tooltip: 'Cari',
              onPressed: _refresh,
              icon: const Icon(Icons.arrow_forward),
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: SbColors.line),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const WorkflowEyebrow('Jenis peluang'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _filterChip('Semua', _type == null, () {
              _type = null;
              _refresh();
            }),
            _filterChip('Magang', _type == OpportunityType.internship, () {
              _type = OpportunityType.internship;
              _refresh();
            }),
            _filterChip('Penuh waktu', _type == OpportunityType.fullTime, () {
              _type = OpportunityType.fullTime;
              _refresh();
            }),
            _filterChip(
              'Kontrak / proyek',
              _type == OpportunityType.contract,
              () {
                _type = OpportunityType.contract;
                _refresh();
              },
            ),
            _filterChip(
              _savedOnly ? 'Tersimpan ✓' : 'Tersimpan',
              _savedOnly,
              () {
                _savedOnly = !_savedOnly;
                _refresh();
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _drop(
                'Lokasi',
                _location,
                const ['Semua lokasi', 'Remote', 'Hybrid', 'On-site'],
                (value) {
                  _location = value == 'Semua lokasi' ? null : value;
                  _refresh();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _drop(
                'Kategori',
                _category,
                const [
                  'Semua kategori',
                  'Teknologi',
                  'Frontend',
                  'Engineering',
                  'Desain',
                  'UX Research',
                  'Bisnis',
                  'Marketing',
                ],
                (value) {
                  _category = value == 'Semua kategori' ? null : value;
                  _refresh();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const WorkflowEyebrow('Hasil pencarian'),
        const SizedBox(height: 8),
        FutureBuilder<List<Opportunity>>(
          future: _results,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const WorkflowLoadingState(message: 'Mencari peluang…');
            }
            if (snapshot.hasError) {
              return WorkflowErrorState(
                message: 'Daftar peluang tidak dapat dimuat. Periksa koneksi lalu coba ulang.',
                onRetry: _refresh,
              );
            }
            final opportunities = snapshot.data ?? const <Opportunity>[];
            if (opportunities.isEmpty) {
              return Column(
                children: [
                  WorkflowEmptyState(
                    title: _savedOnly
                        ? 'Belum ada peluang tersimpan'
                        : 'Tidak ada hasil',
                    description: _savedOnly
                        ? 'Simpan peluang dari hasil pencarian untuk melihatnya di sini.'
                        : 'Ubah kata kunci, jenis, lokasi, atau kategori.',
                  ),
                  if (_type != null ||
                      _savedOnly ||
                      _searchController.text.isNotEmpty ||
                      _location != null ||
                      _category != null)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        _type = null;
                        _location = null;
                        _category = null;
                        _savedOnly = false;
                        _refresh();
                      },
                      child: const Text('Hapus filter dan pencarian'),
                    ),
                ],
              );
            }
            return Column(
              children: [
                for (final item in opportunities) ...[
                  _OpportunityResultCard(
                    opportunity: item,
                    store: widget.store,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _filterChip(String label, bool selected, VoidCallback onTap) =>
      ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: SbColors.teal,
        labelStyle: TextStyle(
          fontFamily: 'SourceSans3',
          fontSize: 14,
          color: selected ? Colors.white : SbColors.ink,
        ),
        onSelected: (_) => onTap(),
      );

  Widget _drop(
    String label,
    String? value,
    List<String> options,
    ValueChanged<String> changed,
  ) => DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: value ?? options.first,
    decoration: InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: SbColors.line),
      ),
    ),
    items: [
      for (final option in options)
        DropdownMenuItem(
          value: option,
          child: Text(
            option,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14),
          ),
        ),
    ],
    onChanged: (next) {
      if (next != null) changed(next);
    },
  );
}

class _OpportunityResultCard extends StatefulWidget {
  const _OpportunityResultCard({
    required this.opportunity,
    required this.store,
  });
  final Opportunity opportunity;
  final ProductWorkflowStore store;
  @override
  State<_OpportunityResultCard> createState() => _OpportunityResultCardState();
}

class _OpportunityResultCardState extends State<_OpportunityResultCard> {
  late Future<bool> _saved;
  @override
  void initState() {
    super.initState();
    _saved = widget.store.isSaved(widget.opportunity.id);
  }

  @override
  Widget build(BuildContext context) => WorkflowCard(
    color: Colors.white,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowEyebrow(
                    widget.opportunity.sourceKind ==
                            OpportunitySourceKind.figmaSnapshot
                        ? 'Snapshot Figma · perlu verifikasi'
                        : 'Data sintetis · bukan listing aktif',
                    color:
                        widget.opportunity.sourceKind ==
                            OpportunitySourceKind.figmaSnapshot
                        ? SbColors.amber
                        : SbColors.indigo,
                  ),
                  const SizedBox(height: 5),
                  Hero(
                    tag: 'opportunity-title-${widget.opportunity.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        widget.opportunity.title,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: SbColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  WorkflowBody(
                    '${widget.opportunity.company}\n${widget.opportunity.location} · ${widget.opportunity.typeLabel}',
                    size: 14,
                  ),
                ],
              ),
            ),
            FutureBuilder<bool>(
              future: _saved,
              builder: (context, snapshot) => IconButton(
                tooltip: snapshot.data == true
                    ? 'Hapus dari tersimpan'
                    : 'Simpan peluang',
                onPressed: () async {
                  try {
                    final saved = await widget.store.toggleSaved(
                      widget.opportunity.id,
                    );
                    if (mounted) setState(() => _saved = Future.value(saved));
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Perubahan belum tersimpan. Coba lagi.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: Icon(
                  snapshot.data == true
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  color: SbColors.teal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          widget.opportunity.summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 14,
            height: 1.4,
            color: SbColors.muted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 5,
          children: [
            for (final category in widget.opportunity.categories.take(3))
              WorkflowStatus(category),
          ],
        ),
        const SizedBox(height: 9),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(
            SkillBridgeRouteNames.opportunityDetail,
            arguments: ProductRouteArgs(opportunityId: widget.opportunity.id),
          ),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Lihat detail peluang'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: SbColors.teal,
            side: const BorderSide(color: SbColors.teal),
          ),
        ),
      ],
    ),
  );
}

class OpportunityDetailScreen extends StatefulWidget {
  const OpportunityDetailScreen({
    super.key,
    required this.store,
    required this.opportunityId,
  });
  final ProductWorkflowStore store;
  final String opportunityId;
  @override
  State<OpportunityDetailScreen> createState() =>
      _OpportunityDetailScreenState();
}

class _OpportunityDetailScreenState extends State<OpportunityDetailScreen> {
  late Future<Opportunity?> _opportunity;
  late Future<bool> _saved;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _opportunity = widget.store.opportunities.getById(widget.opportunityId);
    _saved = widget.store.isSaved(widget.opportunityId);
  }

  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Detail peluang',
    selectedTab: 2,
    footer: WorkflowBottomAction(
      label: widget.store.connected
          ? 'Siapkan draf lamaran'
          : 'Siapkan draf lokal',
      onPressed: () => Navigator.of(context).pushNamed(
        SkillBridgeRouteNames.applicationAssistant,
        arguments: ProductRouteArgs(opportunityId: widget.opportunityId),
      ),
    ),
    child: FutureBuilder<Opportunity?>(
      future: _opportunity,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const WorkflowLoadingState(message: 'Memuat detail peluang…');
        }
        if (snapshot.hasError) {
          return WorkflowErrorState(
            message: 'Detail peluang belum dapat dimuat dari repositori.',
            onRetry: () => setState(_load),
          );
        }
        final opportunity = snapshot.data;
        if (opportunity == null) {
          return const WorkflowEmptyState(
            title: 'Peluang tidak ditemukan',
            description: 'Kembali ke daftar dan pilih peluang yang tersedia.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkflowCard(
              color: SbColors.ink,
              borderColor: SbColors.ink,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowEyebrow(
                    opportunity.company.toUpperCase(),
                    color: SbColors.mint,
                  ),
                  const SizedBox(height: 5),
                  Hero(
                    tag: 'opportunity-title-${opportunity.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        opportunity.title,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 26,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  WorkflowBody(
                    '${opportunity.location} · ${opportunity.typeLabel} · ${opportunity.summary}',
                    size: 14,
                    color: const Color(0xFFE1E6EF),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            WorkflowCard(
              color: const Color(0xFFFBF0D2),
              borderColor: const Color(0xFFE4D4A9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WorkflowStatus(
                    opportunity.sourceLabel,
                    color: const Color(0xFFFFF2CC),
                    foreground: SbColors.amber,
                  ),
                  const SizedBox(height: 7),
                  WorkflowBody(opportunity.description, size: 14, maxLines: 3),
                  const SizedBox(height: 6),
                  WorkflowBody(
                    widget.store.connected
                        ? 'Diterbitkan ${_date(opportunity.checkedAt)}. Cek syarat dan cara melamar di sumber resmi.'
                        : 'Sumber dicek ${_date(opportunity.checkedAt)}. Status dan syarat perlu diverifikasi ulang di sumber resmi.',
                    size: 13,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WorkflowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WorkflowEyebrow('Informasi posisi'),
                  const SizedBox(height: 6),
                  _DetailLine('Lokasi', opportunity.location),
                  _DetailLine('Jenis', opportunity.typeLabel),
                  _DetailLine(
                    'Batas waktu',
                    opportunity.deadline == null
                        ? 'Tidak dicantumkan'
                        : _date(opportunity.deadline!),
                  ),
                  _DetailLine('Cara melamar', opportunity.applicationMethod),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _listSection('Tanggung jawab', opportunity.responsibilities),
            _listSection('Keterampilan yang dibutuhkan', [
              for (final req in opportunity.requirements)
                '${req.name} · ${req.importance}: ${req.description}',
            ]),
            _listSection('Kualifikasi', opportunity.qualifications),
            const SizedBox(height: 8),
            FutureBuilder<bool>(
              future: _saved,
              builder: (context, saved) => OutlinedButton.icon(
                onPressed: () async {
                  final result = await widget.store
                      .toggleSaved(opportunity.id)
                      .onError((e, stack) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Perubahan belum tersimpan. Coba lagi.',
                              ),
                            ),
                          );
                        }
                        return saved.data ?? false;
                      });
                  if (mounted) setState(() => _saved = Future.value(result));
                },
                icon: Icon(
                  saved.data == true ? Icons.bookmark : Icons.bookmark_border,
                ),
                label: Text(
                  saved.data == true
                      ? 'Tersimpan · ubah status'
                      : 'Simpan peluang',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  foregroundColor: SbColors.indigo,
                  side: const BorderSide(color: SbColors.indigo),
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(
                SkillBridgeRouteNames.skillMatch,
                arguments: ProductRouteArgs(opportunityId: opportunity.id),
              ),
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Lihat Skill Match'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                foregroundColor: SbColors.teal,
                side: const BorderSide(color: SbColors.teal),
              ),
            ),
            const SizedBox(height: 8),
            if (opportunity.sourceUrl != null)
              InkWell(
                onTap: () => launchUrl(
                  Uri.parse(opportunity.sourceUrl!),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(
                  'Buka sumber: ${opportunity.sourceUrl}',
                  style: const TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 14,
                    color: SbColors.indigo,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class SkillMatchingScreen extends StatelessWidget {
  const SkillMatchingScreen({
    super.key,
    required this.store,
    required this.opportunityId,
  });
  final ProductWorkflowStore store;
  final String opportunityId;
  @override
  Widget build(BuildContext context) => WorkflowScaffold(
    title: 'Kecocokan keterampilan',
    selectedTab: 2,
    child: FutureBuilder<Opportunity?>(
      future: store.opportunities.getById(opportunityId),
      builder: (context, opportunitySnapshot) {
        if (opportunitySnapshot.connectionState != ConnectionState.done) {
          return const WorkflowLoadingState(message: 'Memuat informasi posisi…');
        }
        if (opportunitySnapshot.hasError) {
          return WorkflowErrorState(
            message: 'Repositori gagal memuat kebutuhan peluang.',
            onRetry: () => Navigator.of(context).pushReplacementNamed(
              SkillBridgeRouteNames.skillMatch,
              arguments: ProductRouteArgs(opportunityId: opportunityId),
            ),
          );
        }
        final opportunity = opportunitySnapshot.data;
        if (opportunity == null) {
          return const WorkflowEmptyState(
            title: 'Peluang tidak ditemukan',
            description: 'Kembali ke daftar untuk memilih peluang lain.',
          );
        }
        return FutureBuilder(
          future: store.skillEvidence.listForCurrentProfile(),
          builder: (context, evidenceSnapshot) {
            if (evidenceSnapshot.connectionState != ConnectionState.done) {
              return const WorkflowLoadingState(message: 'Mencocokkan bukti…');
            }
            if (evidenceSnapshot.hasError) {
              return WorkflowErrorState(
                message: 'Repositori bukti gagal dimuat.',
                onRetry: () => Navigator.of(context).pushReplacementNamed(
                  SkillBridgeRouteNames.skillMatch,
                  arguments: ProductRouteArgs(opportunityId: opportunityId),
                ),
              );
            }
            final evidence = evidenceSnapshot.data ?? const [];
            final comparison = const SkillMatchingService().compare(
              opportunity: opportunity,
              evidence: evidence,
            );
            final supported = comparison
                .where((item) => item.status == SkillMatchStatus.supported)
                .length;
            final partial = comparison
                .where((item) => item.status == SkillMatchStatus.partial)
                .length;
            final missing = comparison
                .where((item) => item.status == SkillMatchStatus.missing)
                .length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WorkflowEyebrow(
                  store.connected
                      ? 'Bukti dari profil saya'
                      : 'Bukti contoh · Nadia Putri',
                ),
                const SizedBox(height: 6),
                const WorkflowHero('Kecocokan skill', size: 27),
                const SizedBox(height: 5),
                WorkflowBody(
                  '${opportunity.title}\n${opportunity.company} · ${opportunity.location} · batas ${opportunity.deadline == null ? 'tidak tercantum' : _date(opportunity.deadline!)}',
                  size: 15,
                ),
                const SizedBox(height: 12),
                WorkflowCard(
                  color: SbColors.paleBlue,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const WorkflowEyebrow('RINGKASAN BUKTI', color: SbColors.indigo),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _MatchCount(value: supported, label: 'Didukung', color: const Color(0xFF2F65C7)),
                          const SizedBox(width: 8),
                          _MatchCount(value: partial, label: 'Sebagian', color: const Color(0xFFD08A27)),
                          const SizedBox(width: 8),
                          _MatchCount(value: missing, label: 'Belum ada', color: const Color(0xFF8492A8)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 9,
                          child: Row(
                            children: [
                              if (supported > 0) Expanded(flex: supported, child: Container(color: const Color(0xFF2C8A67))),
                              if (partial > 0) Expanded(flex: partial, child: Container(color: const Color(0xFFD08A27))),
                              if (missing > 0) Expanded(flex: missing, child: Container(color: const Color(0xFFD8E0EC))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                for (final item in comparison) ...[
                  _SkillCriterionCard(criterion: item),
                  const SizedBox(height: 8),
                ],
                WorkflowCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const WorkflowEyebrow('Data yang dibandingkan'),
                      const SizedBox(height: 5),
                      WorkflowBody(
                        '${evidence.length} bukti dari profil · belum diverifikasi.',
                        size: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                WorkflowPrimaryButton(
                  label: store.connected
                      ? 'Siapkan draf lamaran'
                      : 'Siapkan draf lamaran demo',
                  onPressed: () => Navigator.of(context).pushNamed(
                    SkillBridgeRouteNames.applicationAssistant,
                    arguments: ProductRouteArgs(opportunityId: opportunity.id),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}

class _MatchCount extends StatelessWidget {
  const _MatchCount({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'SourceSans3',
              fontSize: 11,
              color: SbColors.muted,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SkillCriterionCard extends StatelessWidget {
  const _SkillCriterionCard({required this.criterion});
  final SkillMatchCriterion criterion;
  @override
  Widget build(BuildContext context) {
    final (label, color, foreground) = switch (criterion.status) {
      SkillMatchStatus.supported => (
        'DIDUKUNG BUKTI',
        SbColors.paleMint,
        SbColors.teal,
      ),
      SkillMatchStatus.partial => (
        'SEBAGIAN',
        SbColors.paleBlue,
        SbColors.indigo,
      ),
      SkillMatchStatus.missing => (
        'BELUM ADA BUKTI',
        const Color(0xFFF8E6E0),
        SbColors.red,
      ),
    };
    return WorkflowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  criterion.requirement.name,
                  style: const TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 16,
                    color: SbColors.ink,
                  ),
                ),
              ),
              WorkflowStatus(label, color: color, foreground: foreground),
            ],
          ),
          const SizedBox(height: 6),
          WorkflowBody(criterion.explanation, size: 13, maxLines: 3),
          if (criterion.evidence.isNotEmpty) ...[
            const SizedBox(height: 7),
            for (final item in criterion.evidence)
              WorkflowBody(
                'Bukti: ${item.artifactTitle} · ${item.dateLabel} — ${item.summary}',
                size: 13,
                color: SbColors.ink,
                maxLines: 2,
              ),
          ],
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 102,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'SourceSans3',
              fontSize: 14,
              color: SbColors.muted,
            ),
          ),
        ),
        Expanded(child: WorkflowBody(value, size: 14, color: SbColors.ink)),
      ],
    ),
  );
}

Widget _listSection(String title, List<String> values) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: WorkflowCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorkflowEyebrow(title),
        const SizedBox(height: 6),
        for (final value in values)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: WorkflowBody('• $value', size: 14),
          ),
      ],
    ),
  ),
);

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
String _month(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
][month - 1];

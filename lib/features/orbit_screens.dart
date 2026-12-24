// ignore: deprecated_member_use -- Match the Material ancestry of the shared scaffold.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../skillbridge_route_names.dart';
import 'shared/orbit_session.dart';
import 'shared/product_workflow_store.dart';
import 'shared/workflow_widgets.dart';
import 'opportunities/presentation/opportunity_workflow_screens.dart'
    show ProductRouteArgs;

typedef P = OrbitPage;
typedef R = SkillBridgeRouteNames;

/// Only mounted by the offline prototype. Connected routes use persisted data.
class OrbitScreen extends StatefulWidget {
  const OrbitScreen({super.key, required this.page, required this.store});
  final OrbitPage page;
  final ProductWorkflowStore store;
  @override
  State<OrbitScreen> createState() => _OrbitScreenState();
}

class _OrbitScreenState extends State<OrbitScreen> {
  static const contributions = [
    'Membuat antarmuka responsif',
    'Menghubungkan API',
    'Menguji alur pengguna',
  ];
  late final state = OrbitSession.forStore(widget.store);
  late int choice = state.contribution;
  static const titles = {
    P.levels: 'Level keterampilan',
    P.checks: 'Cek portofolio',
    P.score: 'Rincian penilaian',
    P.sources: 'Sumber penilaian',
    P.correction: 'Koreksi penilaian',
    P.recheck: 'Periksa kembali',
    P.found: 'Bukti ditemukan',
    P.verification: 'Verifikasi perubahan',
    P.progress: 'Progres saya',
    P.result: 'Hasil latihan',
    P.portfolio: 'Portofolio saya',
    P.edit: 'Edit kontribusi',
    P.preview: 'Pratinjau portofolio',
    P.share: 'Bagikan portofolio',
    P.choices: 'Pilihan karier',
    P.history: 'Riwayat keputusan',
    P.ui: 'UI Engineer',
    P.qa: 'QA Web',
    P.evidence: 'Bukti keterampilan',
    P.plan: 'Rencana agen',
    P.execution: 'Pelaksanaan misi',
    P.paused: 'Misi dijeda',
    P.stopped: 'Misi dihentikan',
    P.failure: 'Misi belum selesai',
    P.evaluation: 'Evaluasi latihan',
    P.reviewProgress: 'Tinjau progres',
    P.recommendation: 'Rekomendasi Kiko',
    P.rationale: 'Alasan rekomendasi',
    P.schedule: 'Jadwal latihan',
    P.split: 'Bagi sesi latihan',
    P.jobs: 'Peluang',
  };
  @override
  Widget build(BuildContext context) {
    OrbitScope.maybeOf(context);
    final page = widget.page;
    final s = state;
    final title = titles[page]!;
    final children = <Widget>[];
    void info(String text) => children.add(
      WorkflowCard(color: SbColors.paleBlue, child: WorkflowBody(text)),
    );
    void action(String name, VoidCallback? fn) =>
        children.add(OutlinedButton(onPressed: fn, child: Text(name)));
    void go(P p) => openOrbit(context, p);
    void link(P p) => action(titles[p]!, () => go(p));
    void route(String name, String path, [ProductRouteArgs? args]) =>
        action(name, () => Navigator.pushNamed(context, path, arguments: args));
    void mission() => route(
      'Misi saya',
      R.missionDetail,
      const ProductRouteArgs(missionId: 'mock-api-45'),
    );
    void record(String entry, P target) {
      s.change(() => s.decisions.add(entry));
      go(target);
    }

    void stage(AgentStage next, P target) {
      s.change(() => s.stage = next);
      go(target);
    }

    switch (page) {
      case P.levels:
        info(
          'Pangkat ${s.rank} · ${s.checks.length} dari 3 pemeriksaan portofolio',
        );
        children.add(LinearProgressIndicator(value: (s.rankIndex + 1) / 4));
        for (final (index, name) in OrbitSession.ranks.indexed) {
          children.add(
            ListTile(
              leading: SvgPicture.asset(
                'assets/orbit/${name.toLowerCase()}.svg',
                width: 40,
                height: 40,
              ),
              title: Text(name),
              trailing: Icon(
                index <= s.rankIndex ? Icons.check_circle : Icons.lock_outline,
              ),
            ),
          );
        }
        route('Ngobrol dengan Kiko', R.careerBridge);
        route('Tinjau bukti', R.evidenceReview);
        mission();
        link(P.checks);
        link(P.jobs);
      case P.checks:
        for (final (i, label) in [
          'Akses proyek',
          'Kontribusi',
          'Hasil uji',
        ].indexed) {
          children.add(
            CheckboxListTile(
              value: s.checks.contains(i),
              title: Text(label),
              onChanged: (v) => s.change(() {
                if (v == true) {
                  s.checks.add(i);
                } else {
                  s.checks.remove(i);
                  s.confirmed = false;
                }
              }),
            ),
          );
        }
        action(
          'Konfirmasi portofolio',
          s.checks.length == 3
              ? () {
                  s.change(() => s.confirmed = true);
                  record('Portofolio dikonfirmasi', P.portfolio);
                }
              : null,
        );
      case P.portfolio:
      case P.preview:
        info(
          'Dashboard Kampus\n${contributions[s.contribution]}\n${s.confirmed ? "Dikonfirmasi" : "Perlu ditinjau"} · ${s.access}',
        );
        link(P.edit);
        link(P.checks);
        if (page == P.portfolio) link(P.preview);
        link(P.share);
        link(P.choices);
      case P.edit:
        for (final (i, name) in contributions.indexed) {
          children.add(
            ListTile(
              title: Text(name),
              leading: Icon(
                choice == i
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              onTap: () => setState(() => choice = i),
            ),
          );
        }
        action('Simpan', () {
          s.change(() {
            s.contribution = choice;
            s.confirmed = false;
            s.checks.remove(1);
          });
          Navigator.pop(context);
        });
      case P.share:
        info(
          'Simulasi lokal · ${s.access}. Tidak ada berkas atau tautan publik yang diterbitkan.',
        );
        for (final value in ['Pratinjau PDF', 'Tautan demo', 'Pribadi']) {
          action(value == 'Pribadi' ? 'Cabut akses' : value, () {
            s.change(() => s.access = value);
            record(value, P.preview);
          });
        }
        link(P.portfolio);
      case P.choices:
      case P.ui:
      case P.qa:
      case P.jobs:
        info(
          page == P.qa
              ? 'Uji alur formulir dan tulis laporan kesalahan.'
              : 'Tinjau proyek antarmuka responsif dan integrasi API.',
        );
        if (page != P.ui) link(P.ui);
        if (page != P.qa) link(P.qa);
        route(
          'Jadi-In · studi kasus',
          R.opportunityDetail,
          const ProductRouteArgs(opportunityId: 'jadiin-frontend-intern'),
        );
        route('Cari lowongan', R.opportunitySearch);
        route('Roadmap saya', R.roadmap);
        link(P.history);
      case P.score:
      case P.sources:
        info(
          'Dashboard Kampus · Antarmuka responsif sebagian terbukti. Integrasi API perlu ditinjau.',
        );
        if (page == P.score) link(P.sources);
        route('Analisis keterampilan', R.skillAnalysis);
        route('Roadmap saya', R.roadmap);
        link(P.correction);
      case P.correction:
      case P.recheck:
        info(
          'Izinkan Kiko memeriksa kembali bukti Dashboard Kampus dalam demo ini?',
        );
        action('Izinkan pemeriksaan', () => go(P.found));
        action(
          'Pertahankan penilaian',
          () => record('Penilaian dipertahankan', P.history),
        );
      case P.found:
      case P.verification:
        info('Kontribusi yang ditemukan · ${contributions[s.contribution]}');
        if (page == P.found) {
          link(P.verification);
        } else {
          action('Terima perubahan', () {
            s.change(() => s.approved = true);
            record('Bukti diterima', P.progress);
          });
          link(P.correction);
        }
        action('Tolak perubahan', () => record('Perubahan ditolak', P.history));
      case P.progress:
      case P.reviewProgress:
      case P.result:
      case P.evaluation:
        info(s.evidence.isEmpty ? 'Belum ada bukti latihan.' : s.evidence);
        if (page != P.result) link(P.result);
        link(P.levels);
        link(P.portfolio);
        route('Riwayat bukti', R.evidenceHistory);
        mission();
      case P.history:
        info(
          s.decisions.isEmpty
              ? 'Belum ada keputusan.'
              : s.decisions.reversed.join('\n'),
        );
        route('Riwayat bukti', R.evidenceHistory);
      case P.rationale:
      case P.recommendation:
      case P.plan:
        info(
          'Latihan integrasi API · 45 menit\nDashboard masih menggunakan data statis. Uji respons berhasil dan gagal.',
        );
        if (page == P.recommendation) link(P.rationale);
        mission();
        link(P.schedule);
        link(P.execution);
      case P.schedule:
      case P.split:
        info(s.split ? 'Dua sesi · 20 dan 25 menit' : 'Satu sesi · 45 menit');
        if (page == P.schedule) link(P.split);
        action(
          page == P.split ? 'Konfirmasi pembagian' : 'Pilih satu sesi',
          () {
            s.change(() => s.split = page == P.split);
            Navigator.pushNamed(
              context,
              R.missionApproval,
              arguments: const ProductRouteArgs(
                approvalId: 'mission-mock-api',
                missionId: 'mock-api-45',
              ),
            );
          },
        );
      case P.execution:
      case P.paused:
      case P.stopped:
      case P.failure:
      case P.evidence:
        info('Latihan integrasi API · ${s.stage.name}');
        if (s.stage == AgentStage.waiting) {
          info('Setujui misi terlebih dahulu.');
          mission();
        } else if (s.stage == AgentStage.running) {
          action('Jeda', () => stage(AgentStage.paused, P.paused));
          action('Hentikan', () => stage(AgentStage.stopped, P.stopped));
          action(
            'Simulasikan kegagalan',
            () => stage(AgentStage.failed, P.failure),
          );
          mission();
        } else if (s.stage == AgentStage.finished) {
          link(P.evaluation);
        } else {
          action(
            'Lanjutkan latihan',
            () => stage(AgentStage.running, P.execution),
          );
        }
        route('Tinjau bukti', R.evidenceReview);
    }
    return WorkflowScaffold(
      title: title,
      selectedTab: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WorkflowEyebrow('Demo lokal'),
          WorkflowHero(title, size: 26),
          for (final child in children)
            Padding(padding: const EdgeInsets.only(top: 10), child: child),
        ],
      ),
    );
  }
}

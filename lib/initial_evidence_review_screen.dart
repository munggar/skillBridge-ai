// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';

import 'features/shared/orbit_navigation.dart';
import 'features/shared/design_tokens.dart';

import 'skillbridge_route_names.dart';

/// Figma's immediate continuation from Profile Setup (node 184:18).
/// Figma's evidence review frame; visual composition stays fixed while local
/// prototype navigation advances to Career Goal Selection.
class InitialEvidenceReviewScreen extends StatefulWidget {
  const InitialEvidenceReviewScreen({super.key});

  @override
  State<InitialEvidenceReviewScreen> createState() =>
      _InitialEvidenceReviewScreenState();
}

class _InitialEvidenceReviewScreenState
    extends State<InitialEvidenceReviewScreen> {
  bool _evidenceSaved = false;

  void _saveEvidence() {
    setState(() => _evidenceSaved = true);
    Navigator.of(context).pushNamed(SkillBridgeRouteNames.careerGoal);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F8FE),
    body: Column(
      children: [
        OrbitHeader(
          'Tinjau bukti awal',
          back: () => Navigator.maybePop(context),
          rank: true,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: SbSpacing.pagePadding(
              context,
              top: SbSpacing.md,
              bottom: SbSpacing.xxl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'BUKTI DARI BERBAGAI BIDANG',
                      style: TextStyle(
                        fontFamily: 'SourceSans3',
                        fontSize: 14,
                        letterSpacing: 1,
                        color: Color(0xFF164ABA),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tinjau bukti awal.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 32,
                        color: Color(0xFF102349),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'AI memetakan bukti ke target peran. Contoh lintas bidang ini bukan syarat untuk semua pengguna.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        height: 1.4,
                        color: Color(0xFF405576),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _evidenceCard(
                      icon: '▤',
                      title: 'Rancangan Modul Ajar · PDF',
                      detail: 'Pendidikan · tujuan belajar, aktivitas, asesmen',
                      format: 'PDF · 4 hlm',
                    ),
                    const SizedBox(height: 10),
                    _evidenceCard(
                      icon: '▦',
                      title: 'Riset Pasar · Campaign Plan',
                      detail: 'Bisnis / Marketing · audiens, strategi, hasil',
                      format: 'PPTX · 8 slide',
                    ),
                    const SizedBox(height: 14),
                    _panel(
                      title: 'CONTOH BUKTI LINTAS BIDANG',
                      text: 'Pendidikan: modul ajar, RPP, asesmen, video praktik.\nBisnis/desain/keuangan: riset, campaign, prototype, laporan, spreadsheet.\nKesehatan/teknologi/operasional: simulasi anonim, demo, SOP, dashboard, repository.',
                    ),
                    const SizedBox(height: 10),
                    _panel(
                      title: 'KENDALI TETAP DI TANGANMU',
                      text: 'AI hanya menilai konten yang dapat dibaca. Tautan/video yang tidak terbaca masuk tinjauan manual. Kesiapan diperbarui setelah keputusan manusia.',
                    ),
                    if (_evidenceSaved) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F0FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Bukti awal ditandai untuk sesi ini · belum diverifikasi.',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 16,
                            color: Color(0xFF164ABA),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _saveEvidence,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF164ABA),
              ),
              child: const Text(
                'Lanjutkan pemeriksaan bukti',
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 16),
              ),
            ),
          ),
        ),
        const OrbitNav(),
      ],
    ),
  );

  Widget _evidenceCard({
    required String icon,
    required String title,
    required String detail,
    required String format,
  }) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFD1DEEF)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              icon,
              style: const TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 22,
                color: Color(0xFF164ABA),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'SourceSans3',
                  fontSize: 17,
                  color: Color(0xFF102349),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          detail,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16,
            height: 1.35,
            color: Color(0xFF405576),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [_tag('CONTOH · BELUM DIVERIFIKASI'), _tag(format)],
        ),
      ],
    ),
  );

  Widget _tag(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFE7F0FF),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 13,
        color: Color(0xFF123887),
      ),
    ),
  );

  Widget _panel({required String title, required String text}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFD1DEEF)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 14,
            color: Color(0xFF123887),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16,
            height: 1.4,
            color: Color(0xFF405576),
          ),
        ),
      ],
    ),
  );
}

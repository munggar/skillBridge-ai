// ignore: deprecated_member_use -- Match the Material ancestry of the shared scaffold.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../skillbridge_route_names.dart' as routes;
import 'design_tokens.dart';
import 'orbit_session.dart';

typedef R = routes.SkillBridgeRouteNames;

class OrbitNav extends StatelessWidget {
  const OrbitNav({super.key, this.selected});
  final int? selected;
  // Keep the original feature IDs so existing routes retain their selection.
  static const tabs = [
    (0, 'Beranda', 'home', R.home),
    (1, 'Roadmap', 'map', R.roadmap),
    (5, 'Tanya Kiko', 'kiko', R.careerBridge),
    (2, 'Peluang', 'jobs', R.opportunities),
    (4, 'Profil', 'profile', R.profilePrivacy),
  ];
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 5, 12, 7),
    child: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            constraints: const BoxConstraints(minHeight: 70),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFEFFFF), Color(0xFFF7F9FC)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFDCE4EE)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x101D2A42),
                  blurRadius: 22,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              children: [
                for (final (id, label, icon, route) in tabs)
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final active = selected == id;
                        final color = active
                            ? const Color(0xFF3559B6)
                            : const Color(0xFF8490A3);

                        void open() {
                          if (ModalRoute.of(context)?.settings.name == route) {
                            return;
                          }
                          if (route == R.careerBridge) {
                            Navigator.pushNamed(context, route);
                          } else {
                            Navigator.pushReplacementNamed(context, route);
                          }
                        }

                        return Semantics(
                          button: true,
                          selected: active,
                          label: label,
                          onTap: open,
                          excludeSemantics: true,
                          child: InkWell(
                            onTap: open,
                            borderRadius: BorderRadius.circular(18),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFFEAF0FC)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: 35,
                                    height: 29,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                        'assets/orbit/${active && id == 5 ? "kikoActive" : icon}.svg',
                                        width: 19,
                                        height: 19,
                                        colorFilter: ColorFilter.mode(
                                          color,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'SourceSans3',
                                      fontSize: 11,
                                      height: 1.25,
                                      fontWeight: active
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class OrbitHeader extends StatelessWidget {
  const OrbitHeader(
    this.title, {
    super.key,
    this.back,
    this.rank = false,
    this.brand = false,
  });
  final String title;
  final VoidCallback? back;
  final bool rank, brand;
  @override
  Widget build(BuildContext context) {
    final session = OrbitScope.maybeOf(context);
    return SafeArea(
      bottom: false,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(minHeight: 62, maxWidth: 680),
          padding: EdgeInsets.symmetric(
            horizontal: SbSpacing.pageHorizontalOf(context),
            vertical: 4,
          ),
          child: Row(
            children: [
              if (back != null) ...[
                SizedBox.square(
                  dimension: 40,
                  child: IconButton(
                    tooltip: 'Kembali',
                    onPressed: back,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: .92),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: Color(0xFFDCE4EE)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: SvgPicture.asset(
                      'assets/orbit/back.svg',
                      width: 21,
                      height: 21,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF253653),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: Color(0xFF1D2A42),
                  ),
                ),
              ),
              if (rank && session != null)
                Tooltip(
                  message: 'Pangkat saya',
                  child: Semantics(
                    button: true,
                    label: 'Pangkat ${session.rank}',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => showRank(context, session),
                      child: SizedBox(
                        width: 54,
                        height: 46,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/orbit/${session.rankIndex == 0 ? "badge" : session.rank.toLowerCase()}.svg',
                            width: 32,
                            height: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else if (brand)
                SvgPicture.asset('assets/orbit/brand.svg', width: 31, height: 27),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showRank(BuildContext context, OrbitSession session) async {
  final page = await showDialog<OrbitPage>(
    context: context,
    barrierColor: const Color(0x80102349),
    builder: (dialog) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: SbSpacing.pageHorizontalOf(dialog),
        vertical: 28,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pangkat saya',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.pop(dialog),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Center(
              child: SvgPicture.asset(
                'assets/orbit/${session.rankIndex == 0 ? "rank" : session.rank.toLowerCase()}.svg',
                width: 80,
                height: 80,
              ),
            ),
            Text(
              session.rank,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pangkat robot menandai progres demo. Skor kesiapan dan keputusan perusahaan dinilai terpisah.',
            ),
            const SizedBox(height: 12),
            for (final (i, name) in OrbitSession.ranks.indexed)
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: i == session.rankIndex
                      ? const Color(0xffe7f0ff)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/orbit/${name.toLowerCase()}.svg',
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(name)),
                    if (i == session.rankIndex)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xff164aba),
                        semanticLabel: 'Pangkat aktif',
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, OrbitPage.evidence),
              child: const Text('Tinjau bukti'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(dialog, OrbitPage.checks),
              child: const Text('Cek portofolio'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, OrbitPage.jobs),
              child: const Text('Cari lowongan'),
            ),
          ],
        ),
      ),
    ),
  );
  if (context.mounted && page != null) openOrbit(context, page);
}

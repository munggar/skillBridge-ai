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
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      top: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: 68, maxWidth: 600),
        padding: const EdgeInsets.symmetric(
          horizontal: SbSpacing.navInset,
          vertical: SbSpacing.navInset,
        ),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xffd1deef))),
        ),
        child: Row(
          children: [
            for (final (id, label, icon, route) in tabs)
              Expanded(
                child: Builder(
                  builder: (context) {
                    final active = selected == id;
                    final color = active
                        ? const Color(0xff164aba)
                        : const Color(0xff405576);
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
                        borderRadius: BorderRadius.circular(13),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: SbSpacing.navItemVerticalInset,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/orbit/${active && id == 5 ? "kikoActive" : icon}.svg',
                                width: 20,
                                height: 20,
                                colorFilter: ColorFilter.mode(
                                  color,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(height: SbSpacing.xs),
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'SourceSans3',
                                  fontSize: 13,
                                  height: 18 / 13,
                                  letterSpacing: 0,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.w600,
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
    return Container(
      constraints: const BoxConstraints(minHeight: 56, maxWidth: 568),
      padding: EdgeInsets.symmetric(
        horizontal: SbSpacing.pageHorizontalOf(context),
      ),
      child: Row(
        children: [
          if (back != null) ...[
            SizedBox.square(
              dimension: 44,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: back,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xffd1deef)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: SvgPicture.asset(
                  'assets/orbit/back.svg',
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(
                    Color(0xff102349),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(width: SbSpacing.sm),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 18 / 15,
                color: Color(0xff102349),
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
                    width: 68,
                    height: 50,
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/orbit/${session.rankIndex == 0 ? "badge" : session.rank.toLowerCase()}.svg',
                        width: 36,
                        height: 36,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else if (brand)
            SvgPicture.asset('assets/orbit/brand.svg', width: 33, height: 29),
        ],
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

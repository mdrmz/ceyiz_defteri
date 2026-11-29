import 'package:material_ui/material_ui.dart';

import '../../core/theme/ceyiz_palette.dart';
import '../../core/widgets/ceyiz_components.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/sandik_header.dart';
import '../../l10n/app_localizations.dart';

class SharingPage extends StatelessWidget {
  const SharingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SandikHeader(
              title: l10n.sharingHeaderTitle,
              titleAccent: l10n.sharingHeaderAccent,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
            sliver: SliverList.list(
              children: [
                const _Together(),
                const SizedBox(height: 18),
                Text(
                  l10n.sharingEmptyTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    l10n.sharingEmpty,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: p.inkSoft,
                    ),
                  ),
                ),
                SectionTitle(title: l10n.sharingFeaturesTitle),
                StitchedCard(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    children: [
                      _Feature(
                        icon: Icons.key_rounded,
                        text: l10n.sharingFeatureInvite,
                      ),
                      _Feature(
                        icon: Icons.sync_rounded,
                        text: l10n.sharingFeatureSync,
                      ),
                      _Feature(
                        icon: Icons.visibility_outlined,
                        text: l10n.sharingFeatureSeen,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two medallions joined by a stitched thread with a heart in the middle.
class _Together extends StatelessWidget {
  const _Together();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);

    Widget person(String label, IconData icon) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconMedallion(icon: icon, size: 76),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(color: p.inkSoft),
        ),
      ],
    );

    return SizedBox(
      height: 120,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 38,
            left: 100,
            right: 100,
            child: CustomPaint(
              size: const Size.fromHeight(2),
              painter: _ThreadPainter(p.brass),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              person(l10n.sharingYou, Icons.face_3_outlined),
              const SizedBox(width: 28),
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: p.brass,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: p.brass.withValues(alpha: .45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 18,
                    color: CeyizPalette.light.headerTop,
                  ),
                ),
              ),
              const SizedBox(width: 28),
              person(l10n.sharingPartner, Icons.face_6_outlined),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    drawStitches(
      canvas,
      Path()
        ..moveTo(0, 1)
        ..lineTo(size.width, 1),
      Paint()
        ..color = color
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => old.color != color;
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: p.brass, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: p.ink),
            ),
          ),
        ],
      ),
    );
  }
}

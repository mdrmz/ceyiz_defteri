import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/ceyiz_palette.dart';
import 'ornaments.dart';

/// Page header shaped like the lid of a trousseau chest: a plum arch with a
/// brass stitch running along its edge.
///
/// Reaches under the status bar, so pages using it have no app bar.
class SandikHeader extends StatelessWidget {
  const SandikHeader({
    super.key,
    required this.title,
    this.titleAccent,
    this.actions = const [],
    this.child,
  });

  /// Main title, set in the display serif.
  final String title;

  /// Optional words after the title, set in brass italics.
  final String? titleAccent;

  /// Icon buttons on the brand row.
  final List<Widget> actions;

  /// Content under the title, such as progress or totals.
  final Widget? child;

  static const double archDepth = 26;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: CustomPaint(
        painter: _LidPainter(
          top: p.headerTop,
          bottom: p.headerBottom,
          stitch: p.brass,
          beads: p.brassLight,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, topInset + 6, 12, archDepth + 28),
          child: IconTheme(
            data: IconThemeData(color: p.brassLight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      const SandikMark(size: 22),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context).appTitle.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: p.brassLight,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const Spacer(),
                      ...actions,
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 2),
                  child: Text.rich(
                    TextSpan(
                      text: title,
                      children: [
                        if (titleAccent case final accent?)
                          TextSpan(
                            text: ' $accent',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: p.brassLight,
                            ),
                          ),
                      ],
                    ),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: p.onHeader,
                      fontSize: 31,
                    ),
                  ),
                ),
                if (child case final child?) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: p.onHeaderMuted),
                      child: child,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LidPainter extends CustomPainter {
  const _LidPainter({
    required this.top,
    required this.bottom,
    required this.stitch,
    required this.beads,
  });

  final Color top;
  final Color bottom;
  final Color stitch;
  final Color beads;

  Path _arch(Size size, double inset) {
    const depth = SandikHeader.archDepth;
    final h = size.height - inset;
    return Path()
      ..moveTo(0, h - depth)
      ..quadraticBezierTo(size.width / 2, h + depth, size.width, h - depth);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const fringe = 8.0;
    final edge = _arch(size, fringe);
    final body = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - fringe - SandikHeader.archDepth)
      ..quadraticBezierTo(
        size.width / 2,
        size.height - fringe + SandikHeader.archDepth,
        0,
        size.height - fringe - SandikHeader.archDepth,
      )
      ..close();
    final rect = Offset.zero & size;
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );

    // Soft light on the lid, as on polished wood.
    canvas
      ..save()
      ..clipPath(body)
      ..drawCircle(
        Offset(size.width * .85, size.height * .1),
        size.width * .55,
        radialGlow(
          Rect.fromCircle(
            center: Offset(size.width * .85, size.height * .1),
            radius: size.width * .55,
          ),
          Colors.white.withValues(alpha: .08),
        ),
      )
      ..restore();

    // Lace fringe hanging from the lid, like the oya edging on a çeyiz
    // cloth: small scallops, each with a brass bead.
    final scallop = Paint()..color = bottom;
    final bead = Paint()..color = beads;
    for (final metric in edge.computeMetrics()) {
      for (var d = 6.0; d < metric.length; d += 13) {
        final point = metric.getTangentForOffset(d)!.position;
        canvas
          ..drawCircle(point, 5, scallop)
          ..drawCircle(point + const Offset(0, 3), 1.5, bead);
      }
    }

    drawStitches(
      canvas,
      _arch(size, fringe + 10),
      Paint()
        ..color = stitch.withValues(alpha: .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
      dash: 6,
      gap: 5,
    );
  }

  @override
  bool shouldRepaint(_LidPainter old) =>
      old.top != top ||
      old.bottom != bottom ||
      old.stitch != stitch ||
      old.beads != beads;
}

/// Icon button sized for the header row.
class HeaderAction extends StatelessWidget {
  const HeaderAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      color: CeyizPalette.of(context).brassLight,
      onPressed: onPressed,
    );
  }
}

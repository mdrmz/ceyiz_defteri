import 'package:material_ui/material_ui.dart';

import '../theme/ceyiz_palette.dart';
import 'ornaments.dart';

/// Linen card with an embroidered dashed line inside its edge.
class StitchedCard extends StatelessWidget {
  const StitchedCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 14, 12),
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    this.faded = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  /// Draws the card lighter, for finished entries.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: margin,
      child: Material(
        color: faded ? p.card.withValues(alpha: .6) : p.card,
        borderRadius: radius,
        shadowColor: p.headerTop.withValues(alpha: .25),
        elevation: faded ? 0 : 0.6,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          splashColor: p.brassLight.withValues(alpha: .35),
          highlightColor: p.stitch.withValues(alpha: .25),
          child: CustomPaint(
            painter: StitchBorderPainter(color: p.stitch),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// The "bought" mark: an empty heart that fills with brass and a check.
class HeartCheck extends StatefulWidget {
  const HeartCheck({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.size = 28,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;
  final double size;

  @override
  State<HeartCheck> createState() => _HeartCheckState();
}

class _HeartCheckState extends State<HeartCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.value ? 1 : 0,
  );

  @override
  void didUpdateWidget(HeartCheck old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      widget.value ? _controller.forward(from: 0) : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    return Semantics(
      checked: widget.value,
      label: widget.semanticLabel,
      button: true,
      child: InkResponse(
        onTap: () => widget.onChanged(!widget.value),
        radius: 24,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                // A little bounce as the heart fills.
                final scale = widget.value
                    ? 1 + 0.22 * Curves.easeOut.transform(1 - (t * 2 - 1).abs())
                    : 1.0;
                return Transform.scale(
                  scale: scale,
                  child: CustomPaint(
                    size: Size.square(widget.size),
                    painter: _HeartPainter(
                      fill: t,
                      outline: p.stitch,
                      brass: p.brass,
                      check: CeyizPalette.light.headerTop,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter({
    required this.fill,
    required this.outline,
    required this.brass,
    required this.check,
  });

  final double fill;
  final Color outline;
  final Color brass;
  final Color check;

  @override
  void paint(Canvas canvas, Size size) {
    final heart = heartPath(size);
    canvas.drawPath(
      heart,
      Paint()
        ..color = Color.lerp(outline, brass, fill)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
    if (fill <= 0) return;
    canvas.drawPath(heart, Paint()..color = brass.withValues(alpha: fill));
    final w = size.width;
    final h = size.height;
    final tick = Path()
      ..moveTo(w * .32, h * .46)
      ..lineTo(w * .45, h * .58)
      ..lineTo(w * .68, h * .34);
    final metric = tick.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * fill.clamp(0, 1)),
      Paint()
        ..color = check
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_HeartPainter old) =>
      old.fill != fill || old.outline != outline || old.brass != brass;
}

/// Progress bar filled with brass thread; turns red when [over] is true.
class BrassProgress extends StatelessWidget {
  const BrassProgress({
    super.key,
    required this.value,
    this.over = false,
    this.height = 8,
    this.trackColor,
  });

  final double value;
  final bool over;
  final double height;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => CustomPaint(
        size: Size.fromHeight(height),
        painter: _ThreadPainter(
          value: v,
          track: trackColor ?? p.line,
          fill: over ? p.danger : p.brass,
          highlight: over ? p.danger : p.brassLight,
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter({
    required this.value,
    required this.track,
    required this.fill,
    required this.highlight,
  });

  final double value;
  final Color track;
  final Color fill;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = track,
    );
    if (value <= 0) return;
    final filled = Rect.fromLTWH(0, 0, size.width * value, size.height);
    final rrect = RRect.fromRectAndRadius(filled, r);
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(filled, Paint()..color = fill);
    // Thread twists: thin light ticks across the fill.
    final tick = Paint()
      ..color = highlight.withValues(alpha: .55)
      ..strokeWidth = 1.4;
    for (var x = 8.0; x < filled.width; x += 9) {
      canvas.drawLine(
        Offset(x - size.height * .4, size.height),
        Offset(x + size.height * .4, 0),
        tick,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.value != value || old.fill != fill || old.track != track;
}

/// A segmented switch with a plum pill that slides to the chosen option.
class PillSwitch<T> extends StatelessWidget {
  const PillSwitch({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);
    final index = options.indexWhere((o) => o.$1 == selected);
    final isDark = theme.brightness == Brightness.dark;
    final pill = isDark ? p.brass : p.headerTop;
    final onPill = isDark ? CeyizPalette.light.headerTop : p.onHeader;

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: p.headerTop.withValues(alpha: .08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: width * index,
                top: 0,
                bottom: 0,
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: pill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (value, label) in options)
                    Expanded(
                      child: Semantics(
                        selected: value == selected,
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onSelected(value),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: theme.textTheme.labelLarge!.copyWith(
                                color: value == selected ? onPill : p.inkSoft,
                              ),
                              child: Text(label),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A rounded filter chip with a dashed stitch outline; solid brass when
/// selected.
class StitchChip extends StatelessWidget {
  const StitchChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);
    final shape = BorderRadius.circular(999);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? p.card : Colors.transparent,
        shape: selected
            ? StadiumBorder(side: BorderSide(color: p.brass, width: 1.6))
            : const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: CustomPaint(
            painter: selected
                ? null
                : StitchBorderPainter(
                    color: p.stitch,
                    radius: 999,
                    inset: 0.8,
                    strokeWidth: 1.5,
                    dash: 4,
                    gap: 3,
                  ),
            child: ClipRRect(
              borderRadius: shape,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: p.accent),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Serif section title with an optional note on the right.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 6),
  });

  final String title;
  final IconData? icon;
  final String? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: p.brass),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: p.accent,
                fontSize: 19,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: theme.textTheme.labelMedium?.copyWith(color: p.inkSoft),
            ),
        ],
      ),
    );
  }
}

/// A round linen badge holding a category icon.
class IconMedallion extends StatelessWidget {
  const IconMedallion({super.key, required this.icon, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.background,
        border: Border.all(color: p.brass.withValues(alpha: .6), width: 1.4),
      ),
      child: Icon(icon, size: size * .48, color: p.accent),
    );
  }
}

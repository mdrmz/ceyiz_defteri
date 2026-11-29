import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/ceyiz_palette.dart';

/// Draws [path] as a hand-stitch: short dashes with gaps.
void drawStitches(
  Canvas canvas,
  Path path,
  Paint paint, {
  double dash = 5,
  double gap = 4,
}) {
  for (final metric in path.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = (distance + dash).clamp(0.0, metric.length);
      canvas.drawPath(metric.extractPath(distance, end), paint);
      distance = end + gap;
    }
  }
}

/// A dashed rounded border, like embroidery sewn inside linen.
class StitchBorderPainter extends CustomPainter {
  const StitchBorderPainter({
    required this.color,
    this.radius = 12,
    this.inset = 4,
    this.strokeWidth = 1.2,
    this.dash = 5,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double inset;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(inset);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    drawStitches(
      canvas,
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
      dash: dash,
      gap: gap,
    );
  }

  @override
  bool shouldRepaint(StitchBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.inset != inset ||
      old.strokeWidth != strokeWidth;
}

/// The trousseau chest from the app logo, drawn with paths so it stays sharp
/// at any size and follows the theme.
class SandikMark extends StatelessWidget {
  const SandikMark({super.key, this.size = 24, this.heartColor});

  final double size;

  /// Colour of the heart lock; defaults to dusty rose.
  final Color? heartColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SandikPainter(
        palette: CeyizPalette.light,
        heart: heartColor ?? const Color(0xFFB5838D),
      ),
    );
  }
}

class _SandikPainter extends CustomPainter {
  const _SandikPainter({required this.palette, required this.heart});

  final CeyizPalette palette;
  final Color heart;

  @override
  void paint(Canvas canvas, Size size) {
    // Logo coordinates span roughly x 26..82, y 29..82.
    final scale = size.width / 56;
    canvas
      ..save()
      ..scale(scale)
      ..translate(-26, -27.5);

    final lid = Path()
      ..moveTo(28, 52)
      ..lineTo(28, 46)
      ..cubicTo(28, 36, 38, 31, 54, 31)
      ..cubicTo(70, 31, 80, 36, 80, 46)
      ..lineTo(80, 52)
      ..close();
    canvas
      ..drawPath(lid, Paint()..color = palette.brassLight)
      ..drawRect(
        const Rect.fromLTWH(28, 52, 52, 4),
        Paint()..color = palette.brass,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(28, 56, 52, 24),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFFFF4EE),
      );
    final strap = Paint()..color = palette.brass.withValues(alpha: .85);
    canvas
      ..drawRect(const Rect.fromLTWH(38, 31.6, 5, 48.4), strap)
      ..drawRect(const Rect.fromLTWH(65, 31.6, 5, 48.4), strap);

    final heartPath = Path()
      ..moveTo(54, 66)
      ..cubicTo(48, 62, 45.5, 59.2, 45.5, 56)
      ..cubicTo(45.5, 53.4, 47.4, 51.6, 49.7, 51.6)
      ..cubicTo(51.6, 51.6, 52.9, 52.7, 54, 54.2)
      ..cubicTo(55.1, 52.7, 56.4, 51.6, 58.3, 51.6)
      ..cubicTo(60.6, 51.6, 62.5, 53.4, 62.5, 56)
      ..cubicTo(62.5, 59.2, 60, 62, 54, 66)
      ..close();
    canvas
      ..drawPath(heartPath, Paint()..color = heart)
      ..drawPath(
        heartPath,
        Paint()
          ..color = const Color(0xFF7A4E5A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawCircle(
        const Offset(54, 57),
        1.4,
        Paint()..color = const Color(0xFF7A4E5A),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SandikPainter old) => old.heart != heart;
}

/// Heart outline used by the bought mark, in a 24×24 box.
Path heartPath(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w * .5, h * .9)
    ..cubicTo(w * .2, h * .7, w * .04, h * .52, w * .04, h * .34)
    ..cubicTo(w * .04, h * .2, w * .15, h * .1, w * .29, h * .1)
    ..cubicTo(w * .39, h * .1, w * .45, h * .16, w * .5, h * .24)
    ..cubicTo(w * .55, h * .16, w * .61, h * .1, w * .71, h * .1)
    ..cubicTo(w * .85, h * .1, w * .96, h * .2, w * .96, h * .34)
    ..cubicTo(w * .96, h * .52, w * .8, h * .7, w * .5, h * .9)
    ..close();
}

/// A soft glow used behind illustrations.
Paint radialGlow(Rect rect, Color color) => Paint()
  ..shader = ui.Gradient.radial(rect.center, rect.shortestSide / 2, [
    color,
    color.withValues(alpha: 0),
  ]);

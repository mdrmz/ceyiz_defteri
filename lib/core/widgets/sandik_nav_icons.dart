import 'package:material_ui/material_ui.dart';

/// Hand-drawn tab icons that belong to the trousseau world.
enum NavGlyph {
  /// The chest itself, for the item list.
  chest,

  /// A little house with an arched door, for rooms and categories.
  rooms,

  /// A tied coin pouch, for the budget.
  pouch,

  /// Two wedding rings, for sharing with a partner.
  rings,
}

/// Draws a [NavGlyph] in a 24×24 box. Selected glyphs get a brass fill.
class NavGlyphIcon extends StatelessWidget {
  const NavGlyphIcon({
    super.key,
    required this.glyph,
    required this.color,
    required this.fill,
    required this.gold,
    required this.selected,
    this.size = 26,
  });

  final NavGlyph glyph;
  final Color color;
  final Color fill;

  /// Brass used for the wedding rings when selected.
  final Color gold;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => CustomPaint(
        size: Size.square(size),
        painter: _GlyphPainter(
          glyph: glyph,
          color: color,
          fill: fill,
          gold: gold,
          t: t,
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.glyph,
    required this.color,
    required this.fill,
    required this.gold,
    required this.t,
  });

  final NavGlyph glyph;
  final Color color;
  final Color fill;
  final Color gold;

  /// 0 when idle, 1 when selected.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final paintFill = Paint()..color = fill.withValues(alpha: t);
    final solid = Paint()..color = color;

    switch (glyph) {
      case NavGlyph.chest:
        final lid = Path()
          ..moveTo(4, 11)
          ..lineTo(4, 9.2)
          ..cubicTo(4, 6.2, 7.4, 4.6, 12, 4.6)
          ..cubicTo(16.6, 4.6, 20, 6.2, 20, 9.2)
          ..lineTo(20, 11)
          ..close();
        final body = RRect.fromLTRBR(
          4,
          11,
          20,
          19.6,
          const Radius.circular(1.6),
        );
        canvas
          ..drawPath(lid, paintFill)
          ..drawPath(lid, stroke)
          ..drawRRect(body, stroke)
          ..drawLine(const Offset(8, 4.9), const Offset(8, 19.6), stroke)
          ..drawLine(const Offset(16, 4.9), const Offset(16, 19.6), stroke);
        final heart = Path()
          ..moveTo(12, 15.6)
          ..cubicTo(10.2, 14.4, 9.5, 13.6, 9.5, 12.7)
          ..cubicTo(9.5, 12, 10, 11.5, 10.7, 11.5)
          ..cubicTo(11.2, 11.5, 11.6, 11.8, 12, 12.3)
          ..cubicTo(12.4, 11.8, 12.8, 11.5, 13.3, 11.5)
          ..cubicTo(14, 11.5, 14.5, 12, 14.5, 12.7)
          ..cubicTo(14.5, 13.6, 13.8, 14.4, 12, 15.6)
          ..close();
        canvas.drawPath(heart, solid);
      case NavGlyph.rooms:
        final house = Path()
          ..moveTo(5.5, 10.4)
          ..lineTo(12, 5)
          ..lineTo(18.5, 10.4)
          ..lineTo(18.5, 19.5)
          ..lineTo(5.5, 19.5)
          ..close();
        final door = Path()
          ..moveTo(10, 19.5)
          ..lineTo(10, 15.6)
          ..arcToPoint(const Offset(14, 15.6), radius: const Radius.circular(2))
          ..lineTo(14, 19.5);
        canvas
          ..drawPath(house, paintFill)
          ..drawPath(house, stroke)
          ..drawLine(const Offset(3.5, 12), const Offset(12, 4.2), stroke)
          ..drawLine(const Offset(12, 4.2), const Offset(20.5, 12), stroke)
          ..drawPath(door, stroke)
          ..drawCircle(const Offset(12, 10.4), 1.1, solid);
      case NavGlyph.pouch:
        final bag = Path()
          ..moveTo(8.2, 9.6)
          ..cubicTo(4.6, 12.4, 4.4, 20, 12, 20)
          ..cubicTo(19.6, 20, 19.4, 12.4, 15.8, 9.6)
          ..close();
        final ruffle = Path()
          ..moveTo(8.6, 9.2)
          ..lineTo(7, 5.6)
          ..quadraticBezierTo(9.4, 6.6, 10.2, 5.4)
          ..quadraticBezierTo(12, 7, 13.8, 5.4)
          ..quadraticBezierTo(14.6, 6.6, 17, 5.6)
          ..lineTo(15.4, 9.2);
        canvas
          ..drawPath(bag, paintFill)
          ..drawPath(bag, stroke)
          ..drawPath(ruffle, stroke)
          ..drawLine(const Offset(7.6, 9.4), const Offset(16.4, 9.4), stroke);
        // Turkish lira sign on the pouch.
        final lira = Path()
          ..moveTo(11, 12.4)
          ..lineTo(11, 17.4)
          ..quadraticBezierTo(14.4, 17.4, 14.4, 14.6);
        final thin = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round;
        canvas
          ..drawPath(lira, thin)
          ..drawLine(const Offset(9.4, 14.7), const Offset(13, 13.3), thin)
          ..drawLine(const Offset(9.4, 16.1), const Offset(13, 14.7), thin);
      case NavGlyph.rings:
        final gem = Path()
          ..moveTo(9.2, 3.8)
          ..lineTo(11, 5.8)
          ..lineTo(9.2, 7.6)
          ..lineTo(7.4, 5.8)
          ..close();
        // Rings turn gold when selected.
        final band = Paint()
          ..color = Color.lerp(color, gold, t)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 + 0.4 * t;
        canvas
          ..drawCircle(const Offset(9.2, 13.6), 5.4, band)
          ..drawCircle(const Offset(14.8, 13.6), 5.4, band)
          ..drawPath(gem, paintFill)
          ..drawPath(gem, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.fill != fill ||
      old.gold != gold ||
      old.t != t;
}

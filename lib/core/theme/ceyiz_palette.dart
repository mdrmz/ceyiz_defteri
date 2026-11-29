import 'package:material_ui/material_ui.dart';

/// Brand colors of the "Sandık ve Nakış" look, taken from the trousseau chest
/// logo: plum wood, brass fittings and ivory linen.
@immutable
class CeyizPalette extends ThemeExtension<CeyizPalette> {
  const CeyizPalette({
    required this.headerTop,
    required this.headerBottom,
    required this.onHeader,
    required this.onHeaderMuted,
    required this.brass,
    required this.brassLight,
    required this.background,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.stitch,
    required this.line,
    required this.danger,
  });

  /// Top and bottom of the chest-lid header gradient.
  final Color headerTop;
  final Color headerBottom;

  /// Text on the header.
  final Color onHeader;
  final Color onHeaderMuted;

  /// Brass fittings: progress, the add button, selected marks.
  final Color brass;
  final Color brassLight;

  /// Page background and the linen card on top of it.
  final Color background;
  final Color card;

  /// Body text and secondary text.
  final Color ink;
  final Color inkSoft;

  /// Plum used for text accents such as section titles and prices.
  final Color accent;

  /// Dashed embroidery line inside cards and around chips.
  final Color stitch;

  /// Hairlines and tracks.
  final Color line;

  final Color danger;

  static const light = CeyizPalette(
    headerTop: Color(0xFF6E4453),
    headerBottom: Color(0xFF8B5A69),
    onHeader: Color(0xFFFFF3EC),
    onHeaderMuted: Color(0xFFE6CDD4),
    brass: Color(0xFFC9A15E),
    brassLight: Color(0xFFF3D9A4),
    background: Color(0xFFF7EAEC),
    card: Color(0xFFFFF8F3),
    ink: Color(0xFF3A2530),
    inkSoft: Color(0xFF8C7480),
    accent: Color(0xFF6E4453),
    stitch: Color(0xFFE3C7CE),
    line: Color(0xFFEBD9DE),
    danger: Color(0xFFB3403A),
  );

  static const dark = CeyizPalette(
    headerTop: Color(0xFF3E2533),
    headerBottom: Color(0xFF55323F),
    onHeader: Color(0xFFFFF3EC),
    onHeaderMuted: Color(0xFFCDB3BB),
    brass: Color(0xFFD4B072),
    brassLight: Color(0xFFF3D9A4),
    background: Color(0xFF1C1317),
    card: Color(0xFF2A1E25),
    ink: Color(0xFFF4E6E0),
    inkSoft: Color(0xFFA9939C),
    accent: Color(0xFFE6BAC6),
    stitch: Color(0xFF4A3540),
    line: Color(0xFF3A2A32),
    danger: Color(0xFFE2847C),
  );

  static CeyizPalette of(BuildContext context) =>
      Theme.of(context).extension<CeyizPalette>() ?? light;

  @override
  CeyizPalette copyWith() => this;

  @override
  CeyizPalette lerp(CeyizPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CeyizPalette(
      headerTop: l(headerTop, other.headerTop),
      headerBottom: l(headerBottom, other.headerBottom),
      onHeader: l(onHeader, other.onHeader),
      onHeaderMuted: l(onHeaderMuted, other.onHeaderMuted),
      brass: l(brass, other.brass),
      brassLight: l(brassLight, other.brassLight),
      background: l(background, other.background),
      card: l(card, other.card),
      ink: l(ink, other.ink),
      inkSoft: l(inkSoft, other.inkSoft),
      accent: l(accent, other.accent),
      stitch: l(stitch, other.stitch),
      line: l(line, other.line),
      danger: l(danger, other.danger),
    );
  }
}

/// Font families bundled under assets/fonts.
abstract final class CeyizFonts {
  /// Soft serif for titles and amounts.
  static const display = 'Fraunces';

  /// Rounded grotesque for everything else.
  static const body = 'Manrope';
}

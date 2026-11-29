import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ceyiz_palette.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, CeyizPalette.light);

  static ThemeData dark() => _build(Brightness.dark, CeyizPalette.dark);

  static ThemeData _build(Brightness brightness, CeyizPalette p) {
    final isDark = brightness == Brightness.dark;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: CeyizPalette.light.headerTop,
          brightness: brightness,
        ).copyWith(
          primary: p.accent,
          onPrimary: isDark ? p.headerTop : p.onHeader,
          primaryContainer: isDark ? p.headerBottom : p.stitch,
          onPrimaryContainer: isDark ? p.onHeader : p.headerTop,
          secondary: p.brass,
          onSecondary: CeyizPalette.light.headerTop,
          secondaryContainer: p.brassLight,
          onSecondaryContainer: CeyizPalette.light.headerTop,
          surface: p.background,
          onSurface: p.ink,
          onSurfaceVariant: p.inkSoft,
          surfaceContainerLowest: p.card,
          surfaceContainerLow: p.card,
          surfaceContainer: p.card,
          surfaceContainerHigh: p.card,
          surfaceContainerHighest: p.line,
          outline: p.stitch,
          outlineVariant: p.line,
          error: p.danger,
        );

    final base = ThemeData(
      colorScheme: colorScheme,
      brightness: brightness,
      fontFamily: CeyizFonts.body,
    );
    final text = _textTheme(base.textTheme, p);
    final shape14 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: text,
      extensions: [p],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.accent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(color: p.ink),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: p.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1),
      listTileTheme: ListTileThemeData(
        iconColor: p.accent,
        titleTextStyle: text.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
        subtitleTextStyle: text.bodySmall?.copyWith(color: p.inkSoft),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        labelStyle: TextStyle(color: p.inkSoft),
        floatingLabelStyle: TextStyle(color: p.accent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.stitch),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.stitch),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.brass, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.danger, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? p.brass : p.headerTop,
          foregroundColor: isDark ? CeyizPalette.light.headerTop : p.onHeader,
          shape: shape14,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.accent,
          side: BorderSide(color: p.brass, width: 1.5),
          shape: shape14,
          minimumSize: const Size(0, 48),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.brass,
        foregroundColor: CeyizPalette.light.headerTop,
        elevation: 6,
        highlightElevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: p.stitch, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.brass : p.card,
        ),
        checkColor: WidgetStatePropertyAll(CeyizPalette.light.headerTop),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: text.titleLarge?.copyWith(color: p.ink),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.stitch,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: text.bodyMedium?.copyWith(color: p.ink),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? p.card : p.headerTop,
        contentTextStyle: text.bodyMedium?.copyWith(color: p.onHeader),
        actionTextColor: p.brassLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.card,
        selectedColor: p.brassLight,
        side: BorderSide(color: p.stitch),
        labelStyle: text.labelLarge?.copyWith(color: p.accent),
        shape: const StadiumBorder(),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.brass,
        linearTrackColor: p.line,
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, CeyizPalette p) {
    TextStyle? serif(TextStyle? s, double size, FontWeight weight) =>
        s?.copyWith(
          fontFamily: CeyizFonts.display,
          fontSize: size,
          fontWeight: weight,
          letterSpacing: -0.3,
          height: 1.15,
          color: p.ink,
        );
    TextStyle? sans(TextStyle? s, FontWeight weight) =>
        s?.copyWith(fontFamily: CeyizFonts.body, fontWeight: weight);

    return base.copyWith(
      displaySmall: serif(base.displaySmall, 36, FontWeight.w500),
      headlineLarge: serif(base.headlineLarge, 32, FontWeight.w500),
      headlineMedium: serif(base.headlineMedium, 28, FontWeight.w500),
      headlineSmall: serif(base.headlineSmall, 24, FontWeight.w500),
      titleLarge: serif(base.titleLarge, 22, FontWeight.w600),
      titleMedium: sans(base.titleMedium, FontWeight.w700),
      titleSmall: sans(base.titleSmall, FontWeight.w700),
      bodyLarge: sans(base.bodyLarge, FontWeight.w500),
      bodyMedium: sans(base.bodyMedium, FontWeight.w500),
      bodySmall: sans(base.bodySmall, FontWeight.w500),
      labelLarge: sans(base.labelLarge, FontWeight.w700),
      labelMedium: sans(base.labelMedium, FontWeight.w700),
      labelSmall: sans(base.labelSmall, FontWeight.w700),
    );
  }
}

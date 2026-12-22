import 'package:flutter/material.dart';

/// Colour tokens. One blue does all the talking, on white, near-black and pale
/// tints of itself. Coral appears only where something is wrong; green and red
/// only on prices.
class Palette {
  static const Color white = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF3F5FB);
  static const Color line = Color(0xFFDDE1EE);

  static const Color ink = Color(0xFF0B0D17);
  static const Color inkRaised = Color(0xFF1C2033);
  static const Color inkSoft = Color(0xFF3C4257);
  static const Color muted = Color(0xFF626980);

  static const Color blue = Color(0xFF2438F5);
  static const Color blueDeep = Color(0xFF1626C4);
  static const Color ice = Color(0xFFDDE3FF);
  static const Color iceDeep = Color(0xFFBBC6FF);

  /// The blue, light enough to read on ink.
  static const Color blueOnInk = Color(0xFF8E9DFF);

  static const Color onDark = Color(0xFFF2F4FF);
  static const Color onDarkSoft = Color(0xFFB0B7D3);

  static const Color coral = Color(0xFFFF5C47);

  static const Color up = Color(0xFF0A7A4B);
  static const Color upSoft = Color(0xFFD8F2E4);
  static const Color down = Color(0xFFC7283C);
  static const Color downSoft = Color(0xFFFCE1E4);
}

/// One family, Anek Latin (Ek Type, OFL), used at two widths: wide for
/// headings, normal for reading. Bundled, so no font is fetched at runtime.
class Fonts {
  static const family = 'Anek Latin';

  static TextStyle _style(
          double size, double weight, double width, double height, Color color,
          {double tracking = 0, bool tabular = false}) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height,
        color: color,
        letterSpacing: tracking * size,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: weight >= 600 ? FontWeight.w600 : FontWeight.w400,
        fontVariations: [
          FontVariation('wght', weight),
          FontVariation('wdth', width),
        ],
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );

  static TextStyle display(double size, {Color color = Palette.ink}) =>
      _style(size, 610, 106, 1.02, color, tracking: -0.032);

  static TextStyle title(double size, {Color color = Palette.ink}) =>
      _style(size, 600, 103, 1.18, color, tracking: -0.015);

  static TextStyle body(
          {double size = 17,
          Color color = Palette.inkSoft,
          double weight = 420}) =>
      _style(size, weight, 100, 1.55, color);

  static TextStyle label(
          {double size = 14.5,
          Color color = Palette.muted,
          double weight = 500}) =>
      _style(size, weight, 100, 1.4, color);

  static TextStyle number(double size,
          {Color color = Palette.ink, double weight = 560}) =>
      _style(size, weight, 100, 1.3, color, tabular: true);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: Fonts.family,
    scaffoldBackgroundColor: Palette.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.blue,
      primary: Palette.blue,
      secondary: Palette.ink,
      surface: Palette.white,
      error: Palette.down,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Palette.blue,
      selectionColor: Palette.iceDeep.withValues(alpha: 0.7),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(Palette.muted.withValues(alpha: 0.55)),
    ),
    splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
  );
}

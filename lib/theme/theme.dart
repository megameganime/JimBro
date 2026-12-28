import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gradients shared by the light and dark theme.
class AppGradients {
  /// Logo and highlighted words.
  static const brand = LinearGradient(colors: [Color(0xFF7A5CFF), Color(0xFFFF2E7E), Color(0xFFFF8A3D)], stops: [0, 0.55, 1]);

  /// Numbers, progress bars and chart lines.
  static const accent = LinearGradient(colors: [Color(0xFF00C2A8), Color(0xFF2F8CFF), Color(0xFF7A5CFF)], stops: [0, 0.55, 1]);

  /// Slightly deeper than [accent] so white button labels stay readable.
  static const button = LinearGradient(colors: [Color(0xFF00897A), Color(0xFF1F70E8), Color(0xFF6A48F5)], stops: [0, 0.5, 1]);

  /// [brand], deep enough to read on white.
  static const deepBrand = LinearGradient(colors: [Color(0xFF6A48F5), Color(0xFFD81B66), Color(0xFFC2500A)], stops: [0, 0.55, 1]);

  /// [accent] for text and numbers.
  static LinearGradient accentText(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? accent : button;

  /// [brand] for headings.
  static LinearGradient brandText(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? brand : deepBrand;
}

/// Colors that differ between the light and dark theme.
class AppPalette extends ThemeExtension<AppPalette> {
  final Color bg, surface, ink, ink2, muted, line, soft, track, glass, glassLine, nav, green, red, shadow;

  /// Weight lifting and cardio in charts and lists. Also distinct for color-blind people.
  final Color lifting, cardio;

  /// Strength of the colored shapes behind the glass panels.
  final double glow;

  /// Whether the panels are solid instead of glass, which is easier to read and to draw.
  final bool solid;

  const AppPalette({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.line,
    required this.soft,
    required this.track,
    required this.glass,
    required this.glassLine,
    required this.nav,
    required this.green,
    required this.red,
    required this.shadow,
    required this.lifting,
    required this.cardio,
    required this.glow,
    this.solid = false,
  });

  static const light = AppPalette(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF0D0E14),
    ink2: Color(0xFF2B2D38),
    muted: Color(0xFF525665),
    line: Color(0xFFE3E5EC),
    soft: Color(0x0F1A1E46),
    track: Color(0x1A1A1E46),
    glass: Color(0xA8FFFFFF),
    glassLine: Color(0xD9FFFFFF),
    nav: Color(0xB8FFFFFF),
    green: Color(0xFF085637),
    red: Color(0xFFB4262B),
    shadow: Color(0x1F10121E),
    lifting: Color(0xFF6A48F5),
    cardio: Color(0xFFD9480F),
    glow: 0.5,
  );

  static const dark = AppPalette(
    bg: Color(0xFF0B0C12),
    surface: Color(0xFF12131C),
    ink: Color(0xFFECEEF3),
    ink2: Color(0xFFC9CCD6),
    muted: Color(0xFFA3A8B8),
    line: Color(0xFF34374A),
    soft: Color(0x14FFFFFF),
    track: Color(0x24FFFFFF),
    glass: Color(0x9E12131C),
    glassLine: Color(0x2EFFFFFF),
    nav: Color(0xA60B0C12),
    green: Color(0xFF4FD69A),
    red: Color(0xFFFF8A8E),
    shadow: Color(0x59000000),
    lifting: Color(0xFF8F75FF),
    cardio: Color(0xFFE8702A),
    glow: 0.62,
  );

  /// The same colors without glass.
  AppPalette get opaque => AppPalette(
        bg: Color.alphaBlend(soft, bg),
        surface: surface,
        ink: ink,
        ink2: ink2,
        muted: muted,
        line: line,
        soft: soft,
        track: track,
        glass: surface,
        glassLine: line,
        nav: surface,
        green: green,
        red: red,
        shadow: shadow,
        lifting: lifting,
        cardio: cardio,
        glow: 0,
        solid: true,
      );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      ink2: mix(ink2, other.ink2),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      soft: mix(soft, other.soft),
      track: mix(track, other.track),
      glass: mix(glass, other.glass),
      glassLine: mix(glassLine, other.glassLine),
      nav: mix(nav, other.nav),
      green: mix(green, other.green),
      red: mix(red, other.red),
      shadow: mix(shadow, other.shadow),
      lifting: mix(lifting, other.lifting),
      cardio: mix(cardio, other.cardio),
      glow: glow + (other.glow - glow) * t,
      solid: t < 0.5 ? solid : other.solid,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  /// The least size of a button: more for fingers than for a mouse.
  double get buttonSize => Theme.of(this).materialTapTargetSize == MaterialTapTargetSize.padded ? 48 : 40;
}

final ThemeData lightMode = _buildTheme(AppPalette.light, Brightness.light);
final ThemeData darkMode = _buildTheme(AppPalette.dark, Brightness.dark);
final ThemeData _solidLightMode = _buildTheme(AppPalette.light.opaque, Brightness.light);
final ThemeData _solidDarkMode = _buildTheme(AppPalette.dark.opaque, Brightness.dark);

ThemeData appTheme({required bool dark, required bool solid}) =>
    dark ? (solid ? _solidDarkMode : darkMode) : (solid ? _solidLightMode : lightMode);

ThemeData _buildTheme(AppPalette p, Brightness brightness) {
  const blue = Color(0xFF2F8CFF);
  final isDark = brightness == Brightness.dark;
  final link = isDark ? const Color(0xFF7CB4FF) : const Color(0xFF1A59C4);

  final scheme = ColorScheme.fromSeed(seedColor: blue, brightness: brightness).copyWith(
    primary: link,
    secondary: const Color(0xFF7A5CFF),
    tertiary: const Color(0xFFFF2E7E),
    error: p.red,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.muted,
    outline: p.line,
    outlineVariant: p.line,
    surfaceTint: Colors.transparent,
  );

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      _InsetLabelBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color, width: width));

  // Elevated and filled buttons are gradient pills.
  final gradientButton = ButtonStyle(
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: const WidgetStatePropertyAll(0),
    foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.muted : Colors.white),
    iconColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.muted : Colors.white),
    overlayColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.14)),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
    textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: 'Trebuchet', fontWeight: FontWeight.bold, fontSize: 14)),
    backgroundBuilder: (context, states, child) => DecoratedBox(
      decoration: states.contains(WidgetState.disabled)
          ? ShapeDecoration(color: p.track, shape: const StadiumBorder())
          : const ShapeDecoration(gradient: AppGradients.button, shape: StadiumBorder()),
      child: child,
    ),
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Trebuchet',
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
    dividerTheme: DividerThemeData(color: p.track, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: p.ink2),
    listTileTheme: ListTileThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    cardTheme: CardThemeData(
      color: p.soft,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: p.track)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontFamily: 'Trebuchet', fontSize: 21, fontWeight: FontWeight.bold, letterSpacing: -0.4, color: p.ink),
      systemOverlayStyle: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(statusBarColor: Colors.transparent),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      selectedItemColor: p.ink,
      unselectedItemColor: p.muted,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontSize: 12),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface.withValues(alpha: p.solid ? 1 : isDark ? 0.86 : 0.9),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: p.glassLine)),
      titleTextStyle: TextStyle(fontFamily: 'Trebuchet', fontSize: 21, fontWeight: FontWeight.bold, letterSpacing: -0.4, color: p.ink),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: gradientButton),
    filledButtonTheme: FilledButtonThemeData(style: gradientButton),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.line),
        shape: const StadiumBorder(),
        // as high as the filled buttons next to them
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: const TextStyle(fontFamily: 'Trebuchet', fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: link, shape: const StadiumBorder())),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.soft,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      labelStyle: TextStyle(color: p.muted),
      enabledBorder: inputBorder(p.track),
      focusedBorder: inputBorder(blue, 1.5),
      errorBorder: inputBorder(p.red),
      focusedErrorBorder: inputBorder(p.red, 1.5),
      border: inputBorder(p.track),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : p.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? blue : p.track),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 10,
      activeTrackColor: blue,
      inactiveTrackColor: p.track,
      thumbColor: Colors.white,
      overlayColor: blue.withValues(alpha: 0.15),
      activeTickMarkColor: Colors.white70,
      inactiveTickMarkColor: p.muted,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: blue),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.ink,
      contentTextStyle: TextStyle(fontFamily: 'Trebuchet', color: p.bg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Full outline that keeps the floating label inside the field instead of cutting
/// through the border, so labels are never clipped at the top of a scroll view.
class _InsetLabelBorder extends OutlineInputBorder {
  const _InsetLabelBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    super.paint(canvas, rect, textDirection: textDirection);
  }
}

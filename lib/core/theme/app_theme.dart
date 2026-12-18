import 'package:flutter/material.dart';

import 'theme_controller.dart';

/// Campus notebook: opaque surfaces, slate blue and semantic status colors.
class AppTheme {
  static const radiusCard = 18.0;
  static const radiusButton = 14.0;
  static const radiusBadge = 8.0;
  static const radiusDock = 20.0;
  static const radiusPill = 20.0;
  static const radiusFloating = 16.0;
  static bool get isDark => ThemeController.isDarkMode.value;
  static Color get bgCanvas =>
      isDark ? const Color(0xFF101A23) : const Color(0xFFF5F7FA);
  static Color get bgSurface =>
      isDark ? const Color(0xFF213240) : const Color(0xFFEAF0F5);
  static Color get bgCard => isDark ? const Color(0xFF182632) : Colors.white;
  static Color get bgCardHighlight => bgSurface;
  static Color get textPrimary =>
      isDark ? const Color(0xFFEDF3F8) : const Color(0xFF172A3A);
  static Color get textSecondary =>
      isDark ? const Color(0xFFB4C3D0) : const Color(0xFF526678);
  static Color get textMuted =>
      isDark ? const Color(0xFFA4B5C4) : const Color(0xFF617386);
  static Color get accentMinimal =>
      isDark ? const Color(0xFFA7C9E3) : const Color(0xFF365F7D);
  static Color get accentMuted =>
      isDark ? const Color(0xFF263F52) : const Color(0xFFE8F0F6);
  static Color get borderSubtle =>
      isDark ? const Color(0xFF2C4050) : const Color(0xFFDFE6ED);
  static Color get borderMedium =>
      isDark ? const Color(0xFF476074) : const Color(0xFFBFCEDB);
  static Color get borderCrisp => accentMinimal;
  static Color get warningText =>
      isDark ? const Color(0xFFF2CC87) : const Color(0xFF875619);
  static Color get dangerText =>
      isDark ? const Color(0xFFF7ACA6) : const Color(0xFFA33730);
  static Color get successText =>
      isDark ? const Color(0xFF99D1C5) : const Color(0xFF296A5A);
  static Color get statusSuccess =>
      isDark ? const Color(0xFF203E39) : const Color(0xFFE9F4EF);
  static Color get statusWarning =>
      isDark ? const Color(0xFF403522) : const Color(0xFFFBF1DE);
  static Color get statusDanger =>
      isDark ? const Color(0xFF432B2E) : const Color(0xFFFBECEB);

  // Compatibility names for shared components, now using matte surfaces.
  static Color get glassSurface => bgCard;
  static Color get glassSurfaceHover => bgSurface;
  static Color get glassBorder => borderSubtle;
  static Color get glassBorderSubtle => borderSubtle;
  static Color get glassDockBg => bgCard;
  static Color get glassDockBorder => borderSubtle;
  static Color get glassButtonBg => bgCard;
  static Color get glassButtonBorder => borderSubtle;
  static List<BoxShadow> get glassShadows => const [];
  static List<BoxShadow> get floatingShadows => [
    BoxShadow(
      color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  static Color get neutralPill => bgSurface;
  static Color get neutralPillBorder => borderSubtle;
  static Color get neutralPillText => textSecondary;
  static Color get neutralActivePill => accentMinimal;
  static Color get neutralActiveText =>
      isDark ? const Color(0xFF101A23) : Colors.white;
  static Color get pastelSage => statusSuccess;
  static Color get pastelSageText => successText;
  static Color get pastelBlue => accentMuted;
  static Color get pastelBlueText => accentMinimal;
  static Color get pastelPeach => statusWarning;
  static Color get pastelPeachText => warningText;
  static Color get pastelLilac => accentMuted;
  static Color get pastelLilacText => accentMinimal;
  static Color get pastelButter => statusWarning;
  static Color get pastelButterText => warningText;
  static Color get pastelSand => bgSurface;
  static Color get pastelSandText => textSecondary;
  static Color get bgObsidian => bgCanvas;
  static Color get bgPill => neutralPill;
  static Color get borderHover => borderMedium;
  static Color get borderActive => borderCrisp;

  static ThemeData get lightTheme => _theme(false);
  static ThemeData get darkTheme => _theme(true);
  static ThemeData _theme(bool dark) {
    final primary = dark ? const Color(0xFFA7C9E3) : const Color(0xFF365F7D);
    final canvas = dark ? const Color(0xFF101A23) : const Color(0xFFF5F7FA);
    final surface = dark ? const Color(0xFF182632) : Colors.white;
    final ink = dark ? const Color(0xFFEDF3F8) : const Color(0xFF172A3A);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: primary,
          onPrimary: dark ? canvas : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF263F52)
              : const Color(0xFFE8F0F6),
          onPrimaryContainer: primary,
          surface: surface,
          onSurface: ink,
          onSurfaceVariant: dark
              ? const Color(0xFFB4C3D0)
              : const Color(0xFF526678),
          outlineVariant: dark
              ? const Color(0xFF2C4050)
              : const Color(0xFFDFE6ED),
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'HubSans',
    );
    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      cardColor: surface,
      dividerColor: scheme.outlineVariant,
      textTheme: base.textTheme
          .apply(bodyColor: ink, displayColor: ink)
          .copyWith(
            headlineMedium: TextStyle(
              fontFamily: 'HubSans',
              fontSize: 30,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.9,
              color: ink,
            ),
            titleLarge: TextStyle(
              fontFamily: 'HubSans',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: ink,
            ),
            titleMedium: TextStyle(
              fontFamily: 'HubSans',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurfaceVariant,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? canvas : const Color(0xFFF5F7FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusButton),
        ),
      ),
    );
  }

  static BoxDecoration glassDecoration({
    Color? color,
    Color? borderColor,
    double? radius,
    List<BoxShadow>? shadows,
    Gradient? gradient,
  }) => BoxDecoration(
    color: gradient == null ? color ?? bgCard : null,
    gradient: gradient,
    borderRadius: BorderRadius.circular(radius ?? radiusCard),
    border: Border.all(color: borderColor ?? borderSubtle),
    boxShadow: shadows ?? const [],
  );
  static BoxDecoration bentoDecoration({
    Color? color,
    Color? borderColor,
    double radius = radiusCard,
  }) => glassDecoration(color: color, borderColor: borderColor, radius: radius);
  static BoxDecoration lineDividerBottom([Color? color]) => BoxDecoration(
    border: Border(bottom: BorderSide(color: color ?? borderSubtle)),
  );
  static BoxDecoration lineDividerTop([Color? color]) => BoxDecoration(
    border: Border(top: BorderSide(color: color ?? borderSubtle)),
  );
}

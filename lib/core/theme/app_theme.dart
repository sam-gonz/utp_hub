import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme_controller.dart';

class AppTheme {
  // Minimalismo Suizo: Sin redondeados, diseño plano y estructurado con líneas
  static const double radiusCard = 0.0;
  static const double radiusButton = 0.0;
  static const double radiusBadge = 0.0;
  static const double radiusDock = 0.0;

  // Paleta Dinámica Minimalista Pastel
  static bool get isDark => ThemeController.isDarkMode.value;

  static Color get bgCanvas => isDark ? const Color(0xFF111113) : const Color(0xFFFAFAFA);
  static Color get bgSurface => isDark ? const Color(0xFF17171A) : const Color(0xFFF4F4F5);
  static Color get bgCard => isDark ? const Color(0xFF18181B) : const Color(0xFFFFFFFF);
  static Color get bgCardHighlight => isDark ? const Color(0xFF202024) : const Color(0xFFF0F0F2);

  // Colores Pasteles Suaves y Refinados (Fondos sutiles + Textos con contraste WCAG)
  static Color get pastelSage => isDark ? const Color(0xFF1B2E1E) : const Color(0xFFEBF5ED);
  static Color get pastelSageText => isDark ? const Color(0xFF86DA9E) : const Color(0xFF235832);

  static Color get pastelBlue => isDark ? const Color(0xFF172638) : const Color(0xFFEDF4FC);
  static Color get pastelBlueText => isDark ? const Color(0xFF88BFEF) : const Color(0xFF184D7A);

  static Color get pastelPeach => isDark ? const Color(0xFF33201B) : const Color(0xFFFDF0EB);
  static Color get pastelPeachText => isDark ? const Color(0xFFF8A793) : const Color(0xFF8B3923);

  static Color get pastelLilac => isDark ? const Color(0xFF281D36) : const Color(0xFFF3EDF9);
  static Color get pastelLilacText => isDark ? const Color(0xFFCAB1ED) : const Color(0xFF563579);

  static Color get pastelButter => isDark ? const Color(0xFF2D2617) : const Color(0xFFFEF8E3);
  static Color get pastelButterText => isDark ? const Color(0xFFE8D084) : const Color(0xFF6B5315);

  static Color get pastelSand => isDark ? const Color(0xFF1E1E22) : const Color(0xFFF3F3F1);
  static Color get pastelSandText => isDark ? const Color(0xFFD5D7DD) : const Color(0xFF3A3832);

  // Tipografía de Alto Contraste (Cero ambigüedad)
  static Color get textPrimary => isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
  static Color get textSecondary => isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);
  static Color get textMuted => isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);

  // Líneas Divisorias Minimalistas (1px Hairlines)
  static Color get borderSubtle => isDark ? const Color(0xFF26262B) : const Color(0xFFE5E7EB);
  static Color get borderMedium => isDark ? const Color(0xFF3B3B42) : const Color(0xFFD1D5DB);
  static Color get borderCrisp => isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);

  // Compatibilidad
  static Color get bgObsidian => bgCanvas;
  static Color get bgPill => pastelSand;
  static Color get borderHover => borderMedium;
  static Color get borderActive => borderCrisp;
  static Color get accentMinimal => borderCrisp;
  static Color get accentMuted => pastelSand;
  static Color get statusSuccess => pastelSage;
  static Color get statusWarning => pastelPeach;
  static Color get statusDanger => isDark ? const Color(0xFF381D1D) : const Color(0xFFFEE2E2);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: false,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      primaryColor: const Color(0xFF111827),
      canvasColor: const Color(0xFFFAFAFA),
      cardColor: const Color(0xFFFFFFFF),
      dividerColor: const Color(0xFFE5E7EB),
      fontFamily: GoogleFonts.nunito().fontFamily,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: false,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF111113),
      primaryColor: const Color(0xFFF9FAFB),
      canvasColor: const Color(0xFF111113),
      cardColor: const Color(0xFF18181B),
      dividerColor: const Color(0xFF26262B),
      fontFamily: GoogleFonts.nunito().fontFamily,
    );
  }

  // Decoración Minimalista basada en Líneas
  static BoxDecoration bentoDecoration({
    Color? color,
    Color? borderColor,
    double radius = 0.0,
  }) {
    return BoxDecoration(
      color: color ?? bgCard,
      borderRadius: BorderRadius.zero,
      border: Border.all(
        color: borderColor ?? borderSubtle,
        width: 1.0,
      ),
    );
  }

  // Divisor inferior sutil
  static BoxDecoration lineDividerBottom([Color? color]) {
    return BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: color ?? borderSubtle,
          width: 1.0,
        ),
      ),
    );
  }

  // Divisor superior sutil
  static BoxDecoration lineDividerTop([Color? color]) {
    return BoxDecoration(
      border: Border(
        top: BorderSide(
          color: color ?? borderSubtle,
          width: 1.0,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_theme_id.dart';

/// Active palette colors + gradients. Call [apply] when the theme changes.
class AppColors {
  AppColors._();

  static AppPalette _p = AppPalette.navy;

  static void apply(AppThemeId id) {
    _p = AppPalette.of(id);
  }

  static AppPalette get palette => _p;

  static Color get primary => _p.primary;
  static Color get secondary => _p.secondary;
  static Color get accent => _p.accent;
  static Color get surface => _p.surface;
  static Color get ink => _p.ink;
  static Color get onPrimary => _p.onPrimary;
  static Color get onSurface => _p.onSurface;
  static Color get onSurfaceMuted => _p.onSurfaceMuted;
  static Color get onHero => _p.onHero;
  static Color get heroCountdown => _p.heroCountdown;
  static Color get deep => _p.deep;

  static LinearGradient get heroGradient => _p.heroGradient;
  static LinearGradient get splashGradient => _p.splashGradient;
  static LinearGradient get cardHighlightGradient => _p.cardHighlightGradient;
  static LinearGradient get navGradient => _p.navGradient;
}

@immutable
class AppPalette {
  const AppPalette({
    required this.id,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.surface,
    required this.ink,
    required this.onPrimary,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.onHero,
    required this.heroCountdown,
    required this.deep,
    required this.heroGradient,
    required this.splashGradient,
    required this.cardHighlightGradient,
    required this.navGradient,
  });

  final AppThemeId id;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color surface;
  final Color ink;
  final Color onPrimary;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color onHero;
  final Color heroCountdown;
  final Color deep;
  final LinearGradient heroGradient;
  final LinearGradient splashGradient;
  final LinearGradient cardHighlightGradient;
  final LinearGradient navGradient;

  static AppPalette of(AppThemeId id) {
    switch (id) {
      case AppThemeId.rose:
        return rose;
      case AppThemeId.navy:
        return navy;
    }
  }

  /// `#FFF5F5` `#F7D6D0` `#E2B4BD` `#4A4A4A`
  static const rose = AppPalette(
    id: AppThemeId.rose,
    primary: Color(0xFFE2B4BD),
    secondary: Color(0xFFF7D6D0),
    accent: Color(0xFFF7D6D0),
    surface: Color(0xFFFFF5F5),
    ink: Color(0xFF4A4A4A),
    onPrimary: Color(0xFF4A4A4A),
    onSurface: Color(0xFF4A4A4A),
    onSurfaceMuted: Color(0xFF6E6E6E),
    onHero: Color(0xFF4A4A4A),
    heroCountdown: Color(0xFF4A4A4A),
    deep: Color(0xFFD49AA6),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFC48492), Color(0xFFE2B4BD), Color(0xFFF7D6D0)],
      stops: [0.0, 0.45, 1.0],
    ),
    splashGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF7D6D0), Color(0xFFE2B4BD), Color(0xFFD49AA6)],
      stops: [0.0, 0.55, 1.0],
    ),
    cardHighlightGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFFF7D6D0), Color(0xFFFFE8E4)],
    ),
    navGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFF5F5), Color(0xFFF7D6D0)],
    ),
  );

  /// `#F1EFEC` `#D4C9BE` `#123458` `#030303`
  static const navy = AppPalette(
    id: AppThemeId.navy,
    primary: Color(0xFF123458),
    secondary: Color(0xFFD4C9BE),
    accent: Color(0xFFD4C9BE),
    surface: Color(0xFFF1EFEC),
    ink: Color(0xFF030303),
    onPrimary: Color(0xFFF1EFEC),
    onSurface: Color(0xFF030303),
    onSurfaceMuted: Color(0xFF5A5A5A),
    onHero: Color(0xFFF1EFEC),
    heroCountdown: Color(0xFFD4C9BE),
    deep: Color(0xFF0D2742),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF081B2E), Color(0xFF123458), Color(0xFF1A4A6E)],
      stops: [0.0, 0.55, 1.0],
    ),
    splashGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF123458), Color(0xFF0D2742), Color(0xFF081B2E)],
      stops: [0.0, 0.55, 1.0],
    ),
    cardHighlightGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFFD4C9BE), Color(0xFFE8E2DB)],
    ),
    navGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF1EFEC), Color(0xFFD4C9BE)],
    ),
  );
}

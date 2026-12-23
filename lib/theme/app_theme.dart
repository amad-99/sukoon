import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme_id.dart';

/// Builds [ThemeData] for a selected [AppThemeId].
class AppTheme {
  AppTheme._();

  /// Arabic & Kurdish use bundled [Family]; English uses Roboto.
  static String fontFamilyFor(String languageCode) {
    if (languageCode == 'ar' || languageCode == 'ku') return 'Family';
    return 'Roboto';
  }

  /// Quran verses & Arabic adhkar body text (clearer letterforms).
  static const String adhkarArabicFontFamily = 'ScheherazadeNew';

  /// Mushaf header/footer Arabic (page glyphs use QCF4 fonts).
  static const String quranFontFamily = 'ScheherazadeNew';

  static ThemeData forId(AppThemeId id, {String languageCode = 'en'}) {
    AppColors.apply(id);
    final p = AppPalette.of(id);
    final fontFamily = fontFamilyFor(languageCode);

    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.secondary,
      onSecondary: p.ink,
      tertiary: p.deep,
      onTertiary: p.onPrimary,
      surface: p.surface,
      onSurface: p.onSurface,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      outline: p.secondary.withValues(alpha: 0.8),
      surfaceContainerHighest: p.secondary.withValues(alpha: 0.55),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: p.onHero,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: p.onHero,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.secondary.withValues(alpha: 0.9),
        indicatorColor: p.primary.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: p.id == AppThemeId.rose ? p.ink : p.primary,
            );
          }
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            color: p.onSurfaceMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: p.id == AppThemeId.rose ? p.ink : p.primary,
            );
          }
          return IconThemeData(color: p.onSurfaceMuted);
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.secondary;
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return p.primary.withValues(alpha: 0.55);
          }
          return null;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.secondary.withValues(alpha: 0.55),
        thumbColor: p.deep,
        overlayColor: p.primary.withValues(alpha: 0.12),
      ),
      dividerTheme: DividerThemeData(
        color: p.secondary.withValues(alpha: 0.7),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: p.ink,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          color: p.ink,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          color: p.ink,
          height: 1.4,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          textStyle: TextStyle(fontFamily: fontFamily),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.id == AppThemeId.rose ? p.deep : p.primary,
          textStyle: TextStyle(fontFamily: fontFamily),
        ),
      ),
    );
  }

  /// Backward-compatible default (navy).
  static ThemeData light() => forId(AppThemeId.navy);
}

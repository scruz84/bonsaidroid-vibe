import 'package:flutter/material.dart';

/// Professional Polish organic palette (ported from Android).
const kPolishPrimary = Color(0xFF3A6931);
const kDarkMonochromeGreen = Color(0xFF81C784);
const kPolishSecondary = Color(0xFF5E8C71);
const kPolishAccent = Color(0xFFD7E8CD);
const kPolishOnAccent = Color(0xFF062100);
const kPolishTerracotta = Color(0xFFC85A32);

const kLightBackground = Color(0xFFFBFDF8);
const kLightSurface = Color(0xFFFFFFFF);
const kLightCardBg = Color(0xFFEEF2E8);
const kLightBorder = Color(0xFFDDE4D6);

const kDarkBackground = Color(0xFF0F120F);
const kDarkSurface = Color(0xFF161C16);
const kDarkCardBg = Color(0xFF1C221C);
const kDarkBorder = Color(0xFF2C322C);

const kLightTextPrimary = Color(0xFF191C19);
const kLightTextSecondary = Color(0xFF43483F);
const kDarkTextPrimary = Color(0xFFE1E3DA);
const kDarkTextSecondary = Color(0xFFBCCBB0);
const kSoftGray = Color(0xFF73796E);

/// Corner-radius conventions used consistently across cards/dialogs/fields,
/// ported from the native app's Compose shape values.
const kCardRadius = 24.0;
const kHeroRadius = 28.0;
const kFieldRadius = 12.0;
const kPillRadius = 100.0;

/// App theme mode (mirrors the Android ThemeMode enum).
enum ThemeModeSetting { system, light, dark }

/// App display-language preference (mirrors the native app's language
/// setting): `system` follows the device locale (falling back to Spanish if
/// unsupported), the rest force a specific locale regardless of device.
enum LanguageModeSetting { system, es, en, fr, it }

class AppColors {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: kPolishPrimary,
    onPrimary: kLightSurface,
    primaryContainer: kPolishAccent,
    onPrimaryContainer: kPolishOnAccent,
    secondary: kPolishSecondary,
    onSecondary: kLightSurface,
    secondaryContainer: kPolishAccent,
    onSecondaryContainer: kPolishOnAccent,
    tertiary: kPolishTerracotta,
    onTertiary: kLightSurface,
    tertiaryContainer: Color(0xFFF3C9B8),
    onTertiaryContainer: Color(0xFF3A1706),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    background: kLightBackground,
    onBackground: kLightTextPrimary,
    surface: kLightSurface,
    onSurface: kLightTextPrimary,
    surfaceVariant: kLightCardBg,
    onSurfaceVariant: kLightTextSecondary,
    outline: kLightBorder,
    outlineVariant: Color(0xFFCFD6C8),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2D312C),
    onInverseSurface: Color(0xFFF2F3EC),
    inversePrimary: kDarkMonochromeGreen,
    surfaceTint: kPolishPrimary,
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: kDarkMonochromeGreen,
    onPrimary: Color(0xFF0F2410),
    primaryContainer: Color(0xFF1E3A20),
    onPrimaryContainer: Color(0xFFC8E6C9),
    secondary: kPolishSecondary,
    onSecondary: Color(0xFF0F2410),
    secondaryContainer: Color(0xFF1E3A20),
    onSecondaryContainer: Color(0xFFC8E6C9),
    tertiary: kPolishTerracotta,
    onTertiary: Color(0xFF3A1706),
    tertiaryContainer: Color(0xFF5E2A15),
    onTertiaryContainer: Color(0xFFFFDBCA),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    background: kDarkBackground,
    onBackground: kDarkTextPrimary,
    surface: kDarkSurface,
    onSurface: kDarkTextPrimary,
    surfaceVariant: kDarkCardBg,
    onSurfaceVariant: kDarkTextSecondary,
    outline: kDarkBorder,
    outlineVariant: Color(0xFF42483F),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE2E4DB),
    onInverseSurface: Color(0xFF2D312C),
    inversePrimary: kPolishPrimary,
    surfaceTint: kDarkMonochromeGreen,
  );
}

ThemeData buildAppTheme(ThemeModeSetting mode, Brightness platformBrightness) {
  final dark = switch (mode) {
    ThemeModeSetting.light => false,
    ThemeModeSetting.dark => true,
    ThemeModeSetting.system => platformBrightness == Brightness.dark,
  };

  final scheme = dark ? AppColors.dark : AppColors.light;
  final base = dark ? ThemeData.dark() : ThemeData.light();

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.background,
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceVariant,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    dividerColor: scheme.outline.withValues(alpha: 0.3),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      labelStyle: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      floatingLabelStyle: const TextStyle(fontSize: 12, color: kPolishPrimary),
      hintStyle: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant.withValues(alpha: 0.7)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPolishPrimary, width: 1.5),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
    ),
  );
}
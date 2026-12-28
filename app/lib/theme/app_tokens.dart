// GENERATED CODE - DO NOT EDIT.
// ignore_for_file: unnecessary_getters_setters
// Source: app/tool/design_tokens.css (@theme base + [data-theme=...] blocks).
// Regenerate with: dart run tool/generate_app_tokens.dart  (from the app/ directory)

import 'package:material_ui/material_ui.dart';

/// A complete color palette for one theme. Const instances
/// live in [AppThemePresets]; the active palette is held by
/// [AppColors].
class AppPalette {
  const AppPalette({
    required this.isLight,
    required this.accentFrom,
    required this.accentTo,
    required this.avatarAmber,
    required this.avatarBlue,
    required this.avatarGreen,
    required this.avatarRose,
    required this.avatarTeal,
    required this.avatarViolet,
    required this.black,
    required this.green400,
    required this.navy700,
    required this.navy800,
    required this.navy900,
    required this.navy950,
    required this.neutral100,
    required this.neutral200,
    required this.neutral300,
    required this.neutral400,
    required this.neutral500,
    required this.neutral600,
    required this.neutral700,
    required this.neutral800,
    required this.neutral900,
    required this.onAccent,
    required this.onAvatar,
    required this.red400,
    required this.red500,
    required this.surface,
    required this.white,
  });

  /// True for light-surface themes (Material stock) — drives
  /// shadow/overlay recipes and the native widget brightness.
  final bool isLight;
  final Color accentFrom;
  final Color accentTo;
  final Color avatarAmber;
  final Color avatarBlue;
  final Color avatarGreen;
  final Color avatarRose;
  final Color avatarTeal;
  final Color avatarViolet;
  final Color black;
  final Color green400;
  final Color navy700;
  final Color navy800;
  final Color navy900;
  final Color navy950;
  final Color neutral100;
  final Color neutral200;
  final Color neutral300;
  final Color neutral400;
  final Color neutral500;
  final Color neutral600;
  final Color neutral700;
  final Color neutral800;
  final Color neutral900;
  final Color onAccent;
  final Color onAvatar;
  final Color red400;
  final Color red500;
  final Color surface;
  final Color white;
}

/// The selectable themes, generated from the token file.
/// Map keys match the data-theme ids in the token file.
abstract final class AppThemePresets {
  static const navy = AppPalette(
    isLight: false,
    accentFrom: Color(0xFF0F172A),
    accentTo: Color(0xFF172554),
    avatarAmber: Color(0xFFB45309),
    avatarBlue: Color(0xFF1D4ED8),
    avatarGreen: Color(0xFF15803D),
    avatarRose: Color(0xFFBE123C),
    avatarTeal: Color(0xFF0F766E),
    avatarViolet: Color(0xFF6D28D9),
    black: Color(0xFF000000),
    green400: Color(0xFF4ADE80),
    navy700: Color(0xFF172554),
    navy800: Color(0xFF0F172A),
    navy900: Color(0xFF020617),
    navy950: Color(0xFF030712),
    neutral100: Color(0xFFF5F5F5),
    neutral200: Color(0xFFE5E5E5),
    neutral300: Color(0xFFD4D4D4),
    neutral400: Color(0xFFA3A3A3),
    neutral500: Color(0xFF737373),
    neutral600: Color(0xFF525252),
    neutral700: Color(0xFF404040),
    neutral800: Color(0xFF262626),
    neutral900: Color(0xFF171717),
    onAccent: Color(0xFFFFFFFF),
    onAvatar: Color(0xFFFFFFFF),
    red400: Color(0xFFF87171),
    red500: Color(0xFFEF4444),
    surface: Color(0xFF13151C),
    white: Color(0xFFFFFFFF),
  );
  static const monochrome = AppPalette(
    isLight: false,
    accentFrom: Color(0xFFFFFFFF),
    accentTo: Color(0xFFD4D4D4),
    avatarAmber: Color(0xFF737373),
    avatarBlue: Color(0xFF666666),
    avatarGreen: Color(0xFF464646),
    avatarRose: Color(0xFF5C5C5C),
    avatarTeal: Color(0xFF525252),
    avatarViolet: Color(0xFF6B6B6B),
    black: Color(0xFF000000),
    green400: Color(0xFFA3A3A3),
    navy700: Color(0xFF262626),
    navy800: Color(0xFF171717),
    navy900: Color(0xFF0A0A0A),
    navy950: Color(0xFF000000),
    neutral100: Color(0xFFF5F5F5),
    neutral200: Color(0xFFE5E5E5),
    neutral300: Color(0xFFD4D4D4),
    neutral400: Color(0xFFA3A3A3),
    neutral500: Color(0xFF737373),
    neutral600: Color(0xFF525252),
    neutral700: Color(0xFF404040),
    neutral800: Color(0xFF262626),
    neutral900: Color(0xFF171717),
    onAccent: Color(0xFF000000),
    onAvatar: Color(0xFFFFFFFF),
    red400: Color(0xFFF5F5F5),
    red500: Color(0xFFFFFFFF),
    surface: Color(0xFF1C1C1C),
    white: Color(0xFFFFFFFF),
  );
  static const material = AppPalette(
    isLight: true,
    accentFrom: Color(0xFF6750A4),
    accentTo: Color(0xFF7F67B5),
    avatarAmber: Color(0xFFB45309),
    avatarBlue: Color(0xFF1D4ED8),
    avatarGreen: Color(0xFF15803D),
    avatarRose: Color(0xFFBE123C),
    avatarTeal: Color(0xFF0F766E),
    avatarViolet: Color(0xFF6D28D9),
    black: Color(0xFF000000),
    green400: Color(0xFF146C2E),
    navy700: Color(0xFFEADDFF),
    navy800: Color(0xFFFFFFFF),
    navy900: Color(0xFFF3EDF7),
    navy950: Color(0xFFFEF7FF),
    neutral100: Color(0xFF1C1B1F),
    neutral200: Color(0xFF313033),
    neutral300: Color(0xFF49454F),
    neutral400: Color(0xFF605D66),
    neutral500: Color(0xFF7A7580),
    neutral600: Color(0xFF938F99),
    neutral700: Color(0xFFCAC4D0),
    neutral800: Color(0xFFCAC4D0),
    neutral900: Color(0xFFE6E0E9),
    onAccent: Color(0xFFFFFFFF),
    onAvatar: Color(0xFFFFFFFF),
    red400: Color(0xFFB3261E),
    red500: Color(0xFF8C1D18),
    surface: Color(0xFFE7E0EC),
    white: Color(0xFF1C1B1F),
  );
  static const cosmic = AppPalette(
    isLight: false,
    accentFrom: Color(0xFF7C3AED),
    accentTo: Color(0xFFA21CAF),
    avatarAmber: Color(0xFFB45309),
    avatarBlue: Color(0xFF1D4ED8),
    avatarGreen: Color(0xFF15803D),
    avatarRose: Color(0xFFBE123C),
    avatarTeal: Color(0xFF0F766E),
    avatarViolet: Color(0xFF6D28D9),
    black: Color(0xFF000000),
    green400: Color(0xFF34D399),
    navy700: Color(0xFF2D2350),
    navy800: Color(0xFF1B1633),
    navy900: Color(0xFF120E24),
    navy950: Color(0xFF0B0817),
    neutral100: Color(0xFFF5F3FF),
    neutral200: Color(0xFFE4E0F5),
    neutral300: Color(0xFFC9C3E8),
    neutral400: Color(0xFF9D94C7),
    neutral500: Color(0xFF7E74A8),
    neutral600: Color(0xFF5F5684),
    neutral700: Color(0xFF453E63),
    neutral800: Color(0xFF2E2A45),
    neutral900: Color(0xFF1E1B2E),
    onAccent: Color(0xFFFFFFFF),
    onAvatar: Color(0xFFFFFFFF),
    red400: Color(0xFFFB7185),
    red500: Color(0xFFF43F5E),
    surface: Color(0xFF151028),
    white: Color(0xFFF5F3FF),
  );
}

const appThemePresets = <String, AppPalette>{
  'navy': AppThemePresets.navy,
  'monochrome': AppThemePresets.monochrome,
  'material': AppThemePresets.material,
  'cosmic': AppThemePresets.cosmic,
};

/// Widget-facing color access. Getters delegate to the ACTIVE
/// palette so call sites read like constants but follow the
/// selected theme after a root rebuild. Switch with
/// `AppColors.current = AppThemePresets.<id>`.
abstract final class AppColors {
  static AppPalette _current = AppThemePresets.navy;

  static AppPalette get current => _current;

  static set current(AppPalette palette) {
    _current = palette;
  }

  static bool get isLight => _current.isLight;
  static Color get accentFrom => _current.accentFrom;
  static Color get accentTo => _current.accentTo;
  static Color get avatarAmber => _current.avatarAmber;
  static Color get avatarBlue => _current.avatarBlue;
  static Color get avatarGreen => _current.avatarGreen;
  static Color get avatarRose => _current.avatarRose;
  static Color get avatarTeal => _current.avatarTeal;
  static Color get avatarViolet => _current.avatarViolet;
  static Color get black => _current.black;
  static Color get green400 => _current.green400;
  static Color get navy700 => _current.navy700;
  static Color get navy800 => _current.navy800;
  static Color get navy900 => _current.navy900;
  static Color get navy950 => _current.navy950;
  static Color get neutral100 => _current.neutral100;
  static Color get neutral200 => _current.neutral200;
  static Color get neutral300 => _current.neutral300;
  static Color get neutral400 => _current.neutral400;
  static Color get neutral500 => _current.neutral500;
  static Color get neutral600 => _current.neutral600;
  static Color get neutral700 => _current.neutral700;
  static Color get neutral800 => _current.neutral800;
  static Color get neutral900 => _current.neutral900;
  static Color get onAccent => _current.onAccent;
  static Color get onAvatar => _current.onAvatar;
  static Color get red400 => _current.red400;
  static Color get red500 => _current.red500;
  static Color get surface => _current.surface;
  static Color get white => _current.white;
}

abstract final class AppFontSizes {
  static const body = 16.0;
  static const caption = 12.0;
  static const h2 = 24.0;
  static const h3 = 30.0;
  static const label = 14.0;
  static const title = 18.0;
}

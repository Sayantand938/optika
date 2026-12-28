import 'package:material_ui/material_ui.dart';

/// Brand seed for the M3 color scheme — Optika navy (navy-700 from the
/// design tokens). Every widget reads colors from [ColorScheme] roles
/// via Theme.of(context); the only hardcoded colors in the project
/// live in this file (brand seed + monochrome palette constants).
const brandSeedColor = Color(0xFF172554);

/// Fallback light scheme — used when dynamic color is unavailable
/// (pre-Android-12 devices, desktop, web, tests).
ColorScheme fallbackLightScheme() =>
    ColorScheme.fromSeed(seedColor: brandSeedColor);

/// Fallback dark scheme — same seed, dark brightness.
ColorScheme fallbackDarkScheme() => ColorScheme.fromSeed(
      seedColor: brandSeedColor,
      brightness: Brightness.dark,
    );

/// Monochrome light scheme — zero-chroma neutral grays with the
/// primary role pushed to pure black for a sharp black-and-white look.
ColorScheme monochromeLightScheme() => ColorScheme.fromSeed(
      seedColor: const Color(0xFF757575),
    ).copyWith(
      primary: const Color(0xFF000000),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFE0E0E0),
      onPrimaryContainer: const Color(0xFF000000),
    );

/// Monochrome dark scheme — inverse: white primary on near-black
/// surfaces.
ColorScheme monochromeDarkScheme() => ColorScheme.fromSeed(
      seedColor: const Color(0xFF757575),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFFFFFFF),
      onPrimary: const Color(0xFF000000),
      primaryContainer: const Color(0xFF424242),
      onPrimaryContainer: const Color(0xFFFFFFFF),
    );

/// OLED dark scheme — TRUE black (#000000) surfaces so pixels are
/// fully off on OLED panels, with pure white content. Containers sit
/// a hair off pure black so cards and bars stay distinguishable.
ColorScheme oledDarkScheme() => ColorScheme.fromSeed(
      seedColor: const Color(0xFF757575),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFFFFFFF),
      onPrimary: const Color(0xFF000000),
      primaryContainer: const Color(0xFF1A1A1A),
      onPrimaryContainer: const Color(0xFFFFFFFF),
      surface: const Color(0xFF000000),
      onSurface: const Color(0xFFFFFFFF),
      surfaceContainerLowest: const Color(0xFF000000),
      surfaceContainerLow: const Color(0xFF0A0A0A),
      surfaceContainer: const Color(0xFF101010),
      surfaceContainerHigh: const Color(0xFF161616),
      surfaceContainerHighest: const Color(0xFF1C1C1C),
      onSurfaceVariant: const Color(0xFFB0B0B0),
      outline: const Color(0xFF3A3A3A),
      outlineVariant: const Color(0xFF262626),
    );

/// OLED light scheme — the inverse: pure white surfaces, black content.
ColorScheme oledLightScheme() => ColorScheme.fromSeed(
      seedColor: const Color(0xFF757575),
    ).copyWith(
      primary: const Color(0xFF000000),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFE8E8E8),
      onPrimaryContainer: const Color(0xFF000000),
      surface: const Color(0xFFFFFFFF),
      onSurface: const Color(0xFF000000),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF5F5F5),
      surfaceContainer: const Color(0xFFEFEFEF),
      surfaceContainerHigh: const Color(0xFFE8E8E8),
      surfaceContainerHighest: const Color(0xFFE0E0E0),
      onSurfaceVariant: const Color(0xFF505050),
      outline: const Color(0xFF8A8A8A),
      outlineVariant: const Color(0xFFD4D4D4),
    );

/// Corner radius for search bars and FABs — matches the stock M3 Card
/// shape (shape-medium, 12dp) so all surfaces read as one family.
const surfaceCornerRadius = Radius.circular(12);

/// White accent for the selected bottom-nav destination
/// (user-requested, replacing the earlier neon green). A fixed
/// accent, not a surface role — it stays white in every palette.
const navAccent = Color(0xFFFFFFFF);

/// Near-black for content sitting on [navAccent] (selected icon
/// inside the white pill; also the selected label on light bars,
/// where white text would be unreadable).
const onNavAccent = Color(0xFF0A0A0A);

/// Eye-soothing avatar palette — soft, desaturated pastels (low
/// saturation, no glare on light or dark/OLED backgrounds). Assigned
/// deterministically by hashing the avatar text, so each person keeps
/// their color across sessions and themes.
const avatarPalette = <Color>[
  Color(0xFFA8C3A0), // soft sage
  Color(0xFFA3B8CC), // dusty blue
  Color(0xFFC3B2D9), // muted lavender
  Color(0xFFE3C9A8), // warm sand
  Color(0xFFE0B4B8), // soft rose
  Color(0xFF9FC5C0), // muted teal
  Color(0xFFE6D9A8), // soft butter
  Color(0xFFC9A9B8), // dusty mauve
];

/// Dark neutral text on the pastel avatar tiles.
const avatarTextColor = Color(0xFF2E2E2E);

/// Deterministic pastel pick for an avatar's initials — stable across
/// runs (plain code-unit hash, not String.hashCode).
Color avatarColorFor(String text) {
  var h = 0;
  for (final c in text.codeUnits) {
    h = (h * 31 + c) & 0x7FFFFFFF;
  }
  return avatarPalette[h % avatarPalette.length];
}

/// Builds the app ThemeData from a color scheme. Stock M3 throughout;
/// the compact bottom navigation's premium styling lives in
/// [PremiumBottomNav] (lib/widgets/premium_bottom_nav.dart), not here.
ThemeData buildAppTheme(ColorScheme scheme) => ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
    );

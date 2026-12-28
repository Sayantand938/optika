import 'package:material_ui/material_ui.dart';

/// Corner radius for search bars and FABs — matches the stock M3 Card
/// shape (shape-medium, 12dp) so all surfaces read as one family.
const surfaceCornerRadius = Radius.circular(12);

/// White accent for the selected bottom-nav destination. A fixed
/// accent, not a surface role — it stays white in every palette.
const navAccent = Color(0xFFFFFFFF);

/// Near-black for content sitting on [navAccent] (selected icon
/// inside the white pill; also the selected label on light bars,
/// where white text would be unreadable).
const onNavAccent = Color(0xFF0A0A0A);

/// WhatsApp brand green for the inline WhatsApp toggle inside the
/// phone fields (active state); inactive uses onSurfaceVariant.
const whatsappGreen = Color(0xFF25D366);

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

/// Builds the app ThemeData from a color scheme. Stock M3 throughout,
/// plus a card theme that keeps cards clearly visible on true-black
/// OLED surfaces: a slightly lighter fill (surfaceContainerHigh) with
/// a hairline outlineVariant border instead of shadow elevation.
/// Screen headers (AppBar titles) use the bundled Spectral serif
/// (user-requested) — semibold, in the scheme's onSurface color.
ThemeData buildAppTheme(ColorScheme scheme) => ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        titleTextStyle: TextStyle(
          fontFamily: 'Spectral',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(surfaceCornerRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );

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

/// Semantic status colors for the StatusPill (owner-requested
/// reference designs for the appointments/orders lists) — the one
/// place semantic hues enter the OLED black & white palette, like
/// the WhatsApp green. Pills use them at low-alpha tints.
///
/// Order lifecycle: draft (amber) → placed (blue) → ready (orange) →
/// delivered (green); cancelled is red. Appointments reuse scheduled
/// (blue), completed (green) and cancelled (red).
const statusDraftColor = Color(0xFFE0A43C); // amber — draft orders
const statusActiveColor = Color(0xFF4ADE80); // green — delivered/completed
const statusCancelledColor = Color(0xFFF87171); // red — cancelled
const statusScheduledColor = Color(0xFF60A5FA); // blue — placed/scheduled
const statusReadyColor = Color(0xFFFB923C); // orange — ready orders

/// Amber fill for the StarRating stars (customer loyalty rating) —
/// the universal star convention, kept here like the WhatsApp green.
const ratingStarColor = Color(0xFFFFB300);

/// Dark-navy gradient for the HeroCard header (user-requested). Dark
/// mode uses deep navy tones so the white hero text stays readable on
/// OLED; light mode uses pale navy-blue tints under the black text.
const heroNavyDarkGradient = <Color>[
  Color(0xFF0A1128),
  Color(0xFF1C3A6E),
];
const heroNavyLightGradient = <Color>[
  Color(0xFFE4EAF7),
  Color(0xFFB4C6E7),
];

/// Button corner radius — 25% of the standard 40dp button height
/// (user-requested rule: every button follows the 25% corner rule).
const buttonCornerRadius = Radius.circular(10);

/// Icon-button corner radius — 25% of the 48dp touch target.
const iconButtonCornerRadius = Radius.circular(12);

/// FAB corner radius — 25% of the standard 56dp FAB.
const fabCornerRadius = Radius.circular(14);

/// Shared button shape — 25% rounded corners instead of the M3 stadium.
const buttonShape = WidgetStatePropertyAll<OutlinedBorder?>(
  RoundedRectangleBorder(
    borderRadius: BorderRadius.all(buttonCornerRadius),
  ),
);

/// Shared icon-button shape — 25% rounded square.
const iconButtonShape = WidgetStatePropertyAll<OutlinedBorder?>(
  RoundedRectangleBorder(
    borderRadius: BorderRadius.all(iconButtonCornerRadius),
  ),
);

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

/// Builds the app ThemeData from a color scheme. ALL text uses the
/// bundled Inter font (user-requested — Jost and Spectral came before;
/// the family string below is the single switch point). Cards use the
/// owner-requested borderless elevated design (near-black fill, no
/// hairline border, subtle shadow), and every button follows the 25%
/// rounded-corner rule.
ThemeData buildAppTheme(ColorScheme scheme) {
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Inter'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Inter'),
    cardTheme: CardThemeData(
      // Owner-requested card design: near-black fill (darker than the
      // old surfaceContainerHigh), NO hairline border, and a subtle
      // elevation instead. surfaceTintColor is transparent so the M3
      // dark-mode elevation overlay (white primary) cannot lighten
      // the fill back up — elevation reads as shadow only.
      color: scheme.surfaceContainerLow,
      elevation: 1,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(surfaceCornerRadius),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: const ButtonStyle(shape: buttonShape),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: const ButtonStyle(shape: buttonShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: const ButtonStyle(shape: buttonShape),
    ),
    textButtonTheme: TextButtonThemeData(
      style: const ButtonStyle(shape: buttonShape),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: const ButtonStyle(shape: iconButtonShape),
    ),
  );
}

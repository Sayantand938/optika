import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

export 'app_tokens.dart';

/// Text styles matching the Tailwind sizes used in the React design.
/// Colors and font sizes come from the generated design tokens
/// (app_tokens.dart, generated from web/src/index.css — do not hand-edit
/// those values here). Getters (not consts) so they follow the active
/// theme palette after a root rebuild.
abstract final class AppText {
  static TextStyle get h2 => TextStyle(
    fontSize: AppFontSizes.h2,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
  static TextStyle get h3 => TextStyle(
    fontSize: AppFontSizes.h3,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
  static TextStyle get body => TextStyle(
    fontSize: AppFontSizes.body,
    color: AppColors.neutral300,
  );
  static TextStyle get bodySmall => TextStyle(
    fontSize: AppFontSizes.label,
    color: AppColors.neutral500,
  );
  static TextStyle get label => TextStyle(
    fontSize: AppFontSizes.label,
    color: AppColors.neutral400,
  );
  static TextStyle get caption => TextStyle(
    fontSize: AppFontSizes.caption,
    color: AppColors.neutral600,
  );
  static TextStyle get detailLabel => TextStyle(
    fontSize: 13,
    color: AppColors.neutral400,
  );
  static TextStyle get detailValue => TextStyle(
    fontSize: AppFontSizes.body,
    color: AppColors.neutral100,
  );
}

/// Builds the ThemeData for the ACTIVE palette (AppColors.current).
/// Light-surface themes (Material stock) get Brightness.light so native
/// widgets (date pickers, selects) render light too; their primary
/// becomes the accent so M3 components pick up the theme's purple.
ThemeData buildAppTheme() {
  final p = AppColors.current;
  final light = p.isLight;
  final brightness = light ? Brightness.light : Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: light ? p.accentFrom : p.neutral100,
    onPrimary: light ? p.onAccent : p.neutral900,
    secondary: p.neutral400,
    onSecondary: p.neutral900,
    error: p.red400,
    onError: p.black,
    surface: p.navy900,
    onSurface: p.neutral100,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.navy950,
    dividerColor: p.neutral800,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.neutral100,
      selectionColor: p.neutral700,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.neutral800,
      contentTextStyle: TextStyle(color: p.neutral100),
    ),
  );
}

/// Shared surface recipes — ports of web/src/theme/surfaces.ts.
/// Colors come from the generated tokens (app_tokens.dart); do not
/// hand-edit token values. Getters (not consts) so they follow the
/// active theme palette. White-alpha overlays (bands, stripes, hover,
/// rings) flip to black-alpha on light-surface themes, mirroring the
/// web's --color-white inversion; shadows soften on light themes,
/// mirroring the web's material shadow damping.
abstract final class AppDecorations {
  /// White (dark themes) or black (light themes) at the given alpha —
  /// the Flutter port of the web's inverted --color-white overlays.
  static Color overlay(int alpha) =>
      AppColors.isLight ? Color((alpha << 24) | 0x000000) : Color((alpha << 24) | 0xFFFFFF);

  /// Card gradient (cardGradient): cards, tables, preview panels.
  static LinearGradient get cardGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.navy950, AppColors.navy900, AppColors.navy800],
  );

  /// Accent gradient (accentGradient): primary buttons, active nav pill.
  static LinearGradient get accentGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.accentFrom, AppColors.accentTo],
  );

  /// Card elevation (cardShadow) — black/50 dark, softened on light.
  static List<BoxShadow> get cardShadow => AppColors.isLight
      ? const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8))]
      : const [BoxShadow(color: Color(0x80000000), blurRadius: 16, offset: Offset(0, 8))];

  /// Tailwind shadow-md at black/40 — secondary buttons, avatars, the
  /// active nav pill (React `shadow-md shadow-black/40`).
  static List<BoxShadow> get shadowMd => AppColors.isLight
      ? const [BoxShadow(color: Color(0x10000000), blurRadius: 8, offset: Offset(0, 4))]
      : const [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4))];

  /// Tailwind shadow-md at black/50 — primary buttons (React
  /// `shadow-md shadow-black/50`).
  static List<BoxShadow> get shadowMdStrong => AppColors.isLight
      ? const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4))]
      : const [BoxShadow(color: Color(0x80000000), blurRadius: 8, offset: Offset(0, 4))];

  /// Sidebar elevation — black/45, blur 24, offset (8, 0).
  static List<BoxShadow> get sidebarShadow => AppColors.isLight
      ? const [BoxShadow(color: Color(0x12000000), blurRadius: 24, offset: Offset(8, 0))]
      : const [BoxShadow(color: Color(0x73000000), blurRadius: 24, offset: Offset(8, 0))];

  /// RingDecor stroke/fill — white at 5% (React strokeOpacity 0.05).
  static Color get ringColor => overlay(0x0D);

  /// RingDecor left-fade mask — transparent until 45%, then ramping to
  /// fully visible at the right edge where the rings originate.
  static LinearGradient get ringFadeGradient => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [overlay(0x00), overlay(0x00), overlay(0xFF)],
    stops: const [0.0, 0.45, 1.0],
  );

  /// Table header band — white at 7% over the card gradient.
  static Color get headerBand => overlay(0x12);

  /// Even-row stripe — white at 3%.
  static Color get rowStripe => overlay(0x08);

  /// Row hover / press feedback — white at 8%.
  static Color get rowHover => overlay(0x14);

  /// Mobile list cards are borderless + elevated like the desktop cards:
  /// they compose cardGradient + cardShadow (see the card list widgets).
  /// Press feedback paints over the gradient.
  static Color get mobileCardPressed => AppColors.navy800;

  /// Hairline border on cards, inputs, and the search bar.
  static Color get hairline => AppColors.neutral800;

  /// Strong pill background (chipStrongSurface).
  static Color get pillStrongBg => AppColors.navy700;

  /// Subtle pill background (chipSubtleSurface) — white at 10%.
  static Color get pillSubtleBg => overlay(0x1A);

  /// Input fill (inputFieldSurface).
  static Color get inputFill => AppColors.neutral900;

  /// Read-only input fill.
  static Color get inputFillReadOnly => AppColors.neutral800;

  /// Input focus ring — white at 50% (React focus:ring-white/50).
  static Color get focusRing => overlay(0x80);
}

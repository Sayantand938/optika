import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

export 'app_tokens.dart';

/// Text styles matching the Tailwind sizes used in the React design.
/// Colors and font sizes come from the generated design tokens
/// (app_tokens.dart, generated from the @theme block of
/// web/src/index.css — do not hand-edit those values here).
abstract final class AppText {
  static const h2 = TextStyle(
    fontSize: AppFontSizes.h2,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
  static const h3 = TextStyle(
    fontSize: AppFontSizes.h3,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
  static const body = TextStyle(
    fontSize: AppFontSizes.body,
    color: AppColors.neutral300,
  );
  static const bodySmall = TextStyle(
    fontSize: AppFontSizes.label,
    color: AppColors.neutral500,
  );
  static const label = TextStyle(
    fontSize: AppFontSizes.label,
    color: AppColors.neutral400,
  );
  static const caption = TextStyle(
    fontSize: AppFontSizes.caption,
    color: AppColors.neutral600,
  );
  static const detailLabel = TextStyle(
    fontSize: 13,
    color: AppColors.neutral400,
  );
  static const detailValue = TextStyle(
    fontSize: AppFontSizes.body,
    color: AppColors.neutral100,
  );
}

/// Dark navy theme — the React design is dark-only.
ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.neutral100,
    onPrimary: AppColors.neutral900,
    secondary: AppColors.neutral400,
    onSecondary: AppColors.neutral900,
    error: AppColors.red400,
    onError: AppColors.black,
    surface: AppColors.navy900,
    onSurface: AppColors.neutral100,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.navy950,
    dividerColor: AppColors.neutral800,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.neutral100,
      selectionColor: AppColors.neutral700,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.neutral800,
      contentTextStyle: TextStyle(color: AppColors.neutral100),
    ),
  );
}

/// Shared surface recipes — ports of web/src/theme/surfaces.ts.
/// Colors come from the generated tokens (app_tokens.dart); do not
/// hand-edit token values. Screens and widgets compose these instead of
/// repeating raw colors, so a theme change is a one-file edit.
abstract final class AppDecorations {
  /// Navy card gradient (navyCardGradient): cards, tables, preview panels.
  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.navy950, AppColors.navy900, AppColors.navy800],
  );

  /// Accent gradient (navyAccentGradient): primary buttons, active nav pill.
  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.navy800, AppColors.navy700],
  );

  /// Card elevation (cardShadow).
  static const cardShadow = [
    BoxShadow(color: Color(0x80000000), blurRadius: 16, offset: Offset(0, 8)),
  ];

  /// Tailwind shadow-md at black/40 — secondary buttons, avatars, the
  /// active nav pill (React `shadow-md shadow-black/40`).
  static const shadowMd = [
    BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4)),
  ];

  /// Tailwind shadow-md at black/50 — primary buttons (React
  /// `shadow-md shadow-black/50`).
  static const shadowMdStrong = [
    BoxShadow(color: Color(0x80000000), blurRadius: 8, offset: Offset(0, 4)),
  ];

  /// Sidebar elevation — black/45, blur 24, offset (8, 0).
  static const sidebarShadow = [
    BoxShadow(color: Color(0x73000000), blurRadius: 24, offset: Offset(8, 0)),
  ];

  /// RingDecor stroke/fill — white at 5% (React strokeOpacity 0.05).
  static const ringColor = Color(0x0DFFFFFF);

  /// RingDecor left-fade mask — transparent until 45%, then ramping to
  /// fully visible at the right edge where the rings originate.
  static const ringFadeGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0x00FFFFFF), Color(0x00FFFFFF), Color(0xFFFFFFFF)],
    stops: [0.0, 0.45, 1.0],
  );

  /// Table header band — white at 7% over the navy gradient.
  static const headerBand = Color(0x12FFFFFF);

  /// Even-row stripe — white at 3%.
  static const rowStripe = Color(0x08FFFFFF);

  /// Row hover / press feedback — white at 8%.
  static const rowHover = Color(0x14FFFFFF);

  /// Mobile list cards are borderless + elevated like the desktop cards:
  /// they compose cardGradient + cardShadow (see the card list widgets).
  /// Press feedback paints over the gradient.
  static const mobileCardPressed = AppColors.navy800;

  /// Hairline border on cards, inputs, and the search bar (navy-800 /
  /// neutral-800 depending on surface — both are near-identical darks).
  static const hairline = AppColors.neutral800;

  /// Strong pill background (chipStrongSurface).
  static const pillStrongBg = AppColors.navy700;

  /// Subtle pill background (chipSubtleSurface) — white at 10%.
  static const pillSubtleBg = Color(0x1AFFFFFF);

  /// Input fill (inputFieldSurface).
  static const inputFill = AppColors.neutral900;

  /// Read-only input fill.
  static const inputFillReadOnly = AppColors.neutral800;

  /// Input focus ring — white at 50% (React focus:ring-white/50).
  static const focusRing = Color(0x80FFFFFF);
}

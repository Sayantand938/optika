import 'package:material_ui/material_ui.dart';

/// Brand seed for the M3 color scheme — Optika navy (navy-700 from the
/// design tokens). The ONLY hardcoded color in the project; every
/// widget reads colors from [ColorScheme] roles via Theme.of(context).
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

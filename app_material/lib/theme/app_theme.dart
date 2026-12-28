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

/// Corner radius for search bars and FABs — matches the stock M3 Card
/// shape (shape-medium, 12dp) so all surfaces read as one family.
const surfaceCornerRadius = Radius.circular(12);

/// Builds the app ThemeData from a color scheme. Component theme data
/// stays stock M3 — only role-based tuning (no hardcoded colors):
/// a slimmer, tonal bottom navigation bar with a strong selected
/// indicator and emphasized selected label.
ThemeData buildAppTheme(ColorScheme scheme) => ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 2,
        shadowColor: scheme.shadow.withValues(alpha: 0.08),
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );

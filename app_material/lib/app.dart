import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/palette_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

/// Root composition — stock M3 theming only. The palette provider
/// cycles three palettes: dynamic color (wallpaper on Android 12+,
/// brand-seed fallback elsewhere), monochrome black-and-white, and
/// true OLED black & white. Light and dark both follow the system.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: _OptikaRoot());
  }
}

class _OptikaRoot extends ConsumerWidget {
  const _OptikaRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(paletteProvider);
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final light = switch (palette) {
          AppPalette.system => lightDynamic ?? fallbackLightScheme(),
          AppPalette.monochrome => monochromeLightScheme(),
          AppPalette.oled => oledLightScheme(),
        };
        final dark = switch (palette) {
          AppPalette.system => darkDynamic ?? fallbackDarkScheme(),
          AppPalette.monochrome => monochromeDarkScheme(),
          AppPalette.oled => oledDarkScheme(),
        };
        return MaterialApp(
          title: 'Optika',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(light),
          darkTheme: buildAppTheme(dark),
          home: const AppShell(),
        );
      },
    );
  }
}

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/palette_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

/// Root composition — stock M3 theming only. The palette provider
/// chooses between dynamic color (wallpaper on Android 12+, brand-seed
/// fallback elsewhere) and the monochrome black-and-white scheme.
/// Light and dark both follow the system.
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
    final monochrome = palette == AppPalette.monochrome;
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final light = monochrome
            ? monochromeLightScheme()
            : (lightDynamic ?? fallbackLightScheme());
        final dark = monochrome
            ? monochromeDarkScheme()
            : (darkDynamic ?? fallbackDarkScheme());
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

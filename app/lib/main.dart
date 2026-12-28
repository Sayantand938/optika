import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'debug/marionette_config.dart' as debug_config;
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized(debug_config.buildMarionetteConfig());
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  // Restore the persisted theme before the first frame so the app never
  // flashes the default navy (mirrors the web's pre-paint script).
  final initialTheme = await loadStoredTheme();
  runApp(MyApp(initialTheme: initialTheme));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initialTheme = 'navy'});

  /// Theme id restored from persistence in main() before runApp.
  final String initialTheme;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        themeProvider.overrideWith(() => ThemeNotifier(initialTheme)),
      ],
      child: const _ThemedApp(),
    );
  }
}

/// Watches the theme provider and applies the active palette before
/// building the MaterialApp, so a theme change rebuilds the whole app
/// under the new colors (AppColors getters read the active palette).
class _ThemedApp extends ConsumerWidget {
  const _ThemedApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeId = ref.watch(themeProvider);
    AppColors.current = appThemePresets[themeId] ?? AppThemePresets.navy;
    return MaterialApp(
      title: 'Optika',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AppShell(),
    );
  }
}

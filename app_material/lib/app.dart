import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

/// Root composition — the OLED black & white palette only (user
/// decision: the system/dynamic and monochrome palettes were
/// removed). Dark = true #000000 surfaces with white content;
/// light = the pure-white inverse. Both follow the system brightness.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Optika',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(oledLightScheme()),
        darkTheme: buildAppTheme(oledDarkScheme()),
        home: const AppShell(),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

/// Persistence key — mirrors the web's localStorage key 'optika-theme'
/// (web/src/stores/useThemeStore.ts).
const themeStorageKey = 'optika-theme';

/// One selectable theme — mirrors THEME_OPTIONS in
/// web/src/stores/useThemeStore.ts. Ids are keys of [appThemePresets].
class ThemeOption {
  final String id;
  final String name;
  final String description;

  const ThemeOption(this.id, this.name, this.description);
}

const themeOptions = [
  ThemeOption(
    'navy',
    'Navy',
    'Deep navy surfaces on OLED black — the original Optika look.',
  ),
  ThemeOption(
    'monochrome',
    'Monochrome',
    'Pure black, white, and gray. Zero hue, maximum focus.',
  ),
  ThemeOption(
    'material',
    'Material Stock',
    'Default Material 3 light — purple primary on clean surfaces.',
  ),
  ThemeOption(
    'cosmic',
    'Cosmic',
    'Deep-space indigo with a violet-to-magenta accent.',
  ),
];

/// Reads the persisted theme id, best-effort: returns 'navy' when
/// nothing valid is stored or persistence is unavailable. Awaited in
/// main() BEFORE runApp so the first frame already uses the stored
/// theme — no flash of the default navy (mirrors the web's pre-paint
/// script in index.html). This is the canonical SharedPreferences
/// startup pattern; restoring from inside the first build raced plugin
/// registration on web and silently kept the default.
Future<String> loadStoredTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(themeStorageKey);
    if (stored != null && appThemePresets.containsKey(stored)) return stored;
  } catch (_) {
    // Persistence unavailable — fall through to the default.
  }
  return 'navy';
}

/// The active theme id — a key of [appThemePresets] ('navy' default).
/// The initial value comes from [loadStoredTheme] via main() (provider
/// override); [AppColors.current] is applied by the root widget that
/// watches this provider, so a state change rebuilds the whole app
/// under the new palette. Persistence is best-effort: when
/// SharedPreferences is unavailable the theme still applies in-session.
class ThemeNotifier extends Notifier<String> {
  ThemeNotifier([this._initial = 'navy']);

  final String _initial;

  @override
  String build() => _initial;

  Future<void> setTheme(String id) async {
    if (!appThemePresets.containsKey(id)) return;
    state = id;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(themeStorageKey, id);
    } catch (_) {
      // Persistence unavailable — the theme still applies in-session.
    }
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, String>(
  ThemeNotifier.new,
);

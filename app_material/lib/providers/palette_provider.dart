import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Color palette choice. [AppPalette.system] follows dynamic color
/// (wallpaper-derived on Android 12+, brand-seed fallback elsewhere);
/// [AppPalette.monochrome] is the neutral black-and-white scheme.
enum AppPalette { system, monochrome }

/// Persisted palette selection (shared_preferences, best-effort —
/// falls back to [AppPalette.system] when the plugin is unavailable,
/// e.g. tests without mock initial values).
class PaletteNotifier extends Notifier<AppPalette> {
  static const _key = 'app_palette';

  @override
  AppPalette build() {
    _restore();
    return AppPalette.system;
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_key) == AppPalette.monochrome.name) {
        state = AppPalette.monochrome;
      }
    } catch (_) {
      // Plugin unavailable — keep the default.
    }
  }

  Future<void> select(AppPalette palette) async {
    state = palette;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, palette.name);
    } catch (_) {
      // Best-effort persistence only.
    }
  }
}

final paletteProvider =
    NotifierProvider<PaletteNotifier, AppPalette>(PaletteNotifier.new);

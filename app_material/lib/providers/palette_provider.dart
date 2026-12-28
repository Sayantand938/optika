import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Color palette choice. [AppPalette.system] follows dynamic color
/// (wallpaper-derived on Android 12+, brand-seed fallback elsewhere);
/// [AppPalette.monochrome] is the neutral black-and-white scheme;
/// [AppPalette.oled] is true OLED black (#000000 surfaces) and white.
enum AppPalette { system, monochrome, oled }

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
      final stored = prefs.getString(_key);
      if (stored != null) {
        for (final p in AppPalette.values) {
          if (p.name == stored) state = p;
        }
      }
    } catch (_) {
      // Plugin unavailable — keep the default.
    }
  }

  /// Cycles system -> monochrome -> oled -> system.
  Future<void> cycle() => select(
        AppPalette.values[(state.index + 1) % AppPalette.values.length],
      );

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

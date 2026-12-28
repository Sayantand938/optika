// Generates app/lib/theme/app_tokens.dart from app/tool/design_tokens.css:
// the @theme base block (the 'navy' default) plus every
// [data-theme='...'] override block, merged over the base. Pure Dart
// (dart:io only). Run from anywhere:
//   dart run tool/generate_app_tokens.dart   (from the app/ directory)
import 'dart:io';

void main() {
  // Resolve paths from this script's own location, independent of the
  // current working directory:
  //   <root>/app/tool/generate_app_tokens.dart
  //   script file -> tool/ (1) -> app/ (2) -> <root> (3)
  final scriptFile = File(Platform.script.toFilePath());
  final root = scriptFile.parent.parent.parent;
  final cssFile = File('${scriptFile.parent.path}/design_tokens.css');
  final outFile = File('${root.path}/app/lib/theme/app_tokens.dart');

  if (!cssFile.existsSync()) {
    stderr.writeln('Error: design token file not found: ${cssFile.path}');
    exit(1);
  }
  final css = cssFile.readAsStringSync();

  // --- Base palette: the @theme { ... } block -------------------------
  final themeMatch = RegExp(
    r'@theme\s*\{([^}]*)\}',
    dotAll: true,
  ).firstMatch(css);
  if (themeMatch == null) {
    stderr.writeln('Error: no @theme { ... } block found in ${cssFile.path}');
    exit(1);
  }
  final base = _parseDeclarations(themeMatch.group(1)!);
  if (base.colors.isEmpty) {
    stderr.writeln('Error: no --color-* tokens found in the @theme block');
    exit(1);
  }

  // Base color-scheme (native widget brightness): the plain
  // :root { color-scheme: ...; } rule. Defaults to dark.
  var baseIsLight = false;
  final rootMatch = RegExp(
    r':root\s*\{([^}]*)\}',
    dotAll: true,
  ).firstMatch(css);
  if (rootMatch != null) {
    baseIsLight = RegExp(
      r'color-scheme\s*:\s*light',
    ).hasMatch(rootMatch.group(1)!);
  }

  // --- Theme overrides: [data-theme='...'] { ... } blocks -------------
  // The regex requires { right after the attribute (optional whitespace)
  // so helper rules like [data-theme='material'] * { ... } are skipped.
  final blockRegex = RegExp(
    r"\[data-theme='([a-z]+)'\]\s*\{([^}]*)\}",
    dotAll: true,
  );
  final themes = <String, _Theme>{}; // id -> merged palette, in file order
  for (final m in blockRegex.allMatches(css)) {
    final id = m.group(1)!;
    final decls = _parseDeclarations(m.group(2)!);
    for (final key in decls.colors.keys) {
      if (!base.colors.containsKey(key)) {
        stderr.writeln(
          "Error: [data-theme='$id'] declares --color-$key, "
          'which does not exist in the @theme base (typo?)',
        );
        exit(1);
      }
    }
    final isLight = decls.isLight ?? baseIsLight;
    themes[id] = _Theme(
      colors: {...base.colors, ...decls.colors},
      isLight: isLight,
      declared: decls.colors,
    );
  }
  if (!themes.containsKey('navy')) {
    stderr.writeln(
      "Error: no [data-theme='navy'] block found — it must mirror the "
      '@theme base so nested preview swatches render true navy.',
    );
    exit(1);
  }

  // Drift check: the navy block must match the @theme base exactly.
  final navy = themes['navy']!;
  for (final key in base.colors.keys) {
    if (!navy.declared.containsKey(key)) {
      stderr.writeln(
        "Error: [data-theme='navy'] is missing --color-$key "
        '(nested navy swatches would inherit the wrong color).',
      );
      exit(1);
    }
    if (navy.declared[key] != base.colors[key]) {
      stderr.writeln(
        "Error: [data-theme='navy'] --color-$key is "
        '${navy.declared[key]} but the @theme base is ${base.colors[key]} '
        '(the two must stay in sync).',
      );
      exit(1);
    }
  }

  final colorKeys = base.colors.keys.toList()..sort();
  final sizeKeys = base.fontSizes.keys.toList()..sort();
  final themeIds = themes.keys.toList();

  // --- Emit Dart -------------------------------------------------------
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT EDIT.')
    ..writeln('// ignore_for_file: unnecessary_getters_setters')
    ..writeln(
      '// Source: app/tool/design_tokens.css '
      '(@theme base + [data-theme=...] blocks).',
    )
    ..writeln(
      '// Regenerate with: dart run tool/generate_app_tokens.dart  '
      '(from the app/ directory)',
    )
    ..writeln()
    ..writeln("import 'package:material_ui/material_ui.dart';")
    ..writeln()
    ..writeln('/// A complete color palette for one theme. Const instances')
    ..writeln('/// live in [AppThemePresets]; the active palette is held by')
    ..writeln('/// [AppColors].')
    ..writeln('class AppPalette {')
    ..writeln('  const AppPalette({')
    ..writeln('    required this.isLight,');
  for (final k in colorKeys) {
    buffer.writeln('    required this.$k,');
  }
  buffer
    ..writeln('  });')
    ..writeln()
    ..writeln('  /// True for light-surface themes (Material stock) — drives')
    ..writeln('  /// shadow/overlay recipes and the native widget brightness.')
    ..writeln('  final bool isLight;');
  for (final k in colorKeys) {
    buffer.writeln('  final Color $k;');
  }
  buffer
    ..writeln('}')
    ..writeln()
    ..writeln('/// The selectable themes, generated from the token file.')
    ..writeln('/// Map keys match the data-theme ids in the token file.')
    ..writeln('abstract final class AppThemePresets {');
  for (final id in themeIds) {
    final t = themes[id]!;
    buffer
      ..writeln('  static const $id = AppPalette(')
      ..writeln('    isLight: ${t.isLight},');
    for (final k in colorKeys) {
      buffer.writeln('    $k: Color(0xFF${t.colors[k]}),');
    }
    buffer.writeln('  );');
  }
  buffer
    ..writeln('}')
    ..writeln()
    ..writeln('const appThemePresets = <String, AppPalette>{');
  for (final id in themeIds) {
    buffer.writeln("  '$id': AppThemePresets.$id,");
  }
  buffer
    ..writeln('};')
    ..writeln()
    ..writeln('/// Widget-facing color access. Getters delegate to the ACTIVE')
    ..writeln('/// palette so call sites read like constants but follow the')
    ..writeln('/// selected theme after a root rebuild. Switch with')
    ..writeln('/// `AppColors.current = AppThemePresets.<id>`.')
    ..writeln('abstract final class AppColors {')
    ..writeln('  static AppPalette _current = AppThemePresets.navy;')
    ..writeln()
    ..writeln('  static AppPalette get current => _current;')
    ..writeln()
    ..writeln('  static set current(AppPalette palette) {')
    ..writeln('    _current = palette;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static bool get isLight => _current.isLight;');
  for (final k in colorKeys) {
    buffer.writeln('  static Color get $k => _current.$k;');
  }
  buffer
    ..writeln('}')
    ..writeln()
    ..writeln('abstract final class AppFontSizes {');
  for (final k in sizeKeys) {
    buffer.writeln('  static const $k = ${base.fontSizes[k]};');
  }
  buffer.writeln('}');

  outFile.parent.createSync(recursive: true);
  outFile.writeAsStringSync(buffer.toString());
  stdout.writeln(
    'Wrote app/lib/theme/app_tokens.dart '
    '(${colorKeys.length} colors x ${themeIds.length} themes '
    '[${themeIds.join(', ')}], ${sizeKeys.length} font sizes)',
  );
}

/// Parsed declarations of one CSS block.
class _Theme {
  _Theme({required this.colors, required this.isLight, required this.declared});

  /// Merged palette (base + overrides), Dart field name -> hex uppercase.
  final Map<String, String> colors;

  /// Native widget brightness for this theme.
  final bool isLight;

  /// Only the colors this block declares (for the navy drift check).
  final Map<String, String> declared;
}

class _Declarations {
  _Declarations({required this.colors, required this.fontSizes, this.isLight});

  final Map<String, String> colors;
  final Map<String, String> fontSizes;
  final bool? isLight;
}

/// Parses the declarations of one CSS block: --color-* (6-digit hex),
/// --text-* (a number followed by px), and color-scheme. Comments are
/// stripped before parsing.
_Declarations _parseDeclarations(String rawBody) {
  final body = rawBody.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');
  final colors = <String, String>{};
  final fontSizes = <String, String>{};
  bool? isLight;

  final declRegex = RegExp(r'--([a-zA-Z0-9-]+)\s*:\s*([^;]+);');
  for (final m in declRegex.allMatches(body)) {
    final name = m.group(1)!;
    final value = m.group(2)!.trim();
    if (name.startsWith('color-')) {
      final hex = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(value);
      if (hex == null) {
        stderr.writeln(
          'Error: --$name has unexpected value "$value" '
          '(expected 6-digit hex color like #171717)',
        );
        exit(1);
      }
      colors[camelCase(name.substring('color-'.length))] = hex
          .group(1)!
          .toUpperCase();
    } else if (name.startsWith('text-')) {
      final px = RegExp(r'^(\d+(?:\.\d+)?)px$').firstMatch(value);
      if (px == null) {
        stderr.writeln(
          'Error: --$name has unexpected value "$value" '
          '(expected <number>px like 12px or 1.5px)',
        );
        exit(1);
      }
      var num = px.group(1)!;
      if (!num.contains('.')) num = '$num.0';
      fontSizes[camelCase(name.substring('text-'.length))] = num;
    }
    // All other properties (e.g. --font-sans) are ignored.
  }
  if (RegExp(r'color-scheme\s*:\s*light').hasMatch(body)) isLight = true;
  if (RegExp(r'color-scheme\s*:\s*dark').hasMatch(body)) isLight = false;
  return _Declarations(colors: colors, fontSizes: fontSizes, isLight: isLight);
}

/// Converts a kebab-case token name to a Dart camelCase field name:
/// `neutral-900` -> `neutral900`, `red-400` -> `red400`, `caption` -> `caption`.
String camelCase(String name) {
  final parts = name.split('-');
  final result = StringBuffer(parts.first);
  for (final part in parts.skip(1)) {
    if (part.isEmpty) continue;
    result
      ..write(part[0].toUpperCase())
      ..write(part.substring(1));
  }
  return result.toString();
}

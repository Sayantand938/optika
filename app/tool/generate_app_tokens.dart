// Generates app/lib/theme/app_tokens.dart from the @theme block of
// web/src/index.css. Pure Dart (dart:io only). Run from anywhere:
//   dart run tool/generate_app_tokens.dart   (from the app/ directory)
import 'dart:io';

void main() {
  // Resolve the repo root from this script's own location, independent of
  // the current working directory:
  //   <root>/app/tool/generate_app_tokens.dart
  //   script file -> tool/ (1) -> app/ (2) -> <root> (3)
  final scriptFile = File(Platform.script.toFilePath());
  final root = scriptFile.parent.parent.parent;
  final cssFile = File('${root.path}/web/src/index.css');
  final outFile = File('${root.path}/app/lib/theme/app_tokens.dart');

  if (!cssFile.existsSync()) {
    stderr.writeln('Error: design token file not found: ${cssFile.path}');
    exit(1);
  }
  final css = cssFile.readAsStringSync();

  // Extract only the @theme { ... } block; ignore everything else in the CSS.
  final themeMatch = RegExp(
    r'@theme\s*\{([^}]*)\}',
    dotAll: true,
  ).firstMatch(css);
  if (themeMatch == null) {
    stderr.writeln('Error: no @theme { ... } block found in ${cssFile.path}');
    exit(1);
  }
  // Strip /* ... */ comments (possibly multi-line) before parsing.
  final body = themeMatch
      .group(1)!
      .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');

  final colors = <String, String>{}; // Dart field name -> hex (uppercase)
  final fontSizes = <String, String>{}; // Dart field name -> number literal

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

  final colorKeys = colors.keys.toList()..sort();
  final sizeKeys = fontSizes.keys.toList()..sort();

  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT EDIT.')
    ..writeln('// Source: web/src/index.css (@theme block).')
    ..writeln(
      '// Regenerate with: dart run tool/generate_app_tokens.dart  '
      '(from the app/ directory)',
    )
    ..writeln()
    ..writeln("import 'package:material_ui/material_ui.dart';")
    ..writeln()
    ..writeln('abstract final class AppColors {');
  for (final k in colorKeys) {
    buffer.writeln('  static const $k = Color(0xFF${colors[k]});');
  }
  buffer
    ..writeln('}')
    ..writeln()
    ..writeln('abstract final class AppFontSizes {');
  for (final k in sizeKeys) {
    buffer.writeln('  static const $k = ${fontSizes[k]};');
  }
  buffer.writeln('}');

  outFile.parent.createSync(recursive: true);
  outFile.writeAsStringSync(buffer.toString());
  stdout.writeln(
    'Wrote app/lib/theme/app_tokens.dart '
    '(${colorKeys.length} colors, ${sizeKeys.length} font sizes)',
  );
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

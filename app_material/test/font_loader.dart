import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;

/// flutter test's shell does not load pubspec asset fonts, so text
/// measures with the 1em-per-glyph Ahem fallback and long labels
/// overflow width-constrained widgets (popup menus, dialogs). Load
/// the real Inter face once per test file so text metrics match the
/// running app. Run from the package root (flutter test's cwd).
Future<void> loadInterFont() async {
  final bytes = await File('assets/fonts/Inter-Regular.ttf').readAsBytes();
  final loader = FontLoader('Inter')
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

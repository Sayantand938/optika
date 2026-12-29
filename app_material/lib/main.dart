import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'debug/marionette_config.dart' as debug_config;

void main() {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized(debug_config.buildMarionetteConfig());
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  runApp(const MyApp());
}

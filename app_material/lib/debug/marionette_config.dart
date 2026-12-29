import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:marionette_material/marionette_material.dart';

/// Marionette (MCP) bridge config for driving the real app on a
/// device — debug builds only (wired in main.dart under kDebugMode).
/// material_ui widget types need the material integration package.
MarionetteConfiguration buildMarionetteConfig() {
  return const MarionetteConfiguration(
    enableSessionReports: true,
  ).withMaterialUi();
}

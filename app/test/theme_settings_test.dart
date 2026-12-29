import 'package:app/main.dart';
import 'package:app/providers/theme_provider.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/sidebar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme picker tests: settings page rendering, palette switching,
/// and SharedPreferences persistence/restore. AppColors.current is a
/// global — every test resets it so tests stay independent.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.current = AppThemePresets.navy;
  });

  tearDown(() {
    AppColors.current = AppThemePresets.navy;
  });

  /// Opens the Settings page through the mobile More sheet.
  Future<void> openSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More destinations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings page lists all four themes', (tester) async {
    await openSettings(tester);
    expect(find.text('APPEARANCE'), findsOneWidget);
    for (final name in ['Navy', 'Monochrome', 'Material Stock', 'Cosmic']) {
      expect(find.text(name), findsOneWidget);
    }
    // Navy is the default: its card carries the check badge.
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('tapping a theme card applies its palette and persists', (
    tester,
  ) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Material Stock'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Material Stock'));
    await tester.pumpAndSettle();

    expect(AppColors.current, AppThemePresets.material);
    expect(find.byIcon(Icons.check), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(themeStorageKey), 'material');
  });

  testWidgets('theme switch repaints the desktop sidebar without navigation', (
    tester,
  ) async {
    // Default 800x600 test surface is expanded → the Sidebar is visible.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    Color sidebarColor() {
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(Sidebar),
              matching: find.byType(Container),
            )
            .first,
      );
      return (container.decoration! as BoxDecoration).color!;
    }

    final before = sidebarColor();
    expect(before, AppColors.navy950); // rail matches the active palette

    // Switch to Material Stock through the Settings UI (desktop rail).
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Material Stock'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Material Stock'));
    await tester.pumpAndSettle();

    expect(AppColors.current, AppThemePresets.material);
    // The rail must repaint immediately — no menu switch in between.
    // (Regression: AppShell did not watch themeProvider, so the rail
    // kept the old palette until the next navigation.)
    expect(sidebarColor(), isNot(before));
    expect(sidebarColor(), AppColors.navy950);
  });

  testWidgets('switching back to navy restores the default palette', (
    tester,
  ) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Cosmic'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cosmic'));
    await tester.pumpAndSettle();
    expect(AppColors.current, AppThemePresets.cosmic);

    await tester.scrollUntilVisible(find.text('Navy'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Navy'));
    await tester.pumpAndSettle();
    expect(AppColors.current, AppThemePresets.navy);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(themeStorageKey), 'navy');
  });

  testWidgets('persisted theme is restored on launch', (tester) async {
    SharedPreferences.setMockInitialValues({themeStorageKey: 'cosmic'});
    final initial = await loadStoredTheme();
    expect(initial, 'cosmic');
    await tester.pumpWidget(MyApp(initialTheme: initial));
    await tester.pumpAndSettle();
    expect(AppColors.current, AppThemePresets.cosmic);
  });

  testWidgets('invalid stored theme falls back to navy', (tester) async {
    SharedPreferences.setMockInitialValues({themeStorageKey: 'neon'});
    expect(await loadStoredTheme(), 'navy');
  });

  testWidgets('default theme is navy when nothing is stored', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(AppColors.current, AppThemePresets.navy);
  });
}

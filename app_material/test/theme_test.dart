import 'package:app_material/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Theme tests — monochrome palette toggle (AppBar action) and the
/// tuned bottom NavigationBar theme data.
void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  testWidgets('monochrome toggle switches the color scheme to black',
      (tester) async {
    await pump(tester);

    MaterialApp app() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().theme!.colorScheme.primary, isNot(const Color(0xFF000000)));

    await tester.tap(find.byTooltip('Use monochrome palette'));
    await tester.pumpAndSettle();

    expect(
      app().theme!.colorScheme.primary,
      const Color(0xFF000000),
    );
    expect(
      app().darkTheme!.colorScheme.primary,
      const Color(0xFFFFFFFF),
    );

    // Toggle back.
    await tester.tap(find.byTooltip('Use system palette'));
    await tester.pumpAndSettle();
    expect(app().theme!.colorScheme.primary, isNot(const Color(0xFF000000)));
  });

  testWidgets('bottom navigation bar uses the tuned theme data',
      (tester) async {
    await pump(tester);

    final element = tester.element(find.byType(NavigationBar));
    final theme = Theme.of(element);
    expect(theme.navigationBarTheme.height, 72);
    expect(
      theme.navigationBarTheme.backgroundColor,
      theme.colorScheme.surfaceContainer,
    );
    expect(
      theme.navigationBarTheme.indicatorColor,
      theme.colorScheme.primaryContainer,
    );
    expect(
      theme.navigationBarTheme.labelBehavior,
      NavigationDestinationLabelBehavior.alwaysShow,
    );
  });
}

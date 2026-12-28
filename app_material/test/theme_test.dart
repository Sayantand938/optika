import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Theme tests — monochrome palette toggle (AppBar action) and the
/// custom premium bottom navigation at compact width.
void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  testWidgets('palette button cycles system -> monochrome -> oled',
      (tester) async {
    await pump(tester);

    MaterialApp app() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().theme!.colorScheme.primary, isNot(const Color(0xFF000000)));

    // system -> monochrome: black primary (light), white (dark).
    await tester.tap(find.byTooltip('Change color palette'));
    await tester.pumpAndSettle();
    expect(app().theme!.colorScheme.primary, const Color(0xFF000000));
    expect(
      app().darkTheme!.colorScheme.primary,
      const Color(0xFFFFFFFF),
    );

    // monochrome -> oled: pure black dark surface, pure white light.
    await tester.tap(find.byTooltip('Change color palette'));
    await tester.pumpAndSettle();
    expect(
      app().darkTheme!.colorScheme.surface,
      const Color(0xFF000000),
    );
    expect(
      app().theme!.colorScheme.surface,
      const Color(0xFFFFFFFF),
    );

    // oled -> system: back to the seeded scheme.
    await tester.tap(find.byTooltip('Change color palette'));
    await tester.pumpAndSettle();
    expect(app().theme!.colorScheme.primary, isNot(const Color(0xFF000000)));
    expect(
      app().darkTheme!.colorScheme.surface,
      isNot(const Color(0xFF000000)),
    );
  });

  testWidgets('compact width uses the premium floating bottom nav',
      (tester) async {
    await pump(tester);

    expect(find.byType(PremiumBottomNav), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // The sliding selection pill uses the white accent.
    final pill = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = pill.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFFFFFFF));
    // Rounded square: 25% of the 32dp pill = 8dp corners.
    expect(decoration.borderRadius, BorderRadius.circular(8));

    // Destinations are tappable through the custom bar.
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Customers'),
      ),
    );
    await tester.pumpAndSettle();
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect((appBar.title! as Text).data, 'Customers');
  });
}

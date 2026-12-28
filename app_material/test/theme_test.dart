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

  testWidgets('compact width uses the premium floating bottom nav',
      (tester) async {
    await pump(tester);

    expect(find.byType(PremiumBottomNav), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // The sliding selection pill uses the neon green accent.
    final pill = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = pill.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFF39FF14));
    // Rounded square: 25% of the 40dp pill = 10dp corners.
    expect(decoration.borderRadius, BorderRadius.circular(10));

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

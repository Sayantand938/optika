import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Theme tests — the OLED black & white palette (the only palette,
/// per user decision) and the custom premium bottom navigation.
void main() {
  setUpAll(loadInterFont);
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  testWidgets('app uses the OLED black & white palette', (tester) async {
    await pump(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    // Dark: true black surface. Light: pure white inverse.
    expect(app.darkTheme!.colorScheme.surface, const Color(0xFF000000));
    expect(app.theme!.colorScheme.surface, const Color(0xFFFFFFFF));

    // Cards: owner-requested borderless elevated design — near-black
    // fill, no hairline border, subtle shadow elevation (transparent
    // surface tint so the dark-mode overlay cannot lighten the fill).
    final dark = app.darkTheme!;
    expect(dark.cardTheme.color, dark.colorScheme.surfaceContainerLow);
    expect(dark.cardTheme.elevation, 1);
    expect(dark.cardTheme.surfaceTintColor, Colors.transparent);
    final shape = dark.cardTheme.shape! as RoundedRectangleBorder;
    expect(shape.side, BorderSide.none);
  });

  testWidgets('all text uses the Inter font', (tester) async {
    await pump(tester);

    // AppBar header inherits Inter through the text theme.
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Dashboard'),
    );
    final style = DefaultTextStyle.of(tester.element(title)).style;
    expect(style.fontFamily, 'Inter');

    // The theme's text styles carry the family too.
    final theme = Theme.of(tester.element(find.byType(AppBar)));
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(theme.textTheme.titleLarge?.fontFamily, 'Inter');
  });

  testWidgets('cards render with the near-black fill on OLED dark',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
      tester.platformDispatcher.clearPlatformBrightnessTestValue,
    );
    await pump(tester);

    // Open the customers list and inspect a rendered Card's Material.
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Customers'),
      ),
    );
    await tester.pumpAndSettle();

    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(Card).first,
            matching: find.byType(Material),
          )
          .first,
    );
    // surfaceContainerLow in the OLED dark scheme.
    expect(material.color, const Color(0xFF0A0A0A));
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

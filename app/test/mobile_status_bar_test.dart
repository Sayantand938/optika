import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';

void main() {
  testWidgets('Drawer logo respects the status bar inset', (
    WidgetTester tester,
  ) async {
    // Phone-sized viewport with a simulated 48px status bar (notched phone).
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // The burger icon lives in the AppBar, which insets itself below the
    // status bar automatically.
    final burgerTop = tester.getTopLeft(
      find.byTooltip('Open navigation menu'),
    ).dy;
    expect(burgerTop, greaterThanOrEqualTo(48));

    // The Optika logo sits at the top of the Sidebar inside the Drawer.
    // Drawer does not inset its child, so without a fix the logo renders
    // underneath the status bar.
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Optika'), findsOneWidget);
    final logoTop = tester.getTopLeft(find.text('Optika')).dy;
    expect(
      logoTop,
      greaterThanOrEqualTo(48),
      reason: 'Drawer logo overlaps the status bar (top=$logoTop)',
    );
  });
}

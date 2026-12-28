import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';

void main() {
  testWidgets('Mobile content and bottom nav respect the system insets', (
    WidgetTester tester,
  ) async {
    // Phone-sized viewport with a simulated 48px status bar and 34px
    // bottom inset (notched phone).
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // No top app bar on small screens (the page heading + the bottom
    // nav's active tab already name the page).
    expect(find.byType(AppBar), findsNothing);

    // The body sits inside a SafeArea, so page content clears the 48px
    // status bar inset.
    final contentTop = tester.getTopLeft(find.text('Coming Soon')).dy;
    expect(
      contentTop,
      greaterThanOrEqualTo(48),
      reason: 'Content overlaps the status bar (top=$contentTop)',
    );

    // The bottom nav wraps itself in a SafeArea, so its items sit above
    // the 34px bottom inset.
    final navBottom = tester.getBottomLeft(
      find.byTooltip('Go to Dashboard'),
    ).dy;
    expect(
      navBottom,
      lessThanOrEqualTo(800 - 34),
      reason: 'Bottom nav overlaps the bottom inset (bottom=$navBottom)',
    );
  });
}

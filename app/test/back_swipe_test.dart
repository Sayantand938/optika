import 'package:app/main.dart';
import 'package:app/widgets/back_swipe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Swipe-left-to-go-back (mobile) — ports the React BackSwipe behavior:
/// screens with a back action (previews, forms) go back on a leftward
/// swipe; right swipes are ignored.
void main() {
  Future<void> openCustomerPreview(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Go to Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();
    expect(find.text('Phone 1'), findsOneWidget); // preview detail row
  }

  testWidgets('Swipe left on a preview goes back to the list', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await openCustomerPreview(tester);

    await tester.drag(find.byType(BackSwipe), const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 customers'), findsOneWidget);
    expect(find.text('Phone 1'), findsNothing);
  });

  testWidgets('Swipe right on a preview does not go back', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await openCustomerPreview(tester);

    await tester.drag(find.byType(BackSwipe), const Offset(200, 0));
    await tester.pumpAndSettle();

    expect(find.text('Phone 1'), findsOneWidget); // still on the preview
  });

  testWidgets('Swipe left on a form cancels it like the Cancel button', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Go to Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add customer'));
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);

    // Swipe from the title area — starting inside a text field lets the
    // field claim the drag for text selection (intended).
    final titleCenter = tester.getCenter(find.text('Add Customer'));
    await tester.dragFrom(titleCenter, const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(find.text('Add Customer'), findsNothing);
    expect(find.text('6 of 6 customers'), findsOneWidget);
  });
}

import 'package:app_material/app.dart';
import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:app_material/widgets/rounded_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Leg 2 tests — customers + consultants list screens. The default
/// providers fall back to the in-memory repositories seeded with the
/// mock data (no Supabase config under flutter test).
void main() {
  setUpAll(loadInterFont);
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> openDestination(WidgetTester tester, String label) async {
    final inBottomBar = find.descendant(
      of: find.byType(PremiumBottomNav),
      matching: find.text(label),
    );
    if (inBottomBar.evaluate().isNotEmpty) {
      await tester.tap(inBottomBar);
    } else {
      await tester.tap(
        find.descendant(
          of: find.byType(PremiumBottomNav),
          matching: find.text('More'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('customers list renders the mock customers with count',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');

    expect(find.text('Mr. Rajesh Kumar'), findsOneWidget);
    expect(find.text('6 of 6 customers'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(6));
  });

  testWidgets('customer search filters name and updates the count',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');

    await tester.enterText(find.byType(TextField), 'priya');
    await tester.pumpAndSettle();

    expect(find.text('Ms. Priya Sharma'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsNothing);
    expect(find.text('1 of 6 customers'), findsOneWidget);
  });

  testWidgets('customer search with no match shows the empty message',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();

    expect(find.text('No customers found'), findsOneWidget);
    expect(find.text('0 of 6 customers'), findsOneWidget);
  });

  testWidgets('avatars are rounded squares with 25% corners',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');

    expect(find.byType(RoundedAvatar), findsNWidgets(6));
    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(RoundedAvatar).first,
        matching: find.byType(Container),
      ),
    );
    final decoration = container.decoration! as BoxDecoration;
    // 25% of the default 40dp size = 10dp corner radius.
    expect(decoration.borderRadius, BorderRadius.circular(10));
    // Colorful but eye-soothing: one of the soft pastel palette.
    expect(avatarPalette, contains(decoration.color));
  });

  testWidgets('consultants list renders via the More sheet', (tester) async {
    await pump(tester);
    await openDestination(tester, 'Consultants');

    expect(find.text('Dr. Vikram Singh'), findsOneWidget);
    expect(find.text('5 of 5 consultants'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(5));
  });

  testWidgets('consultant search filters by role', (tester) async {
    await pump(tester);
    await openDestination(tester, 'Consultants');

    await tester.enterText(find.byType(TextField), 'optometrist');
    await tester.pumpAndSettle();

    // dr2 Meera, dr4 Divya + dr5 are Optometrists in the mock data.
    expect(find.text('3 of 5 consultants'), findsOneWidget);
    expect(find.text('Dr. Vikram Singh'), findsNothing);
  });
}

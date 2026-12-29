import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:app_material/widgets/star_rating.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Tests for the StarRating widget (read-only display + tappable
/// input) and its wiring into the customer form, list and preview.
void main() {
  setUpAll(loadInterFont);

  Future<void> pump(WidgetTester tester) async {
    // Tall viewport: lazy ListViews must build every card/field.
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> openCustomers(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Customers'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('read-only display renders filled and empty stars',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: StarRating(value: 3))),
      ),
    );
    expect(find.byIcon(Icons.star), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border), findsNWidgets(2));
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('unrated display shows five empty stars', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: StarRating(value: 0))),
      ),
    );
    expect(find.byIcon(Icons.star), findsNothing);
    expect(find.byIcon(Icons.star_border), findsNWidgets(5));
  });

  testWidgets('tapping a star emits its index; re-tapping clears',
      (tester) async {
    var value = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => StarRating(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Rate 4 of 5 stars'));
    await tester.pump();
    expect(value, 4);
    expect(find.byIcon(Icons.star), findsNWidgets(4));

    // Re-tapping the current rating clears it back to unrated.
    await tester.tap(find.byTooltip('Clear rating'));
    await tester.pump();
    expect(value, 0);
    expect(find.byIcon(Icons.star), findsNothing);
  });

  testWidgets('customers list shows stars only for rated customers',
      (tester) async {
    await pump(tester);
    await openCustomers(tester);
    // Mock data: c1=5, c2=4, c3=3, c5=4, c6=2 rated; c4 unrated.
    expect(find.byType(StarRating), findsNWidgets(5));
  });

  testWidgets('add form saves the chosen rating and preview shows it',
      (tester) async {
    await pump(tester);
    await openCustomers(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Anita'); // first name
    await tester.enterText(fields.at(1), 'Desai'); // last name
    await tester.enterText(fields.at(2), '+91 90000 11111'); // phone 1
    await tester.tap(find.byTooltip('Rate 4 of 5 stars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('7 of 7 customers'), findsOneWidget);
    await tester.tap(find.text('Mr. Anita Desai'));
    await tester.pumpAndSettle();

    expect(find.text('Rating'), findsOneWidget);
    expect(
      tester.widget<StarRating>(find.byType(StarRating)).value,
      4,
    );
  });

  testWidgets('edit form prefills the existing rating', (tester) async {
    await pump(tester);
    await openCustomers(tester);
    await tester.tap(find.text('Mr. Rajesh Kumar')); // c1, rating 5
    await tester.pumpAndSettle();

    expect(
      tester.widget<StarRating>(find.byType(StarRating)).value,
      5,
    );

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Customer'), findsOneWidget);
    expect(
      tester.widget<StarRating>(find.byType(StarRating)).value,
      5,
    );
  });

  testWidgets('unrated customer preview shows Unrated', (tester) async {
    await pump(tester);
    await openCustomers(tester);
    await tester.tap(find.text('Mrs. Sunita Reddy')); // c4, unrated
    await tester.pumpAndSettle();

    expect(find.text('Rating'), findsOneWidget);
    expect(find.text('Unrated'), findsOneWidget);
    expect(find.byType(StarRating), findsNothing);
  });
}

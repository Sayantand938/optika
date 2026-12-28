import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Tests for the list FABs (square) and the add-customer /
/// add-consultant forms pulled forward from the forms leg.
void main() {
  setUpAll(loadInterFont);
  Future<void> pump(WidgetTester tester) async {
    // Tall viewport: the form ListView builds lazily, so a short
    // viewport would leave the lower fields and the Save button
    // unbuilt and unfindable.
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

  Future<void> openConsultants(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Consultants').last);
    await tester.pumpAndSettle();
  }

  testWidgets('FAB and search bar match the card corners; FAB opens the form',
      (tester) async {
    await pump(tester);
    await openCustomers(tester);

    // FAB: 25% of 56dp = 14dp. Search bar keeps the card-matched 12dp.
    const fabExpected = BorderRadius.all(Radius.circular(14));
    const searchExpected = BorderRadius.all(Radius.circular(12));
    final fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    expect(
      (fab.shape! as RoundedRectangleBorder).borderRadius,
      fabExpected,
    );
    final searchBar = tester.widget<SearchBar>(find.byType(SearchBar));
    final searchShape = searchBar.shape!.resolve(<WidgetState>{})!
        as RoundedRectangleBorder;
    expect(searchShape.borderRadius, searchExpected);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);
  });

  testWidgets('saving a new customer adds it to the list', (tester) async {
    await pump(tester);
    await openCustomers(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Anita'); // first name
    await tester.enterText(fields.at(1), 'Desai'); // last name
    await tester.enterText(fields.at(2), '+91 90000 11111'); // phone 1
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('7 of 7 customers'), findsOneWidget);
    expect(find.text('Mr. Anita Desai'), findsOneWidget);
  });

  testWidgets('phone fields accept digits only, max 10', (tester) async {
    await pump(tester);
    await openCustomers(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), '98765432101234');
    expect(
      tester.widget<TextFormField>(fields.at(2)).controller!.text,
      '9876543210',
    );

    await tester.enterText(fields.at(3), '+91 abc 12345');
    expect(
      tester.widget<TextFormField>(fields.at(3)).controller!.text,
      '9112345',
    );
  });

  testWidgets('empty required fields block saving', (tester) async {
    await pump(tester);
    await openCustomers(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('Add Customer'), findsOneWidget); // still on form
    expect(find.text('Required'), findsWidgets);
  });

  testWidgets('consultant add form saves with fees', (tester) async {
    await pump(tester);
    await openConsultants(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Rohit'); // first name
    await tester.enterText(fields.at(1), 'Verma'); // last name
    await tester.enterText(fields.at(2), '1500'); // fees
    await tester.enterText(fields.at(3), '+91 90000 22222'); // phone 1
    await tester.tap(find.text('Save Consultant'));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 consultants'), findsOneWidget);
    expect(find.text('Dr. Rohit Verma'), findsOneWidget);
  });
}

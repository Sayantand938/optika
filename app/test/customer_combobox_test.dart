import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/customer_combobox.dart';
import 'package:engine/engine.dart';

// Widget tests for CustomerCombobox (app/lib/widgets/customer_combobox.dart,
// port of web/src/components/CustomerCombobox.tsx).
void main() {
  Customer customer(String id, String first, String last, String phone) =>
      Customer(
        id: id,
        salutation: 'Mr.',
        firstName: first,
        lastName: last,
        gender: 'Male',
        ageGroup: 'Adult',
        phone1: phone,
      );

  final customers = [
    customer('c1', 'Rajesh', 'Kumar', '+91 90000 00000'),
    customer('c2', 'Anita', 'Sharma', '+91 91111 11111'),
    customer('c3', 'Vikram', 'Singh', '+91 92222 22222'),
  ];

  Widget wrap(CustomerCombobox box) => MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: box),
  );

  testWidgets('tap field opens the dropdown with all customers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        CustomerCombobox(customers: customers, value: null, onChanged: (_) {}),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();

    expect(find.text('Rajesh Kumar'), findsOneWidget);
    expect(find.text('Anita Sharma'), findsOneWidget);
    expect(find.text('Vikram Singh'), findsOneWidget);
  });

  testWidgets('typing filters by name case-insensitively', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        CustomerCombobox(customers: customers, value: null, onChanged: (_) {}),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'anita');
    await tester.pumpAndSettle();

    expect(find.text('Anita Sharma'), findsOneWidget);
    expect(find.text('Rajesh Kumar'), findsNothing);
    expect(find.text('Vikram Singh'), findsNothing);
  });

  testWidgets('typing filters by phone number', (WidgetTester tester) async {
    await tester.pumpWidget(
      wrap(
        CustomerCombobox(customers: customers, value: null, onChanged: (_) {}),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '91111');
    await tester.pumpAndSettle();

    expect(find.text('Anita Sharma'), findsOneWidget);
    expect(find.text('Rajesh Kumar'), findsNothing);
    expect(find.text('Vikram Singh'), findsNothing);
  });

  testWidgets('tapping a row calls onChanged with the id and closes', (
    WidgetTester tester,
  ) async {
    String? chosen;
    await tester.pumpWidget(
      wrap(
        CustomerCombobox(
          customers: customers,
          value: null,
          onChanged: (id) => chosen = id,
        ),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anita Sharma'));
    await tester.pumpAndSettle();

    expect(chosen, 'c2');
    // Dropdown closed: no rows remain.
    expect(find.text('Vikram Singh'), findsNothing);
    expect(find.text('Anita Sharma'), findsNothing);
  });

  testWidgets('closed field shows the selected customer full name', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        CustomerCombobox(customers: customers, value: 'c1', onChanged: (_) {}),
      ),
    );

    expect(find.text('Rajesh Kumar'), findsOneWidget);
  });

  testWidgets('query with no matches shows "No customers match"', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        CustomerCombobox(customers: customers, value: null, onChanged: (_) {}),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('No customers match'), findsOneWidget);
    expect(find.text('Rajesh Kumar'), findsNothing);
  });
}

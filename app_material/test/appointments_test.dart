import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Appointments leg tests — the list renders the mock appointments,
/// the FAB opens the add form, saving without a customer shows a clean
/// SnackBar, and a full add flow (combobox customer + consultant
/// dropdown + save) lands on the list. No time slot yet (owner
/// decision: date + customer + consultant only).
void main() {
  setUpAll(loadInterFont);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> openAppointments(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appointments').last);
    await tester.pumpAndSettle();
  }

  Future<void> openAddForm(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  testWidgets('list renders the mock appointments', (tester) async {
    await pump(tester);
    await openAppointments(tester);

    expect(find.text('4 of 4 appointments'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsOneWidget);
    expect(find.text('Ms. Priya Sharma'), findsOneWidget);
  });

  testWidgets('saving without a customer shows a clean SnackBar',
      (tester) async {
    await pump(tester);
    await openAppointments(tester);
    await openAddForm(tester);

    expect(find.text('Add Appointment'), findsOneWidget);
    await tester.tap(find.text('Save Appointment'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a customer'), findsOneWidget);
    // Still on the form — nothing was saved.
    expect(find.text('Add Appointment'), findsOneWidget);
  });

  testWidgets('add flow: combobox customer + consultant dropdown + save',
      (tester) async {
    await pump(tester);
    await openAppointments(tester);
    await openAddForm(tester);

    // Customer via the shared combobox: search text filters inline.
    final combobox = find.byType(TextField).last;
    await tester.enterText(combobox, 'Rajesh');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    // Consultant via the stock dropdown.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dr. Vikram Singh').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Appointment'));
    await tester.pumpAndSettle();

    // Back on the list with the new appointment counted.
    expect(find.text('5 of 5 appointments'), findsOneWidget);
  });
}

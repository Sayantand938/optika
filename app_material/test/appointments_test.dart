import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Appointments leg tests — the list renders the mock appointments,
/// the FAB opens the add form, saving without a customer shows a clean
/// SnackBar, a full add flow (combobox customer + consultant
/// dropdown + save) lands on the list, and the preview page's
/// owner-requested workflow buttons (Mark completed / Cancel
/// appointment, scheduled only) transition the status through the
/// engine contract. No time slot yet (owner decision: date +
/// customer + consultant only). Mock statuses: a1/a2 scheduled,
/// a3 completed, a4 cancelled.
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

  /// Opens an appointment preview from the list by customer name.
  Future<void> openPreview(WidgetTester tester, String customerName) async {
    await openAppointments(tester);
    await tester.tap(find.text(customerName));
    await tester.pumpAndSettle();
  }

  testWidgets('list renders the mock appointments', (tester) async {
    await pump(tester);
    await openAppointments(tester);

    expect(find.text('4 of 4 appointments'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsOneWidget);
    expect(find.text('Ms. Priya Sharma'), findsOneWidget);
    // Reference-design cards: date badges (day over month) and
    // semantic status pills (a1/a2 scheduled, a3 completed, a4
    // cancelled; dates 30/30/31/29 Dec).
    expect(find.text('DEC'), findsNWidgets(4));
    expect(find.text('29'), findsOneWidget);
    expect(find.text('30'), findsNWidgets(2));
    expect(find.text('31'), findsOneWidget);
    expect(find.text('Scheduled'), findsNWidgets(2));
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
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

  testWidgets('scheduled preview offers Mark completed and Cancel',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'Mr. Rajesh Kumar'); // a1, scheduled

    expect(find.text('Mark completed'), findsOneWidget);
    expect(find.text('Cancel appointment'), findsOneWidget);
    expect(find.text('scheduled'), findsOneWidget);
  });

  testWidgets('mark completed transitions and hides the buttons',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'Mr. Rajesh Kumar'); // a1, scheduled

    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();
    expect(find.text('Mark completed?'), findsOneWidget); // dialog

    // Confirm inside the dialog (the body button shares the label).
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Mark completed'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('completed'), findsOneWidget); // status row
    expect(find.text('Mark completed'), findsNothing);
    expect(find.text('Cancel appointment'), findsNothing);
    expect(find.text('Appointment completed'), findsOneWidget); // snack
  });

  testWidgets('cancel asks first, then transitions on confirm',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'Ms. Priya Sharma'); // a2, scheduled

    await tester.tap(find.text('Cancel appointment'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel appointment?'), findsOneWidget); // dialog

    // Dismissing keeps the appointment scheduled.
    await tester.tap(find.text('Keep appointment'));
    await tester.pumpAndSettle();
    expect(find.text('scheduled'), findsOneWidget);
    expect(find.text('Cancel appointment'), findsOneWidget);

    // Re-open and confirm inside the dialog.
    await tester.tap(find.text('Cancel appointment'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel appointment'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('cancelled'), findsOneWidget); // status row
    expect(find.text('Mark completed'), findsNothing);
    expect(find.text('Cancel appointment'), findsNothing);
    expect(find.text('Appointment cancelled'), findsOneWidget); // snack
  });

  testWidgets('terminal appointment shows no action buttons',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'Dr. Amit Patel'); // a3, completed

    expect(find.text('completed'), findsOneWidget);
    expect(find.text('Mark completed'), findsNothing);
    expect(find.text('Cancel appointment'), findsNothing);
  });
}

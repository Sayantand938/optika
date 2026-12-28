import 'package:app/providers/appointments_provider.dart';
import 'package:app/screens/appointment_form_page.dart';
import 'package:app/screens/appointment_preview_page.dart';
import 'package:app/screens/appointment_table.dart';
import 'package:app/screens/appointments_page.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Screen tests for the appointments feature (docs/features/
/// appointments.md): list + search, form validation and save, and the
/// preview kebab's cancel/complete actions with their visibility rule.
void main() {
  ProviderContainer container() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    return c;
  }

  Widget host(ProviderContainer c, Widget child) =>
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: Scaffold(body: child),
        ),
      );

  group('AppointmentsPage', () {
    testWidgets('lists mock appointments with resolved names', (
      tester,
    ) async {
      final c = container();
      await tester.pumpWidget(
        host(
          c,
          AppointmentsPage(onAdd: () {}, onPreview: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Appointments'), findsOneWidget);
      // a1: customer c1 (Mr. Rajesh Kumar) with consultant dr1.
      expect(find.text('Mr. Rajesh Kumar'), findsWidgets);
      expect(find.text('5 of 5 appointments'), findsOneWidget);
    });

    testWidgets('search filters by customer name and slot', (tester) async {
      final c = container();
      await tester.pumpWidget(
        host(
          c,
          AppointmentsPage(onAdd: () {}, onPreview: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'priya');
      await tester.pumpAndSettle();
      expect(find.text('1 of 5 appointments'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('0 of 5 appointments'), findsOneWidget);
      expect(find.text('No appointments found'), findsOneWidget);
    });
  });

  group('AppointmentTable', () {
    testWidgets('renders the empty state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppointmentTable(rows: const [], onRowClick: (_) {}),
          ),
        ),
      );
      expect(find.text('No appointments found'), findsOneWidget);
    });
  });

  group('AppointmentFormPage', () {
    testWidgets('save without selections shows an error', (tester) async {
      final c = container();
      var done = false;
      await tester.pumpWidget(
        host(
          c,
          AppointmentFormPage(onDone: () => done = true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add Appointment'), findsOneWidget);
      await tester.tap(find.text('Save Appointment'));
      await tester.pumpAndSettle();

      expect(done, isFalse);
      expect(
        find.text('Please select a time slot, customer and consultant'),
        findsOneWidget,
      );
    });

    testWidgets('picking slot, customer, consultant and saving creates', (
      tester,
    ) async {
      final c = container();
      var done = false;
      await tester.pumpWidget(
        host(
          c,
          AppointmentFormPage(onDone: () => done = true),
        ),
      );
      await tester.pumpAndSettle();

      // Three IdSelect dropdowns: time slot, customer, consultant.
      final dropdowns = find.byType(DropdownButtonFormField<String>);
      expect(dropdowns, findsNWidgets(3));

      Future<void> pick(int index, String label) async {
        await tester.tap(dropdowns.at(index));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      // NOT '10:00 AM': mock a1 books dr1 in that slot on 2026-12-29,
      // and the form defaults to today's date — on that one calendar
      // day the double-booking rule (same consultant, same day, same
      // slot) rejects the save. '11:00 AM' is free for dr1 on every
      // date in the mock data, keeping the test deterministic.
      await pick(0, '11:00 AM');
      await pick(1, 'Mr. Rajesh Kumar');
      await pick(2, 'Dr. Vikram Singh');

      await tester.tap(find.text('Save Appointment'));
      await tester.pumpAndSettle();

      expect(done, isTrue);
      final appointments =
          c.read(appointmentsProvider).asData?.value ?? const [];
      expect(appointments, hasLength(6)); // 5 mock + 1 new
      final created = appointments.last;
      expect(created.timeSlot, '11:00 AM');
      expect(created.customerId, 'c1');
      expect(created.consultantId, 'dr1');
      expect(created.status, AppointmentStatus.scheduled);
    });
  });

  group('AppointmentPreviewPage kebab', () {
    testWidgets('scheduled appointment offers cancel and complete', (
      tester,
    ) async {
      final c = container();
      await tester.pumpWidget(
        host(
          c,
          AppointmentPreviewPage(id: 'a1', onBack: () {}, onEdit: () {}),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel appointment'), findsOneWidget);
      expect(find.text('Mark completed'), findsOneWidget);

      await tester.tap(find.text('Mark completed'));
      await tester.pumpAndSettle();

      final updated = c.read(appointmentByIdProvider('a1'));
      expect(updated?.status, AppointmentStatus.completed);

      // Terminal state: the status items disappear from the kebab.
      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel appointment'), findsNothing);
      expect(find.text('Mark completed'), findsNothing);
    });

    testWidgets('cancel moves a scheduled appointment to cancelled', (
      tester,
    ) async {
      final c = container();
      await tester.pumpWidget(
        host(
          c,
          AppointmentPreviewPage(id: 'a2', onBack: () {}, onEdit: () {}),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel appointment'));
      await tester.pumpAndSettle();

      final updated = c.read(appointmentByIdProvider('a2'));
      expect(updated?.status, AppointmentStatus.cancelled);
    });

    testWidgets('completed appointment shows no status items', (
      tester,
    ) async {
      final c = container();
      await tester.pumpWidget(
        host(
          c,
          AppointmentPreviewPage(id: 'a3', onBack: () {}, onEdit: () {}),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel appointment'), findsNothing);
      expect(find.text('Mark completed'), findsNothing);
      // Edit and Delete are always present.
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });
  });
}

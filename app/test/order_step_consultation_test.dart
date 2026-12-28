import 'package:app/providers/consultants_provider.dart';
import 'package:app/providers/order_consultation_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/screens/order_step_consultation.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/prescription_input.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Widget tests for OrderStepConsultation (app/lib/screens/order_step_consultation.dart,
// port of web/src/components/OrderStepConsultation.tsx). ProviderScope
// overrides mirror app/test/order_step_customer_test.dart: the
// consultation and wizard providers are backed by fake notifiers (the
// real ones would hit the repository), and consultantsProvider serves
// seeded engine Consultants.
void main() {
  final consultants = [
    Consultant(
      id: 'k1',
      salutation: 'Dr.',
      firstName: 'Rajesh',
      lastName: 'Kumar',
      gender: 'Male',
      role: 'Optometrist',
      phone1: '+91 90000 00000',
      fees: 500,
    ),
    Consultant(
      id: 'k2',
      salutation: 'Dr.',
      firstName: 'Anita',
      lastName: 'Sharma',
      gender: 'Female',
      role: 'Ophthalmologist',
      phone1: '+91 91111 11111',
      fees: 800,
    ),
  ];

  late _FakeConsultationNotifier consultation;
  late _FakeWizardNotifier wizard;

  setUp(() {
    consultation = _FakeConsultationNotifier(
      OrderConsultationState(
        walkIn: false,
        consultantId: null,
        consultationDate: DateTime(2026, 1, 1),
        prescription: emptyPrescription(),
        submitting: false,
        error: null,
      ),
    );
    wizard = _FakeWizardNotifier(
      OrderWizardState(
        currentStep: 2,
        orderDate: DateTime(2026, 1, 1),
        draftOrderNumber: 'ABC-8',
      ),
    );
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderConsultationProvider.overrideWith(() => consultation),
          orderWizardProvider.overrideWith(() => wizard),
          consultantsProvider.overrideWith(
            () => _FakeConsultantsNotifier(consultants),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          // The step is taller than the default test viewport, so the
          // harness hosts it in a scroll view (the real wizard page
          // provides the scrolling).
          home: Scaffold(
            body: SingleChildScrollView(child: const OrderStepConsultation()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the card title', (WidgetTester tester) async {
    await pumpScreen(tester);

    expect(find.text('Consultation & prescription'), findsOneWidget);
  });

  testWidgets('shows the draft order line from step 1', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Draft order ABC-8 — saved in step 1'), findsOneWidget);
  });

  testWidgets('toggling the walk-in checkbox calls setWalkIn on the fake', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(consultation.walkInCalls, [true]);
  });

  testWidgets('consultant dropdown lists the consultant display labels', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Rajesh Kumar — Optometrist'), findsOneWidget);
    expect(find.text('Dr. Anita Sharma — Ophthalmologist'), findsOneWidget);
  });

  testWidgets('prescription fields render', (WidgetTester tester) async {
    await pumpScreen(tester);

    expect(find.byType(PrescriptionInput), findsOneWidget);
  });

  testWidgets('submit button invokes submitStepTwo on the fake', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Next →'));
    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();

    expect(consultation.submitCount, 1);
  });
}

/// OrderConsultationNotifier fake: build() serves a fixed state; the
/// repository-touching methods record calls instead of saving.
class _FakeConsultationNotifier extends OrderConsultationNotifier {
  _FakeConsultationNotifier(this.seed);
  final OrderConsultationState seed;
  final List<bool> walkInCalls = [];
  int submitCount = 0;

  @override
  OrderConsultationState build() => seed;

  @override
  void setWalkIn(bool walkIn) => walkInCalls.add(walkIn);

  @override
  Future<void> submitStepTwo() async {
    submitCount++;
  }
}

/// OrderWizardNotifier fake: build() serves a fixed state with a draft
/// order number, like a completed step 1.
class _FakeWizardNotifier extends OrderWizardNotifier {
  _FakeWizardNotifier(this.seed);
  final OrderWizardState seed;

  @override
  OrderWizardState build() => seed;
}

/// ConsultantsNotifier stub serving the seeded consultant list.
class _FakeConsultantsNotifier extends ConsultantsNotifier {
  _FakeConsultantsNotifier(this.seed);
  final List<Consultant> seed;

  @override
  Future<List<Consultant>> build() async => seed;
}

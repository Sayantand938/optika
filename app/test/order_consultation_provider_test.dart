import 'package:app/providers/order_consultation_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late InMemoryOrderRepository repo;
  late OrderConsultationNotifier notifier;

  OrderConsultationState state() => container.read(orderConsultationProvider);

  setUp(() {
    repo = InMemoryOrderRepository();
    container = ProviderContainer(
      overrides: [orderRepositoryProvider.overrideWithValue(repo)],
    );
    notifier = container.read(orderConsultationProvider.notifier);
  });

  tearDown(() => container.dispose());

  /// Creates a draft through the real step-1 flow so submitStepTwo has
  /// a draftId to work with.
  Future<String> createDraft() async {
    final wizard = container.read(orderWizardProvider.notifier);
    wizard.setCustomerId('c1');
    await wizard.submitStepOne();
    return container.read(orderWizardProvider).draftId!;
  }

  void fillPrescription({String odSph = '-2.25'}) {
    notifier.setPrescriptionField(PrescriptionField.odSph, odSph);
    notifier.setPrescriptionField(PrescriptionField.odCyl, '-0.75');
    notifier.setPrescriptionField(PrescriptionField.odAxis, '90');
    notifier.setPrescriptionField(PrescriptionField.osSph, '-1.25');
    notifier.setPrescriptionField(PrescriptionField.osCyl, '-0.50');
    notifier.setPrescriptionField(PrescriptionField.osAxis, '85');
    notifier.setPrescriptionField(PrescriptionField.pd, '62');
  }

  test('initial state: not walk-in, date today, empty prescription', () {
    final s = state();
    expect(s.walkIn, isFalse);
    expect(s.consultantId, isNull);
    final today = DateTime.now();
    expect(s.consultationDate, DateTime(today.year, today.month, today.day));
    expect(s.prescription.values.every((v) => v.isEmpty), isTrue);
    expect(s.prescription.length, 7);
    expect(s.submitting, isFalse);
    expect(s.error, isNull);
  });

  group('setWalkIn', () {
    test('enabling clears consultant + date; disabling keeps them cleared', () {
      notifier.setConsultantId('cons1');
      notifier.setWalkIn(true);
      expect(state().walkIn, isTrue);
      expect(state().consultantId, isNull);
      expect(state().consultationDate, isNull);
      notifier.setWalkIn(false);
      expect(state().walkIn, isFalse);
      expect(state().consultantId, isNull);
      expect(state().consultationDate, isNull);
    });
  });

  test('setPrescriptionField updates the map and clears the error', () async {
    await notifier.submitStepTwo(); // sets an error (no draft)
    notifier.setPrescriptionField(PrescriptionField.pd, '62');
    expect(state().prescription[PrescriptionField.pd], '62');
    expect(state().error, isNull);
  });

  group('submitStepTwo validations', () {
    test('no draft order', () async {
      await notifier.submitStepTwo();
      expect(state().error, 'No draft order — please complete step 1 first');
      expect(state().submitting, isFalse);
    });

    test('no consultant when not walk-in', () async {
      await createDraft();
      fillPrescription();
      await notifier.submitStepTwo();
      expect(
        state().error,
        'Please choose a consultant (or switch to walk-in)',
      );
    });

    test('blank prescription field', () async {
      await createDraft();
      notifier.setWalkIn(true);
      notifier.setPrescriptionField(PrescriptionField.odSph, '-2.25');
      await notifier.submitStepTwo();
      expect(state().error, 'Please fill in every prescription field');
    });

    test('non-numeric prescription field', () async {
      await createDraft();
      notifier.setWalkIn(true);
      fillPrescription();
      notifier.setPrescriptionField(PrescriptionField.pd, 'abc');
      await notifier.submitStepTwo();
      expect(state().error, 'Prescription fields must be numbers');
    });

    test('NaN and Infinity prescription values are rejected', () async {
      await createDraft();
      notifier.setWalkIn(true);
      fillPrescription();
      for (final bad in ['NaN', 'Infinity', '-Infinity']) {
        notifier.setPrescriptionField(PrescriptionField.pd, bad);
        await notifier.submitStepTwo();
        expect(
          state().error,
          'Prescription fields must be numbers',
          reason: 'pd=$bad',
        );
      }
    });

    test('engine range validation surfaces its clean message', () async {
      await createDraft();
      notifier.setWalkIn(true);
      fillPrescription(odSph: '25');
      await notifier.submitStepTwo();
      expect(state().error, contains('odSph must be between'));
      expect(state().submitting, isFalse);
    });
  });

  group('submitStepTwo success', () {
    test('walk-in: updates the draft, nulls consultant/date, step 3', () async {
      final draftId = await createDraft();
      notifier.setWalkIn(true);
      fillPrescription();
      await notifier.submitStepTwo();

      expect(state().error, isNull);
      expect(state().submitting, isFalse);
      expect(container.read(orderWizardProvider).currentStep, 3);

      final order = await repo.getById(draftId);
      expect(order, isNotNull);
      expect(order!.consultantId, isNull);
      expect(order.consultationDate, isNull);
      final p = order.prescription;
      expect(p, isNotNull);
      expect(p!.odSph, -2.25);
      expect(p.odCyl, -0.75);
      expect(p.odAxis, 90);
      expect(p.osSph, -1.25);
      expect(p.osCyl, -0.50);
      expect(p.osAxis, 85);
      expect(p.pd, 62);
    });

    test('with consultant: stores consultant + consultation date', () async {
      final draftId = await createDraft();
      notifier.setConsultantId('cons1');
      notifier.setConsultationDate(DateTime(2026, 1, 10));
      fillPrescription();
      await notifier.submitStepTwo();

      expect(state().error, isNull);
      expect(container.read(orderWizardProvider).currentStep, 3);
      final order = await repo.getById(draftId);
      expect(order!.consultantId, 'cons1');
      expect(order.consultationDate, DateTime(2026, 1, 10));
      expect(order.prescription, isNotNull);
    });
  });

  test('reset restores the initial state', () async {
    await createDraft();
    notifier.setWalkIn(true);
    fillPrescription();
    await notifier.submitStepTwo();
    notifier.reset();
    final s = state();
    expect(s.walkIn, isFalse);
    expect(s.consultantId, isNull);
    expect(s.prescription.values.every((v) => v.isEmpty), isTrue);
    expect(s.submitting, isFalse);
    expect(s.error, isNull);
  });
}

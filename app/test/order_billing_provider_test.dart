import 'package:app/providers/draft_order_provider.dart';
import 'package:app/providers/order_billing_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late InMemoryOrderRepository repo;
  late OrderBillingNotifier notifier;

  OrderBillingState state() => container.read(orderBillingProvider);

  setUp(() {
    repo = InMemoryOrderRepository();
    container = ProviderContainer(
      overrides: [orderRepositoryProvider.overrideWithValue(repo)],
    );
    notifier = container.read(orderBillingProvider.notifier);
  });

  tearDown(() => container.dispose());

  Future<String> createDraft() async {
    final wizard = container.read(orderWizardProvider.notifier);
    wizard.setCustomerId('c1');
    await wizard.submitStepOne();
    return container.read(orderWizardProvider).draftId!;
  }

  test('initial state: blank inputs, not submitting, no error', () {
    final s = state();
    expect(s.discount, '');
    expect(s.advance, '');
    expect(s.paymentMethod, '');
    expect(s.submitting, isFalse);
    expect(s.error, isNull);
  });

  test('submitBilling without a draft shows the React error message', () async {
    await notifier.submitBilling();
    expect(state().error, 'No draft order — please complete the earlier steps');
    expect(state().submitting, isFalse);
  });

  group('with a draft', () {
    test('missing payment method is rejected', () async {
      await createDraft();
      await notifier.submitBilling();
      expect(state().error, 'Please choose a payment method');
    });

    test('non-numeric discount is rejected', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setDiscount('abc');
      await notifier.submitBilling();
      expect(state().error, 'Discount must be a non-negative number');
    });

    test('negative discount is rejected', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setDiscount('-5');
      await notifier.submitBilling();
      expect(state().error, 'Discount must be a non-negative number');
    });

    test('non-numeric advance is rejected', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setAdvance('xyz');
      await notifier.submitBilling();
      expect(state().error, 'Advance must be a non-negative number');
    });

    test('negative advance is rejected', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setAdvance('-1');
      await notifier.submitBilling();
      expect(state().error, 'Advance must be a non-negative number');
    });

    test('NaN discount is rejected like React Number.isNaN', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setDiscount('NaN');
      await notifier.submitBilling();
      expect(state().error, 'Discount must be a non-negative number');
    });

    test('NaN advance is rejected like React Number.isNaN', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setAdvance('NaN');
      await notifier.submitBilling();
      expect(state().error, 'Advance must be a non-negative number');
    });

    test('infinite amounts are rejected by the engine guard', () async {
      await createDraft();
      notifier.setPaymentMethod('cash');
      notifier.setDiscount('Infinity');
      await notifier.submitBilling();
      expect(state().error, 'discount must be a finite number');
      notifier.setDiscount('');
      notifier.setAdvance('Infinity');
      await notifier.submitBilling();
      expect(state().error, 'advance must be a finite number');
    });

    test('valid billing saves and advances to step 5', () async {
      final draftId = await createDraft();
      await repo.addItem(
        draftId,
        OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        1999,
      );
      notifier.setPaymentMethod('upi');
      notifier.setDiscount('100');
      notifier.setAdvance('50');
      await notifier.submitBilling();
      final s = state();
      expect(s.error, isNull);
      expect(s.submitting, isFalse);
      expect(container.read(orderWizardProvider).currentStep, 5);
      final saved = (await repo.getById(draftId))!;
      expect(saved.discount, 100);
      expect(saved.advance, 50);
      expect(saved.paymentMethod, 'upi');
      // The cached draft record is updated too (React setOrder).
      final cached = container.read(draftOrderProvider).order;
      expect(cached?.discount, 100);
      expect(cached?.paymentMethod, 'upi');
    });

    test('blank amounts save as zero', () async {
      final draftId = await createDraft();
      notifier.setPaymentMethod('cash');
      await notifier.submitBilling();
      expect(state().error, isNull);
      final saved = (await repo.getById(draftId))!;
      expect(saved.discount, 0);
      expect(saved.advance, 0);
    });

    test(
      'engine validation surfaces its message (discount over total)',
      () async {
        final draftId = await createDraft();
        await repo.addItem(
          draftId,
          OrderItemDraft(
            productType: OrderItemType.frame,
            productId: 'f1',
            quantity: 1,
          ),
          1999,
        );
        notifier.setPaymentMethod('cash');
        notifier.setDiscount('5000');
        await notifier.submitBilling();
        expect(
          state().error,
          contains('discount cannot exceed the order total'),
        );
        // Still on step 2 (where submitStepOne left the wizard).
        expect(container.read(orderWizardProvider).currentStep, 2);
      },
    );

    test('setters clear the error', () async {
      await createDraft();
      await notifier.submitBilling();
      expect(state().error, isNotNull);
      notifier.setDiscount('10');
      expect(state().error, isNull);
      notifier.setAdvance('10');
      expect(state().error, isNull);
      notifier.setPaymentMethod('card');
      expect(state().error, isNull);
    });

    test('prefillFromOrder maps stored amounts like React String()', () async {
      final draftId = await createDraft();
      await repo.addItem(
        draftId,
        OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        1999,
      );
      await repo.updateBilling(
        draftId,
        OrderBillingDraft(discount: 100, advance: 2.5, paymentMethod: 'card'),
      );
      notifier.prefillFromOrder((await repo.getById(draftId))!);
      final s = state();
      expect(s.discount, '100');
      expect(s.advance, '2.5');
      expect(s.paymentMethod, 'card');
      expect(s.error, isNull);
    });

    test('prefillFromOrder keeps zero amounts blank', () async {
      final draftId = await createDraft();
      notifier.prefillFromOrder((await repo.getById(draftId))!);
      final s = state();
      expect(s.discount, '');
      expect(s.advance, '');
      expect(s.paymentMethod, '');
    });
  });

  test('reset clears everything', () async {
    await createDraft();
    notifier.setDiscount('10');
    notifier.setPaymentMethod('cash');
    notifier.reset();
    final s = state();
    expect(s.discount, '');
    expect(s.advance, '');
    expect(s.paymentMethod, '');
    expect(s.error, isNull);
  });

  test('payment method display labels port the React METHOD_LABELS', () {
    expect(paymentMethodDisplayLabel('cash'), 'Cash');
    expect(paymentMethodDisplayLabel('upi'), 'UPI');
    expect(paymentMethodDisplayLabel('card'), 'Card');
    expect(paymentMethodDisplayLabel('crypto'), 'crypto');
  });
}

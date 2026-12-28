import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  late FakeOrderRepository repo;
  setUp(() => repo = FakeOrderRepository());

  Future<Order> createDraft() => repo.create(
        OrderDraft(customerId: 'c1', orderDate: todayOnly),
      );

  Future<Order> createDraftWithItems() async {
    final order = await createDraft();
    await repo.addItem(
      order.id,
      const OrderItemDraft(
        productType: OrderItemType.frame,
        productId: 'f1',
        quantity: 1,
      ),
      2999,
    );
    await repo.addItem(
      order.id,
      const OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        quantity: 2,
      ),
      1500,
    );
    return order; // total = 2999 + 2*1500 = 5999
  }


  group('OrderBillingDraft.validate', () {
    const valid = OrderBillingDraft(
      discount: 500,
      advance: 2000,
      paymentMethod: 'upi',
    );

    test('accepts amounts within the total', () {
      expect(() => valid.validate(5999), returnsNormally);
    });

    test('accepts the exact boundary (advance == total - discount)', () {
      const draft = OrderBillingDraft(
        discount: 999,
        advance: 5000,
        paymentMethod: 'cash',
      );
      expect(() => draft.validate(5999), returnsNormally);
    });

    test('rejects negative amounts', () {
      const negativeDiscount = OrderBillingDraft(
        discount: -1,
        advance: 0,
        paymentMethod: 'cash',
      );
      const negativeAdvance = OrderBillingDraft(
        discount: 0,
        advance: -1,
        paymentMethod: 'cash',
      );
      expect(
        () => negativeDiscount.validate(100),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => negativeAdvance.validate(100),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects discount above the total', () {
      const draft = OrderBillingDraft(
        discount: 6000,
        advance: 0,
        paymentMethod: 'cash',
      );
      expect(
        () => draft.validate(5999),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects advance above the balance after discount', () {
      const draft = OrderBillingDraft(
        discount: 500,
        advance: 6000,
        paymentMethod: 'card',
      );
      expect(
        () => draft.validate(5999),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects non-finite amounts (NaN comparisons are all false)', () {
      const drafts = [
        OrderBillingDraft(
          discount: double.nan,
          advance: 0,
          paymentMethod: 'cash',
        ),
        OrderBillingDraft(
          discount: 0,
          advance: double.nan,
          paymentMethod: 'cash',
        ),
        OrderBillingDraft(
          discount: double.infinity,
          advance: 0,
          paymentMethod: 'cash',
        ),
        OrderBillingDraft(
          discount: 0,
          advance: double.infinity,
          paymentMethod: 'cash',
        ),
      ];
      for (final d in drafts) {
        expect(
          () => d.validate(5999),
          throwsA(isA<ValidationException>()),
        );
      }
    });
  });

  test('orderItemsTotal sums the line totals', () {
    const items = [
      OrderItem(
        id: 'i1',
        orderId: 'o1',
        productType: OrderItemType.frame,
        productId: 'f1',
        quantity: 1,
        unitPrice: 2999,
      ),
      OrderItem(
        id: 'i2',
        orderId: 'o1',
        productType: OrderItemType.lens,
        productId: 'l1',
        quantity: 2,
        unitPrice: 1500,
      ),
    ];
    expect(orderItemsTotal(items), 5999);
    expect(orderItemsTotal(const []), 0);
  });

  test('orderBalanceDue is total - discount - advance', () {
    expect(orderBalanceDue(5999, 500, 2000), 3499);
  });

  group('OrderRepository.updateBilling', () {
    test('applies discount, advance and payment method', () async {
      final order = await createDraftWithItems();
      final updated = await repo.updateBilling(
        order.id,
        const OrderBillingDraft(
          discount: 500,
          advance: 2000,
          paymentMethod: 'upi',
        ),
      );
      expect(updated.discount, 500);
      expect(updated.advance, 2000);
      expect(updated.paymentMethod, 'upi');
    });

    test('validates against the current items total', () async {
      final order = await createDraftWithItems();
      expect(
        () => repo.updateBilling(
          order.id,
          const OrderBillingDraft(
            discount: 0,
            advance: 99999,
            paymentMethod: 'cash',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects a missing order and non-draft orders', () async {
      const draft = OrderBillingDraft(
        discount: 0,
        advance: 0,
        paymentMethod: 'cash',
      );
      expect(
        () => repo.updateBilling('nope', draft),
        throwsA(isA<NotFoundException>()),
      );
      final order = await createDraft();
      await repo.confirm(order.id);
      expect(
        () => repo.updateBilling(order.id, draft),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('OrderRepository.confirm', () {
    test('transitions a draft to confirmed', () async {
      final order = await createDraft();
      final confirmed = await repo.confirm(order.id);
      expect(confirmed.status, OrderStatus.confirmed);
      expect((await repo.getById(order.id))!.status, OrderStatus.confirmed);
    });

    test('rejects confirming a confirmed or cancelled order', () async {
      final order = await createDraft();
      await repo.confirm(order.id);
      expect(
        () => repo.confirm(order.id),
        throwsA(isA<ValidationException>()),
      );
      repo.seed(
        Order(
          id: 'oX',
          customerId: 'c1',
          orderDate: todayOnly,
          status: OrderStatus.cancelled,
          priority: 'normal',
          createdAt: todayOnly,
          orderPrefix: 'ABC',
          orderSeq: 99,
          discount: 0,
          advance: 0,
          paymentMethod: null,
        ),
      );
      expect(
        () => repo.confirm('oX'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects a missing order', () async {
      expect(
        () => repo.confirm('nope'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('step-2 details are rejected once confirmed', () async {
      final order = await createDraft();
      await repo.confirm(order.id);
      expect(
        () => repo.updateDetails(
          order.id,
          OrderDetailsDraft(
            walkIn: true,
            prescription: PrescriptionDraft(
              odSph: -2,
              odCyl: -0.5,
              odAxis: 90,
              osSph: -2,
              osCyl: -0.5,
              osAxis: 85,
              pd: 62,
            ),
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}

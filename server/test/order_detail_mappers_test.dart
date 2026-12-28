import 'package:engine/engine.dart';
import 'package:server/src/order_detail_mappers.dart';
import 'package:test/test.dart';

void main() {
  group('orderItemFromRow / orderItemToApi', () {
    test('round-trips a line row', () {
      final item = orderItemFromRow({
        'id': 'i1',
        'order_id': 'o1',
        'product_type': 'lens',
        'product_id': 'l1',
        'quantity': 2,
        'unit_price': 1500,
      });
      expect(item.productType, OrderItemType.lens);
      expect(item.lineTotal, 3000);
      final api = orderItemToApi(item);
      expect(api['productType'], 'lens');
      expect(api['quantity'], 2);
      expect(api['unitPrice'], 1500.0);
      expect(api['lineTotal'], 3000.0);
    });
  });

  group('orderItemDraftFromApi', () {
    test('parses a valid payload', () {
      final d = orderItemDraftFromApi({
        'productType': 'frame',
        'productId': 'f1',
        'quantity': 3,
      });
      expect(d.productType, OrderItemType.frame);
      expect(d.productId, 'f1');
      expect(d.quantity, 3);
    });

    test('rejects missing fields and unknown types', () {
      expect(
        () => orderItemDraftFromApi({'productType': 'frame'}),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => orderItemDraftFromApi({
          'productType': 'contact',
          'productId': 'f1',
          'quantity': 1,
        }),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => orderItemDraftFromApi({
          'productType': 'frame',
          'productId': 'f1',
          'quantity': 'two',
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('orderBillingDraftFromApi', () {
    test('parses a full payload', () {
      final d = orderBillingDraftFromApi({
        'discount': 500,
        'advance': 2000,
        'paymentMethod': 'upi',
      });
      expect(d.discount, 500);
      expect(d.advance, 2000);
      expect(d.paymentMethod, 'upi');
    });

    test('defaults discount and advance to 0', () {
      final d = orderBillingDraftFromApi({'paymentMethod': 'cash'});
      expect(d.discount, 0);
      expect(d.advance, 0);
    });

    test('rejects a missing payment method', () {
      expect(
        () => orderBillingDraftFromApi({}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('passes any non-empty payment method through (membership is '
        'checked at the repository layer)', () {
      final d = orderBillingDraftFromApi({'paymentMethod': 'cheque'});
      expect(d.paymentMethod, 'cheque');
    });
  });

  group('orderBillingToRow', () {
    test('maps to snake_case columns', () {
      const draft = OrderBillingDraft(
        discount: 500,
        advance: 2000,
        paymentMethod: 'card',
      );
      expect(orderBillingToRow(draft), {
        'discount': 500.0,
        'advance': 2000.0,
        'payment_method': 'card',
      });
    });
  });

  group('orderDetailToApi', () {
    Order order() => Order(
          id: 'o1',
          customerId: 'c1',
          orderDate: DateTime(2026, 12, 28),
          status: OrderStatus.draft,
          priority: 'urgent',
          createdAt: DateTime.utc(2026, 12, 28, 10),
          orderPrefix: 'ABC',
          orderSeq: 1,
          discount: 500,
          advance: 2000,
          paymentMethod: 'upi',
        );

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

    test('adds items and derived totals to the order fields', () {
      final api = orderDetailToApi(order(), items);
      expect(api['orderNumber'], 'ABC-1');
      expect(api['priority'], 'urgent');
      expect(api['items'], hasLength(2));
      expect(api['totalAmount'], 5999);
      expect(api['balanceDue'], 5999 - 500 - 2000);
    });

    test('an order without lines has zero totals', () {
      final api = orderDetailToApi(order(), const []);
      expect(api['items'], isEmpty);
      expect(api['totalAmount'], 0);
      expect(api['balanceDue'], -2500); // 0 - 500 - 2000
    });
  });
}

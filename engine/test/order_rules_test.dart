import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Unit tests for the engine-level order rule functions
/// (ensureOrderEditable / ensureOrderConfirmable). The repository-level
/// behavior built on them is covered in order_billing_test.dart and
/// order_item_test.dart.
void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  Order orderWith(OrderStatus status) => Order(
        id: 'o1',
        customerId: 'c1',
        orderDate: todayOnly,
        status: status,
        priority: OrderPriority.normal,
        createdAt: todayOnly,
        orderPrefix: 'ABC',
        orderSeq: 1,
        discount: 0,
        advance: 0,
        paymentMethod: null,
      );

  group('ensureOrderEditable / ensureOrderConfirmable', () {
    test('both allow drafts', () {
      final draft = orderWith(OrderStatus.draft);
      expect(() => ensureOrderEditable(draft), returnsNormally);
      expect(() => ensureOrderConfirmable(draft), returnsNormally);
    });

    test('both reject confirmed and cancelled orders', () {
      for (final status in [OrderStatus.confirmed, OrderStatus.cancelled]) {
        final order = orderWith(status);
        expect(
          () => ensureOrderEditable(order),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => ensureOrderConfirmable(order),
          throwsA(isA<ValidationException>()),
        );
      }
    });

    test('messages name the actual status', () {
      final confirmed = orderWith(OrderStatus.confirmed);
      expect(
        () => ensureOrderEditable(confirmed),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('confirmed'),
          ),
        ),
      );
      expect(
        () => ensureOrderConfirmable(confirmed),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('confirmed'),
          ),
        ),
      );
    });
  });
}

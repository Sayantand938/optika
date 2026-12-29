import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Unit tests for the engine-level order rule functions
/// (ensureOrderEditable / ensureOrderPlaceable /
/// ensureOrderStatusUpdatable / ensureOrderCancellable). The
/// repository-level behavior built on them is covered in
/// order_billing_test.dart, order_status_test.dart and
/// order_item_test.dart.
void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  Order orderWith(OrderStatus status) => Order(
        id: 'o1',
        customerId: 'c1',
        orderDate: todayOnly,
        status: status,
        priority: 'normal',
        createdAt: todayOnly,
        orderPrefix: 'ABC',
        orderSeq: 1,
        discount: 0,
        advance: 0,
        paymentMethod: null,
      );

  group('ensureOrderEditable / ensureOrderPlaceable', () {
    test('both allow drafts', () {
      final draft = orderWith(OrderStatus.draft);
      expect(() => ensureOrderEditable(draft), returnsNormally);
      expect(() => ensureOrderPlaceable(draft), returnsNormally);
    });

    test('both reject every non-draft status', () {
      for (final status in [
        OrderStatus.placed,
        OrderStatus.ready,
        OrderStatus.delivered,
        OrderStatus.cancelled,
      ]) {
        final order = orderWith(status);
        expect(
          () => ensureOrderEditable(order),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => ensureOrderPlaceable(order),
          throwsA(isA<ValidationException>()),
        );
      }
    });

    test('messages name the actual status', () {
      final placed = orderWith(OrderStatus.placed);
      expect(
        () => ensureOrderEditable(placed),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('placed'),
          ),
        ),
      );
      expect(
        () => ensureOrderPlaceable(placed),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('placed'),
          ),
        ),
      );
    });
  });

  group('ensureOrderStatusUpdatable', () {
    test('allows every move between the live statuses', () {
      for (final from in OrderStatus.manual) {
        for (final to in OrderStatus.manual) {
          expect(
            () => ensureOrderStatusUpdatable(orderWith(from), to),
            returnsNormally,
            reason: '$from -> $to should be allowed',
          );
        }
      }
    });

    test('rejects draft and cancelled as the current status', () {
      for (final status in [OrderStatus.draft, OrderStatus.cancelled]) {
        expect(
          () => ensureOrderStatusUpdatable(
            orderWith(status),
            OrderStatus.ready,
          ),
          throwsA(isA<ValidationException>()),
        );
      }
    });

    test('rejects draft and cancelled as the target', () {
      for (final target in [OrderStatus.draft, OrderStatus.cancelled]) {
        expect(
          () => ensureOrderStatusUpdatable(
            orderWith(OrderStatus.placed),
            target,
          ),
          throwsA(isA<ValidationException>()),
        );
      }
    });
  });

  group('ensureOrderCancellable', () {
    test('allows draft, placed and ready orders', () {
      for (final status in [
        OrderStatus.draft,
        OrderStatus.placed,
        OrderStatus.ready,
      ]) {
        expect(
          () => ensureOrderCancellable(orderWith(status)),
          returnsNormally,
        );
      }
    });

    test('rejects delivered and cancelled orders', () {
      for (final status in [
        OrderStatus.delivered,
        OrderStatus.cancelled,
      ]) {
        expect(
          () => ensureOrderCancellable(orderWith(status)),
          throwsA(isA<ValidationException>()),
        );
      }
    });

    test('message names the actual status', () {
      expect(
        () => ensureOrderCancellable(orderWith(OrderStatus.delivered)),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('delivered'),
          ),
        ),
      );
    });
  });
}

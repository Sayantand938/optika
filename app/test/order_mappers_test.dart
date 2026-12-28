import 'package:app/repositories/order_mappers.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('orderFromRow', () {
    test('maps a full row including prescription', () {
      final order = orderFromRow({
        'id': 'o1',
        'customer_id': 'c1',
        'order_date': '2025-01-15',
        'status': 'confirmed',
        'notes': 'call before delivery',
        'created_at': '2025-01-15T10:30:00+00:00',
        'consultant_id': 'k1',
        'consultation_date': '2025-01-14',
        'od_sph': -1.5,
        'od_cyl': -0.5,
        'od_axis': 90,
        'os_sph': -2.0,
        'os_cyl': -0.25,
        'os_axis': 180,
        'pd': 62,
        'order_prefix': 'ABC',
        'order_seq': 6,
        'priority': 'normal',
        'discount': 500.0,
        'advance': 1000.0,
        'payment_method': 'cash',
      });

      expect(order.id, 'o1');
      expect(order.customerId, 'c1');
      expect(order.orderDate, DateTime.parse('2025-01-15'));
      expect(order.status, OrderStatus.confirmed);
      expect(order.notes, 'call before delivery');
      expect(order.createdAt, DateTime.parse('2025-01-15T10:30:00+00:00'));
      expect(order.consultantId, 'k1');
      expect(order.consultationDate, DateTime.parse('2025-01-14'));
      final p = order.prescription!;
      expect(p.odSph, -1.5);
      expect(p.odCyl, -0.5);
      expect(p.odAxis, 90);
      expect(p.osSph, -2.0);
      expect(p.osCyl, -0.25);
      expect(p.osAxis, 180);
      expect(p.pd, 62.0);
      expect(order.orderPrefix, 'ABC');
      expect(order.orderSeq, 6);
      expect(order.orderNumber, 'ABC-6');
      expect(order.priority, 'normal');
      expect(order.discount, 500.0);
      expect(order.advance, 1000.0);
      expect(order.paymentMethod, 'cash');
    });

    test('null od_sph means no prescription and null consultant', () {
      final order = orderFromRow({
        'id': 'o2',
        'customer_id': 'c2',
        'order_date': '2025-02-01',
        'status': 'draft',
        'notes': null,
        'created_at': '2025-02-01T09:00:00+00:00',
        'consultant_id': null,
        'consultation_date': null,
        'od_sph': null,
        'od_cyl': null,
        'od_axis': null,
        'os_sph': null,
        'os_cyl': null,
        'os_axis': null,
        'pd': null,
        'order_prefix': 'XYZ',
        'order_seq': 1,
        'priority': 'urgent',
        'discount': 0,
        'advance': 0,
        'payment_method': null,
      });

      expect(order.status, OrderStatus.draft);
      expect(order.prescription, isNull);
      expect(order.consultantId, isNull);
      expect(order.consultationDate, isNull);
      expect(order.notes, isNull);
      expect(order.paymentMethod, isNull);
      expect(order.priority, 'urgent');
      expect(order.discount, 0.0);
      expect(order.advance, 0.0);
    });
  });

  group('orderDraftToRow', () {
    test('produces exactly the insert key set', () {
      final row = orderDraftToRow(
        OrderDraft(
          customerId: 'c1',
          orderDate: DateTime(2025, 3, 5),
          orderPrefix: 'ABC',
          notes: 'rush',
          priority: 'normal',
        ),
        7,
      );

      expect(row.keys, {
        'customer_id',
        'order_date',
        'status',
        'notes',
        'order_prefix',
        'order_seq',
        'priority',
        'discount',
        'advance',
        'payment_method',
      });
      expect(row['customer_id'], 'c1');
      expect(row['order_date'], '2025-03-05');
      expect(row['status'], 'draft');
      expect(row['notes'], 'rush');
      expect(row['order_prefix'], 'ABC');
      expect(row['order_seq'], 7);
      expect(row['priority'], 'normal');
      expect(row['discount'], 0);
      expect(row['advance'], 0);
      expect(row['payment_method'], isNull);
    });
  });

  group('orderDetailsToRow', () {
    final prescription = PrescriptionDraft(
      odSph: -1.0,
      odCyl: -0.5,
      odAxis: 90,
      osSph: -1.25,
      osCyl: -0.25,
      osAxis: 175,
      pd: 61,
    );

    test('walk-in keeps consultant and consultation date null', () {
      final row = orderDetailsToRow(
        OrderDetailsDraft(walkIn: true, prescription: prescription),
      );
      expect(row['consultant_id'], isNull);
      expect(row['consultation_date'], isNull);
      expect(row['od_sph'], -1.0);
      expect(row['od_axis'], 90);
      expect(row['os_sph'], -1.25);
      expect(row['os_axis'], 175);
      expect(row['pd'], 61);
    });

    test('named consultant stores id and date', () {
      final row = orderDetailsToRow(
        OrderDetailsDraft(
          walkIn: false,
          consultantId: 'k1',
          consultationDate: DateTime(2025, 3, 4),
          prescription: prescription,
        ),
      );
      expect(row['consultant_id'], 'k1');
      expect(row['consultation_date'], '2025-03-04');
      expect(row['od_cyl'], -0.5);
      expect(row['os_cyl'], -0.25);
    });
  });

  group('orderBillingToRow', () {
    test('maps discount, advance and payment method', () {
      final row = orderBillingToRow(
        const OrderBillingDraft(
          discount: 200.0,
          advance: 800.0,
          paymentMethod: 'card',
        ),
      );
      expect(row, {
        'discount': 200.0,
        'advance': 800.0,
        'payment_method': 'card',
      });
    });
  });

  group('dateOnly', () {
    test('zero-pads month and day', () {
      expect(dateOnly(DateTime(2025, 3, 5)), '2025-03-05');
      expect(dateOnly(DateTime(2025, 12, 25)), '2025-12-25');
      expect(dateOnly(DateTime(2025, 1, 1)), '2025-01-01');
    });
  });

  group('order items', () {
    test('orderItemFromRow maps labels and numerics', () {
      final item = orderItemFromRow({
        'id': 'i1',
        'order_id': 'o1',
        'product_type': 'frame',
        'product_id': 'f1',
        'quantity': 2,
        'unit_price': 1499,
      });
      expect(item.id, 'i1');
      expect(item.orderId, 'o1');
      expect(item.productType, OrderItemType.frame);
      expect(item.productId, 'f1');
      expect(item.quantity, 2);
      expect(item.unitPrice, 1499.0);
      expect(item.lineTotal, 2998.0);
    });

    test('orderItemToRow/orderItemFromRow round-trip', () {
      for (final type in OrderItemType.values) {
        final draft = OrderItemDraft(
          productType: type,
          productId: 'p-${type.label}',
          quantity: 1,
        );
        final row = orderItemToRow('o1', draft, 999.5);
        expect(row['product_type'], type.label);

        final item = orderItemFromRow({'id': 'i1', ...row});
        expect(item.productType, type);
        expect(item.productId, 'p-${type.label}');
        expect(item.quantity, 1);
        expect(item.unitPrice, 999.5);
        expect(item.orderId, 'o1');
      }
    });
  });
}

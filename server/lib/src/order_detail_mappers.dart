import 'package:engine/engine.dart';

import 'mappers.dart' show requiredNum, requiredString;
import 'order_mappers.dart' show orderToApi;

/// Order detail mapping (wizard v5): item lines, billing input parsing,
/// and the detail API shape — order fields + items + derived totals.
/// Split from order_mappers.dart to keep every file under the 300-line
/// limit (AGENTS.md Rule 3).

// ---------- Order items ----------

OrderItem orderItemFromRow(Map<String, dynamic> row) => OrderItem(
      id: row['id'] as String,
      orderId: row['order_id'] as String,
      productType: OrderItemType.fromLabel(row['product_type'] as String),
      productId: row['product_id'] as String,
      quantity: row['quantity'] as int,
      unitPrice: (row['unit_price'] as num).toDouble(),
    );

Map<String, dynamic> orderItemToApi(OrderItem item) => {
      'id': item.id,
      'orderId': item.orderId,
      'productType': item.productType.label,
      'productId': item.productId,
      'quantity': item.quantity,
      'unitPrice': item.unitPrice,
      'lineTotal': item.lineTotal,
    };

OrderItemDraft orderItemDraftFromApi(Map<String, dynamic> json) =>
    OrderItemDraft(
      productType:
          OrderItemType.fromLabel(requiredString(json, 'productType')),
      productId: requiredString(json, 'productId'),
      quantity: requiredNum(json, 'quantity').toInt(),
    );

// ---------- Billing ----------

OrderBillingDraft orderBillingDraftFromApi(Map<String, dynamic> json) =>
    OrderBillingDraft(
      discount: json['discount'] == null
          ? 0
          : requiredNum(json, 'discount').toDouble(),
      advance: json['advance'] == null
          ? 0
          : requiredNum(json, 'advance').toDouble(),
      paymentMethod: PaymentMethod.fromLabel(
        requiredString(json, 'paymentMethod'),
      ),
    );

Map<String, dynamic> orderBillingToRow(OrderBillingDraft d) => {
      'discount': d.discount,
      'advance': d.advance,
      'payment_method': d.paymentMethod.label,
    };

// ---------- Detail shape ----------

/// The single-order API shape: the order fields plus its item lines and
/// the derived totals (totalAmount = sum of line totals, balanceDue =
/// total - discount - advance). Every single-order endpoint returns this
/// shape so the client always replaces one consistent object.
Map<String, dynamic> orderDetailToApi(Order order, List<OrderItem> items) {
  final total = orderItemsTotal(items);
  return {
    ...orderToApi(order),
    'items': items.map(orderItemToApi).toList(),
    'totalAmount': total,
    'balanceDue': orderBalanceDue(total, order.discount, order.advance),
  };
}

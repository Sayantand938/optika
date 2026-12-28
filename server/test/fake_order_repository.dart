/// Shared in-memory [OrderRepository] fake for the server handler tests.
///
/// Mirrors the behavioral contract (merge semantics, draft-only edits,
/// billing validation against the items total, confirm) with UUID-format
/// ids, like the real Supabase repository. Kept in its own file so test
/// files stay under the 300-line limit (AGENTS.md Rule 3).
library;

import 'package:engine/engine.dart';


/// UUID-format id for the n-th record created through the fakes (the
/// handler param guard requires well-formed UUIDs in tests too).
String fakeId(int n) =>
    '00000000-0000-0000-0000-${n.toString().padLeft(12, '0')}';

class FakeOrderRepository implements OrderRepository {
  final List<Order> orders = [];
  final Map<String, List<OrderItem>> items = {}; // orderId -> lines
  var _nextItemId = 1;

  @override
  Future<List<Order>> list() async =>
      List.of(orders.reversed); // newest first, like the real repo

  @override
  Future<Order?> getById(String id) async {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Computed from the store (like the real repo's max query) so the
  /// counter correctly drops back after the max-seq order is deleted.
  @override
  Future<int> nextSeq(String prefix) async {
    final seqs = orders
        .where((o) => o.orderPrefix == prefix)
        .map((o) => o.orderSeq);
    if (seqs.isEmpty) return 1;
    return seqs.reduce((a, b) => a > b ? a : b) + 1;
  }

  @override
  Future<Order> create(OrderDraft draft) async {
    draft.validate();
    // Mirrors the Supabase repository: dropdown membership is enforced
    // against the effective option list (defaults in this fake).
    requireDropdownMembership(DropdownCatalog.defaultLabels, {
      'order_priority': draft.priority,
    });
    final seq = draft.orderSeq ?? await nextSeq(draft.orderPrefix);
    for (final o in orders) {
      if (o.orderPrefix == draft.orderPrefix && o.orderSeq == seq) {
        throw ValidationException(
          'Order ID ${draft.orderPrefix}-$seq already exists',
        );
      }
    }
    final order = Order(
      id: fakeId(orders.length + 1),
      customerId: draft.customerId,
      orderDate: draft.orderDate,
      status: OrderStatus.draft,
      priority: draft.priority,
      notes: draft.notes,
      createdAt: DateTime.utc(2026, 12, 28, 10, orders.length),
      orderPrefix: draft.orderPrefix,
      orderSeq: seq,
      discount: 0,
      advance: 0,
      paymentMethod: null,
    );
    orders.add(order);
    return order;
  }

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) async {
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) throw NotFoundException('Order not found: $id');
    ensureOrderEditable(orders[index]);
    draft.validate();
    final existing = orders[index];
    // Constructed directly: walk-in mode must CLEAR consultant/date.
    final updated = Order(
      id: existing.id,
      customerId: existing.customerId,
      orderDate: existing.orderDate,
      status: existing.status,
      priority: existing.priority,
      notes: existing.notes,
      createdAt: existing.createdAt,
      consultantId: draft.effectiveConsultantId,
      consultationDate: draft.effectiveConsultationDate,
      prescription: Prescription.fromDraft(draft.prescription),
      orderPrefix: existing.orderPrefix,
      orderSeq: existing.orderSeq,
      discount: existing.discount,
      advance: existing.advance,
      paymentMethod: existing.paymentMethod,
    );
    orders[index] = updated;
    return updated;
  }

  @override
  Future<List<OrderItem>> listItems(String orderId) async =>
      List.of(items[orderId] ?? const []);

  @override
  Future<OrderItem> addItem(
    String orderId,
    OrderItemDraft draft,
    double unitPrice,
  ) async {
    final order = await getById(orderId);
    if (order == null) throw NotFoundException('Order not found: $orderId');
    ensureOrderEditable(order);
    draft.validate();
    requireValidUnitPrice(unitPrice);
    final lines = items[orderId] ??= [];
    final index = lines.indexWhere(
      (l) =>
          l.productType == draft.productType && l.productId == draft.productId,
    );
    if (index != -1) {
      final merged = OrderItem(
        id: lines[index].id,
        orderId: orderId,
        productType: lines[index].productType,
        productId: lines[index].productId,
        quantity: lines[index].quantity + draft.quantity,
        unitPrice: lines[index].unitPrice,
      );
      lines[index] = merged;
      return merged;
    }
    final line = OrderItem(
      id: fakeId(1000 + _nextItemId++),
      orderId: orderId,
      productType: draft.productType,
      productId: draft.productId,
      quantity: draft.quantity,
      unitPrice: unitPrice,
    );
    lines.add(line);
    return line;
  }

  @override
  Future<OrderItem> setItemQuantity(
    String orderId,
    String itemId,
    int quantity,
  ) async {
    final order = await getById(orderId);
    if (order == null) throw NotFoundException('Order not found: $orderId');
    ensureOrderEditable(order);
    requirePositiveQuantity(quantity);
    final lines = items[orderId] ?? [];
    final index = lines.indexWhere((l) => l.id == itemId);
    if (index == -1) {
      throw NotFoundException('Order item not found: $itemId');
    }
    final updated = OrderItem(
      id: lines[index].id,
      orderId: orderId,
      productType: lines[index].productType,
      productId: lines[index].productId,
      quantity: quantity,
      unitPrice: lines[index].unitPrice,
    );
    lines[index] = updated;
    return updated;
  }

  @override
  Future<void> removeItem(String orderId, String itemId) async {
    final order = await getById(orderId);
    if (order == null) throw NotFoundException('Order not found: $orderId');
    ensureOrderEditable(order);
    final lines = items[orderId] ?? [];
    final index = lines.indexWhere((l) => l.id == itemId);
    if (index == -1) {
      throw NotFoundException('Order item not found: $itemId');
    }
    lines.removeAt(index);
  }

  @override
  Future<Order> updateBilling(String id, OrderBillingDraft draft) async {
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) throw NotFoundException('Order not found: $id');
    ensureOrderEditable(orders[index]);
    final total = orderItemsTotal(await listItems(id));
    draft.validate(total);
    requireDropdownMembership(DropdownCatalog.defaultLabels, {
      'payment_method': draft.paymentMethod,
    });
    final existing = orders[index];
    final updated = _copyWith(
      existing,
      discount: draft.discount,
      advance: draft.advance,
      paymentMethod: draft.paymentMethod,
    );
    orders[index] = updated;
    return updated;
  }

  @override
  Future<Order> confirm(String id) async {
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) throw NotFoundException('Order not found: $id');
    ensureOrderConfirmable(orders[index]);
    final updated = _copyWith(orders[index], status: OrderStatus.confirmed);
    orders[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) throw NotFoundException('Order not found: $id');
    ensureOrderDeletable(orders[index]);
    orders.removeAt(index);
    items.remove(id);
  }
}

Order _copyWith(
  Order o, {
  OrderStatus? status,
  double? discount,
  double? advance,
  String? paymentMethod,
}) =>
    Order(
      id: o.id,
      customerId: o.customerId,
      orderDate: o.orderDate,
      status: status ?? o.status,
      priority: o.priority,
      notes: o.notes,
      createdAt: o.createdAt,
      consultantId: o.consultantId,
      consultationDate: o.consultationDate,
      prescription: o.prescription,
      orderPrefix: o.orderPrefix,
      orderSeq: o.orderSeq,
      discount: discount ?? o.discount,
      advance: advance ?? o.advance,
      paymentMethod: paymentMethod ?? o.paymentMethod,
    );

/// Shared in-memory [OrderRepository] fake for the engine tests.
///
/// Proves the interface is implementable and defines the behavioral
/// contract every implementation must follow (merge semantics, draft-only
/// edits, billing validation against the items total, confirm).
/// Kept in its own file so test files stay under the 300-line limit
/// (AGENTS.md Rule 3). Not executed as a test itself.
library;

import 'package:engine/engine.dart';

class FakeOrderRepository implements OrderRepository {
  final _store = <String, Order>{};
  final _items = <String, List<OrderItem>>{}; // orderId -> lines
  var _nextId = 1;
  var _nextItemId = 1;

  /// Seeds an order with an arbitrary status (tests that need
  /// confirmed/cancelled records without running the whole flow).
  void seed(Order o) => _store[o.id] = o;

  @override
  Future<List<Order>> list() async =>
      _store.values.toList().reversed.toList(); // newest first

  @override
  Future<Order?> getById(String id) async => _store[id];

  @override
  Future<int> nextSeq(String prefix) async {
    final seqs = _store.values
        .where((o) => o.orderPrefix == prefix)
        .map((o) => o.orderSeq);
    if (seqs.isEmpty) return 1;
    return seqs.reduce((a, b) => a > b ? a : b) + 1;
  }

  @override
  Future<Order> create(OrderDraft draft) async {
    draft.validate();
    final seq = draft.orderSeq ?? await nextSeq(draft.orderPrefix);
    final duplicate = _store.values.any(
      (o) => o.orderPrefix == draft.orderPrefix && o.orderSeq == seq,
    );
    if (duplicate) {
      throw ValidationException(
        'Order ID ${draft.orderPrefix}-$seq already exists',
      );
    }
    final order = Order(
      id: 'o${_nextId++}',
      customerId: draft.customerId,
      orderDate: draft.orderDate,
      status: OrderStatus.draft,
      priority: draft.priority,
      notes: draft.notes,
      createdAt: DateTime.now(),
      orderPrefix: draft.orderPrefix,
      orderSeq: seq,
      discount: 0,
      advance: 0,
      paymentMethod: null,
    );
    _store[order.id] = order;
    return order;
  }

  @override
  Future<Order> updateHeader(String id, OrderHeaderDraft draft) async {
    final existing = _requireOrder(id);
    ensureOrderEditable(existing);
    draft.validate();
    final duplicate = _store.values.any(
      (o) =>
          o.id != id &&
          o.orderPrefix == draft.orderPrefix &&
          o.orderSeq == draft.orderSeq,
    );
    if (duplicate) {
      throw ValidationException(
        'Order ID ${draft.orderPrefix}-${draft.orderSeq} already exists',
      );
    }
    final updated = Order(
      id: existing.id,
      customerId: draft.customerId,
      orderDate: draft.orderDate,
      status: existing.status,
      priority: draft.priority,
      notes: draft.notes,
      createdAt: existing.createdAt,
      consultantId: existing.consultantId,
      consultationDate: existing.consultationDate,
      prescription: existing.prescription,
      orderPrefix: draft.orderPrefix,
      orderSeq: draft.orderSeq,
      discount: existing.discount,
      advance: existing.advance,
      paymentMethod: existing.paymentMethod,
    );
    _store[id] = updated;
    return updated;
  }

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) async {
    final existing = _requireOrder(id);
    ensureOrderEditable(existing);
    draft.validate();
    // Constructed directly (not via _copyWith): walk-in mode must be
    // able to CLEAR the consultant/date with null values.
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
    _store[id] = updated;
    return updated;
  }

  @override
  Future<List<OrderItem>> listItems(String orderId) async =>
      List.of(_items[orderId] ?? const []);

  @override
  Future<OrderItem> addItem(
    String orderId,
    OrderItemDraft draft,
    double unitPrice,
  ) async {
    final order = _requireOrder(orderId);
    ensureOrderEditable(order);
    draft.validate();
    requireValidUnitPrice(unitPrice);
    final lines = _items[orderId] ??= [];
    // Lens lines merge on re-add only when the product id AND the
    // full lens snapshot match; frame lines never merge.
    final index = draft.productId == null
        ? -1
        : lines.indexWhere(
            (l) =>
                l.productType == draft.productType &&
                l.productId == draft.productId &&
                l.lens == draft.lens,
          );
    if (index != -1) {
      // Merge: quantities add up, the original unit price is kept.
      final merged = OrderItem(
        id: lines[index].id,
        orderId: orderId,
        productType: lines[index].productType,
        productId: lines[index].productId,
        frame: lines[index].frame,
        lens: lines[index].lens,
        quantity: lines[index].quantity + draft.quantity,
        unitPrice: lines[index].unitPrice,
      );
      lines[index] = merged;
      return merged;
    }
    final line = OrderItem(
      id: 'i${_nextItemId++}',
      orderId: orderId,
      productType: draft.productType,
      productId: draft.productId,
      frame: draft.frame,
      lens: draft.lens,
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
    final order = _requireOrder(orderId);
    ensureOrderEditable(order);
    requirePositiveQuantity(quantity);
    final lines = _items[orderId] ?? [];
    final index = lines.indexWhere((l) => l.id == itemId);
    if (index == -1) {
      throw NotFoundException('Order item not found: $itemId');
    }
    final updated = OrderItem(
      id: lines[index].id,
      orderId: orderId,
      productType: lines[index].productType,
      productId: lines[index].productId,
      frame: lines[index].frame,
      lens: lines[index].lens,
      quantity: quantity,
      unitPrice: lines[index].unitPrice,
    );
    lines[index] = updated;
    return updated;
  }

  @override
  Future<void> removeItem(String orderId, String itemId) async {
    final order = _requireOrder(orderId);
    ensureOrderEditable(order);
    final lines = _items[orderId] ?? [];
    final index = lines.indexWhere((l) => l.id == itemId);
    if (index == -1) {
      throw NotFoundException('Order item not found: $itemId');
    }
    lines.removeAt(index);
  }

  @override
  Future<Order> updateBilling(String id, OrderBillingDraft draft) async {
    final existing = _requireOrder(id);
    ensureOrderEditable(existing);
    final total = orderItemsTotal(await listItems(id));
    draft.validate(total);
    final updated = _copyWith(
      existing,
      discount: draft.discount,
      advance: draft.advance,
      paymentMethod: draft.paymentMethod,
    );
    _store[id] = updated;
    return updated;
  }

  @override
  Future<Order> confirm(String id) async {
    final existing = _requireOrder(id);
    ensureOrderConfirmable(existing);
    final updated = _copyWith(existing, status: OrderStatus.confirmed);
    _store[id] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final existing = _requireOrder(id);
    ensureOrderDeletable(existing);
    _store.remove(id);
    _items.remove(id);
  }

  Order _requireOrder(String id) {
    final order = _store[id];
    if (order == null) {
      throw NotFoundException('Order not found: $id');
    }
    return order;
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

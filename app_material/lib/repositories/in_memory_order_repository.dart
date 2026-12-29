import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [OrderRepository] — the app-side implementation of the
/// engine's persistence contract for orders.
///
/// TODO: swap for a persistent implementation (direct Supabase from the
/// app). Providers and screens depend only on the engine contract, so
/// this file is the only thing that changes.
class InMemoryOrderRepository implements OrderRepository {
  final List<Order> _orders;
  final List<OrderItem> _items;

  InMemoryOrderRepository({List<Order>? seedOrders, List<OrderItem>? seedItems})
    : _orders = List.of(seedOrders ?? const <Order>[]),
      _items = List.of(seedItems ?? const <OrderItem>[]);

  @override
  Future<List<Order>> list() async {
    final sorted = List<Order>.of(_orders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  @override
  Future<Order?> getById(String id) async {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Future<Order> create(OrderDraft draft) async {
    draft.validate();
    final seq = draft.orderSeq ?? await nextSeq(draft.orderPrefix);
    for (final o in _orders) {
      if (o.orderPrefix == draft.orderPrefix && o.orderSeq == seq) {
        throw ValidationException(
          'Duplicate order ID: ${draft.orderPrefix}-$seq',
        );
      }
    }
    final order = Order(
      id: const Uuid().v4(),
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
    _orders.add(order);
    return order;
  }

  @override
  Future<int> nextSeq(String prefix) async {
    var max = 0;
    for (final o in _orders) {
      if (o.orderPrefix == prefix && o.orderSeq > max) max = o.orderSeq;
    }
    return max + 1;
  }

  @override
  Future<Order> updateHeader(String id, OrderHeaderDraft draft) async {
    final order = _requireOrder(id);
    ensureOrderEditable(order);
    draft.validate();
    for (final o in _orders) {
      if (o.id != id &&
          o.orderPrefix == draft.orderPrefix &&
          o.orderSeq == draft.orderSeq) {
        throw ValidationException(
          'Duplicate order ID: ${draft.orderPrefix}-${draft.orderSeq}',
        );
      }
    }
    final updated = Order(
      id: order.id,
      customerId: draft.customerId,
      orderDate: draft.orderDate,
      status: order.status,
      priority: draft.priority,
      notes: draft.notes,
      createdAt: order.createdAt,
      consultantId: order.consultantId,
      consultationDate: order.consultationDate,
      prescription: order.prescription,
      orderPrefix: draft.orderPrefix,
      orderSeq: draft.orderSeq,
      discount: order.discount,
      advance: order.advance,
      paymentMethod: order.paymentMethod,
    );
    _orders[_orders.indexOf(order)] = updated;
    return updated;
  }

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) async {
    final order = _requireOrder(id);
    ensureOrderEditable(order);
    draft.validate();
    final updated = Order(
      id: order.id,
      customerId: order.customerId,
      orderDate: order.orderDate,
      status: order.status,
      priority: order.priority,
      notes: order.notes,
      createdAt: order.createdAt,
      consultantId: draft.effectiveConsultantId,
      consultationDate: draft.effectiveConsultationDate,
      prescription: Prescription.fromDraft(draft.prescription),
      orderPrefix: order.orderPrefix,
      orderSeq: order.orderSeq,
      discount: order.discount,
      advance: order.advance,
      paymentMethod: order.paymentMethod,
    );
    _orders[_orders.indexOf(order)] = updated;
    return updated;
  }

  @override
  Future<List<OrderItem>> listItems(String orderId) async {
    return List.unmodifiable(
      _items.where((i) => i.orderId == orderId).toList(),
    );
  }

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
    for (var i = 0; i < _items.length; i++) {
      final line = _items[i];
      // Lens lines merge on re-add only when the product id AND the
      // full lens snapshot match; frame lines never merge.
      if (draft.productId != null &&
          line.orderId == orderId &&
          line.productType == draft.productType &&
          line.productId == draft.productId &&
          line.lens == draft.lens) {
        // Merge: quantities add, the original unit price snapshot is kept.
        final merged = OrderItem(
          id: line.id,
          orderId: line.orderId,
          productType: line.productType,
          productId: line.productId,
          frame: line.frame,
          lens: line.lens,
          quantity: line.quantity + draft.quantity,
          unitPrice: line.unitPrice,
        );
        _items[i] = merged;
        return merged;
      }
    }
    final line = OrderItem(
      id: const Uuid().v4(),
      orderId: orderId,
      productType: draft.productType,
      productId: draft.productId,
      frame: draft.frame,
      lens: draft.lens,
      quantity: draft.quantity,
      unitPrice: unitPrice,
    );
    _items.add(line);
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
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1 || _items[index].orderId != orderId) {
      throw NotFoundException('Order item not found: $itemId');
    }
    final line = _items[index];
    final updated = OrderItem(
      id: line.id,
      orderId: line.orderId,
      productType: line.productType,
      productId: line.productId,
      frame: line.frame,
      lens: line.lens,
      quantity: quantity,
      unitPrice: line.unitPrice,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<void> removeItem(String orderId, String itemId) async {
    final order = _requireOrder(orderId);
    ensureOrderEditable(order);
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1 || _items[index].orderId != orderId) {
      throw NotFoundException('Order item not found: $itemId');
    }
    _items.removeAt(index);
  }

  @override
  Future<Order> updateBilling(String id, OrderBillingDraft draft) async {
    final order = _requireOrder(id);
    ensureOrderEditable(order);
    final total = orderItemsTotal(
      _items.where((i) => i.orderId == id).toList(),
    );
    draft.validate(total);
    final updated = Order(
      id: order.id,
      customerId: order.customerId,
      orderDate: order.orderDate,
      status: order.status,
      priority: order.priority,
      notes: order.notes,
      createdAt: order.createdAt,
      consultantId: order.consultantId,
      consultationDate: order.consultationDate,
      prescription: order.prescription,
      orderPrefix: order.orderPrefix,
      orderSeq: order.orderSeq,
      discount: draft.discount,
      advance: draft.advance,
      paymentMethod: draft.paymentMethod,
    );
    _orders[_orders.indexOf(order)] = updated;
    return updated;
  }

  @override
  Future<Order> confirm(String id) async {
    final order = _requireOrder(id);
    ensureOrderConfirmable(order);
    final confirmed = Order(
      id: order.id,
      customerId: order.customerId,
      orderDate: order.orderDate,
      status: OrderStatus.confirmed,
      priority: order.priority,
      notes: order.notes,
      createdAt: order.createdAt,
      consultantId: order.consultantId,
      consultationDate: order.consultationDate,
      prescription: order.prescription,
      orderPrefix: order.orderPrefix,
      orderSeq: order.orderSeq,
      discount: order.discount,
      advance: order.advance,
      paymentMethod: order.paymentMethod,
    );
    _orders[_orders.indexOf(order)] = confirmed;
    return confirmed;
  }

  @override
  Future<void> delete(String id) async {
    final order = _requireOrder(id);
    ensureOrderDeletable(order);
    _orders.remove(order);
    _items.removeWhere((i) => i.orderId == id);
  }

  /// Returns the order with [id], or throws [NotFoundException].
  Order _requireOrder(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    throw NotFoundException('Order not found: $id');
  }
}

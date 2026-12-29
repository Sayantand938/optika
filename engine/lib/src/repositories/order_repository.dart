import '../errors.dart';
import '../models/frame_snapshot.dart';
import '../models/order.dart';
import '../models/order_billing.dart';
import '../models/order_item.dart';

/// Persistence contract for [Order] records.
///
/// The engine defines the interface; implementations live outside the
/// engine (e.g. Supabase-backed in the server, in-memory for tests).
abstract interface class OrderRepository {
  /// Lists orders, newest first.
  Future<List<Order>> list();

  /// Returns the order with the given id, or null if not found.
  Future<Order?> getById(String id);

  /// Validates and persists a new draft order. Returns the stored record.
  ///
  /// When [OrderDraft.orderSeq] is null, the implementation auto-assigns
  /// the next sequence number for the prefix (see [nextSeq]).
  /// Throws [ValidationException] if the resulting order ID already exists.
  Future<Order> create(OrderDraft draft);

  /// Returns the next sequence number for [prefix]: the max existing
  /// sequence + 1, or 1 when the prefix has no orders yet.
  Future<int> nextSeq(String prefix);

  /// Validates and applies wizard step 1 (header: customer, date,
  /// priority, notes, order ID) to an existing draft order — the edit
  /// mode of the wizard. Returns the updated record.
  ///
  /// Only draft orders may be edited (see [ensureOrderEditable]).
  /// Throws [NotFoundException] if the id does not exist,
  /// [ValidationException] if the order is not a draft, the draft is
  /// invalid, or the new order ID collides with another order.
  Future<Order> updateHeader(String id, OrderHeaderDraft draft);

  /// Validates and applies wizard step 2 (consultation/walk-in +
  /// prescription) to an existing order. Returns the updated record.
  ///
  /// Only draft orders may be edited (see [ensureOrderEditable]).
  /// Throws [NotFoundException] if the id does not exist.
  Future<Order> updateDetails(String id, OrderDetailsDraft draft);

  /// Lists the item lines of the order with the given id.
  Future<List<OrderItem>> listItems(String orderId);

  /// Validates and adds an item line to a draft order (wizard step 3).
  ///
  /// [unitPrice] is the price resolved by the caller (the lens
  /// snapshot's offer price); it is snapshotted onto the line. When
  /// the order already has a line for the same catalogue lens AND the
  /// same [LensSnapshot] (all fields equal), the quantities merge
  /// into that line and its original unit price is kept; a re-pick
  /// with different customized values creates a new line. Frame lines
  /// embed a [FrameSnapshot] and never merge.
  ///
  /// Throws [NotFoundException] if the order does not exist,
  /// [ValidationException] if the order is not a draft or the draft is
  /// invalid.
  Future<OrderItem> addItem(
    String orderId,
    OrderItemDraft draft,
    double unitPrice,
  );

  /// Sets the quantity of an existing item line (absolute, ≥ 1).
  ///
  /// Throws [NotFoundException] if the order or the line does not exist
  /// (or the line belongs to another order), [ValidationException] if
  /// the order is not a draft or the quantity is invalid.
  Future<OrderItem> setItemQuantity(
    String orderId,
    String itemId,
    int quantity,
  );

  /// Removes an item line from a draft order.
  ///
  /// Throws [NotFoundException] if the order or the line does not exist
  /// (or the line belongs to another order), [ValidationException] if
  /// the order is not a draft.
  Future<void> removeItem(String orderId, String itemId);

  /// Validates and applies wizard step 4 (billing) to a draft order.
  ///
  /// The draft is validated against the order's current items total
  /// (see [OrderBillingDraft.validate]). Returns the updated record.
  /// Throws [NotFoundException] if the id does not exist,
  /// [ValidationException] if the order is not a draft or the billing
  /// is invalid.
  Future<Order> updateBilling(String id, OrderBillingDraft draft);

  /// Places a draft order (wizard step 5, Save Order): status
  /// draft → placed. This is the automatic forward transition.
  ///
  /// Placed orders are permanent records — every later mutation
  /// except the manual tracking moves ([updateStatus]) and
  /// [cancel] is rejected (see [ensureOrderEditable]).
  /// Throws [NotFoundException] if the id does not exist,
  /// [ValidationException] if the order is not a draft.
  Future<Order> place(String id);

  /// Manual tracking move between the live statuses (placed, ready,
  /// delivered) — staff mark an order ready, then delivered, and can
  /// move back if a status was set by mistake. Draft and cancelled
  /// orders are outside this flow (see
  /// [ensureOrderStatusUpdatable]).
  /// Throws [NotFoundException] if the id does not exist,
  /// [ValidationException] if the transition is not allowed.
  Future<Order> updateStatus(String id, OrderStatus status);

  /// Cancels an order (the preview's Cancel action): status →
  /// cancelled from draft, placed or ready. Delivered and already
  /// cancelled orders cannot be cancelled (see
  /// [ensureOrderCancellable]).
  /// Throws [NotFoundException] if the id does not exist,
  /// [ValidationException] if the order cannot be cancelled.
  Future<Order> cancel(String id);

  /// Deletes the order with the given id.
  ///
  /// Every status except cancelled may be deleted (see
  /// [ensureOrderDeletable]); cancelled orders are permanent records.
  /// Throws [NotFoundException] if the id does not exist and
  /// [ValidationException] if the order is cancelled.
  Future<void> delete(String id);
}

/// Business rule for deletion: every order except a cancelled one may
/// be deleted; cancelled orders are permanent records (owner
/// decision).
///
/// Lives in the engine so every repository implementation (Supabase,
/// in-memory fakes) enforces the same rule (AGENTS.md Rule 6).
/// Throws [ValidationException] when the order is cancelled.
void ensureOrderDeletable(Order order) {
  if (order.status == OrderStatus.cancelled) {
    throw ValidationException(
      'Cancelled orders cannot be deleted '
      '(this order is ${order.status.label})',
    );
  }
}

/// Business rule for edits: only draft orders may be mutated (step-2
/// details, item lines, billing). Once placed, an order is a
/// permanent record.
///
/// Lives in the engine so every repository implementation (Supabase,
/// in-memory fakes) enforces the same rule (AGENTS.md Rule 6).
/// Throws [ValidationException] when the order is not a draft.
void ensureOrderEditable(Order order) {
  if (order.status != OrderStatus.draft) {
    throw ValidationException(
      'Only draft orders can be edited '
      '(this order is ${order.status.label})',
    );
  }
}

/// Business rule for placing: only a draft order may be placed
/// (draft → placed is the only automatic forward transition).
///
/// Throws [ValidationException] when the order is not a draft.
void ensureOrderPlaceable(Order order) {
  if (order.status != OrderStatus.draft) {
    throw ValidationException(
      'Only draft orders can be placed '
      '(this order is ${order.status.label})',
    );
  }
}

/// Business rule for manual tracking moves: both the current status
/// and the target must be one of the live statuses (placed, ready,
/// delivered). Drafts must be placed first; cancelled orders are
/// terminal. Moves in both directions are allowed so a status set by
/// mistake can be corrected.
///
/// Throws [ValidationException] when either side is outside the live
/// statuses.
void ensureOrderStatusUpdatable(Order order, OrderStatus target) {
  if (!OrderStatus.manual.contains(order.status)) {
    throw ValidationException(
      'Only placed, ready or delivered orders can be updated '
      '(this order is ${order.status.label})',
    );
  }
  if (!OrderStatus.manual.contains(target)) {
    throw ValidationException(
      'Status can only be moved between placed, ready and delivered '
      '(target is ${target.label})',
    );
  }
}

/// Business rule for cancellation: draft, placed and ready orders may
/// be cancelled; delivered orders are final and cancelled orders are
/// terminal.
///
/// Throws [ValidationException] when the order cannot be cancelled.
void ensureOrderCancellable(Order order) {
  if (order.status == OrderStatus.delivered ||
      order.status == OrderStatus.cancelled) {
    throw ValidationException(
      'Only draft, placed or ready orders can be cancelled '
      '(this order is ${order.status.label})',
    );
  }
}

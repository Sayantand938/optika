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

  /// Confirms a draft order (wizard step 5): status draft → confirmed.
  ///
  /// Confirmed orders are permanent records — every later mutation is
  /// rejected (see [ensureOrderEditable]).
  /// Throws [NotFoundException] if the id does not exist,
  /// [ValidationException] if the order is not a draft.
  Future<Order> confirm(String id);

  /// Deletes the order with the given id.
  ///
  /// Draft and confirmed orders may be deleted (see
  /// [ensureOrderDeletable]); cancelled orders are permanent records.
  /// Throws [NotFoundException] if the id does not exist and
  /// [ValidationException] if the order is cancelled.
  Future<void> delete(String id);
}

/// Business rule for deletion: draft and confirmed orders may be
/// deleted; cancelled orders are permanent records (owner decision).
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
/// details, item lines, billing). Once confirmed, an order is a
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

/// Business rule for confirmation: only a draft order may be confirmed
/// (draft → confirmed is the only forward transition; confirmed and
/// cancelled orders cannot be confirmed).
///
/// Throws [ValidationException] when the order is not a draft.
void ensureOrderConfirmable(Order order) {
  if (order.status != OrderStatus.draft) {
    throw ValidationException(
      'Only draft orders can be confirmed '
      '(this order is ${order.status.label})',
    );
  }
}

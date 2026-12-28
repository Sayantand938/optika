import '../errors.dart';
import '../models/order.dart';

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

  /// Validates and applies wizard step 2 (consultation/walk-in +
  /// prescription) to an existing order. Returns the updated record.
  /// Throws [NotFoundException] if the id does not exist.
  Future<Order> updateDetails(String id, OrderDetailsDraft draft);

  /// Deletes the order with the given id.
  ///
  /// Only draft orders may be deleted (see [ensureOrderDeletable]);
  /// confirmed and cancelled orders are permanent records.
  /// Throws [NotFoundException] if the id does not exist and
  /// [ValidationException] if the order is not a draft.
  Future<void> delete(String id);
}

/// Business rule for deletion: only draft orders may be deleted.
///
/// Lives in the engine so every repository implementation (Supabase,
/// in-memory fakes) enforces the same rule (AGENTS.md Rule 6).
/// Throws [ValidationException] when the order is not a draft.
void ensureOrderDeletable(Order order) {
  if (order.status != OrderStatus.draft) {
    throw ValidationException(
      'Only draft orders can be deleted '
      '(this order is ${order.status.label})',
    );
  }
}

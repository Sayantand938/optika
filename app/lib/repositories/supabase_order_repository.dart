import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'dropdown_membership.dart';
import 'order_mappers.dart';
import 'postgrest_errors.dart';

/// Supabase-backed [OrderRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Tables:
/// public.orders and public.order_items (anon access opened by migration
/// 20261228221500_orders_app_access_policies.sql). Item lines cascade
/// on order delete (FK ON DELETE CASCADE).
///
/// Dropdown membership (order_priority, payment_method) is enforced on
/// every write via [requireMembers], replacing the CHECK constraints the
/// dropdown-options migration dropped.
class SupabaseOrderRepository implements OrderRepository {
  static const _orders = 'orders';
  static const _items = 'order_items';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseOrderRepository(this._client, this._dropdowns);

  /// Maps PostgREST failures to engine ValidationExceptions so raw
  /// Postgres internals never reach the UI (AGENTS.md Rule 6).
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on PostgrestException catch (e) {
      // Constraint violations get clean, human-readable messages so raw
      // Postgres internals never reach the UI (AGENTS.md Rule 6).
      final code = postgrestCode(e);
      if (code == '23505') {
        throw ValidationException('That order ID is already taken');
      }
      if (code == '23503') {
        throw ValidationException('Referenced record does not exist');
      }
      rethrowAsValidation(e);
    }
  }

  Future<Order> _orderOrThrow(String id) async {
    final order = await getById(id);
    if (order == null) throw NotFoundException('Order not found: $id');
    return order;
  }

  @override
  Future<List<Order>> list() => _guard(() async {
    final rows = await _client
        .from(_orders)
        .select()
        .order('created_at', ascending: false);
    return rows.map(orderFromRow).toList();
  });

  @override
  Future<Order?> getById(String id) => _guard(() async {
    final row = await _client.from(_orders).select().eq('id', id).maybeSingle();
    return row == null ? null : orderFromRow(row);
  });

  @override
  Future<Order> create(OrderDraft draft) => _guard(() async {
    draft.validate();
    await requireMembers(_dropdowns, {'order_priority': draft.priority});
    final seq = draft.orderSeq ?? await nextSeq(draft.orderPrefix);
    final dup = await _client
        .from(_orders)
        .select('id')
        .eq('order_prefix', draft.orderPrefix)
        .eq('order_seq', seq)
        .maybeSingle();
    if (dup != null) {
      throw ValidationException(
        'Order ${draft.orderPrefix}-$seq already exists',
      );
    }
    final row = await _client
        .from(_orders)
        .insert(orderDraftToRow(draft, seq))
        .select()
        .single();
    return orderFromRow(row);
  });

  @override
  Future<int> nextSeq(String prefix) => _guard(() async {
    final rows = await _client
        .from(_orders)
        .select('order_seq')
        .eq('order_prefix', prefix)
        .order('order_seq', ascending: false)
        .limit(1);
    if (rows.isEmpty) return 1;
    return (rows.first['order_seq'] as int) + 1;
  });

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) =>
      _guard(() async {
        final order = await _orderOrThrow(id);
        ensureOrderEditable(order);
        draft.validate();
        final row = await _client
            .from(_orders)
            .update(orderDetailsToRow(draft))
            .eq('id', id)
            .select()
            .maybeSingle();
        if (row == null) throw NotFoundException('Order not found: $id');
        return orderFromRow(row);
      });

  @override
  Future<List<OrderItem>> listItems(String orderId) => _guard(() async {
    final rows = await _client
        .from(_items)
        .select()
        .eq('order_id', orderId)
        .order('created_at', ascending: true);
    return rows.map(orderItemFromRow).toList();
  });

  @override
  Future<OrderItem> addItem(
    String orderId,
    OrderItemDraft draft,
    double unitPrice,
  ) => _guard(() async {
    final order = await _orderOrThrow(orderId);
    ensureOrderEditable(order);
    draft.validate();
    requireValidUnitPrice(unitPrice);
    final existing = await _client
        .from(_items)
        .select()
        .eq('order_id', orderId)
        .eq('product_type', draft.productType.label)
        .eq('product_id', draft.productId)
        .maybeSingle();
    if (existing != null) {
      // Merge into the existing line: quantities add, the original
      // unit price snapshot is kept (engine contract).
      final merged = (existing['quantity'] as int) + draft.quantity;
      final row = await _client
          .from(_items)
          .update({'quantity': merged})
          .eq('id', existing['id'] as String)
          .select()
          .single();
      return orderItemFromRow(row);
    }
    final row = await _client
        .from(_items)
        .insert(orderItemToRow(orderId, draft, unitPrice))
        .select()
        .single();
    return orderItemFromRow(row);
  });

  @override
  Future<OrderItem> setItemQuantity(
    String orderId,
    String itemId,
    int quantity,
  ) => _guard(() async {
    final order = await _orderOrThrow(orderId);
    ensureOrderEditable(order);
    requirePositiveQuantity(quantity);
    final row = await _client
        .from(_items)
        .update({'quantity': quantity})
        .eq('id', itemId)
        .eq('order_id', orderId)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Order item not found: $itemId');
    }
    return orderItemFromRow(row);
  });

  @override
  Future<void> removeItem(String orderId, String itemId) => _guard(() async {
    final order = await _orderOrThrow(orderId);
    ensureOrderEditable(order);
    final row = await _client
        .from(_items)
        .delete()
        .eq('id', itemId)
        .eq('order_id', orderId)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Order item not found: $itemId');
    }
  });

  @override
  Future<Order> updateBilling(String id, OrderBillingDraft draft) => _guard(
    () async {
      final order = await _orderOrThrow(id);
      ensureOrderEditable(order);
      final total = orderItemsTotal(await listItems(id));
      draft.validate(total);
      await requireMembers(_dropdowns, {'payment_method': draft.paymentMethod});
      final row = await _client
          .from(_orders)
          .update(orderBillingToRow(draft))
          .eq('id', id)
          .select()
          .maybeSingle();
      if (row == null) throw NotFoundException('Order not found: $id');
      return orderFromRow(row);
    },
  );

  @override
  Future<Order> confirm(String id) => _guard(() async {
    final order = await _orderOrThrow(id);
    ensureOrderConfirmable(order);
    final row = await _client
        .from(_orders)
        .update({'status': OrderStatus.confirmed.label})
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) throw NotFoundException('Order not found: $id');
    return orderFromRow(row);
  });

  @override
  Future<void> delete(String id) => _guard(() async {
    final order = await _orderOrThrow(id);
    ensureOrderDeletable(order);
    final row = await _client
        .from(_orders)
        .delete()
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) throw NotFoundException('Order not found: $id');
    // Item lines cascade via the FK (ON DELETE CASCADE).
  });
}

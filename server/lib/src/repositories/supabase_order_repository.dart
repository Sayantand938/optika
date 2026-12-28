import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import '../dropdown_membership.dart';
import '../order_detail_mappers.dart';
import '../order_mappers.dart';
import '../postgrest_errors.dart';

/// Supabase-backed [OrderRepository].
///
/// Uses the service_role key (server-side only, bypasses RLS per the
/// locked-down security posture). Tables: public.orders, public.order_items.
class SupabaseOrderRepository implements OrderRepository {
  static const _table = 'orders';
  static const _itemsTable = 'order_items';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseOrderRepository(this._client, this._dropdowns);

  @override
  Future<List<Order>> list() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    return rows.map(orderFromRow).toList();
  }

  @override
  Future<Order?> getById(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return orderFromRow(row);
  }

  @override
  Future<int> nextSeq(String prefix) async {
    final rows = await _client
        .from(_table)
        .select('order_seq')
        .eq('order_prefix', prefix)
        .order('order_seq', ascending: false)
        .limit(1);
    if (rows.isEmpty) return 1;
    return (rows.first['order_seq'] as int) + 1;
  }

  @override
  Future<Order> create(OrderDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {'order_priority': draft.priority});
    final seq = draft.orderSeq ?? await nextSeq(draft.orderPrefix);
    try {
      final row = await _client
          .from(_table)
          .insert(orderDraftToRow(draft, seq))
          .select()
          .single();
      return orderFromRow(row);
    } on PostgrestException catch (e) {
      if (postgrestCode(e) == '23505') {
        // unique(order_prefix, order_seq) violated
        throw ValidationException(
          'Order ID ${draft.orderPrefix}-$seq already exists',
        );
      }
      rethrow;
    }
  }

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) async {
    final order = await _requireOrder(id);
    ensureOrderEditable(order);
    draft.validate();
    final row = await _client
        .from(_table)
        .update(orderDetailsToRow(draft))
        .eq('id', id)
        .select()
        .single();
    return orderFromRow(row);
  }

  @override
  Future<List<OrderItem>> listItems(String orderId) async {
    final rows = await _client
        .from(_itemsTable)
        .select()
        .eq('order_id', orderId)
        .order('created_at');
    return rows.map(orderItemFromRow).toList();
  }

  @override
  Future<OrderItem> addItem(
    String orderId,
    OrderItemDraft draft,
    double unitPrice,
  ) async {
    final order = await _requireOrder(orderId);
    ensureOrderEditable(order);
    draft.validate();
    requireValidUnitPrice(unitPrice);
    final existing = await _client
        .from(_itemsTable)
        .select()
        .eq('order_id', orderId)
        .eq('product_type', draft.productType.label)
        .eq('product_id', draft.productId)
        .maybeSingle();
    if (existing != null) {
      // Merge: quantities add up, the original unit price is kept.
      final line = orderItemFromRow(existing);
      final row = await _client
          .from(_itemsTable)
          .update({'quantity': line.quantity + draft.quantity})
          .eq('id', line.id)
          .select()
          .single();
      return orderItemFromRow(row);
    }
    final row = await _client
        .from(_itemsTable)
        .insert({
          'order_id': orderId,
          'product_type': draft.productType.label,
          'product_id': draft.productId,
          'quantity': draft.quantity,
          'unit_price': unitPrice,
        })
        .select()
        .single();
    return orderItemFromRow(row);
  }

  @override
  Future<OrderItem> setItemQuantity(
    String orderId,
    String itemId,
    int quantity,
  ) async {
    final order = await _requireOrder(orderId);
    ensureOrderEditable(order);
    requirePositiveQuantity(quantity);
    final line = await _requireItem(orderId, itemId);
    final row = await _client
        .from(_itemsTable)
        .update({'quantity': quantity})
        .eq('id', line.id)
        .select()
        .single();
    return orderItemFromRow(row);
  }

  @override
  Future<void> removeItem(String orderId, String itemId) async {
    final order = await _requireOrder(orderId);
    ensureOrderEditable(order);
    final line = await _requireItem(orderId, itemId);
    await _client.from(_itemsTable).delete().eq('id', line.id);
  }

  @override
  Future<Order> updateBilling(String id, OrderBillingDraft draft) async {
    final order = await _requireOrder(id);
    ensureOrderEditable(order);
    final total = orderItemsTotal(await listItems(id));
    draft.validate(total);
    await requireMembers(_dropdowns, {'payment_method': draft.paymentMethod});
    final row = await _client
        .from(_table)
        .update(orderBillingToRow(draft))
        .eq('id', id)
        .select()
        .single();
    return orderFromRow(row);
  }

  @override
  Future<Order> confirm(String id) async {
    final order = await _requireOrder(id);
    ensureOrderConfirmable(order);
    final row = await _client
        .from(_table)
        .update({'status': OrderStatus.confirmed.label})
        .eq('id', id)
        .select()
        .single();
    return orderFromRow(row);
  }

  @override
  Future<void> delete(String id) async {
    final order = await _requireOrder(id);
    // Draft-only rule lives in the engine and is enforced here.
    ensureOrderDeletable(order);
    await _client.from(_table).delete().eq('id', id);
  }

  Future<Order> _requireOrder(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) {
      throw NotFoundException('Order not found: $id');
    }
    return orderFromRow(row);
  }

  /// Fetches an item line scoped to its order — a line id that belongs
  /// to another order is treated as not found.
  Future<OrderItem> _requireItem(String orderId, String itemId) async {
    final row = await _client
        .from(_itemsTable)
        .select()
        .eq('id', itemId)
        .eq('order_id', orderId)
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Order item not found: $itemId');
    }
    return orderItemFromRow(row);
  }
}

import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import '../order_mappers.dart';
import '../postgrest_errors.dart';

/// Supabase-backed [OrderRepository].
///
/// Uses the service_role key (server-side only, bypasses RLS per the
/// locked-down security posture). Table: public.orders.
class SupabaseOrderRepository implements OrderRepository {
  static const _table = 'orders';

  final SupabaseClient _client;

  SupabaseOrderRepository(this._client);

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
    draft.validate();
    final row = await _client
        .from(_table)
        .update(orderDetailsToRow(draft))
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Order not found: $id');
    }
    return orderFromRow(row);
  }

  @override
  Future<void> delete(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) {
      throw NotFoundException('Order not found: $id');
    }
    // Draft-only rule lives in the engine and is enforced here.
    ensureOrderDeletable(orderFromRow(row));
    await _client.from(_table).delete().eq('id', id);
  }
}

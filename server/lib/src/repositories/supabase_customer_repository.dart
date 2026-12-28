import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import '../dropdown_membership.dart';
import '../mappers.dart';
import '../postgrest_errors.dart';

/// Supabase-backed [CustomerRepository].
///
/// Uses the service_role key (server-side only, bypasses RLS per the
/// locked-down security posture). Table: public.customers.
class SupabaseCustomerRepository implements CustomerRepository {
  static const _table = 'customers';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseCustomerRepository(this._client, this._dropdowns);

  @override
  Future<List<Customer>> list({String? search}) async {
    var builder = _client.from(_table).select();
    final q = _sanitizeSearch(search);
    if (q.isNotEmpty) {
      builder = builder.or(
        'first_name.ilike.%$q%,'
        'last_name.ilike.%$q%,'
        'phone1.ilike.%$q%,'
        'email.ilike.%$q%,'
        'address.ilike.%$q%',
      );
    }
    final rows = await builder.order('created_at');
    return rows.map(customerFromRow).toList();
  }

  @override
  Future<Customer?> getById(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return customerFromRow(row);
  }

  @override
  Future<Customer> create(CustomerDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'age_group': draft.ageGroup,
    });
    final row = await _client
        .from(_table)
        .insert(customerDraftToRow(draft))
        .select()
        .single();
    return customerFromRow(row);
  }

  @override
  Future<Customer> update(String id, CustomerDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'age_group': draft.ageGroup,
    });
    final row = await _client
        .from(_table)
        .update(customerDraftToRow(draft))
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Customer not found: $id');
    }
    return customerFromRow(row);
  }

  @override
  Future<void> delete(String id) async {
    try {
      final row = await _client
          .from(_table)
          .delete()
          .eq('id', id)
          .select()
          .maybeSingle();
      if (row == null) {
        throw NotFoundException('Customer not found: $id');
      }
    } on PostgrestException catch (e) {
      if (postgrestCode(e) == '23503') {
        // orders.customer_id references this customer
        throw ValidationException(
          'Cannot delete this customer — existing orders reference them',
        );
      }
      rethrow;
    }
  }
}

/// Strips characters that would break the PostgREST or() filter syntax.
String _sanitizeSearch(String? search) {
  if (search == null) return '';
  return search.replaceAll(RegExp(r'[%(),\\]'), ' ').trim();
}

import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'dropdown_membership.dart';
import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [CustomerRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.customers (anon access opened by migration
/// 20261228173000_open_client_access_policies.sql).
class SupabaseCustomerRepository implements CustomerRepository {
  static const _table = 'customers';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseCustomerRepository(this._client, this._dropdowns);

  @override
  Future<List<Customer>> list({String? search}) async {
    try {
      var builder = _client.from(_table).select();
      final q = sanitizeSearch(search);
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
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Customer?> getById(String id) async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (row == null) return null;
      return customerFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Customer> create(CustomerDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'age_group': draft.ageGroup,
    });
    try {
      final row = await _client
          .from(_table)
          .insert(customerDraftToRow(draft))
          .select()
          .single();
      return customerFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Customer> update(String id, CustomerDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'age_group': draft.ageGroup,
    });
    try {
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
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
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
        // orders.customer_id / appointments.customer_id reference this
        throw ValidationException(
          'Cannot delete this customer — existing orders or appointments '
          'reference them',
        );
      }
      rethrowAsValidation(e);
    }
  }
}

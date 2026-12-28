import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'dropdown_membership.dart';
import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [ConsultantRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.consultants (anon access opened by migration
/// 20261228173000_open_client_access_policies.sql).
class SupabaseConsultantRepository implements ConsultantRepository {
  static const _table = 'consultants';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseConsultantRepository(this._client, this._dropdowns);

  @override
  Future<List<Consultant>> list({String? search}) async {
    try {
      var builder = _client.from(_table).select();
      final q = sanitizeSearch(search);
      if (q.isNotEmpty) {
        builder = builder.or(
          'first_name.ilike.%$q%,'
          'last_name.ilike.%$q%,'
          'role.ilike.%$q%,'
          'phone1.ilike.%$q%,'
          'email.ilike.%$q%,'
          'address.ilike.%$q%',
        );
      }
      final rows = await builder.order('created_at');
      return rows.map(consultantFromRow).toList();
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Consultant?> getById(String id) async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (row == null) return null;
      return consultantFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Consultant> create(ConsultantDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'role': draft.role,
    });
    try {
      final row = await _client
          .from(_table)
          .insert(consultantDraftToRow(draft))
          .select()
          .single();
      return consultantFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Consultant> update(String id, ConsultantDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'role': draft.role,
    });
    try {
      final row = await _client
          .from(_table)
          .update(consultantDraftToRow(draft))
          .eq('id', id)
          .select()
          .maybeSingle();
      if (row == null) {
        throw NotFoundException('Consultant not found: $id');
      }
      return consultantFromRow(row);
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
        throw NotFoundException('Consultant not found: $id');
      }
    } on PostgrestException catch (e) {
      if (postgrestCode(e) == '23503') {
        // orders.consultant_id / appointments.consultant_id reference this
        throw ValidationException(
          'Cannot delete this consultant — existing orders or appointments '
          'reference them',
        );
      }
      rethrowAsValidation(e);
    }
  }
}

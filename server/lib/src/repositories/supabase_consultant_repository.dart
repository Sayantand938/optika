import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import '../dropdown_membership.dart';
import '../mappers.dart';
import '../postgrest_errors.dart';

/// Supabase-backed [ConsultantRepository].
///
/// Uses the service_role key (server-side only, bypasses RLS per the
/// locked-down security posture). Table: public.consultants.
class SupabaseConsultantRepository implements ConsultantRepository {
  static const _table = 'consultants';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseConsultantRepository(this._client, this._dropdowns);

  @override
  Future<List<Consultant>> list({String? search}) async {
    var builder = _client.from(_table).select();
    final q = _sanitizeSearch(search);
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
  }

  @override
  Future<Consultant?> getById(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return consultantFromRow(row);
  }

  @override
  Future<Consultant> create(ConsultantDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'role': draft.role,
    });
    final row = await _client
        .from(_table)
        .insert(consultantDraftToRow(draft))
        .select()
        .single();
    return consultantFromRow(row);
    }

  @override
  Future<Consultant> update(String id, ConsultantDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'salutation': draft.salutation,
      'gender': draft.gender,
      'role': draft.role,
    });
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
        // orders.consultant_id references this consultant
        throw ValidationException(
          'Cannot delete this consultant — existing orders reference them',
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

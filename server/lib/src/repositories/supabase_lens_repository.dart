import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import '../dropdown_membership.dart';
import '../product_mappers.dart';

/// Supabase-backed [LensRepository].
///
/// Uses the service_role key (server-side only, bypasses RLS per the
/// locked-down security posture). Table: public.lenses.
class SupabaseLensRepository implements LensRepository {
  static const _table = 'lenses';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseLensRepository(this._client, this._dropdowns);

  @override
  Future<List<Lens>> list({String? search}) async {
    var builder = _client.from(_table).select();
    final q = _sanitizeSearch(search);
    if (q.isNotEmpty) {
      builder = builder.or(
        'brand_name.ilike.%$q%,'
        'model_code.ilike.%$q%,'
        'lens_type.ilike.%$q%,'
        'lens_material.ilike.%$q%,'
        'lens_coating.ilike.%$q%',
      );
    }
    final rows = await builder.order('created_at');
    return rows.map(lensFromRow).toList();
  }

  @override
  Future<Lens?> getById(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return lensFromRow(row);
  }

  @override
  Future<Lens> create(LensDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, _dropdownFields(draft));
    final row = await _client
        .from(_table)
        .insert(lensDraftToRow(draft))
        .select()
        .single();
    return lensFromRow(row);
  }

  @override
  Future<Lens> update(String id, LensDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, _dropdownFields(draft));
    final row = await _client
        .from(_table)
        .update(lensDraftToRow(draft))
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Lens not found: $id');
    }
    return lensFromRow(row);
  }

  @override
  Future<void> delete(String id) async {
    final row = await _client
        .from(_table)
        .delete()
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Lens not found: $id');
    }
  }
}

/// Strips characters that would break the PostgREST or() filter syntax.
String _sanitizeSearch(String? search) {
  if (search == null) return '';
  return search.replaceAll(RegExp(r'[%(),\\]'), ' ').trim();
}

/// The dropdown fields of a lens draft, keyed for membership checks.
Map<String, String> _dropdownFields(LensDraft d) => {
      'lens_type': d.lensType,
      'lens_material': d.lensMaterial,
      'lens_coating': d.lensCoating,
    };

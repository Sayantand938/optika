import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import '../dropdown_membership.dart';
import '../product_mappers.dart';

/// Supabase-backed [FrameRepository].
///
/// Uses the service_role key (server-side only, bypasses RLS per the
/// locked-down security posture). Table: public.frames.
class SupabaseFrameRepository implements FrameRepository {
  static const _table = 'frames';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseFrameRepository(this._client, this._dropdowns);

  @override
  Future<List<Frame>> list({String? search}) async {
    var builder = _client.from(_table).select();
    final q = _sanitizeSearch(search);
    if (q.isNotEmpty) {
      builder = builder.or(
        'brand_name.ilike.%$q%,'
        'model_code.ilike.%$q%,'
        'size.ilike.%$q%,'
        'frame_category.ilike.%$q%,'
        'gender.ilike.%$q%,'
        'frame_material.ilike.%$q%,'
        'frame_shape.ilike.%$q%,'
        'frame_color.ilike.%$q%,'
        'warranty.ilike.%$q%',
      );
    }
    final rows = await builder.order('created_at');
    return rows.map(frameFromRow).toList();
  }

  @override
  Future<Frame?> getById(String id) async {
    final row =
        await _client.from(_table).select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return frameFromRow(row);
  }

  @override
  Future<Frame> create(FrameDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, _dropdownFields(draft));
    final row = await _client
        .from(_table)
        .insert(frameDraftToRow(draft))
        .select()
        .single();
    return frameFromRow(row);
  }

  @override
  Future<Frame> update(String id, FrameDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, _dropdownFields(draft));
    final row = await _client
        .from(_table)
        .update(frameDraftToRow(draft))
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotFoundException('Frame not found: $id');
    }
    return frameFromRow(row);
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
      throw NotFoundException('Frame not found: $id');
    }
  }
}

/// Strips characters that would break the PostgREST or() filter syntax.
String _sanitizeSearch(String? search) {
  if (search == null) return '';
  return search.replaceAll(RegExp(r'[%(),\\]'), ' ').trim();
}

/// The dropdown fields of a frame draft, keyed for membership checks.
Map<String, String> _dropdownFields(FrameDraft d) => {
      'frame_category': d.frameCategory,
      'gender': d.gender,
      'frame_material': d.frameMaterial,
      'frame_shape': d.frameShape,
      'frame_color': d.frameColor,
      'warranty': d.warranty,
    };

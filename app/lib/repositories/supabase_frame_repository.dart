import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'dropdown_membership.dart';
import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [FrameRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.frames (anon access opened by migration
/// 20261228173000_open_client_access_policies.sql).
class SupabaseFrameRepository implements FrameRepository {
  static const _table = 'frames';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseFrameRepository(this._client, this._dropdowns);

  @override
  Future<List<Frame>> list({String? search}) async {
    try {
      var builder = _client.from(_table).select();
      final q = sanitizeSearch(search);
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
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Frame?> getById(String id) async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (row == null) return null;
      return frameFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Frame> create(FrameDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'frame_category': draft.frameCategory,
      'gender': draft.gender,
      'frame_material': draft.frameMaterial,
      'frame_shape': draft.frameShape,
      'frame_color': draft.frameColor,
      'warranty': draft.warranty,
    });
    try {
      final row = await _client
          .from(_table)
          .insert(frameDraftToRow(draft))
          .select()
          .single();
      return frameFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Frame> update(String id, FrameDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'frame_category': draft.frameCategory,
      'gender': draft.gender,
      'frame_material': draft.frameMaterial,
      'frame_shape': draft.frameShape,
      'frame_color': draft.frameColor,
      'warranty': draft.warranty,
    });
    try {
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
        throw NotFoundException('Frame not found: $id');
      }
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }
}

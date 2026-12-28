import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [LensRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.lenses (anon access opened by migration
/// 20261228173000_open_client_access_policies.sql).
class SupabaseLensRepository implements LensRepository {
  static const _table = 'lenses';

  final SupabaseClient _client;

  SupabaseLensRepository(this._client);

  @override
  Future<List<Lens>> list({String? search}) async {
    try {
      var builder = _client.from(_table).select();
      final q = sanitizeSearch(search);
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
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Lens?> getById(String id) async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (row == null) return null;
      return lensFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Lens> create(LensDraft draft) async {
    draft.validate();
    try {
      final row = await _client
          .from(_table)
          .insert(lensDraftToRow(draft))
          .select()
          .single();
      return lensFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Lens> update(String id, LensDraft draft) async {
    draft.validate();
    try {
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
        throw NotFoundException('Lens not found: $id');
      }
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }
}

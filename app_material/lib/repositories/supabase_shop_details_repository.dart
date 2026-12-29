import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [ShopDetailsRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.shop_details — a singleton row (id = true) created by
/// migration 20261229170000_shop_details.sql.
class SupabaseShopDetailsRepository implements ShopDetailsRepository {
  static const _table = 'shop_details';

  final SupabaseClient _client;

  SupabaseShopDetailsRepository(this._client);

  @override
  Future<ShopDetails?> get() async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', true)
          .maybeSingle();
      if (row == null) return null;
      return shopDetailsFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<ShopDetails> save(ShopDetailsDraft draft) async {
    draft.validate();
    try {
      final row = await _client
          .from(_table)
          .upsert({
            'id': true,
            ...shopDetailsDraftToRow(draft),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
      return shopDetailsFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }
}

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_shop_details.dart';
import '../repositories/in_memory_shop_details_repository.dart';
import '../repositories/supabase_shop_details_repository.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [ShopDetailsRepository] contract — Supabase direct when configured
/// (--dart-define), in-memory seeded with mock data otherwise (the
/// same pattern as the other entities).
final shopDetailsRepositoryProvider = Provider<ShopDetailsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) return SupabaseShopDetailsRepository(client);
  return InMemoryShopDetailsRepository(seed: mockShopDetails);
});

/// The shop details singleton, loaded and mutated through the engine
/// contract. Null data = no details saved yet (the form starts empty).
class ShopDetailsNotifier extends AsyncNotifier<ShopDetails?> {
  @override
  Future<ShopDetails?> build() =>
      ref.watch(shopDetailsRepositoryProvider).get();

  Future<ShopDetails> save(ShopDetailsDraft draft) async {
    final saved =
        await ref.read(shopDetailsRepositoryProvider).save(draft);
    state = AsyncData(saved);
    return saved;
  }
}

final shopDetailsProvider =
    AsyncNotifierProvider<ShopDetailsNotifier, ShopDetails?>(
      ShopDetailsNotifier.new,
    );

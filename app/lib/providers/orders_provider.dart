import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/in_memory_order_repository.dart';
import '../repositories/supabase_order_repository.dart';
import 'dropdown_options_provider.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [OrderRepository] contract. The Flutter app imports the engine
/// directly and talks to Supabase itself — it never calls the server
/// HTTP API (project AGENTS.md). When no Supabase config is provided
/// at build time (--dart-define), falls back to the in-memory
/// implementation (tests, design-time runs).
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseOrderRepository(
      client,
      ref.watch(dropdownOptionRepositoryProvider),
    );
  }
  return InMemoryOrderRepository();
});

/// Shared order list state, loaded through the engine's
/// [OrderRepository] contract (async). Mutations go through the
/// repository directly; call [OrdersNotifier.refresh] to reload.
class OrdersNotifier extends AsyncNotifier<List<Order>> {
  @override
  Future<List<Order>> build() => ref.watch(orderRepositoryProvider).list();

  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      state = AsyncData(await ref.read(orderRepositoryProvider).list());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);

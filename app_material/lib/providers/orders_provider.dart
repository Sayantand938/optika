import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_orders.dart';
import '../repositories/in_memory_order_repository.dart';
import 'async_value_x.dart';

/// The app-side persistence implementation behind the engine's
/// [OrderRepository] contract. In-memory seeded with mock data for
/// now — TODO: add the Supabase-backed implementation and switch on
/// the Supabase client provider like the other entities when order
/// persistence lands. Providers and screens depend only on the
/// engine contract, so that swap is isolated to this file.
final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => InMemoryOrderRepository(
    seedOrders: mockOrders,
    seedItems: mockOrderItems,
  ),
);

/// Shared order list state, loaded through the engine's
/// [OrderRepository] contract (async, newest first).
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

/// Looks up a single order by id; null while loading or when missing.
final orderByIdProvider = Provider.family<Order?, String>((ref, id) {
  final orders = ref.watch(ordersProvider).dataOrEmpty;
  for (final o in orders) {
    if (o.id == id) return o;
  }
  return null;
});

/// The item lines of one order.
final orderItemsProvider = FutureProvider.family<List<OrderItem>, String>(
  (ref, orderId) =>
      ref.watch(orderRepositoryProvider).listItems(orderId),
);

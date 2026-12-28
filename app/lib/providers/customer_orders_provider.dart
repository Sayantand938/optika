import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'orders_provider.dart';

/// One row of the customer order-history timeline: the order plus the
/// derived item count (total quantity across all lines — pieces
/// bought, not line count) and total (the Order record itself carries
/// no items — they live behind [OrderRepository.listItems]).
class CustomerOrderEntry {
  final Order order;
  final int itemCount;
  final double total;

  const CustomerOrderEntry({
    required this.order,
    required this.itemCount,
    required this.total,
  });
}

/// Order-history data for one customer — the shared orders list
/// filtered client-side (deliberately NO engine contract change:
/// small-shop volume; revisit as `listByCustomer` on the
/// OrderRepository contract if volume grows), newest first, with each
/// order's total quantity and total fetched in parallel.
///
/// Watches [ordersProvider], so the timeline refreshes automatically
/// when the orders list reloads (e.g. after the wizard closes).
final customerOrdersProvider =
    FutureProvider.family<List<CustomerOrderEntry>, String>((
      ref,
      customerId,
    ) async {
      try {
        final orders = await ref.watch(ordersProvider.future);
        final repo = ref.watch(orderRepositoryProvider);
        final mine = orders.where((o) => o.customerId == customerId).toList()
          ..sort((a, b) {
            final byDate = b.orderDate.compareTo(a.orderDate);
            return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
          });
        return await Future.wait(
          mine.map((order) async {
            final items = await repo.listItems(order.id);
            return CustomerOrderEntry(
              order: order,
              itemCount: items.fold(0, (sum, i) => sum + i.quantity),
              total: orderItemsTotal(items),
            );
          }),
        );
      } catch (e, st) {
        // Rule 6: log the full error internally at the source (once
        // per load attempt); the UI only ever sees the clean message.
        developer.log('customer orders load failed', error: e, stackTrace: st);
        rethrow;
      }
    });

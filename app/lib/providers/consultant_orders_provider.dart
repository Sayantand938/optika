import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'customers_provider.dart';
import 'orders_provider.dart';

/// One row of the consultant order-history timeline: the order plus the
/// customer's display name and the derived item count (total quantity
/// across all lines — pieces, not line count) and total (the Order
/// record itself carries no items — they live behind
/// [OrderRepository.listItems]).
class ConsultantOrderEntry {
  final Order order;
  final String customerName;
  final int itemCount;
  final double total;

  const ConsultantOrderEntry({
    required this.order,
    required this.customerName,
    required this.itemCount,
    required this.total,
  });
}

/// Order-history data for one consultant — the shared orders list
/// filtered client-side (deliberately NO engine contract change:
/// small-shop volume; revisit as `listByConsultant` on the
/// OrderRepository contract if volume grows), newest first, with each
/// order's customer name, total quantity and total fetched in parallel.
/// Orders without a consultant (walk-ins, step-1 drafts) never match.
///
/// Watches [ordersProvider] and [customersProvider], so the timeline
/// refreshes automatically when either list reloads. Mirrors
/// [customerOrdersProvider] on the customer preview side.
final consultantOrdersProvider =
    FutureProvider.family<List<ConsultantOrderEntry>, String>((
      ref,
      consultantId,
    ) async {
      try {
        final orders = await ref.watch(ordersProvider.future);
        final customers = await ref.watch(customersProvider.future);
        final repo = ref.watch(orderRepositoryProvider);
        final names = {
          for (final c in customers)
            c.id: '${c.salutation} ${c.firstName} ${c.lastName}',
        };
        final mine =
            orders.where((o) => o.consultantId == consultantId).toList()
              ..sort((a, b) {
                final byDate = b.orderDate.compareTo(a.orderDate);
                return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
              });
        return await Future.wait(
          mine.map((order) async {
            final items = await repo.listItems(order.id);
            return ConsultantOrderEntry(
              order: order,
              customerName: names[order.customerId] ?? 'Unknown customer',
              itemCount: items.fold(0, (sum, i) => sum + i.quantity),
              total: orderItemsTotal(items),
            );
          }),
        );
      } catch (e, st) {
        // Rule 6: log the full error internally at the source (once
        // per load attempt); the UI only ever sees the clean message.
        developer.log(
          'consultant orders load failed',
          error: e,
          stackTrace: st,
        );
        rethrow;
      }
    });

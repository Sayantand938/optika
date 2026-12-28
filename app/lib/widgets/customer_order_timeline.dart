import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customer_orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/order_format.dart';
import 'order_priority_pill.dart';
import 'order_status_pill.dart';

/// Vertical order-history timeline for the customer preview screen:
/// a dot-and-line rail down the left, each entry showing the order
/// number with status/priority pills and a
/// date · item-count · total summary line. Entries come from
/// [customerOrdersProvider] (already filtered to [customerId] and
/// sorted newest first).
class CustomerOrderTimeline extends ConsumerWidget {
  final String customerId;

  const CustomerOrderTimeline({super.key, required this.customerId});

  /// yyyy-MM-dd, formatted manually (no intl dependency) — same
  /// pattern as OrderStepConsultation._formatDate.
  static String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Rail dot color by status: confirmed green, cancelled red,
  /// everything else neutral.
  static Color _dotColor(OrderStatus status) {
    if (status == OrderStatus.confirmed) return AppColors.green400;
    if (status == OrderStatus.cancelled) return AppColors.red400;
    return AppColors.neutral500;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(customerOrdersProvider(customerId));
    if (orders.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (orders.hasError) {
      return Text(
        'Failed to load the order history',
        style: TextStyle(fontSize: 14, color: AppColors.neutral400),
      );
    }
    final entries = orders.dataOrEmpty;
    if (entries.isEmpty) {
      return Text(
        'No orders yet.',
        style: TextStyle(fontSize: 14, color: AppColors.neutral500),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++)
          _buildEntry(entries[i], isLast: i == entries.length - 1),
      ],
    );
  }

  /// One timeline entry: rail (dot + connecting line except on the
  /// last entry) beside the order summary content.
  Widget _buildEntry(CustomerOrderEntry entry, {required bool isLast}) {
    final order = entry.order;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _dotColor(order.status),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              if (!isLast)
                Expanded(child: Container(width: 2, color: AppColors.navy800)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        order.orderNumber,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.neutral100,
                        ),
                      ),
                      const Spacer(),
                      OrderStatusPill(status: order.status),
                      const SizedBox(width: 8),
                      OrderPriorityPill(priority: order.priority),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(order.orderDate)} · ${entry.itemCount} '
                    '${entry.itemCount == 1 ? 'item' : 'items'} · '
                    '${formatINR(entry.total)}',
                    style: TextStyle(fontSize: 13, color: AppColors.neutral400),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

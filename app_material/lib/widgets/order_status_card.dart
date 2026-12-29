import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/orders_provider.dart';
import '../utils/format.dart';
import 'status_pill.dart';

/// Order preview → order tracking: the manual status moves between
/// the live statuses (placed → ready → delivered, and backward to
/// correct a mistake). Hidden for drafts (must be placed first) and
/// cancelled orders (terminal). The engine enforces the rules
/// (ensureOrderStatusUpdatable); the card only offers legal moves.
class OrderStatusCard extends ConsumerWidget {
  const OrderStatusCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!OrderStatus.manual.contains(order.status)) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Order tracking', style: text.titleMedium),
                ),
                StatusPill(
                  label: formatCapitalized(order.status.label),
                  showDot: true,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Move the order along as it is prepared and handed over.',
              style: text.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (order.status == OrderStatus.placed)
                  FilledButton.icon(
                    onPressed: () => _move(context, ref, OrderStatus.ready),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Mark Ready'),
                  ),
                if (order.status == OrderStatus.ready) ...[
                  FilledButton.icon(
                    onPressed: () =>
                        _move(context, ref, OrderStatus.delivered),
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: const Text('Mark Delivered'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _move(context, ref, OrderStatus.placed),
                    icon: const Icon(Icons.undo),
                    label: const Text('Back to Placed'),
                  ),
                ],
                if (order.status == OrderStatus.delivered)
                  OutlinedButton.icon(
                    onPressed: () => _move(context, ref, OrderStatus.ready),
                    icon: const Icon(Icons.undo),
                    label: const Text('Back to Ready'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Applies a manual status move through the engine contract and
  /// refreshes the shared orders list; rule violations surface as a
  /// SnackBar with the engine's message.
  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    OrderStatus target,
  ) async {
    try {
      await ref.read(orderRepositoryProvider).updateStatus(order.id, target);
      ref.invalidate(ordersProvider);
    } on ValidationException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

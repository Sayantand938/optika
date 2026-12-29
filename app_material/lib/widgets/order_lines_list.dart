import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';

/// Current order lines for wizard step 3 — each line shows the product
/// name, quantity stepper, line total, and a remove button. Frame
/// and lens lines render from their embedded snapshots; the catalogue
/// lookup is only a fallback for legacy lines. Stock M3 widgets only.
/// Embedded (no Scaffold).
class OrderLinesList extends ConsumerWidget {
  final List<OrderItem> items;
  final List<Lens> lenses;
  final bool submitting;
  final Future<void> Function(String itemId, int quantity) onSetQuantity;
  final Future<void> Function(String itemId) onRemove;

  const OrderLinesList({
    super.key,
    required this.items,
    required this.lenses,
    required this.submitting,
    required this.onSetQuantity,
    required this.onRemove,
  });

  String _productName(OrderItem item) {
    if (item.productType == OrderItemType.frame) {
      final f = item.frame;
      return f == null ? 'Frame' : '${f.brandName} ${f.modelCode}';
    }
    final snapshot = item.lens;
    if (snapshot != null) {
      return '${snapshot.brandName} ${snapshot.modelCode}';
    }
    for (final l in lenses) {
      if (l.id == item.productId) return '${l.brandName} ${l.modelCode}';
    }
    return item.productId ?? 'Lens';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Text(
        'No items yet — add a frame, a lens, or both.',
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in items) _lineRow(context, item),
        const Divider(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total', style: text.titleMedium),
            Text(
              formatInr(orderItemsTotal(items)),
              style: text.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _lineRow(BuildContext context, OrderItem item) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _productName(item),
                  style: text.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item.productType.label,
                  style: text.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove, size: 18),
            tooltip: 'Decrease quantity',
            onPressed: submitting || item.quantity <= 1
                ? null
                : () => onSetQuantity(item.id, item.quantity - 1),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 24,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 18),
            tooltip: 'Increase quantity',
            onPressed: submitting
                ? null
                : () => onSetQuantity(item.id, item.quantity + 1),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 72,
            child: Text(
              formatInr(item.lineTotal),
              textAlign: TextAlign.right,
              style: text.bodyMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            tooltip: 'Remove line',
            onPressed: submitting ? null : () => onRemove(item.id),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

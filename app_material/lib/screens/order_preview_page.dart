import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/orders_provider.dart';
import '../utils/format.dart';
import '../utils/order_item_display.dart';
import '../widgets/order_hero_card.dart';
import '../widgets/order_preview_kebab.dart';
import '../widgets/order_status_card.dart';
import '../widgets/prescription_card.dart';

/// Order preview — watches the shared orders provider by id, so
/// status changes reflect immediately. Actions live in
/// [OrderPreviewKebab] (edit, share PDF, cancel, delete) and the
/// manual tracking moves in [OrderStatusCard].
class OrderPreviewPage extends ConsumerWidget {
  const OrderPreviewPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order')),
        body: const Center(child: Text('Order not found')),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final customer = ref.watch(customerByIdProvider(order.customerId));
    final consultant = ref.watch(
      consultantByIdProvider(order.consultantId ?? ''),
    );
    final lenses = ref.watch(lensesProvider).dataOrEmpty;
    final itemsAsync = ref.watch(orderItemsProvider(order.id));

    final customerName = customer == null
        ? '—'
        : formatPersonName(
            customer.salutation,
            customer.firstName,
            customer.lastName,
          );
    final initials = customer == null
        ? '?'
        : '${customer.firstName.isNotEmpty ? customer.firstName[0] : ''}'
            '${customer.lastName.isNotEmpty ? customer.lastName[0] : ''}';
    final consultantName = consultant == null
        ? 'Walk-in'
        : formatPersonName(
            consultant.salutation,
            consultant.firstName,
            consultant.lastName,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(order.orderNumber),
        actions: [
          OrderPreviewKebab(order: order),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OrderHeroCard(
            orderNumber: order.orderNumber,
            orderDate: order.orderDate,
            customerName: customerName,
            initials: initials,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _row(context, 'Status', formatCapitalized(order.status.label)),
                _row(context, 'Priority', formatCapitalized(order.priority)),
                _row(context, 'Order Date', formatDate(order.orderDate)),
                _row(context, 'Customer', customerName),
                _row(context, 'Consultant', consultantName),
                if (order.consultationDate != null)
                  _row(
                    context,
                    'Consultation',
                    formatDate(order.consultationDate!),
                  ),
                _row(context, 'Payment', order.paymentMethod ?? '—'),
                if (order.notes != null)
                  _row(context, 'Notes', order.notes!),
              ],
            ),
          ),
          if (OrderStatus.manual.contains(order.status)) ...[
            const SizedBox(height: 12),
            OrderStatusCard(order: order),
          ],
          if (order.prescription != null) ...[
            const SizedBox(height: 12),
            PrescriptionCard(rx: order.prescription!),
          ],
          const SizedBox(height: 12),
          Card(
            child: itemsAsync.when(
              data: (items) {
                final itemsTotal = orderItemsTotal(items);
                final total = itemsTotal - order.discount;
                return Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        title: Text(
                          '${formatCapitalized(item.productType.label)} — '
                          '${orderItemDisplayName(item, lenses)}',
                        ),
                        subtitle: Text(
                          'Qty ${item.quantity} × '
                          '${formatInr(item.unitPrice)}',
                        ),
                        trailing: Text(
                          formatInr(item.unitPrice * item.quantity),
                        ),
                      ),
                    const Divider(height: 1),
                    _row(context, 'Items Total', formatInr(itemsTotal)),
                    _row(context, 'Discount', formatInr(order.discount)),
                    _row(context, 'Total', formatInr(total)),
                    _row(context, 'Advance', formatInr(order.advance)),
                    _row(
                      context,
                      'Balance',
                      formatInr(total - order.advance),
                    ),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, st) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Could not load items',
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        label,
        style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: Text(value, style: text.bodyLarge),
    );
  }
}

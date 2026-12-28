import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/frames_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/orders_provider.dart';
import '../utils/format.dart';
import '../utils/order_pdf_export.dart';
import '../widgets/hero_card.dart';
import '../widgets/rounded_avatar.dart';

/// Order preview — watches the shared orders provider by id, so
/// status changes reflect immediately. Kebab menu: Share PDF (builds
/// the A4 document via the engine and opens the platform share
/// sheet). The order wizard arrives in its own leg.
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
    final textTheme = Theme.of(context).textTheme;
    final customer = ref.watch(customerByIdProvider(order.customerId));
    final consultant = ref.watch(
      consultantByIdProvider(order.consultantId ?? ''),
    );
    final frames = ref.watch(framesProvider).dataOrEmpty;
    final lenses = ref.watch(lensesProvider).dataOrEmpty;
    final itemsAsync = ref.watch(orderItemsProvider(order.id));

    String personName(String salutation, String first, String last) =>
        '$salutation $first $last';

    final customerName = customer == null
        ? '—'
        : personName(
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
        : personName(
            consultant.salutation,
            consultant.firstName,
            consultant.lastName,
          );

    String productName(OrderItem item) {
      if (item.productType == OrderItemType.frame) {
        for (final f in frames) {
          if (f.id == item.productId) {
            return '${f.brandName} ${f.modelCode}';
          }
        }
      } else {
        for (final l in lenses) {
          if (l.id == item.productId) {
            return '${l.brandName} ${l.modelCode}';
          }
        }
      }
      return item.productId;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(order.orderNumber),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More actions',
            icon: const Icon(Icons.more_vert),
            onSelected: (action) {
              if (action == 'share_pdf') {
                exportOrderPdf(ref, context, order.id);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'share_pdf',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.picture_as_pdf_outlined, size: 20),
                    SizedBox(width: 12),
                    Text('Share PDF'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroCard(
            child: Row(
              children: [
                RoundedAvatar(text: initials, size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$customerName · ${formatDate(order.orderDate)}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _row(context, 'Status', _capitalized(order.status.label)),
                _row(context, 'Priority', _capitalized(order.priority)),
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
                          '${item.productType.label} — '
                          '${productName(item)}',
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

  static String _capitalized(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

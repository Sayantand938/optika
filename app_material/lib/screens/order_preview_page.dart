import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/orders_provider.dart';
import '../utils/format.dart';
import '../utils/order_pdf_export.dart';
import '../widgets/hero_card.dart';
import '../widgets/prescription_card.dart';
import '../widgets/rounded_avatar.dart';
import 'order_wizard_page.dart';

/// Order preview — watches the shared orders provider by id, so
/// status changes reflect immediately. Kebab: Edit order (drafts),
/// Share PDF, Delete (drafts + confirmed; cancelled get a SnackBar).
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

    String productName(OrderItem item) {
      if (item.productType == OrderItemType.frame) {
        final f = item.frame;
        return f == null ? 'Frame' : '${f.brandName} ${f.modelCode}';
      }
      final snapshot = item.lens;
      if (snapshot != null) {
        return '${snapshot.brandName} ${snapshot.modelCode}';
      }
      for (final l in lenses) {
        if (l.id == item.productId) {
          return '${l.brandName} ${l.modelCode}';
        }
      }
      return item.productId ?? 'Lens';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(order.orderNumber),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More actions',
            icon: const Icon(Icons.more_vert),
            onSelected: (action) {
              switch (action) {
                case 'edit':
                  _editOrder(context, ref, order);
                case 'share_pdf':
                  exportOrderPdf(ref, context, order.id);
                case 'delete':
                  _confirmDelete(context, ref, order);
              }
            },
            itemBuilder: (context) => [
              _menuItem('edit', Icons.edit_outlined, 'Edit order'),
              _menuItem(
                'share_pdf',
                Icons.picture_as_pdf_outlined,
                'Share PDF',
              ),
              _menuItem('delete', Icons.delete_outline, 'Delete'),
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

  /// One kebab menu item: icon + label row.
  PopupMenuItem<String> _menuItem(String value, IconData icon, String label) =>
      PopupMenuItem(
        value: value,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      );

  /// Opens the wizard in edit mode (drafts only; others get a SnackBar).
  void _editOrder(BuildContext context, WidgetRef ref, Order order) {
    if (order.status != OrderStatus.draft) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Only draft orders can be edited '
            '(this order is ${order.status.label})'),
      ));
      return;
    }
    ref.read(orderWizardProvider.notifier).loadForEdit(order);
    ref.read(orderConsultationProvider.notifier).loadFromOrder(order);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const OrderWizardPage()),
    );
  }

  /// Deletes an order after confirmation, then pops to the list.
  /// Cancelled orders show the engine's rule as a SnackBar.
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Order order,
  ) async {
    if (order.status == OrderStatus.cancelled) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Cancelled orders cannot be deleted '
            '(this order is ${order.status.label})'),
      ));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete order?'),
        content: Text('Order ${order.orderNumber} will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(orderRepositoryProvider).delete(order.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    ref.invalidate(ordersProvider);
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

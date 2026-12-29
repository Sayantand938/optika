import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/order_billing_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/orders_provider.dart';
import '../screens/order_wizard_page.dart';
import '../utils/order_pdf_export.dart';

/// Order preview kebab menu: Edit order (drafts only), Share PDF,
/// Cancel order (draft/placed/ready) and Delete (everything except
/// cancelled). Illegal actions surface the engine rule's message as
/// a SnackBar, like the rest of the preview flows.
class OrderPreviewKebab extends ConsumerWidget {
  const OrderPreviewKebab({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'More actions',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) {
        switch (action) {
          case 'edit':
            _editOrder(context, ref);
          case 'share_pdf':
            exportOrderPdf(ref, context, order.id);
          case 'cancel':
            _confirmCancel(context, ref);
          case 'delete':
            _confirmDelete(context, ref);
        }
      },
      itemBuilder: (context) => [
        _menuItem('edit', Icons.edit_outlined, 'Edit order'),
        _menuItem('share_pdf', Icons.picture_as_pdf_outlined, 'Share PDF'),
        _menuItem('cancel', Icons.cancel_outlined, 'Cancel order'),
        _menuItem('delete', Icons.delete_outline, 'Delete'),
      ],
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
  void _editOrder(BuildContext context, WidgetRef ref) {
    if (order.status != OrderStatus.draft) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Only draft orders can be edited '
            '(this order is ${order.status.label})'),
      ));
      return;
    }
    ref.read(orderWizardProvider.notifier).loadForEdit(order);
    ref.read(orderConsultationProvider.notifier).loadFromOrder(order);
    ref.read(orderBillingProvider.notifier).loadFromOrder(order);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const OrderWizardPage()),
    );
  }

  /// Cancels the order after confirmation (draft/placed/ready only;
  /// delivered and cancelled orders get the engine rule as a SnackBar).
  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    try {
      ensureOrderCancellable(order);
    } on ValidationException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text(
          'Order ${order.orderNumber} will be marked as cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep order'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(orderRepositoryProvider).cancel(order.id);
    ref.invalidate(ordersProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order ${order.orderNumber} cancelled')),
    );
  }

  /// Deletes an order after confirmation, then pops to the list.
  /// Cancelled orders show the engine's rule as a SnackBar.
  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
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
}

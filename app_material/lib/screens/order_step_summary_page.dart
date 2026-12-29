import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/wizard_items_provider.dart';
import '../utils/format.dart';
import '../utils/order_item_display.dart';
import '../widgets/prescription_card.dart';

/// Wizard step 5 'Summary' — a read-only recap of the whole order
/// (header, consultation, prescription, item lines, billing) read
/// fresh from the repository, with the Save Order button that
/// confirms the draft through the engine contract (draft →
/// confirmed) and pops back to the orders list.
class OrderStepSummaryPage extends ConsumerWidget {
  const OrderStepSummaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(orderWizardProvider);
    final billing = ref.watch(orderBillingProvider);
    final draftId = wizard.draftId;
    final order =
        draftId == null ? null : ref.watch(orderByIdProvider(draftId));
    final items = ref.watch(wizardItemsProvider).items;
    final lenses = ref.watch(lensesProvider).dataOrEmpty;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (order == null) {
      return Center(
        child: Text(
          'Loading summary…',
          style: text.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }

    final customer = ref.watch(customerByIdProvider(order.customerId));
    final consultant = ref.watch(
      consultantByIdProvider(order.consultantId ?? ''),
    );
    final customerName = customer == null
        ? '—'
        : formatPersonName(
            customer.salutation,
            customer.firstName,
            customer.lastName,
          );
    final consultantName = consultant == null
        ? 'Walk-in'
        : formatPersonName(
            consultant.salutation,
            consultant.firstName,
            consultant.lastName,
          );
    final itemsTotal = orderItemsTotal(items);
    final balance =
        orderBalanceDue(itemsTotal, order.discount, order.advance);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              _row(context, 'Order', order.orderNumber),
              _row(context, 'Customer', customerName),
              _row(context, 'Date', formatDate(order.orderDate)),
              _row(
                context,
                'Priority',
                formatCapitalized(order.priority),
              ),
              _row(context, 'Consultant', consultantName),
              _row(
                context,
                'Payment',
                order.paymentMethod ?? '—',
              ),
            ],
          ),
        ),
        if (order.prescription != null) ...[
          const SizedBox(height: 12),
          PrescriptionCard(rx: order.prescription!),
        ],
        const SizedBox(height: 12),
        Card(
          child: Column(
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
                  trailing: Text(formatInr(item.lineTotal)),
                ),
              const Divider(height: 1),
              _row(context, 'Items Total', formatInr(itemsTotal)),
              _row(context, 'Discount', formatInr(order.discount)),
              _row(context, 'Advance', formatInr(order.advance)),
              _row(context, 'Balance Due', formatInr(balance)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    ref.read(orderWizardProvider.notifier).previousStep(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed:
                    billing.submitting ? null : () => _save(context, ref),
                icon: billing.submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check, size: 18),
                label: const Text('Save Order'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Confirms the order, pops to the orders list, and resets every
  /// wizard provider so the next FAB open starts fresh (the same
  /// resets the FAB performs).
  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(orderBillingProvider.notifier).confirmOrder();
    if (!context.mounted) return;
    if (!ok) {
      final error = ref.read(orderBillingProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Failed to save the order')),
      );
      return;
    }
    Navigator.of(context).pop();
    ref.read(orderWizardProvider.notifier).reset();
    ref.read(orderConsultationProvider.notifier).reset();
    ref.read(wizardItemsProvider.notifier).reset();
    ref.read(orderBillingProvider.notifier).reset();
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/order_wizard_provider.dart';
import 'order_step_billing_page.dart';
import 'order_step_consultation_page.dart';
import 'order_step_customer_page.dart';
import 'order_step_products_page.dart';
import 'order_step_summary_page.dart';

/// New-order wizard shell — bare design matching the add forms
/// (customer/consultant/product): a Scaffold whose AppBar carries the
/// 'New Order' title and whose automatic back button pops to the
/// orders list. A 'Step X of 5' counter and progress bar sit above
/// the content, which switches on [OrderWizardState.currentStep].
class OrderWizardPage extends ConsumerWidget {
  const OrderWizardPage({super.key});

  static const _stepLabels = [
    'Customer & Date',
    'Consultation',
    'Products',
    'Billing',
    'Summary',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(orderWizardProvider);
    final step = wizard.currentStep.clamp(1, 5);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(wizard.isEditing ? 'Edit Order' : 'New Order'),
        actions: [
          if (wizard.isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
            )
          else
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Discard draft',
              onPressed: () => _confirmDiscard(context, ref),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Step $step of 5 · ${_stepLabels[step - 1]}',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: step / 5),
              ],
            ),
          ),
          Expanded(child: _stepContent(step)),
        ],
      ),
    );
  }

  Widget _stepContent(int step) {
    switch (step) {
      case 1:
        return const OrderStepCustomerPage();
      case 2:
        return const OrderStepConsultationPage();
      case 3:
        return const OrderStepProductsPage();
      case 4:
        return const OrderStepBillingPage();
      default:
        return const OrderStepSummaryPage();
    }
  }

  /// Top-right discard: confirms, deletes the step-1 draft through the
  /// repository, then pops to the orders list. With no draft saved it
  /// simply leaves the wizard. Engine errors surface as a SnackBar
  /// and the wizard stays open.
  Future<void> _confirmDiscard(BuildContext context, WidgetRef ref) async {
    final wizard = ref.read(orderWizardProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard draft?'),
        content: Text(
          wizard.draftId != null
              ? 'Draft order ${wizard.draftOrderNumber} will be '
                  'permanently deleted.'
              : 'No draft has been saved yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final notifier = ref.read(orderWizardProvider.notifier);
    await notifier.discardDraft();
    if (!context.mounted) return;
    final error = ref.read(orderWizardProvider).error;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    Navigator.of(context).pop();
  }
}

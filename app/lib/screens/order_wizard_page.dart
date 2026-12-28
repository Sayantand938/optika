import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/draft_order_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';
import '../widgets/wizard_stepper.dart';
import 'order_step_billing.dart';
import 'order_step_consultation.dart';
import 'order_step_customer.dart';
import 'order_step_products.dart';
import 'order_step_summary.dart';

/// New-order wizard shell — port of web/src/components/OrderWizardPage.tsx.
/// Back button, 'New Order' title, 'Step X of 5' counter and the
/// stepper; the content switches on [OrderWizardState.currentStep].
class OrderWizardPage extends ConsumerWidget {
  final VoidCallback onExit;

  const OrderWizardPage({super.key, required this.onExit});

  static const _steps = [
    WizardStep(id: 'customer', label: 'Customer & Date'),
    WizardStep(id: 'consultation', label: 'Consultation'),
    WizardStep(id: 'products', label: 'Products'),
    WizardStep(id: 'billing', label: 'Billing'),
    WizardStep(id: 'summary', label: 'Summary'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(orderWizardProvider);
    final notifier = ref.read(orderWizardProvider.notifier);

    /// 'Start another order' (step 5 success view) — resets every
    /// wizard provider and returns to step 1, like the React
    /// onStartAnother. The shell's onNewOrder does the same resets
    /// when opening the wizard fresh.
    void startAnother() {
      ref.read(orderWizardProvider.notifier).reset();
      ref.read(orderConsultationProvider.notifier).reset();
      ref.read(orderItemsProvider.notifier).reset();
      ref.read(orderBillingProvider.notifier).reset();
      ref.read(draftOrderProvider.notifier).reset();
    }

    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: onExit,
                      tooltip: 'Back to orders',
                    ),
                    const SizedBox(width: 8),
                    Text('New Order', style: AppText.h2),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Step ${wizard.currentStep} of 5',
                  style: AppText.bodySmall,
                ),
                const SizedBox(height: 20),
                WizardStepper(steps: _steps, currentStep: wizard.currentStep),
                const SizedBox(height: 24),
                _stepContent(wizard, notifier, startAnother),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepContent(
    OrderWizardState wizard,
    OrderWizardNotifier notifier,
    VoidCallback onStartAnother,
  ) {
    switch (wizard.currentStep) {
      case 1:
        return const OrderStepCustomer();
      case 2:
        return const OrderStepConsultation();
      case 3:
        return const OrderStepProducts();
      case 4:
        return const OrderStepBilling();
      case 5:
        return OrderStepSummary(onStartAnother: onStartAnother);
      default:
        return _placeholder(wizard, notifier);
    }
  }

  /// Defensive fallback for an out-of-range step (currentStep is
  /// guarded to 1..5, so this is unreachable in practice).
  Widget _placeholder(OrderWizardState wizard, OrderWizardNotifier notifier) {
    final step = _steps[wizard.currentStep - 1];
    return WizardCard(
      title: step.label,
      description: 'Something went wrong — please go back to the orders list.',
      child: WizardActions(
        children: [
          AppButton(
            label: '← Back',
            variant: AppButtonVariant.secondary,
            onTap: notifier.previousStep,
          ),
          AppButton(
            label: 'Back to orders',
            variant: AppButtonVariant.secondary,
            onTap: onExit,
          ),
        ],
      ),
    );
  }
}

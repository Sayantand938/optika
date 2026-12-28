import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';
import '../widgets/wizard_stepper.dart';
import 'order_step_consultation.dart';
import 'order_step_customer.dart';
import 'order_step_products.dart';

/// New-order wizard shell — port of web/src/components/OrderWizardPage.tsx.
/// Back button, 'New Order' title, 'Step X of 5' counter and the
/// stepper; the content switches on [OrderWizardState.currentStep].
/// Steps 4-5 are placeholders until their port legs land — they are
/// marked "(soon)" in the stepper via `WizardStep.implemented == false`.
class OrderWizardPage extends ConsumerWidget {
  final VoidCallback onExit;

  const OrderWizardPage({super.key, required this.onExit});

  static const _steps = [
    WizardStep(id: 'customer', label: 'Customer & Date'),
    WizardStep(id: 'consultation', label: 'Consultation'),
    WizardStep(id: 'products', label: 'Products'),
    WizardStep(id: 'billing', label: 'Billing', implemented: false),
    WizardStep(id: 'summary', label: 'Summary', implemented: false),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(orderWizardProvider);
    final notifier = ref.read(orderWizardProvider.notifier);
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
                _stepContent(wizard, notifier),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepContent(OrderWizardState wizard, OrderWizardNotifier notifier) {
    switch (wizard.currentStep) {
      case 1:
        return const OrderStepCustomer();
      case 2:
        return const OrderStepConsultation();
      case 3:
        return const OrderStepProducts();
      default:
        return _placeholder(wizard, notifier);
    }
  }

  /// Steps whose port leg has not landed yet. The draft (when step 1
  /// already saved one) stays resumable from the Orders list.
  Widget _placeholder(OrderWizardState wizard, OrderWizardNotifier notifier) {
    final step = _steps[wizard.currentStep - 1];
    return WizardCard(
      title: step.label,
      description: wizard.draftId != null
          ? 'Draft saved — this step arrives in the next port leg. '
                'You can also continue the order from the Orders list.'
          : 'This step arrives in the next port leg.',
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

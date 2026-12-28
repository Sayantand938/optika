import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'wizard_card.dart';

/// The wizard step-5 success view once an order is confirmed — port
/// of the React `status === 'confirmed'` branch of
/// web/src/components/OrderStepSummary.tsx. Extracted from
/// order_step_summary.dart for Rule 3 (300-line max).
class OrderConfirmedView extends StatelessWidget {
  final Order order;
  final VoidCallback onStartAnother;

  const OrderConfirmedView({
    super.key,
    required this.order,
    required this.onStartAnother,
  });

  @override
  Widget build(BuildContext context) {
    return WizardCard(
      title: 'Order confirmed',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.green400, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Order ${order.orderNumber} confirmed',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This order is now a permanent record — it can no '
                      'longer be edited or deleted.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.neutral500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Start another order',
            variant: AppButtonVariant.secondary,
            onTap: onStartAnother,
          ),
        ],
      ),
    );
  }
}

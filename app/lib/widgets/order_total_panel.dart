import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/order_format.dart';

/// The billing step's left panel — the order lines and the computed
/// total. Port of the "Order total" card in
/// web/src/components/OrderStepBilling.tsx. Extracted to its own file
/// for Rule 3 (300-line max) and reuse.
class OrderTotalPanel extends StatelessWidget {
  final List<OrderItem> items;
  final double total;

  const OrderTotalPanel({super.key, required this.items, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.navy800),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order total',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.neutral300,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in items) _line(item),
          if (items.isEmpty)
            Text(
              'No items on this order.',
              style: TextStyle(fontSize: 14, color: AppColors.neutral500),
            ),
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.navy800)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: TextStyle(fontSize: 14, color: AppColors.neutral400),
                ),
                Text(
                  formatINR(total),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${item.productType.label} × ${item.quantity}',
              style: TextStyle(fontSize: 14, color: AppColors.neutral400),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatINR(item.lineTotal),
            style: TextStyle(fontSize: 14, color: AppColors.neutral200),
          ),
        ],
      ),
    );
  }
}

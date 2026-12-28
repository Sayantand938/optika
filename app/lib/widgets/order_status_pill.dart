import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pill.dart';

/// Order status pill — ports the React `statusClass` mapping in
/// web/src/components/OrderTable.tsx: draft on the subtle pill tone,
/// confirmed green (`bg-green-900/40 text-green-400`), cancelled red
/// (`bg-red-900/40 text-red-400`). The green/red tones reuse Pill's
/// exact metrics (h10 v2 padding, radius 999, 12px w500) with the
/// generated green400/red400 tokens as text and a translucent fill.
class OrderStatusPill extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.draft) {
      return Pill(label: status.label, variant: PillVariant.subtle);
    }
    final color = status == OrderStatus.confirmed
        ? AppColors.green400
        : AppColors.red400;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

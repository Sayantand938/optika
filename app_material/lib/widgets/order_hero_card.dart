import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import 'hero_card.dart';
import 'rounded_avatar.dart';

/// Hero header for the order preview: customer avatar, order number,
/// customer name, and the order date on its own line with a calendar
/// icon (owner-requested layout).
class OrderHeroCard extends StatelessWidget {
  const OrderHeroCard({
    super.key,
    required this.orderNumber,
    required this.orderDate,
    required this.customerName,
    required this.initials,
  });

  final String orderNumber;
  final DateTime orderDate;
  final String customerName;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return HeroCard(
      child: Row(
        children: [
          RoundedAvatar(text: initials, size: 56),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(orderNumber, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(customerName, style: muted),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(formatDate(orderDate), style: muted),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

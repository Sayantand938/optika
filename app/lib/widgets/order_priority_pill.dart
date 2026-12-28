import 'package:material_ui/material_ui.dart';

import 'pill.dart';

/// Order priority pill — ports the priority chip of
/// web/src/components/OrderTable.tsx: 'urgent' on the strong tone,
/// every other label on the subtle tone. The label is the raw
/// priority string from the order.
class OrderPriorityPill extends StatelessWidget {
  final String priority;

  const OrderPriorityPill({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    return Pill(
      label: priority,
      variant: priority == 'urgent'
          ? PillVariant.strong
          : PillVariant.subtle,
    );
  }
}

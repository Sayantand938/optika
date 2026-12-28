import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pill.dart';

/// Appointment status pill — same recipe as [OrderStatusPill]:
/// scheduled green, completed on the subtle pill tone, cancelled red.
/// The green/red tones reuse Pill's exact metrics (h10 v2 padding,
/// radius 999, 12px w500) with the generated green400/red400 tokens
/// as text and a translucent fill.
class AppointmentStatusPill extends StatelessWidget {
  final AppointmentStatus status;

  const AppointmentStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == AppointmentStatus.completed) {
      return Pill(label: status.label, variant: PillVariant.subtle);
    }
    final color = status == AppointmentStatus.scheduled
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

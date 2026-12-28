import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/appointments_provider.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/appointment_status_pill.dart';
import '../widgets/avatar.dart';
import '../widgets/detail_grid.dart';
import '../widgets/detail_row.dart';
import '../widgets/kebab_menu.dart';
import '../widgets/ring_decor.dart';

/// Appointment detail preview (docs/features/appointments.md).
/// Gradient card with the [RingDecor] lens pattern behind the customer
/// Avatar + name + status pill header, then the detail grid (Date,
/// Time Slot, Consultant, Phone, Notes). Kebab menu: Edit, Delete, plus
/// **Cancel appointment** / **Mark completed** while the appointment is
/// still scheduled (engine transition rule — terminal states show
/// neither).
class AppointmentPreviewPage extends ConsumerWidget {
  final String id;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const AppointmentPreviewPage({
    super.key,
    required this.id,
    required this.onBack,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(appointmentsProvider);
    final appointment = ref.watch(appointmentByIdProvider(id));
    if (listAsync.isLoading && !listAsync.hasValue) {
      return Container(
        color: AppColors.navy950,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (appointment == null) {
      return Container(
        color: AppColors.navy950,
        padding: context.pagePadding,
        alignment: Alignment.topLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Appointment not found.',
              style: TextStyle(fontSize: 16, color: AppColors.neutral400),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Back to Appointments',
              variant: AppButtonVariant.secondary,
              dense: true,
              onTap: onBack,
            ),
          ],
        ),
      );
    }

    final customer = ref.watch(customerByIdProvider(appointment.customerId));
    final consultant =
        ref.watch(consultantByIdProvider(appointment.consultantId));
    final customerName = customer == null
        ? '—'
        : '${customer.salutation} ${customer.firstName} ${customer.lastName}';
    final consultantName = consultant == null
        ? '—'
        : '${consultant.salutation} ${consultant.firstName} '
            '${consultant.lastName}';

    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButtonTheme(
                  data: IconButtonThemeData(
                    style: IconButton.styleFrom(
                      foregroundColor: AppColors.neutral200,
                      hoverColor: AppColors.navy800,
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back to Appointments',
                    onPressed: onBack,
                  ),
                ),
                const Spacer(),
                KebabMenu(
                  onEdit: onEdit,
                  extraItems: _statusItems(appointment.status),
                  onExtraSelected: (value) =>
                      _onStatusAction(context, ref, appointment, value),
                  onDelete: () async {
                    final notifier =
                        ref.read(appointmentsProvider.notifier);
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await notifier.remove(appointment.id);
                      onBack();
                    } on NotFoundException catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: AppDecorations.cardGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppDecorations.cardShadow,
              ),
              child: Stack(
                children: [
                  const Positioned.fill(child: RingDecor()),
                  Padding(
                    padding: EdgeInsets.all(context.isExpanded ? 24 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            if (customer != null)
                              Avatar(
                                firstName: customer.firstName,
                                lastName: customer.lastName,
                                size: AvatarSize.lg,
                              ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.h2,
                                  ),
                                  const SizedBox(height: 6),
                                  AppointmentStatusPill(
                                    status: appointment.status,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        DetailGrid(
                          rows: [
                            DetailRow(
                              label: 'Date',
                              value: formatDate(appointment.date),
                            ),
                            DetailRow(
                              label: 'Time Slot',
                              value: appointment.timeSlot,
                            ),
                            DetailRow(
                              label: 'Consultant',
                              value: consultantName,
                            ),
                            DetailRow(
                              label: 'Phone',
                              value: customer?.phone1,
                            ),
                            DetailRow(
                              label: 'Notes',
                              value: appointment.notes,
                              fullWidth: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cancel / complete entries — only while the appointment is still
  /// scheduled; terminal states are final (engine rule).
  static List<PopupMenuEntry<String>> _statusItems(AppointmentStatus status) {
    if (status != AppointmentStatus.scheduled) return const [];
    return [
      KebabMenu.menuItem(
        'cancel',
        Icon(Icons.cancel_outlined, size: 16, color: AppColors.red400),
        'Cancel appointment',
        labelColor: AppColors.red400,
      ),
      KebabMenu.menuItem(
        'complete',
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: AppColors.green400,
        ),
        'Mark completed',
      ),
    ];
  }

  static Future<void> _onStatusAction(
    BuildContext context,
    WidgetRef ref,
    Appointment appointment,
    String value,
  ) async {
    final status = value == 'cancel'
        ? AppointmentStatus.cancelled
        : AppointmentStatus.completed;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(appointmentsProvider.notifier)
          .setStatus(appointment.id, status);
    } on ValidationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } on NotFoundException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

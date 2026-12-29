import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/appointments_provider.dart';
import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../utils/format.dart';
import '../utils/preview_actions.dart';
import 'appointment_form_page.dart';

/// Appointment preview — stock M3 widgets only. Watches the shared
/// appointments provider by id, so edits saved from the form reflect
/// here immediately. Kebab menu: Edit and Delete (same shared helpers
/// as the customer/consultant previews; no contact actions — an
/// appointment has no phone number of its own). Owner-requested
/// workflow actions: while the appointment is scheduled, two buttons
/// below the details card — 'Mark completed' and 'Cancel
/// appointment' — each behind a confirmation dialog, moving the
/// status through the engine's setStatus contract (terminal states
/// show no buttons).
class AppointmentPreviewPage extends ConsumerWidget {
  const AppointmentPreviewPage({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointment = ref.watch(appointmentByIdProvider(appointmentId));
    if (appointment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Appointment')),
        body: const Center(child: Text('Appointment not found')),
      );
    }
    final customers = ref.watch(customersProvider).dataOrEmpty;
    final consultants = ref.watch(consultantsProvider).dataOrEmpty;

    String customerName = 'Unknown customer';
    for (final c in customers) {
      if (c.id == appointment.customerId) {
        customerName = '${c.salutation} ${c.firstName} ${c.lastName}';
      }
    }
    String consultantName = 'Unknown consultant';
    for (final c in consultants) {
      if (c.id == appointment.consultantId) {
        consultantName = '${c.salutation} ${c.firstName} ${c.lastName}';
      }
    }

    final displayName =
        '${formatDate(appointment.date)} — $customerName';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment'),
        actions: [
          buildPreviewKebabMenu(
            showContactActions: false,
            onSelected: (action) => handlePreviewMenuAction(
              context,
              action,
              onEdit: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      AppointmentFormPage(existing: appointment),
                ),
              ),
              onDelete: () => deleteWithConfirmation(
                context,
                displayName: displayName,
                entityLabel: 'appointment',
                remove: () => ref
                    .read(appointmentsProvider.notifier)
                    .remove(appointment.id),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                _row(context, 'Date', formatDate(appointment.date)),
                if (appointment.timeSlot != null)
                  _row(context, 'Time Slot', appointment.timeSlot!),
                _row(context, 'Customer', customerName),
                _row(context, 'Consultant', consultantName),
                _row(context, 'Status', appointment.status.label),
                if (appointment.notes != null)
                  _row(context, 'Notes', appointment.notes!),
              ],
            ),
          ),
          if (appointment.status == AppointmentStatus.scheduled) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _confirmStatus(
                context,
                ref,
                appointment,
                AppointmentStatus.completed,
              ),
              icon: const Icon(Icons.check),
              label: const Text('Mark completed'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _confirmStatus(
                context,
                ref,
                appointment,
                AppointmentStatus.cancelled,
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel appointment'),
            ),
          ],
        ],
      ),
    );
  }

  /// Confirm + transition the appointment status (engine rule: only
  /// scheduled appointments move, to cancelled or completed — the
  /// buttons only render in that state). Errors surface as a clean
  /// SnackBar (Rule 6) and are logged with the stack trace here, at
  /// the source.
  Future<void> _confirmStatus(
    BuildContext context,
    WidgetRef ref,
    Appointment appointment,
    AppointmentStatus target,
  ) async {
    final isCancel = target == AppointmentStatus.cancelled;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isCancel ? 'Cancel appointment?' : 'Mark completed?'),
        content: Text(
          isCancel
              ? 'This appointment will be marked as cancelled. The record '
                  'is kept for history.'
              : 'Mark this appointment as completed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(isCancel ? 'Keep appointment' : 'Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(isCancel ? 'Cancel appointment' : 'Mark completed'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(appointmentsProvider.notifier)
          .setStatus(appointment.id, target);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Appointment ${target.label}')),
        );
    } on ValidationException catch (e, st) {
      developer.log(
        'appointment setStatus refused',
        error: e,
        stackTrace: st,
      );
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e, st) {
      developer.log(
        'appointment setStatus failed',
        error: e,
        stackTrace: st,
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not update the appointment'),
        ),
      );
    }
  }

  Widget _row(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        label,
        style: text.labelMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: Text(value, style: text.bodyLarge),
    );
  }
}

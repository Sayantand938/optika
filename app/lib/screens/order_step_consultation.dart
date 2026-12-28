import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_form_field.dart';
import '../widgets/form_grid.dart';
import '../widgets/prescription_input.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';

/// Wizard step 2 "Consultation & prescription" — port of
/// web/src/components/OrderStepConsultation.tsx. Stateless: all state
/// lives in [OrderConsultationNotifier]; the consultation date field is
/// read-only and opens the date picker on tap (engine rule: the date
/// must not be in the future). No Back button — back-navigation is a
/// recorded follow-up for a later leg.
class OrderStepConsultation extends ConsumerWidget {
  const OrderStepConsultation({super.key});

  /// yyyy-MM-dd, formatted manually (no intl dependency).
  static String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(orderConsultationProvider);
    final notifier = ref.read(orderConsultationProvider.notifier);
    final wizard = ref.watch(orderWizardProvider);
    final consultantsAsync = ref.watch(consultantsProvider);
    final consultants = consultantsAsync.dataOrEmpty;
    final loadingConsultants = consultantsAsync.isLoading;
    // React surfaces a load failure in the error banner; mirror that.
    final consultantsError = consultantsAsync.hasError
        ? 'Failed to load consultants'
        : null;

    final enabled = !step.submitting;
    final fields = <({Widget child, bool fullWidth})>[
      if (!step.walkIn) ...[
        (
          child: _consultantField(
            step,
            notifier,
            consultants,
            loadingConsultants,
          ),
          fullWidth: false,
        ),
        (
          child: _consultationDateField(context, step, notifier),
          fullWidth: false,
        ),
      ],
      (
        child: PrescriptionInput(
          values: step.prescription,
          onChanged: notifier.setPrescriptionField,
        ),
        fullWidth: true,
      ),
    ];

    return WizardCard(
      title: 'Consultation & prescription',
      description: 'Who saw the customer and the prescription for this order — every order gets its own.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wizard.draftOrderNumber != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'Draft order ${wizard.draftOrderNumber} — saved in step 1',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.neutral500,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              children: [
                Checkbox(
                  value: step.walkIn,
                  onChanged: (v) => notifier.setWalkIn(v ?? false),
                ),
                const SizedBox(width: 12),
                Text(
                  'Walk-in — skip consultant & consultation date',
                  style: TextStyle(fontSize: 14, color: AppColors.neutral300),
                ),
              ],
            ),
          ),
          FormGrid(fields: fields),
          WizardActions(
            error: step.error ?? consultantsError,
            hint: 'Updates the draft with the consultation & prescription.',
            children: [
              Opacity(
                opacity: enabled ? 1.0 : 0.5,
                child: AppButton(
                  label: step.submitting ? 'Saving…' : 'Next →',
                  onTap: enabled ? () => notifier.submitStepTwo() : () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Consultant dropdown — built inline (not form_select.dart) because
  /// the options come from the async [consultantsProvider], not the
  /// dropdown-options tables.
  Widget _consultantField(
    OrderConsultationState step,
    OrderConsultationNotifier notifier,
    List<Consultant> consultants,
    bool loading,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Consultant', style: AppText.label),
            Text(' *', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(step.consultantId),
          initialValue: step.consultantId,
          // Expanded so the long consultant labels ellipsize inside
          // the half-width grid column instead of overflowing the
          // dropdown's internal min-width row.
          isExpanded: true,
          items: [
            for (final c in consultants)
              DropdownMenuItem(
                value: c.id,
                child: Text(
                  '${c.salutation} ${c.firstName} ${c.lastName} — ${c.role}',
                  style: TextStyle(fontSize: 16, color: AppColors.neutral100),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: loading ? null : (v) => notifier.setConsultantId(v),
          decoration: darkInputDecoration(
            hintText: loading ? 'Loading consultants…' : 'Choose a consultant',
          ),
          dropdownColor: AppColors.navy900,
          icon: Icon(Icons.arrow_drop_down, color: AppColors.neutral400),
          style: TextStyle(fontSize: 16, color: AppColors.neutral100),
        ),
      ],
    );
  }

  /// Read-only consultation date; tapping opens the date picker.
  Widget _consultationDateField(
    BuildContext context,
    OrderConsultationState step,
    OrderConsultationNotifier notifier,
  ) {
    final date = step.consultationDate;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Consultation Date', style: AppText.label),
            Text(' *', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        // Read-only display: an InputDecorator (not a TextFormField
        // with a controller built in build(), which would leak a
        // controller per rebuild) wrapped in an InkWell for the tap.
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: step.consultationDate ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (picked != null) notifier.setConsultationDate(picked);
          },
          child: InputDecorator(
            decoration: darkInputDecoration(readOnly: true),
            child: Text(
              // ' ' keeps the line height when no date is chosen.
              date == null ? ' ' : _formatDate(date),
              style: TextStyle(fontSize: 16, color: AppColors.neutral300),
            ),
          ),
        ),
      ],
    );
  }
}

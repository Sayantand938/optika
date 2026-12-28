import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/appointments_provider.dart';
import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_form_field.dart';
import '../widgets/appointment_date_field.dart';
import '../widgets/form_actions.dart';
import '../widgets/form_grid.dart';
import '../widgets/id_select.dart';
import '../widgets/not_found_view.dart';
import '../widgets/required_hint.dart';

/// Appointment add/edit form (docs/features/appointments.md): date
/// picker, time-slot dropdown (managed list), customer and consultant
/// pickers (id-keyed), optional notes. Save goes through the engine's
/// AppointmentRepository contract; ValidationException surfaces as a
/// SnackBar (Rule 6). Save/Cancel share one row 50/50 on phones via
/// [FormActions].
class AppointmentFormPage extends ConsumerStatefulWidget {
  final String? editId;
  final VoidCallback onDone;

  const AppointmentFormPage({super.key, this.editId, required this.onDone});

  @override
  ConsumerState<AppointmentFormPage> createState() =>
      _AppointmentFormPageState();
}

class _AppointmentFormPageState extends ConsumerState<AppointmentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();
  String? _timeSlot;
  String? _customerId;
  String? _consultantId;
  String? _loadedForId;

  Appointment? get _existing {
    final id = widget.editId;
    if (id == null) return null;
    for (final a in ref.read(appointmentsProvider).dataOrEmpty) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Loads the edit target into the form state once per record. Called
  /// from build (not initState) so an edit form opened while the list
  /// is still loading fills correctly once the data arrives.
  void _loadExisting(Appointment existing) {
    _date = existing.date;
    _timeSlot = existing.timeSlot;
    _customerId = existing.customerId;
    _consultantId = existing.consultantId;
    _notes.text = existing.notes ?? '';
    _loadedForId = existing.id;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  static String? _blankToNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final timeSlot = _timeSlot;
    final customerId = _customerId;
    final consultantId = _consultantId;
    if (timeSlot == null || customerId == null || consultantId == null) {
      _showError('Please select a time slot, customer and consultant');
      return;
    }
    final draft = AppointmentDraft(
      date: _date,
      timeSlot: timeSlot,
      customerId: customerId,
      consultantId: consultantId,
      notes: _blankToNull(_notes.text),
    );
    final notifier = ref.read(appointmentsProvider.notifier);
    final existing = _existing;
    // Not-found guard: an edit id that resolves to nothing must never
    // fall through to add().
    if (widget.editId != null && existing == null) return;
    try {
      if (existing != null) {
        await notifier.replace(existing.id, draft);
      } else {
        await notifier.add(draft);
      }
    } on ValidationException catch (e) {
      _showError(e.message);
      return;
    } on NotFoundException catch (e) {
      _showError(e.message);
      return;
    }
    if (!context.mounted) return;
    widget.onDone();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.editId != null) {
      final listAsync = ref.watch(appointmentsProvider);
      if (listAsync.isLoading && !listAsync.hasValue) {
        return Container(
          color: AppColors.navy950,
          child: const Center(child: CircularProgressIndicator()),
        );
      }
      final existing = _existing;
      if (existing == null) {
        return NotFoundView(
          message: 'Appointment not found.',
          onBack: widget.onDone,
        );
      }
      if (_loadedForId != existing.id) _loadExisting(existing);
    }
    return _buildForm(context);
  }

  Widget _buildForm(BuildContext context) {
    final existing = _existing;
    final slots = ref.watch(
      dropdownLabelsProvider('appointment_time_slot'),
    );
    final customers = ref.watch(customersProvider).dataOrEmpty;
    final consultants = ref.watch(consultantsProvider).dataOrEmpty;

    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 768),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing != null ? 'Edit Appointment' : 'Add Appointment',
                  style: AppText.h2,
                ),
                const SizedBox(height: 4),
                const RequiredHint(),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormGrid(
                        fields: [
                          (
                            child: AppointmentDateField(
                              date: _date,
                              onChanged: (d) => setState(() => _date = d),
                            ),
                            fullWidth: false,
                          ),
                          (
                            child: IdSelect(
                              label: 'Time Slot',
                              value: _timeSlot,
                              options: [
                                for (final s in slots) (id: s, label: s),
                              ],
                              onChanged: (v) =>
                                  setState(() => _timeSlot = v),
                              hintText: 'Select a time slot',
                            ),
                            fullWidth: false,
                          ),
                          (
                            child: IdSelect(
                              label: 'Customer',
                              value: _customerId,
                              options: [
                                for (final c in customers)
                                  (
                                    id: c.id,
                                    label:
                                        '${c.salutation} ${c.firstName} '
                                        '${c.lastName}',
                                  ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _customerId = v),
                              hintText: 'Select a customer',
                            ),
                            fullWidth: false,
                          ),
                          (
                            child: IdSelect(
                              label: 'Consultant',
                              value: _consultantId,
                              options: [
                                for (final c in consultants)
                                  (
                                    id: c.id,
                                    label:
                                        '${c.salutation} ${c.firstName} '
                                        '${c.lastName}',
                                  ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _consultantId = v),
                              hintText: 'Select a consultant',
                            ),
                            fullWidth: false,
                          ),
                          (
                            child: AppFormField(
                              label: 'Notes',
                              controller: _notes,
                              multiline: true,
                              fullWidth: true,
                              hintText: 'Optional — e.g. prefers morning',
                            ),
                            fullWidth: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FormActions(
                        saveLabel: existing != null
                            ? 'Save Changes'
                            : 'Save Appointment',
                        onSave: _save,
                        onCancel: widget.onDone,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

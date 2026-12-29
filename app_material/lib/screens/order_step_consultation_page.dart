import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_wizard_provider.dart';

/// Wizard step 2 'Consultation & prescription' — bare add-form design:
/// Form + ListView, labelText decorations, inline validators, Back/Next.
/// Engine errors surface as a SnackBar. Walk-in is a compact Switch.
/// Prescription (v3): per-eye distance SPH/CYL/AXIS + one shared add;
/// near SPH derived (distance + add), shown read-only. 'Same power both
/// eyes' links the eyes into one mirrored editor. Submit updates the
/// step-1 draft via the engine contract → step 3.
class OrderStepConsultationPage extends ConsumerStatefulWidget {
  const OrderStepConsultationPage({super.key});

  @override
  ConsumerState<OrderStepConsultationPage> createState() =>
      _OrderStepConsultationPageState();
}

class _OrderStepConsultationPageState
    extends ConsumerState<OrderStepConsultationPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    final s = ref.read(orderConsultationProvider);
    _dateController = TextEditingController(
      text: s.consultationDate == null ? '' : _formatDate(s.consultationDate!),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }
  /// yyyy-MM-dd, formatted manually (no intl dependency).
  static String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;
  /// Required + numeric (AXIS whole degrees); ranges are the engine's
  /// job at submit — its message surfaces as a SnackBar.
  String? _rxValidator(String? v, {required bool integer}) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Required';
    final num? n = integer ? int.tryParse(t) : double.tryParse(t);
    if (n == null || (n is double && !n.isFinite)) {
      return integer ? 'Whole number' : 'Must be a number';
    }
    return null;
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(orderConsultationProvider.notifier);
    await notifier.submitStepTwo();
    // Success has already advanced the wizard to step 3; errors
    // surface as a SnackBar, like the add forms.
    final error = ref.read(orderConsultationProvider).error;
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(orderConsultationProvider);
    final notifier = ref.read(orderConsultationProvider.notifier);
    final wizard = ref.watch(orderWizardProvider);
    final consultantsAsync = ref.watch(consultantsProvider);
    final consultants = consultantsAsync.dataOrEmpty;
    final loadingConsultants = consultantsAsync.isLoading;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // External state -> date controller (picker picks, walk-in clear).
    final dateText =
        step.consultationDate == null ? '' : _formatDate(step.consultationDate!);
    if (_dateController.text != dateText) _dateController.text = dateText;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (wizard.draftOrderNumber != null)
            _field(Text(
              '${wizard.isEditing ? 'Editing' : 'Draft'} order ${wizard.draftOrderNumber}${wizard.isEditing ? '' : ' — saved in step 1'}',
              style: text.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            )),
          _switchTile('Walk-in', step.walkIn, notifier.setWalkIn),
          if (!step.walkIn) ...[
            _field(DropdownButtonFormField<String>(
              key: const ValueKey('consultant'),
              initialValue: step.consultantId,
              decoration: InputDecoration(
                labelText: 'Consultant',
                hintText: loadingConsultants
                    ? 'Loading consultants...'
                    : 'Choose a consultant',
              ),
              isExpanded: true,
              items: [
                for (final c in consultants)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      '${c.salutation} ${c.firstName} ${c.lastName} — ${c.role}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged:
                  loadingConsultants ? null : (v) => notifier.setConsultantId(v),
              validator: _required,
            )),
            _field(TextFormField(
              key: const ValueKey('consultationDate'),
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Consultation Date',
                suffixIcon: Icon(Icons.event),
              ),
              validator: _required,
              onTap: () async {
                // Engine rule: the date must not be in the future.
                final picked = await showDatePicker(
                  context: context,
                  initialDate: step.consultationDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) notifier.setConsultationDate(picked);
              },
            )),
          ],
          Text('Prescription *', style: text.labelLarge),
          _switchTile('Same power both eyes', step.samePower,
              notifier.setSamePower),
          if (step.samePower)
            _eyeSection(step, notifier, 'Both eyes (OD = OS)',
                PrescriptionField.odSph, PrescriptionField.odCyl,
                PrescriptionField.odAxis)
          else ...[
            _eyeSection(step, notifier, 'Right eye (OD)',
                PrescriptionField.odSph, PrescriptionField.odCyl,
                PrescriptionField.odAxis),
            const SizedBox(height: 12),
            _eyeSection(step, notifier, 'Left eye (OS)',
                PrescriptionField.osSph, PrescriptionField.osCyl,
                PrescriptionField.osAxis),
          ],
          const SizedBox(height: 12),
          _field(_rxField(step, notifier, PrescriptionField.add)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(orderWizardProvider.notifier).previousStep(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: step.submitting ? null : _next,
                  child: step.submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);

  /// Compact M3 switch row — short label only, no long descriptions.
  Widget _switchTile(String title, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(title),
        contentPadding: EdgeInsets.zero,
      );

  /// One eye: a distance SPH/CYL/AXIS row plus the read-only near
  /// SPH, auto-calculated as distance SPH + add.
  Widget _eyeSection(
    OrderConsultationState step,
    OrderConsultationNotifier notifier,
    String title,
    PrescriptionField sph,
    PrescriptionField cyl,
    PrescriptionField axis,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.labelLarge),
        Text('Distance',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        _eyeRow(step, notifier, sph, cyl, axis),
        _nearDisplay(step, sph),
      ],
    );
  }

  /// Read-only near SPH (distance + add); '—' until both parse.
  Widget _nearDisplay(OrderConsultationState step, PrescriptionField sphField) {
    final scheme = Theme.of(context).colorScheme;
    final sph = double.tryParse(step.prescription[sphField]!.trim());
    final add =
        double.tryParse(step.prescription[PrescriptionField.add]!.trim());
    final near = (sph != null && add != null && sph.isFinite && add.isFinite)
        ? sph + add
        : null;
    return _field(InputDecorator(
      isEmpty: false,
      decoration: const InputDecoration(
        labelText: 'Near SPH (auto = distance + add)',
      ),
      child: Text(
        near == null ? '—' : near.toStringAsFixed(2),
        style: TextStyle(
          color: near == null ? scheme.onSurfaceVariant : null,
        ),
      ),
    ));
  }

  /// SPH/CYL/AXIS row; keys preserve field state across walk-in toggles.
  Widget _eyeRow(
    OrderConsultationState step,
    OrderConsultationNotifier notifier,
    PrescriptionField sph,
    PrescriptionField cyl,
    PrescriptionField axis,
  ) {
    return _field(Row(
      children: [
        Expanded(child: _rxField(step, notifier, sph)),
        const SizedBox(width: 8),
        Expanded(child: _rxField(step, notifier, cyl)),
        const SizedBox(width: 8),
        Expanded(child: _rxField(step, notifier, axis)),
      ],
    ));
  }

  /// One prescription number field (uncontrolled; raw strings in provider).
  Widget _rxField(
    OrderConsultationState step,
    OrderConsultationNotifier notifier,
    PrescriptionField field,
  ) {
    return TextFormField(
      key: ValueKey('rx-${field.name}'),
      initialValue: step.prescription[field],
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.hint,
      ),
      onChanged: (v) => notifier.setPrescriptionField(field, v),
      validator: (v) => _rxValidator(v, integer: field.isInteger),
    );
  }
}

import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_wizard_provider.dart';
import 'orders_provider.dart';

/// Prescription fields — port of the `PrescriptionField` type in
/// web/src/stores/orderUtils.ts. Raw form strings live in
/// [OrderConsultationState.prescription]; parsing happens at submit.
enum PrescriptionField { odSph, odCyl, odAxis, osSph, osCyl, osAxis, pd }

/// Field label + input hint per prescription field — ports the labels
/// and placeholders of web/src/components/PrescriptionInput.tsx.
extension PrescriptionFieldInfo on PrescriptionField {
  String get label => switch (this) {
    PrescriptionField.odSph || PrescriptionField.osSph => 'SPH',
    PrescriptionField.odCyl || PrescriptionField.osCyl => 'CYL',
    PrescriptionField.odAxis || PrescriptionField.osAxis => 'AXIS',
    PrescriptionField.pd => 'PD (mm)',
  };

  String get hint => switch (this) {
    PrescriptionField.odSph || PrescriptionField.osSph => '-2.25',
    PrescriptionField.odCyl || PrescriptionField.osCyl => '-0.75',
    PrescriptionField.odAxis || PrescriptionField.osAxis => '90',
    PrescriptionField.pd => '62',
  };
}

Map<PrescriptionField, String> emptyPrescription() => {
  for (final f in PrescriptionField.values) f: '',
};

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// State for wizard step 2 (consultation & prescription) — port of
/// web/src/stores/useOrderConsultationStore.ts. Split into its own
/// provider file exactly like the React store split (Rule 3).
class OrderConsultationState {
  final bool walkIn;
  final String? consultantId;
  final DateTime? consultationDate;

  /// Raw form strings per field ('' = not filled yet).
  final Map<PrescriptionField, String> prescription;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  const OrderConsultationState({
    this.walkIn = false,
    this.consultantId,
    required this.consultationDate,
    required this.prescription,
    this.submitting = false,
    this.error,
  });

  static const _unset = Object();

  OrderConsultationState copyWith({
    bool? walkIn,
    Object? consultantId = _unset,
    Object? consultationDate = _unset,
    Map<PrescriptionField, String>? prescription,
    bool? submitting,
    Object? error = _unset,
  }) {
    return OrderConsultationState(
      walkIn: walkIn ?? this.walkIn,
      consultantId: consultantId == _unset
          ? this.consultantId
          : consultantId as String?,
      consultationDate: consultationDate == _unset
          ? this.consultationDate
          : consultationDate as DateTime?,
      prescription: prescription ?? this.prescription,
      submitting: submitting ?? this.submitting,
      error: error == _unset ? this.error : error as String?,
    );
  }
}

class OrderConsultationNotifier extends Notifier<OrderConsultationState> {
  @override
  OrderConsultationState build() => OrderConsultationState(
    consultationDate: _today(),
    prescription: emptyPrescription(),
  );

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  /// Port of the React setWalkIn: enabling walk-in clears the
  /// consultant + consultation date (they stay null for walk-in
  /// orders); disabling does not restore them.
  void setWalkIn(bool walkIn) {
    state = state.copyWith(
      walkIn: walkIn,
      consultantId: walkIn ? null : state.consultantId,
      consultationDate: walkIn ? null : state.consultationDate,
      error: null,
    );
  }

  void setConsultantId(String? id) =>
      state = state.copyWith(consultantId: id, error: null);

  void setConsultationDate(DateTime? date) =>
      state = state.copyWith(consultationDate: date, error: null);

  void setPrescriptionField(PrescriptionField field, String value) {
    state = state.copyWith(
      prescription: {...state.prescription, field: value},
      error: null,
    );
  }

  /// Step 2 submit — port of the React submitStepTwo, including its
  /// client-side validations and exact messages. Updates the draft
  /// created in step 1 through the repository and advances the wizard
  /// to step 3.
  Future<void> submitStepTwo() async {
    if (state.submitting) return;
    final draftId = ref.read(orderWizardProvider).draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete step 1 first',
      );
      return;
    }
    final walkIn = state.walkIn;
    final consultantId = state.consultantId;
    if (!walkIn && (consultantId == null || consultantId.isEmpty)) {
      state = state.copyWith(
        error: 'Please choose a consultant (or switch to walk-in)',
      );
      return;
    }
    final date = state.consultationDate;
    if (!walkIn && date == null) {
      state = state.copyWith(error: 'Please choose a consultation date');
      return;
    }
    final raw = state.prescription;
    if (raw.values.any((v) => v.trim().isEmpty)) {
      state = state.copyWith(error: 'Please fill in every prescription field');
      return;
    }
    double? num(PrescriptionField f) {
      final v = double.tryParse(raw[f]!.trim());
      // isFinite is false for both NaN and Infinity — React rejects
      // these via Number.isNaN, and NaN would otherwise sail through
      // the engine's range comparisons (both are false for NaN).
      if (v == null || !v.isFinite) return null;
      return v;
    }

    final odSph = num(PrescriptionField.odSph);
    final odCyl = num(PrescriptionField.odCyl);
    final odAxis = int.tryParse(raw[PrescriptionField.odAxis]!.trim());
    final osSph = num(PrescriptionField.osSph);
    final osCyl = num(PrescriptionField.osCyl);
    final osAxis = int.tryParse(raw[PrescriptionField.osAxis]!.trim());
    final pd = num(PrescriptionField.pd);
    if (odSph == null ||
        odCyl == null ||
        odAxis == null ||
        osSph == null ||
        osCyl == null ||
        osAxis == null ||
        pd == null) {
      state = state.copyWith(error: 'Prescription fields must be numbers');
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      await _repo.updateDetails(
        draftId,
        OrderDetailsDraft(
          walkIn: walkIn,
          consultantId: walkIn ? null : consultantId,
          consultationDate: walkIn ? null : date,
          prescription: PrescriptionDraft(
            odSph: odSph,
            odCyl: odCyl,
            odAxis: odAxis,
            osSph: osSph,
            osCyl: osCyl,
            osAxis: osAxis,
            pd: pd,
          ),
        ),
      );
      // Force the orders list to reload when the wizard closes.
      ref.invalidate(ordersProvider);
      ref.read(orderWizardProvider.notifier).goToStep(3);
      state = state.copyWith(submitting: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard submitStepTwo validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log(
        'order wizard submitStepTwo failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        submitting: false,
        error: 'Failed to save the consultation details',
      );
    }
  }

  /// Fresh step-2 state (called when the shell opens the wizard).
  void reset() => state = OrderConsultationState(
    consultationDate: _today(),
    prescription: emptyPrescription(),
  );
}

final orderConsultationProvider =
    NotifierProvider<OrderConsultationNotifier, OrderConsultationState>(
      OrderConsultationNotifier.new,
    );

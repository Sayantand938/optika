import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_wizard_provider.dart';
import 'orders_provider.dart';

/// Prescription fields — raw form strings live in
/// [OrderConsultationState.prescription]; parsing happens at submit.
enum PrescriptionField { odSph, odCyl, odAxis, osSph, osCyl, osAxis, add }

/// Field label + input hint per prescription field.
extension PrescriptionFieldInfo on PrescriptionField {
  String get label => switch (this) {
    PrescriptionField.odSph || PrescriptionField.osSph => 'SPH',
    PrescriptionField.odCyl || PrescriptionField.osCyl => 'CYL',
    PrescriptionField.odAxis || PrescriptionField.osAxis => 'AXIS',
    PrescriptionField.add => 'Add',
  };

  String get hint => switch (this) {
    PrescriptionField.odSph || PrescriptionField.osSph => '-2.25',
    PrescriptionField.odCyl || PrescriptionField.osCyl => '-0.75',
    PrescriptionField.odAxis || PrescriptionField.osAxis => '90',
    PrescriptionField.add => '1.00',
  };

  /// AXIS fields are whole degrees; the rest are decimals.
  bool get isInteger =>
      this == PrescriptionField.odAxis || this == PrescriptionField.osAxis;
}

Map<PrescriptionField, String> emptyPrescription() => {
  for (final f in PrescriptionField.values) f: '',
};

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// State for wizard step 2 (consultation & prescription) — port of
/// the old app's order_consultation_provider (Rule 3).
class OrderConsultationState {
  final bool walkIn;

  /// Links both eyes to the same power: edits to one eye's
  /// SPH/CYL/AXIS mirror into the other.
  final bool samePower;
  final String? consultantId;
  final DateTime? consultationDate;

  /// Raw form strings per field ('' = not filled yet).
  final Map<PrescriptionField, String> prescription;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  const OrderConsultationState({
    this.walkIn = false,
    this.samePower = false,
    this.consultantId,
    required this.consultationDate,
    required this.prescription,
    this.submitting = false,
    this.error,
  });

  static const _unset = Object();

  OrderConsultationState copyWith({
    bool? walkIn,
    bool? samePower,
    Object? consultantId = _unset,
    Object? consultationDate = _unset,
    Map<PrescriptionField, String>? prescription,
    bool? submitting,
    Object? error = _unset,
  }) {
    return OrderConsultationState(
      walkIn: walkIn ?? this.walkIn,
      samePower: samePower ?? this.samePower,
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

  /// Enabling walk-in clears the consultant + consultation date (they
  /// stay null for walk-in orders); disabling does not restore them.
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

  /// OD/OS field pairs mirrored while [OrderConsultationState.samePower]
  /// is on. Add is shared and never mirrored.
  static const _eyePairs = [
    (PrescriptionField.odSph, PrescriptionField.osSph),
    (PrescriptionField.odCyl, PrescriptionField.osCyl),
    (PrescriptionField.odAxis, PrescriptionField.osAxis),
  ];

  /// Links/unlinks the eyes. Enabling mirrors each pair so neither
  /// eye's entered values are lost: a filled eye fills an empty one,
  /// otherwise the right eye wins.
  void setSamePower(bool samePower) {
    var rx = state.prescription;
    if (samePower) {
      rx = {...rx};
      for (final pair in _eyePairs) {
        final odV = rx[pair.$1]!.trim();
        final osV = rx[pair.$2]!.trim();
        if (odV.isEmpty && osV.isNotEmpty) {
          rx[pair.$1] = osV;
        } else {
          rx[pair.$2] = odV;
        }
      }
    }
    state = state.copyWith(
      samePower: samePower,
      prescription: rx,
      error: null,
    );
  }

  void setPrescriptionField(PrescriptionField field, String value) {
    final rx = {...state.prescription, field: value};
    if (state.samePower) {
      for (final pair in _eyePairs) {
        if (pair.$1 == field) rx[pair.$2] = value;
        if (pair.$2 == field) rx[pair.$1] = value;
      }
    }
    state = state.copyWith(prescription: rx, error: null);
  }

  /// Step 2 submit — client-side validations, then updates the draft
  /// created in step 1 through the repository and advances the wizard
  /// to step 3. Range sanity (SPH/CYL/AXIS/PD) is enforced by the
  /// engine's PrescriptionDraft.validate; its message surfaces here.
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
      // isFinite is false for both NaN and Infinity — NaN would
      // otherwise sail through the engine's range comparisons.
      if (v == null || !v.isFinite) return null;
      return v;
    }

    final odSph = num(PrescriptionField.odSph);
    final odCyl = num(PrescriptionField.odCyl);
    final odAxis = int.tryParse(raw[PrescriptionField.odAxis]!.trim());
    final osSph = num(PrescriptionField.osSph);
    final osCyl = num(PrescriptionField.osCyl);
    final osAxis = int.tryParse(raw[PrescriptionField.osAxis]!.trim());
    final add = num(PrescriptionField.add);
    if (odSph == null ||
        odCyl == null ||
        odAxis == null ||
        osSph == null ||
        osCyl == null ||
        osAxis == null ||
        add == null) {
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
            add: add,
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

  /// Prefills step-2 state from an existing order (edit mode). Walk-in
  /// is inferred: a saved prescription with no consultant = walk-in.
  void loadFromOrder(Order order) {
    final rx = order.prescription;
    final walkIn = rx != null && order.consultantId == null;
    state = OrderConsultationState(
      walkIn: walkIn,
      consultantId: order.consultantId,
      consultationDate: order.consultationDate ?? (walkIn ? null : _today()),
      prescription: rx == null ? emptyPrescription() : _rxFrom(rx),
    );
  }

  static Map<PrescriptionField, String> _rxFrom(Prescription rx) => {
        PrescriptionField.odSph: rx.odSph.toStringAsFixed(2),
        PrescriptionField.odCyl: rx.odCyl.toStringAsFixed(2),
        PrescriptionField.odAxis: '${rx.odAxis}',
        PrescriptionField.osSph: rx.osSph.toStringAsFixed(2),
        PrescriptionField.osCyl: rx.osCyl.toStringAsFixed(2),
        PrescriptionField.osAxis: '${rx.osAxis}',
        PrescriptionField.add: rx.add.toStringAsFixed(2),
      };
  /// Fresh step-2 state (called when the orders FAB opens the wizard).
  void reset() => state = OrderConsultationState(
    consultationDate: _today(),
    prescription: emptyPrescription(),
  );
}

final orderConsultationProvider =
    NotifierProvider<OrderConsultationNotifier, OrderConsultationState>(
      OrderConsultationNotifier.new,
    );

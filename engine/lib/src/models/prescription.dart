import '../errors.dart';

/// An eye prescription owned by a single order.
///
/// Per the feature spec (docs/features/order_wizard.md), every order gets
/// its own prescription and previous prescriptions are never reused —
/// there is no prescription history.
class Prescription {
  final double odSph;
  final double odCyl;
  final int odAxis;
  final double osSph;
  final double osCyl;
  final int osAxis;
  final double pd;

  const Prescription({
    required this.odSph,
    required this.odCyl,
    required this.odAxis,
    required this.osSph,
    required this.osCyl,
    required this.osAxis,
    required this.pd,
  });

  factory Prescription.fromDraft(PrescriptionDraft d) => Prescription(
        odSph: d.odSph,
        odCyl: d.odCyl,
        odAxis: d.odAxis,
        osSph: d.osSph,
        osCyl: d.osCyl,
        osAxis: d.osAxis,
        pd: d.pd,
      );
}

/// Data required to record a [Prescription] on an order.
///
/// OD = right eye, OS = left eye. SPH/CYL in diopters (0.25 steps),
/// AXIS in degrees (1–180), PD in millimetres.
class PrescriptionDraft {
  final double odSph;
  final double odCyl;
  final int odAxis;
  final double osSph;
  final double osCyl;
  final int osAxis;
  final double pd;

  const PrescriptionDraft({
    required this.odSph,
    required this.odCyl,
    required this.odAxis,
    required this.osSph,
    required this.osCyl,
    required this.osAxis,
    required this.pd,
  });

  /// Throws [ValidationException] if any sanity range is violated.
  void validate() {
    _range('odSph', odSph, -20, 20);
    _range('odCyl', odCyl, -10, 10);
    _axis('odAxis', odAxis);
    _range('osSph', osSph, -20, 20);
    _range('osCyl', osCyl, -10, 10);
    _axis('osAxis', osAxis);
    _range('pd', pd, 20, 80);
  }
}

void _range(String field, double value, double min, double max) {
  if (value < min || value > max) {
    throw ValidationException('$field must be between $min and $max');
  }
}

void _axis(String field, int value) {
  if (value < 1 || value > 180) {
    throw ValidationException('$field must be between 1 and 180');
  }
}

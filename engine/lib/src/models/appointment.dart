import '../errors.dart';
import 'common.dart';

/// Workflow state of an [Appointment].
///
/// Like `orders.status`, this is a CHECK-constrained workflow column,
/// not a managed dropdown: the states and their transitions are business
/// rules, not user-editable labels. Cancelled and completed are terminal
/// — the record is kept for history and cannot move again.
enum AppointmentStatus {
  scheduled('scheduled'),
  cancelled('cancelled'),
  completed('completed');

  final String label;

  const AppointmentStatus(this.label);

  static AppointmentStatus fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () =>
            throw ValidationException('Invalid appointment status: $label'),
      );

  /// Whether this state is terminal (no further transitions allowed).
  bool get isTerminal => this != AppointmentStatus.scheduled;
}

/// Throws [ValidationException] unless [from] -> [to] is a legal
/// appointment status transition. Same-state is a no-op; only a
/// [AppointmentStatus.scheduled] appointment can move, and only to
/// cancelled or completed.
void requireLegalTransition(AppointmentStatus from, AppointmentStatus to) {
  if (from == to) return;
  if (from.isTerminal) {
    throw ValidationException(
      'Cannot change a ${from.label} appointment to ${to.label}',
    );
  }
}

/// An appointment at the optical center: a customer meets a consultant
/// on [date] in the [timeSlot] label.
///
/// The time slot is a plain label whose option list is managed in
/// Settings (dropdown key `appointment_time_slot`, see
/// docs/features/dropdown_management.md), so the engine cannot
/// enum-type it — membership is enforced by the repository layer.
/// Customer and consultant are referenced by id only.
class Appointment {
  final String id;
  final DateTime date;
  final String timeSlot;
  final String customerId;
  final String consultantId;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;

  const Appointment({
    required this.id,
    required this.date,
    required this.timeSlot,
    required this.customerId,
    required this.consultantId,
    this.status = AppointmentStatus.scheduled,
    this.notes,
    required this.createdAt,
  });
}

/// Data required to create or update an [Appointment].
///
/// The id is assigned by the persistence layer on create; the status
/// starts as scheduled and moves only through
/// [AppointmentRepository.setStatus].
class AppointmentDraft {
  final DateTime date;
  final String timeSlot;
  final String customerId;
  final String consultantId;
  final String? notes;

  const AppointmentDraft({
    required this.date,
    required this.timeSlot,
    required this.customerId,
    required this.consultantId,
    this.notes,
  });

  /// Throws [ValidationException] if any business rule is violated.
  ///
  /// Past dates are allowed (recording a walk-in after the fact);
  /// double-booking prevention is deliberately out of scope for v1
  /// (docs/features/appointments.md).
  void validate() {
    requireNonEmpty('timeSlot', timeSlot);
    requireNonEmpty('customerId', customerId);
    requireNonEmpty('consultantId', consultantId);
  }
}

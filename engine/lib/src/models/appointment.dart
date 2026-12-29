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
/// on [date], optionally in the [timeSlot] label.
///
/// The time slot is a plain label whose option list is managed in
/// Settings (dropdown key `appointment_time_slot`, see
/// docs/features/dropdown_management.md), so the engine cannot
/// enum-type it — membership is enforced by the repository layer.
/// It is **optional for now** (owner decision 2026-12-29: the first
/// app_material version books date + customer + consultant only; slots
/// return in a later leg). Customer and consultant are referenced by
/// id only.
class Appointment {
  final String id;
  final DateTime date;
  final String? timeSlot;
  final String customerId;
  final String consultantId;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;

  const Appointment({
    required this.id,
    required this.date,
    this.timeSlot,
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
  final String? timeSlot;
  final String customerId;
  final String consultantId;
  final String? notes;

  const AppointmentDraft({
    required this.date,
    this.timeSlot,
    required this.customerId,
    required this.consultantId,
    this.notes,
  });

  /// Throws [ValidationException] if any business rule is violated.
  ///
  /// Past dates are allowed (recording a walk-in after the fact).
  /// The time slot is optional (see [Appointment]); when one is
  /// provided it must not be blank. Double-booking prevention is a
  /// cross-record rule and lives in [requireNoDoubleBooking],
  /// enforced by the repository layer.
  void validate() {
    final slot = timeSlot;
    if (slot != null) requireNonEmpty('timeSlot', slot);
    requireNonEmpty('customerId', customerId);
    requireNonEmpty('consultantId', consultantId);
  }
}

/// Throws [ValidationException] if [draft] would double-book the
/// consultant: another **scheduled** appointment already exists for the
/// same consultant on the same date (compared date-only) in the same
/// time slot.
///
/// The rule only applies when **both** sides carry a time slot —
/// slot-less appointments (the current app_material scope) never
/// block each other; the rule activates once slots are reintroduced.
///
/// Cancelled and completed appointments never block — their slots are
/// free again. [excludeId] skips one record (the appointment being
/// edited on update, so a record never conflicts with itself).
///
/// Cross-record rule: the draft alone cannot see other appointments,
/// so the repository layer loads the candidate records and calls this
/// on every create/update (docs/features/appointments.md). Customer-side
/// double-booking (same customer in two slots at once) is a possible
/// extension, deliberately not part of this rule.
void requireNoDoubleBooking(
  List<Appointment> existing,
  AppointmentDraft draft, {
  String? excludeId,
}) {
  for (final a in existing) {
    if (a.id == excludeId) continue;
    if (a.status != AppointmentStatus.scheduled) continue;
    if (a.consultantId != draft.consultantId) continue;
    if (!_sameDay(a.date, draft.date)) continue;
    if (a.timeSlot == null || draft.timeSlot == null) continue;
    if (a.timeSlot != draft.timeSlot) continue;
    throw ValidationException(
      'Double booking: this consultant already has a scheduled '
      'appointment at ${a.timeSlot} on ${_formatDay(a.date)}',
    );
  }
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _formatDay(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

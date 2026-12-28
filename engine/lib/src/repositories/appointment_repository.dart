import '../models/appointment.dart';

/// Persistence contract for [Appointment] records.
///
/// The engine defines the interface; implementations live outside the
/// engine (Supabase-backed in the Flutter app, in-memory for tests).
/// The Flutter lane talks to Supabase directly — never the server
/// HTTP API (project AGENTS.md).
///
/// Search/filtering happens client-side in the list page: the
/// searchable text (customer and consultant names) lives in other
/// tables, so the contract exposes a plain [list].
abstract interface class AppointmentRepository {
  /// Lists all appointments, oldest first.
  Future<List<Appointment>> list();

  /// Returns the appointment with the given id, or null if not found.
  Future<Appointment?> getById(String id);

  /// Validates and persists a new appointment (status scheduled).
  /// Returns the stored record.
  Future<Appointment> create(AppointmentDraft draft);

  /// Validates and replaces the appointment with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<Appointment> update(String id, AppointmentDraft draft);

  /// Moves the appointment to [status] (cancel / complete).
  ///
  /// Throws [ValidationException] on an illegal transition (engine rule
  /// [requireLegalTransition]: only scheduled appointments move, to
  /// cancelled or completed) and [NotFoundException] for a missing id.
  Future<Appointment> setStatus(String id, AppointmentStatus status);

  /// Deletes the appointment with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<void> delete(String id);
}

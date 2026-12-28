import '../errors.dart';
import '../models/consultant.dart';

/// Persistence contract for [Consultant] records.
///
/// The engine defines the interface; implementations live outside the
/// engine (e.g. Supabase-backed in the server, in-memory for tests).
abstract interface class ConsultantRepository {
  /// Lists consultants, optionally filtered by a case-insensitive search
  /// term matched against name, role, phone, email, and address.
  Future<List<Consultant>> list({String? search});

  /// Returns the consultant with the given id, or null if not found.
  Future<Consultant?> getById(String id);

  /// Validates and persists a new consultant. Returns the stored record.
  Future<Consultant> create(ConsultantDraft draft);

  /// Validates and replaces the consultant with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<Consultant> update(String id, ConsultantDraft draft);

  /// Deletes the consultant with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<void> delete(String id);
}

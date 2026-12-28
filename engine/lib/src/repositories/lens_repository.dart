import '../models/lens.dart';

/// Persistence contract for [Lens] records.
///
/// The engine defines the interface; implementations live outside the
/// engine (e.g. Supabase-backed in the server, in-memory for tests).
abstract interface class LensRepository {
  /// Lists lenses, optionally filtered by a case-insensitive search
  /// term matched against brand name, model code, type, material,
  /// and coating.
  Future<List<Lens>> list({String? search});

  /// Returns the lens with the given id, or null if not found.
  Future<Lens?> getById(String id);

  /// Validates and persists a new lens. Returns the stored record.
  Future<Lens> create(LensDraft draft);

  /// Validates and replaces the lens with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<Lens> update(String id, LensDraft draft);

  /// Deletes the lens with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<void> delete(String id);
}

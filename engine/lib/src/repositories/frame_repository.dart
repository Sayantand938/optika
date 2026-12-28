import '../models/frame.dart';

/// Persistence contract for [Frame] records.
///
/// The engine defines the interface; implementations live outside the
/// engine (e.g. Supabase-backed in the server, in-memory for tests).
abstract interface class FrameRepository {
  /// Lists frames, optionally filtered by a case-insensitive search
  /// term matched against brand name, model code, and size.
  Future<List<Frame>> list({String? search});

  /// Returns the frame with the given id, or null if not found.
  Future<Frame?> getById(String id);

  /// Validates and persists a new frame. Returns the stored record.
  Future<Frame> create(FrameDraft draft);

  /// Validates and replaces the frame with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<Frame> update(String id, FrameDraft draft);

  /// Deletes the frame with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<void> delete(String id);
}

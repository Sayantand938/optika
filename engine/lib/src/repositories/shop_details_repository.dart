import '../errors.dart';
import '../models/shop_details.dart';

/// Persistence contract for the [ShopDetails] singleton.
///
/// The engine defines the interface; implementations live outside the
/// engine (Supabase-backed in the app, in-memory for tests).
abstract interface class ShopDetailsRepository {
  /// Returns the stored shop details, or null when none are saved yet.
  Future<ShopDetails?> get();

  /// Validates and upserts the singleton record. Returns the stored
  /// record. Throws [ValidationException] if the draft is invalid.
  Future<ShopDetails> save(ShopDetailsDraft draft);
}

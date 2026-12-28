import '../models/customer.dart';

/// Persistence contract for [Customer] records.
///
/// The engine defines the interface; implementations live outside the
/// engine (e.g. Supabase-backed in the server, in-memory for tests).
abstract interface class CustomerRepository {
  /// Lists customers, optionally filtered by a case-insensitive search
  /// term matched against name, phone, email, and address.
  Future<List<Customer>> list({String? search});

  /// Returns the customer with the given id, or null if not found.
  Future<Customer?> getById(String id);

  /// Validates and persists a new customer. Returns the stored record.
  Future<Customer> create(CustomerDraft draft);

  /// Validates and replaces the customer with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<Customer> update(String id, CustomerDraft draft);

  /// Deletes the customer with the given id.
  /// Throws [NotFoundException] if the id does not exist.
  Future<void> delete(String id);
}

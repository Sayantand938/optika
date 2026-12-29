import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [CustomerRepository] — the app-side implementation of the
/// engine's persistence contract. The engine defines the interface;
/// implementations live outside it (Supabase-backed in the server,
/// in-memory here). Seeded with design-time mock data.
///
/// TODO: swap for a persistent implementation (local database or direct
/// Supabase from the app). Providers and screens depend only on the
/// engine contract, so this file is the only thing that changes.
class InMemoryCustomerRepository implements CustomerRepository {
  final List<Customer> _records;

  InMemoryCustomerRepository({List<Customer>? seed})
    : _records = List.of(seed ?? const <Customer>[]);

  @override
  Future<List<Customer>> list({String? search}) async {
    final q = search?.trim().toLowerCase();
    if (q == null || q.isEmpty) return List.unmodifiable(_records);
    return _records.where((c) => _matches(c, q)).toList();
  }

  /// Case-insensitive match against name, phone, email, and address.
  static bool _matches(Customer c, String q) =>
      c.firstName.toLowerCase().contains(q) ||
      c.lastName.toLowerCase().contains(q) ||
      c.phone1.contains(q) ||
      (c.phone2?.contains(q) ?? false) ||
      (c.email?.toLowerCase().contains(q) ?? false) ||
      (c.address?.toLowerCase().contains(q) ?? false);

  @override
  Future<Customer?> getById(String id) async {
    for (final c in _records) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<Customer> create(CustomerDraft draft) async {
    draft.validate();
    final customer = _fromDraft(const Uuid().v4(), draft);
    _records.add(customer);
    return customer;
  }

  @override
  Future<Customer> update(String id, CustomerDraft draft) async {
    draft.validate();
    final index = _records.indexWhere((c) => c.id == id);
    if (index == -1) throw NotFoundException('Customer not found: $id');
    final updated = _fromDraft(id, draft);
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = _records.indexWhere((c) => c.id == id);
    if (index == -1) throw NotFoundException('Customer not found: $id');
    _records.removeAt(index);
  }

  /// Builds the stored record; the persistence layer assigns the id.
  static Customer _fromDraft(String id, CustomerDraft d) => Customer(
    id: id,
    salutation: d.salutation,
    firstName: d.firstName,
    lastName: d.lastName,
    gender: d.gender,
    ageGroup: d.ageGroup,
    phone1: d.phone1,
    phone2: d.phone2,
    email: d.email,
    address: d.address,
    phone1HasWhatsapp: d.phone1HasWhatsapp,
    phone2HasWhatsapp: d.phone2HasWhatsapp,
    rating: d.rating,
  );
}

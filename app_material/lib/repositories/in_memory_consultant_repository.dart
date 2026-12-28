import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [ConsultantRepository] — the app-side implementation of the
/// engine's persistence contract. The engine defines the interface;
/// implementations live outside it (Supabase-backed in the server,
/// in-memory here). Seeded with design-time mock data.
///
/// TODO: swap for a persistent implementation (local database or direct
/// Supabase from the app). Providers and screens depend only on the
/// engine contract, so this file is the only thing that changes.
class InMemoryConsultantRepository implements ConsultantRepository {
  final List<Consultant> _records;

  InMemoryConsultantRepository({List<Consultant>? seed})
    : _records = List.of(seed ?? const <Consultant>[]);

  @override
  Future<List<Consultant>> list({String? search}) async {
    final q = search?.trim().toLowerCase();
    if (q == null || q.isEmpty) return List.unmodifiable(_records);
    return _records.where((c) => _matches(c, q)).toList();
  }

  /// Case-insensitive match against name, role, phone, email, and address.
  static bool _matches(Consultant c, String q) =>
      c.firstName.toLowerCase().contains(q) ||
      c.lastName.toLowerCase().contains(q) ||
      c.role.toLowerCase().contains(q) ||
      c.phone1.contains(q) ||
      (c.phone2?.contains(q) ?? false) ||
      (c.email?.toLowerCase().contains(q) ?? false) ||
      (c.address?.toLowerCase().contains(q) ?? false);

  @override
  Future<Consultant?> getById(String id) async {
    for (final c in _records) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<Consultant> create(ConsultantDraft draft) async {
    draft.validate();
    final consultant = _fromDraft(const Uuid().v4(), draft);
    _records.add(consultant);
    return consultant;
  }

  @override
  Future<Consultant> update(String id, ConsultantDraft draft) async {
    draft.validate();
    final index = _records.indexWhere((c) => c.id == id);
    if (index == -1) throw NotFoundException('Consultant not found: $id');
    final updated = _fromDraft(id, draft);
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = _records.indexWhere((c) => c.id == id);
    if (index == -1) throw NotFoundException('Consultant not found: $id');
    _records.removeAt(index);
  }

  /// Builds the stored record; the persistence layer assigns the id.
  static Consultant _fromDraft(String id, ConsultantDraft d) => Consultant(
    id: id,
    salutation: d.salutation,
    firstName: d.firstName,
    lastName: d.lastName,
    gender: d.gender,
    role: d.role,
    phone1: d.phone1,
    phone2: d.phone2,
    email: d.email,
    address: d.address,
    phone1HasWhatsapp: d.phone1HasWhatsapp,
    phone2HasWhatsapp: d.phone2HasWhatsapp,
    fees: d.fees,
  );
}

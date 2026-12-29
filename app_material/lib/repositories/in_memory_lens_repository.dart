import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [LensRepository] — the app-side implementation of the
/// engine's persistence contract. Seeded with design-time mock data.
///
/// TODO: swap for a persistent implementation (local database or direct
/// Supabase from the app). Providers and screens depend only on the
/// engine contract, so this file is the only thing that changes.
class InMemoryLensRepository implements LensRepository {
  final List<Lens> _records;

  InMemoryLensRepository({List<Lens>? seed})
    : _records = List.of(seed ?? const <Lens>[]);

  @override
  Future<List<Lens>> list({String? search}) async {
    final q = search?.trim().toLowerCase();
    if (q == null || q.isEmpty) return List.unmodifiable(_records);
    return _records.where((l) => _matches(l, q)).toList();
  }

  /// Case-insensitive match against brand, model code, type, material,
  /// and coating — the fields the engine contract documents for lens
  /// search.
  static bool _matches(Lens l, String q) =>
      l.brandName.toLowerCase().contains(q) ||
      l.modelCode.toLowerCase().contains(q) ||
      l.lensType.toLowerCase().contains(q) ||
      l.lensMaterial.toLowerCase().contains(q) ||
      l.lensCoating.toLowerCase().contains(q);

  @override
  Future<Lens?> getById(String id) async {
    for (final l in _records) {
      if (l.id == id) return l;
    }
    return null;
  }

  @override
  Future<Lens> create(LensDraft draft) async {
    draft.validate();
    final lens = _fromDraft(const Uuid().v4(), draft);
    _records.add(lens);
    return lens;
  }

  @override
  Future<Lens> update(String id, LensDraft draft) async {
    draft.validate();
    final index = _records.indexWhere((l) => l.id == id);
    if (index == -1) throw NotFoundException('Lens not found: $id');
    final updated = _fromDraft(id, draft);
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = _records.indexWhere((l) => l.id == id);
    if (index == -1) throw NotFoundException('Lens not found: $id');
    _records.removeAt(index);
  }

  /// Builds the stored record; the persistence layer assigns the id.
  static Lens _fromDraft(String id, LensDraft d) => Lens(
    id: id,
    brandName: d.brandName,
    modelCode: d.modelCode,
    lensType: d.lensType,
    lensMaterial: d.lensMaterial,
    lensCoating: d.lensCoating,
    lensIndex: d.lensIndex,
    mrp: d.mrp,
    offerPrice: d.offerPrice,
    description: d.description,
  );
}

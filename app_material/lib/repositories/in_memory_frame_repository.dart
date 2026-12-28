import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [FrameRepository] — the app-side implementation of the
/// engine's persistence contract. Seeded with design-time mock data.
///
/// TODO: swap for a persistent implementation (local database or direct
/// Supabase from the app). Providers and screens depend only on the
/// engine contract, so this file is the only thing that changes.
class InMemoryFrameRepository implements FrameRepository {
  final List<Frame> _records;

  InMemoryFrameRepository({List<Frame>? seed})
    : _records = List.of(seed ?? const <Frame>[]);

  @override
  Future<List<Frame>> list({String? search}) async {
    final q = search?.trim().toLowerCase();
    if (q == null || q.isEmpty) return List.unmodifiable(_records);
    return _records.where((f) => _matches(f, q)).toList();
  }

  /// Case-insensitive match against brand, model code, and size —
  /// the fields the engine contract documents for frame search.
  static bool _matches(Frame f, String q) =>
      f.brandName.toLowerCase().contains(q) ||
      f.modelCode.toLowerCase().contains(q) ||
      f.size.toLowerCase().contains(q);

  @override
  Future<Frame?> getById(String id) async {
    for (final f in _records) {
      if (f.id == id) return f;
    }
    return null;
  }

  @override
  Future<Frame> create(FrameDraft draft) async {
    draft.validate();
    final frame = _fromDraft(const Uuid().v4(), draft);
    _records.add(frame);
    return frame;
  }

  @override
  Future<Frame> update(String id, FrameDraft draft) async {
    draft.validate();
    final index = _records.indexWhere((f) => f.id == id);
    if (index == -1) throw NotFoundException('Frame not found: $id');
    final updated = _fromDraft(id, draft);
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = _records.indexWhere((f) => f.id == id);
    if (index == -1) throw NotFoundException('Frame not found: $id');
    _records.removeAt(index);
  }

  /// Builds the stored record; the persistence layer assigns the id.
  static Frame _fromDraft(String id, FrameDraft d) => Frame(
    id: id,
    brandName: d.brandName,
    modelCode: d.modelCode,
    size: d.size,
    frameCategory: d.frameCategory,
    gender: d.gender,
    frameMaterial: d.frameMaterial,
    frameShape: d.frameShape,
    frameColor: d.frameColor,
    warranty: d.warranty,
    mrp: d.mrp,
    offerPrice: d.offerPrice,
  );
}

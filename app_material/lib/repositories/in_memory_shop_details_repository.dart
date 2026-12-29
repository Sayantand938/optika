import 'package:engine/engine.dart';

/// In-memory [ShopDetailsRepository] — the config-free fallback (tests,
/// design-time runs). Seeded with [mockShopDetails]; the singleton is
/// replaced wholesale on every save.
class InMemoryShopDetailsRepository implements ShopDetailsRepository {
  ShopDetails? _record;

  InMemoryShopDetailsRepository({ShopDetails? seed}) : _record = seed;

  @override
  Future<ShopDetails?> get() async => _record;

  @override
  Future<ShopDetails> save(ShopDetailsDraft draft) async {
    draft.validate();
    final saved = ShopDetails(
      id: 'true',
      name: draft.name,
      ownerName: draft.ownerName,
      phone1: draft.phone1,
      phone2: draft.phone2,
      email: draft.email,
      address: draft.address,
      gstNumber: draft.normalizedGst,
    );
    _record = saved;
    return saved;
  }
}

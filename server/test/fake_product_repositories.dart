/// Minimal catalogue fakes for the order handler tests: the add-item
/// handler resolves the unit price via [FrameRepository.getById] /
/// [LensRepository.getById], so only reads are implemented.
library;

import 'package:engine/engine.dart';


Frame fakeFrame(String id, double offerPrice) => Frame(
      id: id,
      brandName: 'Acme',
      modelCode: 'F-1',
      size: 'M',
      frameCategory: FrameCategory.frame,
      gender: Gender.other,
      frameMaterial: FrameMaterial.plastic,
      frameShape: FrameShape.square,
      frameColor: FrameColor.blue,
      warranty: WarrantyPeriod.sixMonths,
      mrp: offerPrice + 500,
      offerPrice: offerPrice,
    );

Lens fakeLens(String id, double offerPrice) => Lens(
      id: id,
      brandName: 'Acme',
      modelCode: 'L-1',
      lensType: LensType.singleVision,
      lensMaterial: LensMaterial.hardCoat,
      lensCoating: LensCoating.blue,
      lensIndex: 1.56,
      mrp: offerPrice + 500,
      offerPrice: offerPrice,
    );

class FakeFrameRepository implements FrameRepository {
  final Map<String, Frame> frames = {};

  void seed(Frame f) => frames[f.id] = f;

  @override
  Future<List<Frame>> list({String? search}) async => frames.values.toList();

  @override
  Future<Frame?> getById(String id) async => frames[id];

  @override
  Future<Frame> create(FrameDraft draft) async => throw UnimplementedError();

  @override
  Future<Frame> update(String id, FrameDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<void> delete(String id) async => throw UnimplementedError();
}

class FakeLensRepository implements LensRepository {
  final Map<String, Lens> lenses = {};

  void seed(Lens l) => lenses[l.id] = l;

  @override
  Future<List<Lens>> list({String? search}) async => lenses.values.toList();

  @override
  Future<Lens?> getById(String id) async => lenses[id];

  @override
  Future<Lens> create(LensDraft draft) async => throw UnimplementedError();

  @override
  Future<Lens> update(String id, LensDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<void> delete(String id) async => throw UnimplementedError();
}

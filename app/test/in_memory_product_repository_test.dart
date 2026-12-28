import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/data/mock_frames.dart';
import 'package:app/data/mock_lenses.dart';
import 'package:app/repositories/in_memory_frame_repository.dart';
import 'package:app/repositories/in_memory_lens_repository.dart';

FrameDraft frameDraft({
  String brandName = 'Titan',
  String modelCode = 'TT-9999',
  String size = '52-18-145',
  double mrp = 2500,
  double offerPrice = 1999,
}) => FrameDraft(
  brandName: brandName,
  modelCode: modelCode,
  size: size,
  frameCategory: FrameCategory.frame,
  gender: Gender.male,
  frameMaterial: FrameMaterial.plastic,
  frameShape: FrameShape.square,
  frameColor: FrameColor.red,
  warranty: WarrantyPeriod.threeMonths,
  mrp: mrp,
  offerPrice: offerPrice,
);

LensDraft lensDraft({
  String brandName = 'Essilor',
  String modelCode = 'ES-9999',
  double lensIndex = 1.6,
  double mrp = 3000,
  double offerPrice = 2400,
}) => LensDraft(
  brandName: brandName,
  modelCode: modelCode,
  lensType: LensType.singleVision,
  lensMaterial: LensMaterial.blueCut,
  lensCoating: LensCoating.blue,
  lensIndex: lensIndex,
  mrp: mrp,
  offerPrice: offerPrice,
);

void main() {
  group('InMemoryFrameRepository', () {
    late InMemoryFrameRepository repo;

    setUp(() => repo = InMemoryFrameRepository(seed: mockFrames));

    test('list returns the seed and search filters case-insensitively',
        () async {
      final all = await repo.list();
      expect(all.length, 5);

      final byBrand = await repo.list(search: 'RAY-BAN');
      expect(byBrand.length, 1);
      expect(byBrand.first.id, 'f2');

      final bySize = await repo.list(search: '52-18');
      expect(bySize.length, 1);
      expect(bySize.first.id, 'f1');

      final none = await repo.list(search: 'zzz-no-match');
      expect(none, isEmpty);
    });

    test('create validates, assigns an id, and appends', () async {
      final created = await repo.create(frameDraft());
      expect(created.id, isNotEmpty);
      expect((await repo.list()).length, 6);
      expect(await repo.getById(created.id), isNotNull);
    });

    test('create rejects an invalid draft (offerPrice > mrp)', () async {
      await expectLater(
        repo.create(frameDraft(mrp: 1000, offerPrice: 1500)),
        throwsA(isA<ValidationException>()),
      );
      expect((await repo.list()).length, 5);
    });

    test('update replaces the record; missing id throws NotFound',
        () async {
      final updated = await repo.update('f1', frameDraft(brandName: 'NewCo'));
      expect(updated.id, 'f1');
      expect(updated.brandName, 'NewCo');
      expect((await repo.getById('f1'))!.brandName, 'NewCo');

      await expectLater(
        repo.update('nope', frameDraft()),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('delete removes the record; missing id throws NotFound', () async {
      await repo.delete('f1');
      expect((await repo.list()).length, 4);
      expect(await repo.getById('f1'), isNull);

      await expectLater(
        repo.delete('f1'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('InMemoryLensRepository', () {
    late InMemoryLensRepository repo;

    setUp(() => repo = InMemoryLensRepository(seed: mockLenses));

    test('list returns the seed and search filters case-insensitively',
        () async {
      final all = await repo.list();
      expect(all.length, 5);

      final byBrand = await repo.list(search: 'essilor');
      expect(byBrand.length, 2);

      final byType = await repo.list(search: 'Progressive');
      expect(byType.length, 2);

      final byMaterial = await repo.list(search: 'hard coat');
      expect(byMaterial.length, 2);

      final none = await repo.list(search: 'zzz-no-match');
      expect(none, isEmpty);
    });

    test('create validates, assigns an id, and appends', () async {
      final created = await repo.create(lensDraft());
      expect(created.id, isNotEmpty);
      expect((await repo.list()).length, 6);
      expect(await repo.getById(created.id), isNotNull);
    });

    test('create rejects an invalid draft (lensIndex <= 0)', () async {
      await expectLater(
        repo.create(lensDraft(lensIndex: 0)),
        throwsA(isA<ValidationException>()),
      );
      expect((await repo.list()).length, 5);
    });

    test('update replaces the record; missing id throws NotFound',
        () async {
      final updated = await repo.update('l1', lensDraft(brandName: 'NewCo'));
      expect(updated.id, 'l1');
      expect(updated.brandName, 'NewCo');
      expect((await repo.getById('l1'))!.brandName, 'NewCo');

      await expectLater(
        repo.update('nope', lensDraft()),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('delete removes the record; missing id throws NotFound', () async {
      await repo.delete('l1');
      expect((await repo.list()).length, 4);
      expect(await repo.getById('l1'), isNull);

      await expectLater(
        repo.delete('l1'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}

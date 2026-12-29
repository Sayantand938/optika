import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('LensSnapshot.validate', () {
    test('accepts a valid snapshot', () {
      expect(lensSnapshot.validate, returnsNormally);
    });

    test('rejects empty required labels', () {
      for (final mutate in [
        (LensSnapshot s) => LensSnapshot(
              brandName: '',
              modelCode: s.modelCode,
              lensType: s.lensType,
              lensMaterial: s.lensMaterial,
              lensCoating: s.lensCoating,
              lensIndex: s.lensIndex,
              mrp: s.mrp,
              offerPrice: s.offerPrice,
              description: s.description,
            ),
        (LensSnapshot s) => LensSnapshot(
              brandName: s.brandName,
              modelCode: s.modelCode,
              lensType: s.lensType,
              lensMaterial: s.lensMaterial,
              lensCoating: s.lensCoating,
              lensIndex: '',
              mrp: s.mrp,
              offerPrice: s.offerPrice,
              description: s.description,
            ),
      ]) {
        expect(
          () => mutate(lensSnapshot).validate(),
          throwsA(isA<ValidationException>()),
        );
      }
    });

    test('rejects mrp <= 0, negative offer, offer above mrp', () {
      LensSnapshot copyWith({double? mrp, double? offerPrice}) =>
          LensSnapshot(
            brandName: lensSnapshot.brandName,
            modelCode: lensSnapshot.modelCode,
            lensType: lensSnapshot.lensType,
            lensMaterial: lensSnapshot.lensMaterial,
            lensCoating: lensSnapshot.lensCoating,
            lensIndex: lensSnapshot.lensIndex,
            mrp: mrp ?? lensSnapshot.mrp,
            offerPrice: offerPrice ?? lensSnapshot.offerPrice,
            description: lensSnapshot.description,
          );
      expect(() => copyWith(mrp: 0).validate(),
          throwsA(isA<ValidationException>()));
      expect(() => copyWith(offerPrice: -1).validate(),
          throwsA(isA<ValidationException>()));
      expect(() => copyWith(mrp: 1000, offerPrice: 1500).validate(),
          throwsA(isA<ValidationException>()));
    });
  });

  test('summary joins the labels with middots', () {
    expect(
      lensSnapshot.summary,
      'Essilor · ES-2000 · Single Vision · Polycarbonate · '
      'Anti-Reflective · 1.67',
    );
  });

  group('equality', () {
    test('identical snapshots are equal', () {
      expect(lensSnapshot, lensSnapshot);
      expect(lensSnapshot.hashCode, lensSnapshot.hashCode);
    });

    test('any field difference breaks equality', () {
      const other = LensSnapshot(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Single Vision',
        lensMaterial: 'Polycarbonate',
        lensCoating: 'Anti-Reflective',
        lensIndex: '1.67',
        mrp: 3000,
        offerPrice: 1200, // customized price
        description: 'Clear lenses with anti-glare coating',
      );
      expect(lensSnapshot == other, isFalse);
    });
  });
}

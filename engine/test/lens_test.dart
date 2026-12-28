import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('LensType', () {
    test('parses valid labels', () {
      expect(LensType.fromLabel('Single Vision'), LensType.singleVision);
      expect(LensType.fromLabel('Bifocal'), LensType.bifocal);
      expect(LensType.fromLabel('Progressive'), LensType.progressive);
    });

    test('rejects invalid label', () {
      expect(
        () => LensType.fromLabel('Trifocal'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('LensMaterial', () {
    test('parses valid labels', () {
      expect(LensMaterial.fromLabel('Blue Cut'), LensMaterial.blueCut);
      expect(LensMaterial.fromLabel('Blue Cut PG'), LensMaterial.blueCutPg);
      expect(LensMaterial.fromLabel('Hard Coat'), LensMaterial.hardCoat);
      expect(
        LensMaterial.fromLabel('Photochromatic'),
        LensMaterial.photochromatic,
      );
    });

    test('rejects invalid label', () {
      expect(
        () => LensMaterial.fromLabel('Polycarbonate'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('LensCoating', () {
    test('parses valid labels', () {
      expect(LensCoating.fromLabel('Blue'), LensCoating.blue);
      expect(LensCoating.fromLabel('Green'), LensCoating.green);
    });

    test('rejects invalid label', () {
      expect(
        () => LensCoating.fromLabel('Red'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('LensDraft.validate', () {
    const valid = LensDraft(
      brandName: 'Essilor',
      modelCode: 'ES-2000',
      lensType: LensType.progressive,
      lensMaterial: LensMaterial.blueCut,
      lensCoating: LensCoating.green,
      lensIndex: 1.67,
      mrp: 4500,
      offerPrice: 3600,
    );

    test('accepts valid draft', () {
      expect(valid.validate, returnsNormally);
    });

    test('rejects empty brandName', () {
      const draft = LensDraft(
        brandName: '',
        modelCode: 'ES-2000',
        lensType: LensType.progressive,
        lensMaterial: LensMaterial.blueCut,
        lensCoating: LensCoating.green,
        lensIndex: 1.67,
        mrp: 4500,
        offerPrice: 3600,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects zero lensIndex', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: LensType.progressive,
        lensMaterial: LensMaterial.blueCut,
        lensCoating: LensCoating.green,
        lensIndex: 0,
        mrp: 4500,
        offerPrice: 3600,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects negative lensIndex', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: LensType.progressive,
        lensMaterial: LensMaterial.blueCut,
        lensCoating: LensCoating.green,
        lensIndex: -1.5,
        mrp: 4500,
        offerPrice: 3600,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects zero mrp', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: LensType.progressive,
        lensMaterial: LensMaterial.blueCut,
        lensCoating: LensCoating.green,
        lensIndex: 1.67,
        mrp: 0,
        offerPrice: 0,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects offerPrice above mrp', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: LensType.progressive,
        lensMaterial: LensMaterial.blueCut,
        lensCoating: LensCoating.green,
        lensIndex: 1.67,
        mrp: 4500,
        offerPrice: 5000,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('Lens.description', () {
    test('joins properties with middots, index fixed to 2 decimals', () {
      const lens = Lens(
        id: 'l1',
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: LensType.progressive,
        lensMaterial: LensMaterial.blueCut,
        lensCoating: LensCoating.green,
        lensIndex: 1.67,
        mrp: 4500,
        offerPrice: 3600,
      );
      expect(
        lens.description,
        'Essilor · ES-2000 · Progressive · Blue Cut · Green · 1.67',
      );
    });

    test('pads single-decimal index', () {
      const lens = Lens(
        id: 'l2',
        brandName: 'Zeiss',
        modelCode: 'ZS-350',
        lensType: LensType.bifocal,
        lensMaterial: LensMaterial.hardCoat,
        lensCoating: LensCoating.green,
        lensIndex: 1.5,
        mrp: 2800,
        offerPrice: 2240,
      );
      expect(
        lens.description,
        'Zeiss · ZS-350 · Bifocal · Hard Coat · Green · 1.50',
      );
    });
  });
}

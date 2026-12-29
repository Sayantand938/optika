import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {



  group('LensDraft.validate', () {
    const valid = LensDraft(
      brandName: 'Essilor',
      modelCode: 'ES-2000',
      lensType: 'Progressive',
      lensMaterial: 'Blue Cut',
      lensCoating: 'Green',
      lensIndex: 1.67,
      mrp: 4500,
      offerPrice: 3600,
      description: '',
    );

    test('accepts valid draft', () {
      expect(valid.validate, returnsNormally);
    });

    test('rejects empty brandName', () {
      const draft = LensDraft(
        brandName: '',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: 1.67,
        mrp: 4500,
        offerPrice: 3600,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects zero lensIndex', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: 0,
        mrp: 4500,
        offerPrice: 3600,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects negative lensIndex', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: -1.5,
        mrp: 4500,
        offerPrice: 3600,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects zero mrp', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: 1.67,
        mrp: 0,
        offerPrice: 0,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects offerPrice above mrp', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: 1.67,
        mrp: 4500,
        offerPrice: 5000,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('Lens.summary', () {
    test('joins properties with middots, index fixed to 2 decimals', () {
      const lens = Lens(
        id: 'l1',
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: 1.67,
        mrp: 4500,
        offerPrice: 3600,
        description: '',
      );
      expect(
        lens.summary,
        'Essilor · ES-2000 · Progressive · Blue Cut · Green · 1.67',
      );
    });

    test('pads single-decimal index', () {
      const lens = Lens(
        id: 'l2',
        brandName: 'Zeiss',
        modelCode: 'ZS-350',
        lensType: 'Bifocal',
        lensMaterial: 'Hard Coat',
        lensCoating: 'Green',
        lensIndex: 1.5,
        mrp: 2800,
        offerPrice: 2240,
        description: '',
      );
      expect(
        lens.summary,
        'Zeiss · ZS-350 · Bifocal · Hard Coat · Green · 1.50',
      );
    });
  });
}

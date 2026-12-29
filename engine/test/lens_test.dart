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
      lensIndex: '1.67',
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
        lensIndex: '1.67',
        mrp: 4500,
        offerPrice: 3600,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects empty lensIndex', () {
      const draft = LensDraft(
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: '',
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
        lensIndex: '1.67',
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
        lensIndex: '1.67',
        mrp: 4500,
        offerPrice: 5000,
        description: '',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('Lens.summary', () {
    test('joins properties with middots', () {
      const lens = Lens(
        id: 'l1',
        brandName: 'Essilor',
        modelCode: 'ES-2000',
        lensType: 'Progressive',
        lensMaterial: 'Blue Cut',
        lensCoating: 'Green',
        lensIndex: '1.67',
        mrp: 4500,
        offerPrice: 3600,
        description: '',
      );
      expect(
        lens.summary,
        'Essilor · ES-2000 · Progressive · Blue Cut · Green · 1.67',
      );
    });

    test('uses the managed index label verbatim', () {
      const lens = Lens(
        id: 'l2',
        brandName: 'Nikon',
        modelCode: 'NK-720',
        lensType: 'Progressive',
        lensMaterial: 'Hard Coat',
        lensCoating: 'Green',
        lensIndex: '1.74',
        mrp: 6500,
        offerPrice: 5200,
        description: '',
      );
      expect(
        lens.summary,
        'Nikon · NK-720 · Progressive · Hard Coat · Green · 1.74',
      );
    });
  });
}

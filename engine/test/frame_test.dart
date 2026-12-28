import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {





  group('FrameDraft.validate', () {
    const valid = FrameDraft(
      brandName: 'Titan',
      modelCode: 'TT-1024',
      size: '52-18-145',
      frameCategory: 'Frame',
      gender: 'Male',
      frameMaterial: 'Plastic',
      frameShape: 'Square',
      frameColor: 'Red',
      warranty: '3M',
      mrp: 2500,
      offerPrice: 1999,
    );

    test('accepts valid draft', () {
      expect(valid.validate, returnsNormally);
    });

    test('rejects empty brandName', () {
      const draft = FrameDraft(
        brandName: ' ',
        modelCode: 'TT-1024',
        size: 'M',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'Plastic',
        frameShape: 'Square',
        frameColor: 'Red',
        warranty: '3M',
        mrp: 2500,
        offerPrice: 1999,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects zero mrp', () {
      const draft = FrameDraft(
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: 'M',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'Plastic',
        frameShape: 'Square',
        frameColor: 'Red',
        warranty: '3M',
        mrp: 0,
        offerPrice: 0,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects offerPrice above mrp', () {
      const draft = FrameDraft(
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: 'M',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'Plastic',
        frameShape: 'Square',
        frameColor: 'Red',
        warranty: '3M',
        mrp: 2500,
        offerPrice: 3000,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('Frame.description', () {
    test('joins all chosen properties with middots', () {
      const frame = Frame(
        id: 'f1',
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: '52-18-145',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'Plastic',
        frameShape: 'Square',
        frameColor: 'Red',
        warranty: '3M',
        mrp: 2500,
        offerPrice: 1999,
      );
      expect(
        frame.description,
        'Titan · TT-1024 · 52-18-145 · Frame · Male · Plastic · Square · Red · 3M',
      );
    });
  });
}

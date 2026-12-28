import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('FrameCategory', () {
    test('parses valid labels', () {
      expect(FrameCategory.fromLabel('Frame'), FrameCategory.frame);
      expect(FrameCategory.fromLabel('Sunglass'), FrameCategory.sunglass);
    });

    test('rejects invalid label', () {
      expect(
        () => FrameCategory.fromLabel('Goggle'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('FrameMaterial', () {
    test('parses valid labels', () {
      expect(FrameMaterial.fromLabel('Plastic'), FrameMaterial.plastic);
      expect(FrameMaterial.fromLabel('TR90'), FrameMaterial.tr90);
      expect(FrameMaterial.fromLabel('SHELL'), FrameMaterial.shell);
    });

    test('rejects invalid label', () {
      expect(
        () => FrameMaterial.fromLabel('Metal'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('FrameShape', () {
    test('parses valid labels', () {
      expect(FrameShape.fromLabel('Square'), FrameShape.square);
      expect(FrameShape.fromLabel('Round'), FrameShape.round);
      expect(FrameShape.fromLabel('Hexa'), FrameShape.hexa);
      expect(FrameShape.fromLabel('Cat Eye'), FrameShape.catEye);
    });

    test('rejects invalid label', () {
      expect(
        () => FrameShape.fromLabel('Oval'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('FrameColor', () {
    test('parses valid labels', () {
      expect(FrameColor.fromLabel('Red'), FrameColor.red);
      expect(FrameColor.fromLabel('Green'), FrameColor.green);
      expect(FrameColor.fromLabel('Blue'), FrameColor.blue);
    });

    test('rejects invalid label', () {
      expect(
        () => FrameColor.fromLabel('Black'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('WarrantyPeriod', () {
    test('parses valid labels', () {
      expect(WarrantyPeriod.fromLabel('3M'), WarrantyPeriod.threeMonths);
      expect(WarrantyPeriod.fromLabel('6M'), WarrantyPeriod.sixMonths);
      expect(WarrantyPeriod.fromLabel('1Y'), WarrantyPeriod.oneYear);
      expect(WarrantyPeriod.fromLabel('1.5Y'), WarrantyPeriod.eighteenMonths);
    });

    test('rejects invalid label', () {
      expect(
        () => WarrantyPeriod.fromLabel('2Y'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('FrameDraft.validate', () {
    const valid = FrameDraft(
      brandName: 'Titan',
      modelCode: 'TT-1024',
      size: '52-18-145',
      frameCategory: FrameCategory.frame,
      gender: Gender.male,
      frameMaterial: FrameMaterial.plastic,
      frameShape: FrameShape.square,
      frameColor: FrameColor.red,
      warranty: WarrantyPeriod.threeMonths,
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
        frameCategory: FrameCategory.frame,
        gender: Gender.male,
        frameMaterial: FrameMaterial.plastic,
        frameShape: FrameShape.square,
        frameColor: FrameColor.red,
        warranty: WarrantyPeriod.threeMonths,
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
        frameCategory: FrameCategory.frame,
        gender: Gender.male,
        frameMaterial: FrameMaterial.plastic,
        frameShape: FrameShape.square,
        frameColor: FrameColor.red,
        warranty: WarrantyPeriod.threeMonths,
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
        frameCategory: FrameCategory.frame,
        gender: Gender.male,
        frameMaterial: FrameMaterial.plastic,
        frameShape: FrameShape.square,
        frameColor: FrameColor.red,
        warranty: WarrantyPeriod.threeMonths,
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
        frameCategory: FrameCategory.frame,
        gender: Gender.male,
        frameMaterial: FrameMaterial.plastic,
        frameShape: FrameShape.square,
        frameColor: FrameColor.red,
        warranty: WarrantyPeriod.threeMonths,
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

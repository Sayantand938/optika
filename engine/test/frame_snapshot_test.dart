import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('FrameSnapshot.validate', () {
    test('accepts a valid snapshot', () {
      expect(frameSnapshot.validate, returnsNormally);
    });

    test('accepts empty notes', () {
      const snapshot = FrameSnapshot(
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: 'Medium',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'TR90',
        frameShape: 'Square',
        frameColor: 'Blue',
        warranty: '1Y',
        mrp: 2500,
        offerPrice: 1999,
        notes: '',
      );
      expect(snapshot.validate, returnsNormally);
    });

    test('rejects empty required labels', () {
      const snapshot = FrameSnapshot(
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: '',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'TR90',
        frameShape: 'Square',
        frameColor: 'Blue',
        warranty: '1Y',
        mrp: 2500,
        offerPrice: 1999,
        notes: '',
      );
      expect(snapshot.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects zero mrp', () {
      const snapshot = FrameSnapshot(
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: 'Medium',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'TR90',
        frameShape: 'Square',
        frameColor: 'Blue',
        warranty: '1Y',
        mrp: 0,
        offerPrice: 0,
        notes: '',
      );
      expect(snapshot.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects offerPrice above mrp', () {
      const snapshot = FrameSnapshot(
        brandName: 'Titan',
        modelCode: 'TT-1024',
        size: 'Medium',
        frameCategory: 'Frame',
        gender: 'Male',
        frameMaterial: 'TR90',
        frameShape: 'Square',
        frameColor: 'Blue',
        warranty: '1Y',
        mrp: 2500,
        offerPrice: 3000,
        notes: '',
      );
      expect(snapshot.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('FrameSnapshot.summary', () {
    test('joins the chosen values with middots', () {
      expect(
        frameSnapshot.summary,
        'Frame · Titan · TT-1024 · Male · TR90 · Medium · '
            'Square · Blue · 1Y',
      );
    });

    test('excludes prices and the notes', () {
      expect(frameSnapshot.summary, isNot(contains('2500')));
      expect(frameSnapshot.summary, isNot(contains('1999')));
    });
  });
}

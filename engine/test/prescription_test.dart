import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('PrescriptionDraft.validate', () {
    const valid = PrescriptionDraft(
      odSph: -2.25,
      odCyl: -0.75,
      odAxis: 90,
      osSph: -2.0,
      osCyl: -0.5,
      osAxis: 85,
      add: 1.0,
    );

    test('accepts a valid prescription', () {
      expect(valid.validate, returnsNormally);
    });

    test('accepts boundary values', () {
      const edge = PrescriptionDraft(
        odSph: -20,
        odCyl: -10,
        odAxis: 1,
        osSph: 20,
        osCyl: 10,
        osAxis: 180,
        add: 6,
      );
      expect(edge.validate, returnsNormally);
    });

    test('accepts a zero add (no near correction)', () {
      const noAdd = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 0,
      );
      expect(noAdd.validate, returnsNormally);
    });

    test('rejects an out-of-range sphere', () {
      const bad = PrescriptionDraft(
        odSph: 25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.0,
      );
      expect(
        bad.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('odSph'),
          ),
        ),
      );
    });

    test('rejects an out-of-range cylinder', () {
      const bad = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -12,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.0,
      );
      expect(
        bad.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('odCyl'),
          ),
        ),
      );
    });

    test('rejects an axis outside 1-180', () {
      const bad = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 0,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.0,
      );
      expect(
        bad.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('odAxis'),
          ),
        ),
      );
    });

    test('rejects a negative add', () {
      const bad = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: -1.0,
      );
      expect(
        bad.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('add'),
          ),
        ),
      );
    });

    test('rejects an out-of-range add', () {
      const bad = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 8.0,
      );
      expect(
        bad.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('add'),
          ),
        ),
      );
    });
  });

  group('Prescription.fromDraft', () {
    test('copies every field', () {
      const draft = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.0,
      );
      final p = Prescription.fromDraft(draft);
      expect(p.odSph, -2.25);
      expect(p.odCyl, -0.75);
      expect(p.odAxis, 90);
      expect(p.osSph, -2.0);
      expect(p.osCyl, -0.5);
      expect(p.osAxis, 85);
      expect(p.add, 1.0);
    });
  });

  group('Prescription near SPH (derived)', () {
    test('near SPH is distance SPH + add, per eye', () {
      const p = Prescription(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.0,
      );
      expect(p.odNearSph, -1.25);
      expect(p.osNearSph, -1.0);
    });

    test('zero add keeps near equal to distance', () {
      const p = Prescription(
        odSph: 1.5,
        odCyl: 0,
        odAxis: 90,
        osSph: 1.25,
        osCyl: 0,
        osAxis: 85,
        add: 0,
      );
      expect(p.odNearSph, 1.5);
      expect(p.osNearSph, 1.25);
    });
  });
}

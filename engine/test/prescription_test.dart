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
      pd: 62,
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
        pd: 20,
      );
      expect(edge.validate, returnsNormally);
    });

    test('rejects an out-of-range sphere', () {
      const bad = PrescriptionDraft(
        odSph: 25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        pd: 62,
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
        pd: 62,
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
        pd: 62,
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

    test('rejects an out-of-range PD', () {
      const bad = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        pd: 95,
      );
      expect(
        bad.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('pd'),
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
        pd: 62,
      );
      final p = Prescription.fromDraft(draft);
      expect(p.odSph, -2.25);
      expect(p.odCyl, -0.75);
      expect(p.odAxis, 90);
      expect(p.osSph, -2.0);
      expect(p.osCyl, -0.5);
      expect(p.osAxis, 85);
      expect(p.pd, 62);
    });
  });
}

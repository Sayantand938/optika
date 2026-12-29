import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('OrderItemType', () {
    test('fromLabel parses known labels', () {
      expect(OrderItemType.fromLabel('frame'), OrderItemType.frame);
      expect(OrderItemType.fromLabel('lens'), OrderItemType.lens);
    });

    test('fromLabel rejects unknown labels', () {
      expect(
        () => OrderItemType.fromLabel('contact'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('OrderItemDraft.validate', () {
    test('accepts a valid lens draft', () {
      expect(lensDraft.validate, returnsNormally);
    });

    test('accepts a valid frame draft', () {
      expect(frameDraft.validate, returnsNormally);
    });

    test('rejects an empty productId on a lens line', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: '  ',
        lens: lensSnapshot,
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects a frame line without a snapshot', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.frame,
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects a frame line carrying a product id', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.frame,
        productId: 'f1',
        frame: frameSnapshot,
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects a lens line carrying a frame snapshot', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        frame: frameSnapshot,
        lens: lensSnapshot,
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects a lens line without a lens snapshot', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects a frame line carrying a lens snapshot', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.frame,
        frame: frameSnapshot,
        lens: lensSnapshot,
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects an invalid lens snapshot', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        lens: LensSnapshot(
          brandName: 'Essilor',
          modelCode: 'ES-2000',
          lensType: 'Single Vision',
          lensMaterial: 'Polycarbonate',
          lensCoating: 'Anti-Reflective',
          lensIndex: '1.67',
          mrp: 1000,
          offerPrice: 1500,
          description: '',
        ),
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects an invalid frame snapshot', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.frame,
        frame: FrameSnapshot(
          brandName: '',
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
        ),
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects quantity below 1', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        lens: lensSnapshot,
        quantity: 0,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  test('OrderItem.lineTotal is unitPrice x quantity', () {
    const item = OrderItem(
      id: 'i1',
      orderId: 'o1',
      productType: OrderItemType.lens,
      productId: 'l1',
      lens: lensSnapshot,
      quantity: 3,
      unitPrice: 499.5,
    );
    expect(item.lineTotal, 1498.5);
  });
}

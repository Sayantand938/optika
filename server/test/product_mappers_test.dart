import 'package:engine/engine.dart';
import 'package:server/src/product_mappers.dart';
import 'package:test/test.dart';

void main() {
  group('frame mapping', () {
    final row = {
      'id': 'f1',
      'brand_name': 'Titan',
      'model_code': 'TT-1024',
      'size': '52-18-145',
      'frame_category': 'Frame',
      'gender': 'Male',
      'frame_material': 'Plastic',
      'frame_shape': 'Square',
      'frame_color': 'Red',
      'warranty': '3M',
      'mrp': 2500,
      'offer_price': 1999,
    };

    test('row -> model handles all enums and pricing', () {
      final frame = frameFromRow(row);
      expect(frame.brandName, 'Titan');
      expect(frame.frameCategory, FrameCategory.frame);
      expect(frame.gender, Gender.male);
      expect(frame.frameMaterial, FrameMaterial.plastic);
      expect(frame.frameShape, FrameShape.square);
      expect(frame.frameColor, FrameColor.red);
      expect(frame.warranty, WarrantyPeriod.threeMonths);
      expect(frame.mrp, 2500.0);
      expect(frame.offerPrice, 1999.0);
    });

    test('model -> API JSON uses camelCase keys and derived description', () {
      final api = frameToApi(frameFromRow(row));
      expect(api['brandName'], 'Titan');
      expect(api['frameCategory'], 'Frame');
      expect(api['gender'], 'Male');
      expect(api['frameMaterial'], 'Plastic');
      expect(api['frameShape'], 'Square');
      expect(api['frameColor'], 'Red');
      expect(api['warranty'], '3M');
      expect(api['mrp'], 2500.0);
      expect(api['offerPrice'], 1999.0);
      expect(
        api['description'],
        'Titan · TT-1024 · 52-18-145 · Frame · Male · Plastic · Square · Red · 3M',
      );
    });

    test('API JSON -> draft -> row uses snake_case keys', () {
      final draft = frameDraftFromApi({
        'brandName': 'Ray-Ban',
        'modelCode': 'RB-3447',
        'size': '58-14-145',
        'frameCategory': 'Sunglass',
        'gender': 'Female',
        'frameMaterial': 'TR90',
        'frameShape': 'Round',
        'frameColor': 'Blue',
        'warranty': '1Y',
        'mrp': 8990,
        'offerPrice': 7490,
      });
      expect(draft.frameCategory, FrameCategory.sunglass);
      expect(draft.gender, Gender.female);
      expect(draft.warranty, WarrantyPeriod.oneYear);
      final map = frameDraftToRow(draft);
      expect(map['brand_name'], 'Ray-Ban');
      expect(map['frame_category'], 'Sunglass');
      expect(map['frame_material'], 'TR90');
      expect(map['frame_shape'], 'Round');
      expect(map['frame_color'], 'Blue');
      expect(map['warranty'], '1Y');
      expect(map['mrp'], 8990.0);
      expect(map.containsKey('brandName'), isFalse);
    });

    test('rejects missing required fields', () {
      expect(
        () => frameDraftFromApi({'brandName': 'Titan'}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects invalid enum labels', () {
      expect(
        () => frameDraftFromApi({
          'brandName': 'Titan',
          'modelCode': 'TT-1024',
          'size': 'M',
          'frameCategory': 'Goggle',
          'gender': 'Male',
          'frameMaterial': 'Plastic',
          'frameShape': 'Square',
          'frameColor': 'Red',
          'warranty': '3M',
          'mrp': 2500,
          'offerPrice': 1999,
        }),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects non-numeric price', () {
      expect(
        () => frameDraftFromApi({
          'brandName': 'Titan',
          'modelCode': 'TT-1024',
          'size': 'M',
          'frameCategory': 'Frame',
          'gender': 'Male',
          'frameMaterial': 'Plastic',
          'frameShape': 'Square',
          'frameColor': 'Red',
          'warranty': '3M',
          'mrp': 'free',
          'offerPrice': 100,
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('lens mapping', () {
    final row = {
      'id': 'l1',
      'brand_name': 'Essilor',
      'model_code': 'ES-2000',
      'lens_type': 'Progressive',
      'lens_material': 'Blue Cut',
      'lens_coating': 'Green',
      'lens_index': 1.67,
      'mrp': 4500,
      'offer_price': 3600,
    };

    test('row -> model handles enums, index and pricing', () {
      final lens = lensFromRow(row);
      expect(lens.lensType, LensType.progressive);
      expect(lens.lensMaterial, LensMaterial.blueCut);
      expect(lens.lensCoating, LensCoating.green);
      expect(lens.lensIndex, 1.67);
      expect(lens.mrp, 4500.0);
      expect(lens.offerPrice, 3600.0);
    });

    test('model -> API JSON uses camelCase keys, labels and description', () {
      final api = lensToApi(lensFromRow(row));
      expect(api['lensType'], 'Progressive');
      expect(api['lensMaterial'], 'Blue Cut');
      expect(api['lensCoating'], 'Green');
      expect(api['lensIndex'], 1.67);
      expect(api['mrp'], 4500.0);
      expect(api['offerPrice'], 3600.0);
      expect(
        api['description'],
        'Essilor · ES-2000 · Progressive · Blue Cut · Green · 1.67',
      );
    });

    test('API JSON -> draft -> row round-trips', () {
      final draft = lensDraftFromApi({
        'brandName': 'Hoya',
        'modelCode': 'HY-100',
        'lensType': 'Single Vision',
        'lensMaterial': 'Photochromatic',
        'lensCoating': 'Blue',
        'lensIndex': 1.56,
        'mrp': 3200,
        'offerPrice': 2560,
      });
      expect(draft.lensType, LensType.singleVision);
      expect(draft.lensMaterial, LensMaterial.photochromatic);
      expect(draft.lensIndex, 1.56);
      expect(draft.mrp, 3200.0);
      final map = lensDraftToRow(draft);
      expect(map['lens_type'], 'Single Vision');
      expect(map['lens_material'], 'Photochromatic');
      expect(map['lens_index'], 1.56);
      expect(map['mrp'], 3200.0);
      expect(map['offer_price'], 2560.0);
    });

    test('rejects invalid enum labels', () {
      expect(
        () => lensDraftFromApi({
          'brandName': 'Hoya',
          'modelCode': 'HY-100',
          'lensType': 'Trifocal',
          'lensMaterial': 'Blue Cut',
          'lensCoating': 'Blue',
          'lensIndex': 1.56,
          'mrp': 3200,
          'offerPrice': 2560,
        }),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects non-numeric lensIndex', () {
      expect(
        () => lensDraftFromApi({
          'brandName': 'Hoya',
          'modelCode': 'HY-100',
          'lensType': 'Bifocal',
          'lensMaterial': 'Hard Coat',
          'lensCoating': 'Green',
          'lensIndex': 'high',
          'mrp': 3200,
          'offerPrice': 2560,
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}

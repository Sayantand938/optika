import 'package:app/utils/product_filters.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Frame frame({
    required String id,
    String category = 'Full Rim',
    String gender = 'Men',
    String material = 'Metal',
    String shape = 'Rectangle',
    String color = 'Black',
    String warranty = '1 Year',
  }) => Frame(
    id: id,
    brandName: 'Titan',
    modelCode: 'TT-$id',
    size: 'Medium',
    frameCategory: category,
    gender: gender,
    frameMaterial: material,
    frameShape: shape,
    frameColor: color,
    warranty: warranty,
    mrp: 2999,
    offerPrice: 1999,
  );

  Lens lens({
    required String id,
    required double index,
    String type = 'Single Vision',
  }) => Lens(
    id: id,
    brandName: 'Nikon',
    modelCode: 'NK-$id',
    lensType: type,
    lensMaterial: 'CR-39',
    lensCoating: 'Anti-Glare',
    lensIndex: index,
    mrp: 5999,
    offerPrice: 5200,
  );

  final frames = [
    frame(id: 'f1', category: 'Full Rim', gender: 'Men'),
    frame(id: 'f2', category: 'Half Rim', gender: 'Men'),
    frame(id: 'f3', category: 'Full Rim', gender: 'Women'),
    frame(
      id: 'f4',
      category: 'Rimless',
      gender: 'Unisex',
      material: 'Titanium',
    ),
  ];

  group('applyFilters', () {
    test('no active filters returns everything', () {
      expect(applyFilters(frames, frameFilterFields, {}), hasLength(4));
      expect(
        applyFilters(frames, frameFilterFields, {'gender': ''}),
        hasLength(4),
      );
    });

    test('single filter narrows to matches', () {
      final result = applyFilters(frames, frameFilterFields, {'gender': 'Men'});
      expect(result.map((f) => f.id).toList(), ['f1', 'f2']);
    });

    test('multiple filters AND together', () {
      final result = applyFilters(frames, frameFilterFields, {
        'gender': 'Men',
        'frameCategory': 'Full Rim',
      });
      expect(result.map((f) => f.id).toList(), ['f1']);
    });
  });

  group('availableOptions', () {
    test('unknown field key returns empty', () {
      expect(availableOptions(frames, frameFilterFields, {}, 'nope'), isEmpty);
    });

    test('no filters lists all distinct values, sorted', () {
      final options = availableOptions(
        frames,
        frameFilterFields,
        {},
        'frameCategory',
      );
      expect(options, ['Full Rim', 'Half Rim', 'Rimless']);
    });

    test('cascades: options narrow given OTHER active filters', () {
      // Gender = Men leaves f1 (Full Rim) and f2 (Half Rim) — the
      // Category dropdown must only suggest those two.
      final options = availableOptions(frames, frameFilterFields, {
        'gender': 'Men',
      }, 'frameCategory');
      expect(options, ['Full Rim', 'Half Rim']);
    });

    test('the field own current value is always included', () {
      // Category = Rimless with gender = Men: no Men frame is Rimless,
      // but 'Rimless' must still be selectable in its own dropdown.
      final options = availableOptions(frames, frameFilterFields, {
        'gender': 'Men',
        'frameCategory': 'Rimless',
      }, 'frameCategory');
      expect(options, contains('Rimless'));
    });

    test('lens indices sort numerically, not alphabetically', () {
      final lenses = [
        lens(id: 'l1', index: 1.67),
        lens(id: 'l2', index: 1.5),
        lens(id: 'l3', index: 1.56),
      ];
      final options = availableOptions(
        lenses,
        lensFilterFields,
        {},
        'lensIndex',
      );
      expect(options, ['1.5', '1.56', '1.67']);
    });
  });

  group('filtersFromProduct', () {
    test('fills every field from the product', () {
      final filters = filtersFromProduct(frameFilterFields, frames.first);
      expect(filters['frameCategory'], 'Full Rim');
      expect(filters['gender'], 'Men');
      expect(filters['frameMaterial'], 'Metal');
      expect(filters['frameShape'], 'Rectangle');
      expect(filters['frameColor'], 'Black');
      expect(filters['warranty'], '1 Year');
      expect(filters.length, 6);
    });
  });

  group('compareOptions', () {
    test('numeric strings order numerically', () {
      expect(compareOptions('9', '10'), lessThan(0));
      expect(compareOptions('1.5', '1.56'), lessThan(0));
    });

    test('non-numeric strings order alphabetically', () {
      expect(compareOptions('Black', 'Brown'), lessThan(0));
      expect(compareOptions('Metal', 'Metal'), 0);
    });

    test('mixed numeric and alpha falls back to alphabetical', () {
      expect(compareOptions('1.5', 'Black'), lessThan(0));
    });
  });
}

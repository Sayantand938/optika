import 'package:engine/engine.dart';

/// Design-time lens catalogue — mirrors web/src/data/mockLenses.ts so
/// the Flutter app shows the same reference data as the React design.
/// `description` is a derived getter on Lens; never stored here.
const mockLenses = <Lens>[
  Lens(
    id: 'l1',
    brandName: 'Essilor',
    modelCode: 'ES-2000',
    lensType: LensType.progressive,
    lensMaterial: LensMaterial.blueCut,
    lensCoating: LensCoating.green,
    lensIndex: 1.67,
    mrp: 4500,
    offerPrice: 3600,
  ),
  Lens(
    id: 'l2',
    brandName: 'Hoya',
    modelCode: 'HY-100',
    lensType: LensType.singleVision,
    lensMaterial: LensMaterial.photochromatic,
    lensCoating: LensCoating.blue,
    lensIndex: 1.56,
    mrp: 3200,
    offerPrice: 2560,
  ),
  Lens(
    id: 'l3',
    brandName: 'Zeiss',
    modelCode: 'ZS-350',
    lensType: LensType.bifocal,
    lensMaterial: LensMaterial.hardCoat,
    lensCoating: LensCoating.green,
    lensIndex: 1.5,
    mrp: 2800,
    offerPrice: 2240,
  ),
  Lens(
    id: 'l4',
    brandName: 'Essilor',
    modelCode: 'ES-110',
    lensType: LensType.singleVision,
    lensMaterial: LensMaterial.blueCutPg,
    lensCoating: LensCoating.blue,
    lensIndex: 1.6,
    mrp: 2000,
    offerPrice: 1600,
  ),
  Lens(
    id: 'l5',
    brandName: 'Nikon',
    modelCode: 'NK-720',
    lensType: LensType.progressive,
    lensMaterial: LensMaterial.hardCoat,
    lensCoating: LensCoating.green,
    lensIndex: 1.74,
    mrp: 6500,
    offerPrice: 5200,
  ),
];

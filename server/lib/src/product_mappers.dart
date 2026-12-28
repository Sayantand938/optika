import 'package:engine/engine.dart';

import 'mappers.dart';

/// Mapping for product catalogue entities (frames, lenses) between
/// Supabase rows (snake_case), engine models, and the public API JSON
/// (camelCase). Split from mappers.dart per AGENTS.md Rule 3
/// (300-line limit). Shares the input helpers from mappers.dart.

// ---------- Frames ----------

Frame frameFromRow(Map<String, dynamic> row) => Frame(
      id: row['id'] as String,
      brandName: row['brand_name'] as String,
      modelCode: row['model_code'] as String,
      size: row['size'] as String,
      frameCategory: FrameCategory.fromLabel(row['frame_category'] as String),
      gender: Gender.fromLabel(row['gender'] as String),
      frameMaterial: FrameMaterial.fromLabel(row['frame_material'] as String),
      frameShape: FrameShape.fromLabel(row['frame_shape'] as String),
      frameColor: FrameColor.fromLabel(row['frame_color'] as String),
      warranty: WarrantyPeriod.fromLabel(row['warranty'] as String),
      mrp: (row['mrp'] as num).toDouble(),
      offerPrice: (row['offer_price'] as num).toDouble(),
    );

Map<String, dynamic> frameDraftToRow(FrameDraft d) => {
      'brand_name': d.brandName,
      'model_code': d.modelCode,
      'size': d.size,
      'frame_category': d.frameCategory.label,
      'gender': d.gender.label,
      'frame_material': d.frameMaterial.label,
      'frame_shape': d.frameShape.label,
      'frame_color': d.frameColor.label,
      'warranty': d.warranty.label,
      'mrp': d.mrp,
      'offer_price': d.offerPrice,
    };

Map<String, dynamic> frameToApi(Frame f) => {
      'id': f.id,
      'brandName': f.brandName,
      'modelCode': f.modelCode,
      'size': f.size,
      'frameCategory': f.frameCategory.label,
      'gender': f.gender.label,
      'frameMaterial': f.frameMaterial.label,
      'frameShape': f.frameShape.label,
      'frameColor': f.frameColor.label,
      'warranty': f.warranty.label,
      'mrp': f.mrp,
      'offerPrice': f.offerPrice,
      'description': f.description,
    };

FrameDraft frameDraftFromApi(Map<String, dynamic> json) => FrameDraft(
      brandName: requiredString(json, 'brandName'),
      modelCode: requiredString(json, 'modelCode'),
      size: requiredString(json, 'size'),
      frameCategory:
          FrameCategory.fromLabel(requiredString(json, 'frameCategory')),
      gender: Gender.fromLabel(requiredString(json, 'gender')),
      frameMaterial:
          FrameMaterial.fromLabel(requiredString(json, 'frameMaterial')),
      frameShape: FrameShape.fromLabel(requiredString(json, 'frameShape')),
      frameColor: FrameColor.fromLabel(requiredString(json, 'frameColor')),
      warranty: WarrantyPeriod.fromLabel(requiredString(json, 'warranty')),
      mrp: requiredNum(json, 'mrp').toDouble(),
      offerPrice: requiredNum(json, 'offerPrice').toDouble(),
    );

// ---------- Lenses ----------

Lens lensFromRow(Map<String, dynamic> row) => Lens(
      id: row['id'] as String,
      brandName: row['brand_name'] as String,
      modelCode: row['model_code'] as String,
      lensType: LensType.fromLabel(row['lens_type'] as String),
      lensMaterial: LensMaterial.fromLabel(row['lens_material'] as String),
      lensCoating: LensCoating.fromLabel(row['lens_coating'] as String),
      lensIndex: (row['lens_index'] as num).toDouble(),
      mrp: (row['mrp'] as num).toDouble(),
      offerPrice: (row['offer_price'] as num).toDouble(),
    );

Map<String, dynamic> lensDraftToRow(LensDraft d) => {
      'brand_name': d.brandName,
      'model_code': d.modelCode,
      'lens_type': d.lensType.label,
      'lens_material': d.lensMaterial.label,
      'lens_coating': d.lensCoating.label,
      'lens_index': d.lensIndex,
      'mrp': d.mrp,
      'offer_price': d.offerPrice,
    };

Map<String, dynamic> lensToApi(Lens l) => {
      'id': l.id,
      'brandName': l.brandName,
      'modelCode': l.modelCode,
      'lensType': l.lensType.label,
      'lensMaterial': l.lensMaterial.label,
      'lensCoating': l.lensCoating.label,
      'lensIndex': l.lensIndex,
      'mrp': l.mrp,
      'offerPrice': l.offerPrice,
      'description': l.description,
    };

LensDraft lensDraftFromApi(Map<String, dynamic> json) => LensDraft(
      brandName: requiredString(json, 'brandName'),
      modelCode: requiredString(json, 'modelCode'),
      lensType: LensType.fromLabel(requiredString(json, 'lensType')),
      lensMaterial:
          LensMaterial.fromLabel(requiredString(json, 'lensMaterial')),
      lensCoating: LensCoating.fromLabel(requiredString(json, 'lensCoating')),
      lensIndex: requiredNum(json, 'lensIndex').toDouble(),
      mrp: requiredNum(json, 'mrp').toDouble(),
      offerPrice: requiredNum(json, 'offerPrice').toDouble(),
    );

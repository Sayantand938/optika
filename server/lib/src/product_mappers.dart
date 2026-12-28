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
      frameCategory: row['frame_category'] as String,
      gender: row['gender'] as String,
      frameMaterial: row['frame_material'] as String,
      frameShape: row['frame_shape'] as String,
      frameColor: row['frame_color'] as String,
      warranty: row['warranty'] as String,
      mrp: (row['mrp'] as num).toDouble(),
      offerPrice: (row['offer_price'] as num).toDouble(),
    );

Map<String, dynamic> frameDraftToRow(FrameDraft d) => {
      'brand_name': d.brandName,
      'model_code': d.modelCode,
      'size': d.size,
      'frame_category': d.frameCategory,
      'gender': d.gender,
      'frame_material': d.frameMaterial,
      'frame_shape': d.frameShape,
      'frame_color': d.frameColor,
      'warranty': d.warranty,
      'mrp': d.mrp,
      'offer_price': d.offerPrice,
    };

Map<String, dynamic> frameToApi(Frame f) => {
      'id': f.id,
      'brandName': f.brandName,
      'modelCode': f.modelCode,
      'size': f.size,
      'frameCategory': f.frameCategory,
      'gender': f.gender,
      'frameMaterial': f.frameMaterial,
      'frameShape': f.frameShape,
      'frameColor': f.frameColor,
      'warranty': f.warranty,
      'mrp': f.mrp,
      'offerPrice': f.offerPrice,
      'description': f.description,
    };

FrameDraft frameDraftFromApi(Map<String, dynamic> json) => FrameDraft(
      brandName: requiredString(json, 'brandName'),
      modelCode: requiredString(json, 'modelCode'),
      size: requiredString(json, 'size'),
      frameCategory:
          requiredString(json, 'frameCategory'),
      gender: requiredString(json, 'gender'),
      frameMaterial:
          requiredString(json, 'frameMaterial'),
      frameShape: requiredString(json, 'frameShape'),
      frameColor: requiredString(json, 'frameColor'),
      warranty: requiredString(json, 'warranty'),
      mrp: requiredNum(json, 'mrp').toDouble(),
      offerPrice: requiredNum(json, 'offerPrice').toDouble(),
    );

// ---------- Lenses ----------

Lens lensFromRow(Map<String, dynamic> row) => Lens(
      id: row['id'] as String,
      brandName: row['brand_name'] as String,
      modelCode: row['model_code'] as String,
      lensType: row['lens_type'] as String,
      lensMaterial: row['lens_material'] as String,
      lensCoating: row['lens_coating'] as String,
      lensIndex: (row['lens_index'] as num).toDouble(),
      mrp: (row['mrp'] as num).toDouble(),
      offerPrice: (row['offer_price'] as num).toDouble(),
    );

Map<String, dynamic> lensDraftToRow(LensDraft d) => {
      'brand_name': d.brandName,
      'model_code': d.modelCode,
      'lens_type': d.lensType,
      'lens_material': d.lensMaterial,
      'lens_coating': d.lensCoating,
      'lens_index': d.lensIndex,
      'mrp': d.mrp,
      'offer_price': d.offerPrice,
    };

Map<String, dynamic> lensToApi(Lens l) => {
      'id': l.id,
      'brandName': l.brandName,
      'modelCode': l.modelCode,
      'lensType': l.lensType,
      'lensMaterial': l.lensMaterial,
      'lensCoating': l.lensCoating,
      'lensIndex': l.lensIndex,
      'mrp': l.mrp,
      'offerPrice': l.offerPrice,
      'description': l.description,
    };

LensDraft lensDraftFromApi(Map<String, dynamic> json) => LensDraft(
      brandName: requiredString(json, 'brandName'),
      modelCode: requiredString(json, 'modelCode'),
      lensType: requiredString(json, 'lensType'),
      lensMaterial:
          requiredString(json, 'lensMaterial'),
      lensCoating: requiredString(json, 'lensCoating'),
      lensIndex: requiredNum(json, 'lensIndex').toDouble(),
      mrp: requiredNum(json, 'mrp').toDouble(),
      offerPrice: requiredNum(json, 'offerPrice').toDouble(),
    );

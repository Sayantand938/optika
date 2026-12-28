import 'package:engine/engine.dart';

/// Mapping between Supabase rows (snake_case) and engine models for the
/// app-side Supabase repositories.
///
/// The engine stays persistence-agnostic; all mapping lives outside it
/// (AGENTS.md Rule 1). Mirrors the server's mappers — the app talks to
/// Supabase directly, never through the server HTTP API.

// ---------- Customers ----------

Customer customerFromRow(Map<String, dynamic> row) => Customer(
  id: row['id'] as String,
  salutation: Salutation.fromLabel(row['salutation'] as String),
  firstName: row['first_name'] as String,
  lastName: row['last_name'] as String,
  gender: Gender.fromLabel(row['gender'] as String),
  ageGroup: AgeGroup.fromLabel(row['age_group'] as String),
  phone1: row['phone1'] as String,
  phone2: row['phone2'] as String?,
  email: row['email'] as String?,
  address: row['address'] as String?,
);

Map<String, dynamic> customerDraftToRow(CustomerDraft d) => {
  'salutation': d.salutation.label,
  'first_name': d.firstName,
  'last_name': d.lastName,
  'gender': d.gender.label,
  'age_group': d.ageGroup.label,
  'phone1': d.phone1,
  'phone2': d.phone2,
  'email': d.email,
  'address': d.address,
};

// ---------- Consultants ----------

Consultant consultantFromRow(Map<String, dynamic> row) => Consultant(
  id: row['id'] as String,
  salutation: Salutation.fromLabel(row['salutation'] as String),
  firstName: row['first_name'] as String,
  lastName: row['last_name'] as String,
  gender: Gender.fromLabel(row['gender'] as String),
  role: ConsultantRole.fromLabel(row['role'] as String),
  phone1: row['phone1'] as String,
  phone2: row['phone2'] as String?,
  email: row['email'] as String?,
  address: row['address'] as String?,
  fees: (row['fees'] as num).toDouble(),
);

Map<String, dynamic> consultantDraftToRow(ConsultantDraft d) => {
  'salutation': d.salutation.label,
  'first_name': d.firstName,
  'last_name': d.lastName,
  'gender': d.gender.label,
  'role': d.role.label,
  'phone1': d.phone1,
  'phone2': d.phone2,
  'email': d.email,
  'address': d.address,
  'fees': d.fees,
};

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

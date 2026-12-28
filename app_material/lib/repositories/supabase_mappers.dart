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
  salutation: row['salutation'] as String,
  firstName: row['first_name'] as String,
  lastName: row['last_name'] as String,
  gender: row['gender'] as String,
  ageGroup: row['age_group'] as String,
  phone1: row['phone1'] as String,
  phone2: row['phone2'] as String?,
  email: row['email'] as String?,
  address: row['address'] as String?,
  phone1HasWhatsapp: row['phone1_has_whatsapp'] as bool? ?? false,
  phone2HasWhatsapp: row['phone2_has_whatsapp'] as bool? ?? false,
);

Map<String, dynamic> customerDraftToRow(CustomerDraft d) => {
  'salutation': d.salutation,
  'first_name': d.firstName,
  'last_name': d.lastName,
  'gender': d.gender,
  'age_group': d.ageGroup,
  'phone1': d.phone1,
  'phone2': d.phone2,
  'email': d.email,
  'address': d.address,
  'phone1_has_whatsapp': d.phone1HasWhatsapp,
  'phone2_has_whatsapp': d.phone2HasWhatsapp,
};

// ---------- Consultants ----------

Consultant consultantFromRow(Map<String, dynamic> row) => Consultant(
  id: row['id'] as String,
  salutation: row['salutation'] as String,
  firstName: row['first_name'] as String,
  lastName: row['last_name'] as String,
  gender: row['gender'] as String,
  role: row['role'] as String,
  phone1: row['phone1'] as String,
  phone2: row['phone2'] as String?,
  email: row['email'] as String?,
  address: row['address'] as String?,
  phone1HasWhatsapp: row['phone1_has_whatsapp'] as bool? ?? false,
  phone2HasWhatsapp: row['phone2_has_whatsapp'] as bool? ?? false,
  fees: (row['fees'] as num).toDouble(),
);

Map<String, dynamic> consultantDraftToRow(ConsultantDraft d) => {
  'salutation': d.salutation,
  'first_name': d.firstName,
  'last_name': d.lastName,
  'gender': d.gender,
  'role': d.role,
  'phone1': d.phone1,
  'phone2': d.phone2,
  'email': d.email,
  'address': d.address,
  'phone1_has_whatsapp': d.phone1HasWhatsapp,
  'phone2_has_whatsapp': d.phone2HasWhatsapp,
  'fees': d.fees,
};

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

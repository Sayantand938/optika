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
  rating: row['rating'] as int? ?? 0,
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
  'rating': d.rating,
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

// ---------- Lenses ----------

Lens lensFromRow(Map<String, dynamic> row) => Lens(
  id: row['id'] as String,
  brandName: row['brand_name'] as String,
  modelCode: row['model_code'] as String,
  lensType: row['lens_type'] as String,
  lensMaterial: row['lens_material'] as String,
  lensCoating: row['lens_coating'] as String,
  lensIndex: row['lens_index'] as String? ?? '',
  mrp: (row['mrp'] as num).toDouble(),
  offerPrice: (row['offer_price'] as num).toDouble(),
  description: row['description'] as String? ?? '',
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
  'description': d.description,
};

// ---------- Appointments ----------

Appointment appointmentFromRow(Map<String, dynamic> row) => Appointment(
  id: row['id'] as String,
  date: DateTime.parse(row['appointment_date'] as String),
  timeSlot: row['time_slot'] as String?,
  customerId: row['customer_id'] as String,
  consultantId: row['consultant_id'] as String,
  status: AppointmentStatus.fromLabel(row['status'] as String),
  notes: row['notes'] as String?,
  createdAt: DateTime.parse(row['created_at'] as String),
);

Map<String, dynamic> appointmentDraftToRow(AppointmentDraft d) => {
  'appointment_date': _dateOnly(d.date),
  'time_slot': d.timeSlot,
  'customer_id': d.customerId,
  'consultant_id': d.consultantId,
  'notes': d.notes,
};

/// Date-only string for postgrest `date` columns (YYYY-MM-DD).
String _dateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

// ---------- Shop details ----------

ShopDetails shopDetailsFromRow(Map<String, dynamic> row) => ShopDetails(
  id: row['id'].toString(),
  name: row['name'] as String,
  ownerName: row['owner_name'] as String,
  phone1: row['phone1'] as String,
  phone2: row['phone2'] as String?,
  email: row['email'] as String?,
  address: row['address'] as String?,
  gstNumber: row['gst_number'] as String,
);

Map<String, dynamic> shopDetailsDraftToRow(ShopDetailsDraft d) => {
  'name': d.name,
  'owner_name': d.ownerName,
  'phone1': d.phone1,
  'phone2': d.phone2,
  'email': d.email,
  'address': d.address,
  'gst_number': d.normalizedGst,
};

// ---------- Profiles ----------

UserProfile userProfileFromRow(Map<String, dynamic> row) => UserProfile(
  id: row['id'].toString(),
  email: row['email'] as String? ?? '',
  role: AppRole.fromLabel(row['role'] as String),
);

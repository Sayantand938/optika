import 'package:engine/engine.dart';

/// Mapping between Supabase rows (snake_case), engine models, and the
/// public API JSON (camelCase, matching the React frontend types).
///
/// The engine stays persistence-agnostic; all mapping lives here in the
/// server, the only bridge between database and frontends.
///
/// Product (frame/lens) mapping lives in product_mappers.dart and order
/// mapping in order_mappers.dart to keep every file under the 300-line
/// limit (AGENTS.md Rule 3).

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

Map<String, dynamic> customerToApi(Customer c) => {
      'id': c.id,
      'salutation': c.salutation.label,
      'firstName': c.firstName,
      'lastName': c.lastName,
      'gender': c.gender.label,
      'ageGroup': c.ageGroup.label,
      'phone1': c.phone1,
      'phone2': c.phone2,
      'email': c.email,
      'address': c.address,
    };

CustomerDraft customerDraftFromApi(Map<String, dynamic> json) => CustomerDraft(
      salutation: Salutation.fromLabel(requiredString(json, 'salutation')),
      firstName: requiredString(json, 'firstName'),
      lastName: requiredString(json, 'lastName'),
      gender: Gender.fromLabel(requiredString(json, 'gender')),
      ageGroup: AgeGroup.fromLabel(requiredString(json, 'ageGroup')),
      phone1: requiredString(json, 'phone1'),
      phone2: json['phone2'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
    );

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

Map<String, dynamic> consultantToApi(Consultant c) => {
      'id': c.id,
      'salutation': c.salutation.label,
      'firstName': c.firstName,
      'lastName': c.lastName,
      'gender': c.gender.label,
      'role': c.role.label,
      'phone1': c.phone1,
      'phone2': c.phone2,
      'email': c.email,
      'address': c.address,
      'fees': c.fees,
    };

ConsultantDraft consultantDraftFromApi(Map<String, dynamic> json) =>
    ConsultantDraft(
      salutation: Salutation.fromLabel(requiredString(json, 'salutation')),
      firstName: requiredString(json, 'firstName'),
      lastName: requiredString(json, 'lastName'),
      gender: Gender.fromLabel(requiredString(json, 'gender')),
      role: ConsultantRole.fromLabel(requiredString(json, 'role')),
      phone1: requiredString(json, 'phone1'),
      phone2: json['phone2'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      fees: requiredNum(json, 'fees').toDouble(),
    );

// ---------- Shared input helpers ----------

String requiredString(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is! String || value.trim().isEmpty) {
    throw ValidationException('$field is required');
  }
  return value;
}

num requiredNum(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is! num) {
    throw ValidationException('$field is required and must be a number');
  }
  return value;
}

DateTime requiredDate(Map<String, dynamic> json, String field) {
  final value = requiredString(json, field);
  try {
    return DateTime.parse(value);
  } on FormatException {
    throw ValidationException('$field must be a valid date (YYYY-MM-DD)');
  }
}

/// Formats a DateTime as a plain YYYY-MM-DD date for date columns and
/// API payloads (no time-of-day component).
String dateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

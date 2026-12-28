import '../errors.dart';

/// Salutation prefix for a person's name.
enum Salutation {
  mr('Mr.'),
  ms('Ms.'),
  mrs('Mrs.'),
  dr('Dr.');

  final String label;
  const Salutation(this.label);

  static Salutation fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid salutation: $label'),
      );
}

/// Gender of a person.
enum Gender {
  male('Male'),
  female('Female'),
  other('Other');

  final String label;
  const Gender(this.label);

  static Gender fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid gender: $label'),
      );
}

/// Shared validation helpers for drafts.
void requireNonEmpty(String field, String value) {
  if (value.trim().isEmpty) {
    throw ValidationException('$field must not be empty');
  }
}

void requireValidEmail(String field, String? value) {
  if (value == null || value.trim().isEmpty) return; // optional
  if (!value.contains('@') || !value.contains('.')) {
    throw ValidationException('$field is not a valid email: $value');
  }
}

/// Throws [ValidationException] if [date] (compared date-only) is after today.
void requireNotFuture(String field, DateTime date) {
  final now = DateTime.now();
  final dateOnly = DateTime(date.year, date.month, date.day);
  final todayOnly = DateTime(now.year, now.month, now.day);
  if (dateOnly.isAfter(todayOnly)) {
    throw ValidationException('$field must not be in the future');
  }
}

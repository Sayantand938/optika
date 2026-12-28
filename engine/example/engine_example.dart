import 'package:engine/engine.dart';

void main() {
  final draft = CustomerDraft(
    salutation: Salutation.mr,
    firstName: 'Rajesh',
    lastName: 'Kumar',
    gender: Gender.male,
    ageGroup: AgeGroup.adult,
    phone1: '+91 98765 43210',
    email: 'rajesh@example.com',
  );
  draft.validate();
  print('Valid customer draft: ${draft.firstName} ${draft.lastName}');

  final consultant = ConsultantDraft(
    salutation: Salutation.dr,
    firstName: 'Vikram',
    lastName: 'Singh',
    gender: Gender.male,
    role: ConsultantRole.ophthalmologist,
    phone1: '+91 98765 10001',
    fees: 1500,
  );
  consultant.validate();
  print('Valid consultant draft: Dr. ${consultant.firstName} (${consultant.role.label})');
}

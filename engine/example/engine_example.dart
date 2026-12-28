import 'package:engine/engine.dart';

void main() {
  final draft = CustomerDraft(
    salutation: 'Mr.',
    firstName: 'Rajesh',
    lastName: 'Kumar',
    gender: 'Male',
    ageGroup: 'Adult',
    phone1: '+91 98765 43210',
    email: 'rajesh@example.com',
  );
  draft.validate();
  print('Valid customer draft: ${draft.firstName} ${draft.lastName}');

  final consultant = ConsultantDraft(
    salutation: 'Dr.',
    firstName: 'Vikram',
    lastName: 'Singh',
    gender: 'Male',
    role: 'Ophthalmologist',
    phone1: '+91 98765 10001',
    fees: 1500,
  );
  consultant.validate();
  print('Valid consultant draft: Dr. ${consultant.firstName} (${consultant.role})');
}

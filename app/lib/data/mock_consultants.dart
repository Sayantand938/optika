import 'package:engine/engine.dart';

/// Design-time seed data — a direct port of web/src/data/mockConsultants.ts.
/// Seeds the app's in-memory ConsultantRepository. The Flutter app imports
/// the engine directly and never calls the server HTTP API.
/// TODO: replace with a persistent repository implementation (local
/// database or direct Supabase from the app) when persistence is decided.
final mockConsultants = <Consultant>[
  const Consultant(
    id: 'dr1',
    salutation: Salutation.dr,
    firstName: 'Vikram',
    lastName: 'Singh',
    gender: Gender.male,
    role: ConsultantRole.ophthalmologist,
    phone1: '+91 98765 10001',
    phone2: '+91 98765 10002',
    email: 'vikram.singh@optika.com',
    address: '100 Health Avenue, Bangalore',
    fees: 1500,
  ),
  const Consultant(
    id: 'dr2',
    salutation: Salutation.dr,
    firstName: 'Meera',
    lastName: 'Nair',
    gender: Gender.female,
    role: ConsultantRole.optometrist,
    phone1: '+91 98765 20001',
    email: 'meera.nair@optika.com',
    fees: 800,
  ),
  const Consultant(
    id: 'dr3',
    salutation: Salutation.dr,
    firstName: 'Karan',
    lastName: 'Malhotra',
    gender: Gender.male,
    role: ConsultantRole.ophthalmologist,
    phone1: '+91 98765 30001',
    phone2: '+91 98765 30002',
    email: 'karan.m@optika.com',
    address: '75 Medical Center, Delhi',
    fees: 2000,
  ),
  const Consultant(
    id: 'dr4',
    salutation: Salutation.dr,
    firstName: 'Divya',
    lastName: 'Menon',
    gender: Gender.female,
    role: ConsultantRole.optometrist,
    phone1: '+91 98765 40001',
    address: '30 Vision Street, Chennai',
    fees: 600,
  ),
  const Consultant(
    id: 'dr5',
    salutation: Salutation.dr,
    firstName: 'Rohan',
    lastName: 'Desai',
    gender: Gender.male,
    role: ConsultantRole.optometrist,
    phone1: '+91 98765 50001',
    phone2: '+91 98765 50002',
    email: 'rohan.desai@optika.com',
    fees: 750,
  ),
];

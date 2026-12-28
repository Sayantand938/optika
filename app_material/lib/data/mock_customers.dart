import 'package:engine/engine.dart';

/// Design-time seed data — a direct port of web/src/data/mockCustomers.ts.
/// Seeds the app's in-memory CustomerRepository. The Flutter app imports
/// the engine directly and never calls the server HTTP API.
/// TODO: replace with a persistent repository implementation (local
/// database or direct Supabase from the app) when persistence is decided.
final mockCustomers = <Customer>[
  const Customer(
    id: 'c1',
    salutation: 'Mr.',
    firstName: 'Rajesh',
    lastName: 'Kumar',
    gender: 'Male',
    ageGroup: 'Adult',
    phone1: '+91 98765 43210',
    phone2: '+91 91234 56780',
    phone1HasWhatsapp: true,
    email: 'rajesh.kumar@email.com',
    address: '42 MG Road, Bangalore',
  ),
  const Customer(
    id: 'c2',
    salutation: 'Ms.',
    firstName: 'Priya',
    lastName: 'Sharma',
    gender: 'Female',
    ageGroup: 'Adult',
    phone1: '+91 98765 11111',
    email: 'priya.sharma@email.com',
    address: '15 Park Street, Kolkata',
  ),
  const Customer(
    id: 'c3',
    salutation: 'Dr.',
    firstName: 'Amit',
    lastName: 'Patel',
    gender: 'Male',
    ageGroup: 'Senior',
    phone1: '+91 98765 22222',
    phone2: '+91 98765 33333',
    address: '8 Lake View, Mumbai',
  ),
  const Customer(
    id: 'c4',
    salutation: 'Mrs.',
    firstName: 'Sunita',
    lastName: 'Reddy',
    gender: 'Female',
    ageGroup: 'Senior',
    phone1: '+91 98765 44444',
    email: 'sunita.reddy@email.com',
  ),
  const Customer(
    id: 'c5',
    salutation: 'Mr.',
    firstName: 'Arjun',
    lastName: 'Mehta',
    gender: 'Male',
    ageGroup: 'Teen',
    phone1: '+91 98765 55555',
    phone2: '+91 98765 66666',
    email: 'arjun.mehta@email.com',
    address: '23 Garden City, Delhi',
  ),
  const Customer(
    id: 'c6',
    salutation: 'Ms.',
    firstName: 'Ananya',
    lastName: 'Iyer',
    gender: 'Female',
    ageGroup: 'Child',
    phone1: '+91 98765 77777',
    address: '56 Temple Street, Chennai',
  ),
];

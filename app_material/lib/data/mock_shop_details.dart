import 'package:engine/engine.dart';

/// Design-time seed for the shop details singleton — shown when the
/// app runs without Supabase config (tests, design-time runs).
final mockShopDetails = ShopDetails(
  id: 'true',
  name: 'Optika Opticals',
  ownerName: 'Arun Prakash',
  phone1: '+91 98765 43210',
  phone2: '+91 91234 56780',
  email: 'care@optika.example',
  address: '42 MG Road, Bangalore',
  gstNumber: '29ABCDE1234F1Z5',
);

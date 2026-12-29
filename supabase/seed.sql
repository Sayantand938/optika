-- Optika demo seed — mirrors app_material/lib/data/mock_*.dart so the
-- hosted DB matches what the app shows in design-time/in-memory mode.
-- Dropdown options are already seeded by the migrations themselves.
-- Apply after all migrations:
--   supabase db query --remote=<ref> --file supabase/seed.sql --yes
-- Fixed UUIDs keep order-line product_id references deterministic:
--   customers ...0001-0006, consultants ...0011-0015, lenses ...0021-0025,
--   orders ...0031-0034, order items ...0041-0046.

insert into public.customers
  (id, salutation, first_name, last_name, gender, age_group, phone1, phone2,
   email, address, phone1_has_whatsapp, phone2_has_whatsapp)
values
  ('00000000-0000-0000-0000-000000000001', 'Mr.', 'Rajesh', 'Kumar', 'Male', 'Adult', '+91 98765 43210', '+91 91234 56780', 'rajesh.kumar@email.com', '42 MG Road, Bangalore', true, false),
  ('00000000-0000-0000-0000-000000000002', 'Ms.', 'Priya', 'Sharma', 'Female', 'Adult', '+91 98765 11111', null, 'priya.sharma@email.com', '15 Park Street, Kolkata', false, false),
  ('00000000-0000-0000-0000-000000000003', 'Dr.', 'Amit', 'Patel', 'Male', 'Senior', '+91 98765 22222', '+91 98765 33333', null, '8 Lake View, Mumbai', false, false),
  ('00000000-0000-0000-0000-000000000004', 'Mrs.', 'Sunita', 'Reddy', 'Female', 'Senior', '+91 98765 44444', null, 'sunita.reddy@email.com', null, false, false),
  ('00000000-0000-0000-0000-000000000005', 'Mr.', 'Arjun', 'Mehta', 'Male', 'Teen', '+91 98765 55555', '+91 98765 66666', 'arjun.mehta@email.com', '23 Garden City, Delhi', false, false),
  ('00000000-0000-0000-0000-000000000006', 'Ms.', 'Ananya', 'Iyer', 'Female', 'Child', '+91 98765 77777', null, null, '56 Temple Street, Chennai', false, false);

insert into public.consultants
  (id, salutation, first_name, last_name, gender, role, phone1, phone2,
   email, address, fees, phone1_has_whatsapp, phone2_has_whatsapp)
values
  ('00000000-0000-0000-0000-000000000011', 'Dr.', 'Vikram', 'Singh', 'Male', 'Ophthalmologist', '+91 98765 10001', '+91 98765 10002', 'vikram.singh@optika.com', '100 Health Avenue, Bangalore', 1500, true, false),
  ('00000000-0000-0000-0000-000000000012', 'Dr.', 'Meera', 'Nair', 'Female', 'Optometrist', '+91 98765 20001', null, 'meera.nair@optika.com', null, 800, false, false),
  ('00000000-0000-0000-0000-000000000013', 'Dr.', 'Karan', 'Malhotra', 'Male', 'Ophthalmologist', '+91 98765 30001', '+91 98765 30002', 'karan.m@optika.com', '75 Medical Center, Delhi', 2000, false, false),
  ('00000000-0000-0000-0000-000000000014', 'Dr.', 'Divya', 'Menon', 'Female', 'Optometrist', '+91 98765 40001', null, null, '30 Vision Street, Chennai', 600, false, false),
  ('00000000-0000-0000-0000-000000000015', 'Dr.', 'Rohan', 'Desai', 'Male', 'Optometrist', '+91 98765 50001', '+91 98765 50002', 'rohan.desai@optika.com', null, 750, false, false);

insert into public.lenses
  (id, brand_name, model_code, lens_type, lens_material, lens_coating,
   lens_index, mrp, offer_price, description)
values
  ('00000000-0000-0000-0000-000000000021', 'Essilor', 'ES-2000', 'Progressive', 'Blue Cut', 'Green', '1.67', 4500, 3600, 'Progressive blue-cut lenses with green anti-reflective coating.'),
  ('00000000-0000-0000-0000-000000000022', 'Hoya', 'HY-100', 'Single Vision', 'Photochromatic', 'Blue', '1.56', 3200, 2560, 'Photochromatic single-vision lenses that darken outdoors.'),
  ('00000000-0000-0000-0000-000000000023', 'Zeiss', 'ZS-350', 'Bifocal', 'Hard Coat', 'Green', '1.56', 2800, 2240, 'Bifocal lenses with hard coating for scratch resistance.'),
  ('00000000-0000-0000-0000-000000000024', 'Essilor', 'ES-110', 'Single Vision', 'Blue Cut PG', 'Blue', '1.61', 2000, 1600, 'Entry-level blue-cut single-vision lenses.'),
  ('00000000-0000-0000-0000-000000000025', 'Nikon', 'NK-720', 'Progressive', 'Hard Coat', 'Green', '1.74', 6500, 5200, 'High-index progressive lenses for strong prescriptions.');

insert into public.orders
  (id, customer_id, order_date, status, notes, consultant_id,
   consultation_date, order_prefix, order_seq, priority, discount,
   advance, payment_method)
values
  ('00000000-0000-0000-0000-000000000031', '00000000-0000-0000-0000-000000000001', '2026-12-28', 'confirmed', 'Delivery by evening', '00000000-0000-0000-0000-000000000011', '2026-12-28', 'OPT', 101, 'normal', 200, 1000, 'upi'),
  ('00000000-0000-0000-0000-000000000032', '00000000-0000-0000-0000-000000000002', '2026-12-29', 'draft', null, null, null, 'OPT', 102, 'urgent', 0, 0, null),
  ('00000000-0000-0000-0000-000000000033', '00000000-0000-0000-0000-000000000003', '2026-12-27', 'confirmed', null, '00000000-0000-0000-0000-000000000012', '2026-12-27', 'OPT', 103, 'normal', 500, 2000, 'cash'),
  ('00000000-0000-0000-0000-000000000034', '00000000-0000-0000-0000-000000000004', '2026-12-20', 'cancelled', null, null, null, 'OPT', 104, 'normal', 0, 0, null);

-- Frame lines: snapshot columns only (product_id null, lens_* null).
insert into public.order_items
  (id, order_id, product_type, product_id, quantity, unit_price,
   frame_brand_name, frame_model_code, frame_size, frame_category,
   frame_gender, frame_material, frame_shape, frame_color, frame_warranty,
   frame_mrp, frame_offer_price, frame_notes)
values
  ('00000000-0000-0000-0000-000000000041', '00000000-0000-0000-0000-000000000031', 'frame', null, 1, 1999,
   'Titan', 'TT-1024', 'Medium', 'Frame', 'Male', 'Plastic', 'Square', 'Red', '3M', 2500, 1999, 'Titan · TT-1024 · Medium · Frame · Male · Plastic · Square · Red · 3M · Gift wrap requested'),
  ('00000000-0000-0000-0000-000000000043', '00000000-0000-0000-0000-000000000032', 'frame', null, 1, 1499,
   'Fastrack', 'FT-5521', 'Large', 'Frame', 'Female', 'Plastic', 'Cat Eye', 'Green', '6M', 1999, 1499, ''),
  ('00000000-0000-0000-0000-000000000044', '00000000-0000-0000-0000-000000000033', 'frame', null, 1, 7490,
   'Ray-Ban', 'RB-3447', 'Oversized', 'Sunglass', 'Male', 'TR90', 'Round', 'Blue', '1Y', 8990, 7490, '');

-- Lens lines: catalogue product_id (blueprint link) + full snapshot.
insert into public.order_items
  (id, order_id, product_type, product_id, quantity, unit_price,
   lens_brand_name, lens_model_code, lens_type, lens_material,
   lens_coating, lens_index, lens_mrp, lens_offer_price, lens_description)
values
  ('00000000-0000-0000-0000-000000000042', '00000000-0000-0000-0000-000000000031', 'lens', '00000000-0000-0000-0000-000000000021', 1, 3600,
   'Essilor', 'ES-2000', 'Progressive', 'Blue Cut', 'Green', '1.67', 4500, 3600, 'Progressive blue-cut lenses with green anti-reflective coating.'),
  ('00000000-0000-0000-0000-000000000045', '00000000-0000-0000-0000-000000000033', 'lens', '00000000-0000-0000-0000-000000000022', 2, 2560,
   'Hoya', 'HY-100', 'Single Vision', 'Photochromatic', 'Blue', '1.56', 3200, 2560, 'Photochromatic single-vision lenses that darken outdoors.'),
  ('00000000-0000-0000-0000-000000000046', '00000000-0000-0000-0000-000000000034', 'lens', '00000000-0000-0000-0000-000000000023', 1, 2240,
   'Zeiss', 'ZS-350', 'Bifocal', 'Hard Coat', 'Green', '1.56', 2800, 2240, 'Bifocal lenses with hard coating for scratch resistance.');

-- Appointments (no time slots yet — owner decision; slots return in a
-- later leg). Mirrors app_material/lib/data/mock_appointments.dart.
insert into public.appointments
  (id, customer_id, consultant_id, appointment_date, time_slot, status,
   notes, created_at)
values
  ('00000000-0000-0000-0000-000000000051', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000011', '2026-12-30', null, 'scheduled', null, '2026-12-29 09:00+00'),
  ('00000000-0000-0000-0000-000000000052', '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000012', '2026-12-30', null, 'scheduled', null, '2026-12-29 10:00+00'),
  ('00000000-0000-0000-0000-000000000053', '00000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000011', '2026-12-31', null, 'completed', 'Regular checkup', '2026-12-28 15:00+00'),
  ('00000000-0000-0000-0000-000000000054', '00000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000013', '2026-12-29', null, 'cancelled', null, '2026-12-27 11:00+00');

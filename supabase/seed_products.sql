-- Optika seed: product catalogue (frames + lenses).
--
-- Mirrors the design-time mock catalogue (web/src/data/mockFrames.ts,
-- mockLenses.ts, app/lib/data/mock_frames.dart, mock_lenses.dart) so both
-- frontends show the same products once wired to Supabase.
--
-- Apply (from repo root, comments stripped — the CLI treats a leading
-- "--" argument as a flag):
--   supabase db query --remote=<project-ref> --yes \
--     "$(grep -vE '^\s*--|^\s*$' supabase/seed_products.sql)"
-- Remove:
--   delete from public.frames; delete from public.lenses;
--
-- Safe to re-apply only on empty tables (ids are gen_random_uuid()).

insert into public.frames
  (brand_name, model_code, size, frame_category, gender, frame_material,
   frame_shape, frame_color, warranty, mrp, offer_price)
values
  ('Titan', 'TT-1024', '52-18-145', 'Frame', 'Male', 'Plastic', 'Square', 'Red', '3M', 2500, 1999),
  ('Ray-Ban', 'RB-3447', '58-14-145', 'Sunglass', 'Male', 'TR90', 'Round', 'Blue', '1Y', 8990, 7490),
  ('Fastrack', 'FT-5521', '54-17-140', 'Frame', 'Female', 'Plastic', 'Cat Eye', 'Green', '6M', 1999, 1499),
  ('Vogue', 'VG-2210', '56-16-145', 'Sunglass', 'Female', 'SHELL', 'Square', 'Red', '1.5Y', 3495, 2795),
  ('Career', 'C-3310', '50-19-140', 'Frame', 'Other', 'TR90', 'Hexa', 'Blue', '3M', 1500, 1200);

insert into public.lenses
  (brand_name, model_code, lens_type, lens_material, lens_coating,
   lens_index, mrp, offer_price)
values
  ('Essilor', 'ES-2000', 'Progressive', 'Blue Cut', 'Green', 1.67, 4500, 3600),
  ('Hoya', 'HY-100', 'Single Vision', 'Photochromatic', 'Blue', 1.56, 3200, 2560),
  ('Zeiss', 'ZS-350', 'Bifocal', 'Hard Coat', 'Green', 1.50, 2800, 2240),
  ('Essilor', 'ES-110', 'Single Vision', 'Blue Cut PG', 'Blue', 1.60, 2000, 1600),
  ('Nikon', 'NK-720', 'Progressive', 'Hard Coat', 'Green', 1.74, 6500, 5200);

-- Optika: extended frame catalogue properties.
-- All are constrained to the engine enum labels. Table is empty,
-- so NOT NULL needs no default.

alter table public.frames
  add column frame_category text not null
    check (frame_category in ('Frame', 'Sunglass')),
  add column gender text not null
    check (gender in ('Male', 'Female', 'Other')),
  add column frame_material text not null
    check (frame_material in ('Plastic', 'TR90', 'SHELL')),
  add column frame_shape text not null
    check (frame_shape in ('Square', 'Round', 'Hexa', 'Cat Eye')),
  add column frame_color text not null
    check (frame_color in ('Red', 'Green', 'Blue')),
  add column warranty text not null
    check (warranty in ('3M', '6M', '1Y', '1.5Y'));

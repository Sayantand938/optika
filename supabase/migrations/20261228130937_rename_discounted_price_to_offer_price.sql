-- Optika: rename discounted price to offer price (catalogue terminology).
-- The CHECK constraints (0 <= price <= mrp) reference the column
-- internally and keep working; their auto names (frames_check /
-- lenses_check) are generic and stay valid.

alter table public.frames rename column discounted_price to offer_price;
alter table public.lenses rename column discounted_price to offer_price;

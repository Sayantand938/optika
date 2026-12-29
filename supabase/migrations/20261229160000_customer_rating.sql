-- Optika: customer loyalty rating (0-5 stars, 0 = unrated).
--
-- Lets the shop mark how loyal/valuable a customer is, set from the
-- add/edit customer form and shown on the list and preview screens.

alter table public.customers
  add column rating integer not null default 0
  check (rating between 0 and 5);

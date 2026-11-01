-- Seed the currencies reference table (was empty in production).
-- customers.currency defaults to 'USD' and FKs to currencies(code);
-- with zero rows, every invoice-create that find-or-creates a customer
-- failed with customers_currency_fkey. Applied live 2026-10-31 06:15 CDT.
insert into public.currencies (code, name, symbol, precision) values
  ('USD','US Dollar','$',2),
  ('EUR','Euro','€',2),
  ('GBP','British Pound','£',2),
  ('CAD','Canadian Dollar','$',2),
  ('AUD','Australian Dollar','$',2),
  ('JPY','Japanese Yen','¥',0),
  ('MXN','Mexican Peso','$',2)
on conflict (code) do nothing;

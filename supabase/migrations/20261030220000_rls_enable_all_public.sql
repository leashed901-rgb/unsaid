-- 2026-10-30 (owner charge): 84 public tables had RLS disabled (incl.
-- commerce_orders, sellers, reviews, promos, the CRM seam tables, ad_events
-- partitions). Enable RLS on every public table that lacks it. Posture
-- matches the 168 tables already RLS-on with no permissive policies:
-- service-role and the server pooler bypass; anon/authenticated direct
-- access is denied unless a policy grants it. Idempotent.
DO $$
DECLARE t record;
BEGIN
  FOR t IN
    SELECT cl.relname FROM pg_class cl
    JOIN pg_namespace n ON n.oid = cl.relnamespace
    WHERE n.nspname = 'public' AND cl.relkind = 'r' AND cl.relrowsecurity = false
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t.relname);
  END LOOP;
END $$;

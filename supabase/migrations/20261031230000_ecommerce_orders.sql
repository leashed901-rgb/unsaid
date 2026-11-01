-- E-commerce orders: the channel's own order record (owner's order,
-- 2026-10-31). One row per storefront order, written by the payment
-- webhook beside the ERP twin, carrying the buyer snapshot and the
-- CRM link so the customer profile reads ONE table for web purchases.
CREATE TABLE IF NOT EXISTS public.ecommerce_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  order_number text,
  storefront_order_id uuid NOT NULL UNIQUE,
  erp_order_id uuid,
  crm_customer_id uuid,
  customer_email text,
  customer_name text,
  customer_phone text,
  shipping_address jsonb,
  status text NOT NULL,
  payment_status text,
  fulfillment_status text NOT NULL DEFAULT 'not_started',
  subtotal numeric,
  shipping_total numeric,
  tax_total numeric,
  total numeric,
  currency text NOT NULL DEFAULT 'USD',
  stripe_payment_intent_id text,
  placed_at timestamptz NOT NULL,
  paid_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ecommerce_orders_tenant_customer_idx
  ON public.ecommerce_orders (tenant_id, crm_customer_id);
CREATE INDEX IF NOT EXISTS ecommerce_orders_tenant_email_idx
  ON public.ecommerce_orders (tenant_id, customer_email);
ALTER TABLE public.ecommerce_orders ENABLE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
      AND tablename='ecommerce_orders' AND policyname='ecommerce_orders_tenant_isolation') THEN
    CREATE POLICY ecommerce_orders_tenant_isolation ON public.ecommerce_orders
      FOR ALL TO public
      USING ((tenant_id = (current_setting('app.current_tenant_id', true))::uuid)
             OR (current_setting('app.current_tenant_id', true) IS NULL));
  END IF;
END $$;

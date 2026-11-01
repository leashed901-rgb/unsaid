-- W1 no-DDL pull (additive only, zero rows).
-- Source of record: AAPAWZ live database information_schema introspection
-- (columns, types, defaults, primary keys, foreign keys) — schema only, no rows read.
-- These 8 tables were referenced by Unsaid code for in-scope admin leaves but were
-- absent from both the Unsaid live database and every Unsaid repo DDL dir
-- (schema/02-full-schema-snapshot.sql, schema/01-migrations/, supabase/migrations/).
-- Leaf need per table:
--   organizations             — tenants/provision + devportal (tenant provisioning)
--   portal_action_permissions — /admin/franchise/[id], /admin/settings/users
--   tenant_stripe_accounts    — /admin/orders, /admin/pos (payments)
--   acct_tax_rules            — /admin/pos, /admin/subscriptions
--   acct_payroll_employees    — orders code path (shared accounting routes)
--   app_settings              — settings/integrations config (key/value)
--   customer_return_requests  — /admin/returns
--   product_taxonomy_nodes    — /admin/catalog-review, /admin/categories
-- Scope cuts respected: no seller/affiliate/appointment/learn/old-ads tables are
-- created here. Seller_id on customer_return_requests is a nullable reference
-- only; it does not build any seller layer.
-- Foreign keys: only simple single-column references to a referenced table's id
-- are enforced. Composite portal_action_permissions references from the source
-- (tenant_id/portal_user_id against portal_users tenant_id) are NOT enforced
-- here because the source introspection returns them as overlapping key usages
-- and the referenced composite uniqueness is not verified in Unsaid.
-- RLS is enabled on each new table (no policies added; admin reads use the
-- service-role key after the staff gate, per schema/README.md).

CREATE TABLE IF NOT EXISTS public.organizations (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid,
  name text NOT NULL,
  slug text NOT NULL,
  description text,
  logo text,
  website text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT organizations_pkey PRIMARY KEY (id)
);
ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.portal_action_permissions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  portal_user_id uuid NOT NULL,
  action_key text NOT NULL,
  is_allowed boolean DEFAULT false NOT NULL,
  granted_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT portal_action_permissions_pkey PRIMARY KEY (id),
  CONSTRAINT portal_action_permissions_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants (id),
  CONSTRAINT portal_action_permissions_portal_user_id_fkey FOREIGN KEY (portal_user_id) REFERENCES public.portal_users (id)
);
ALTER TABLE public.portal_action_permissions ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.tenant_stripe_accounts (
  tenant_id uuid NOT NULL,
  stripe_account_id text NOT NULL,
  charges_enabled boolean DEFAULT false NOT NULL,
  payouts_enabled boolean DEFAULT false NOT NULL,
  onboarding_complete boolean DEFAULT false NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT tenant_stripe_accounts_pkey PRIMARY KEY (tenant_id),
  CONSTRAINT tenant_stripe_accounts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants (id)
);
ALTER TABLE public.tenant_stripe_accounts ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.acct_tax_rules (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  jurisdiction text NOT NULL,
  tax_type text DEFAULT 'STATE_SALES_TAX'::text NOT NULL,
  state_code text DEFAULT 'TN'::text NOT NULL,
  rate numeric(6,3) DEFAULT 0 NOT NULL,
  tax_code text,
  classification text DEFAULT 'ALL_SALES'::text NOT NULL,
  auto_calc boolean DEFAULT true NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT acct_tax_rules_pkey PRIMARY KEY (id),
  CONSTRAINT acct_tax_rules_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants (id)
);
ALTER TABLE public.acct_tax_rules ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.acct_payroll_employees (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  staff_id uuid,
  user_id uuid,
  employee_name text NOT NULL,
  pay_type text DEFAULT 'hourly'::text NOT NULL,
  pay_rate numeric DEFAULT 0 NOT NULL,
  tax_info jsonb DEFAULT '{}'::jsonb NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  hire_date date,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT acct_payroll_employees_pkey PRIMARY KEY (id),
  CONSTRAINT acct_payroll_employees_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants (id),
  CONSTRAINT acct_payroll_employees_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.crm_staff (id)
);
ALTER TABLE public.acct_payroll_employees ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.app_settings (
  key text NOT NULL,
  value jsonb NOT NULL,
  description text,
  updated_at timestamp with time zone DEFAULT now(),
  updated_by text,
  CONSTRAINT app_settings_pkey PRIMARY KEY (key)
);
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.customer_return_requests (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  tenant_id uuid,
  order_id uuid,
  order_number text NOT NULL,
  order_email text NOT NULL,
  customer_id uuid,
  auth_user_id uuid,
  seller_id uuid,
  request_type text NOT NULL,
  reason_code text NOT NULL,
  item_name text,
  item_sku text,
  quantity integer DEFAULT 1 NOT NULL,
  details text,
  status text DEFAULT 'requested'::text NOT NULL,
  admin_notes text,
  seller_response text,
  seller_read_at timestamp with time zone,
  handled_by text,
  CONSTRAINT customer_return_requests_pkey PRIMARY KEY (id),
  CONSTRAINT customer_return_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants (id),
  CONSTRAINT customer_return_requests_seller_id_fkey FOREIGN KEY (seller_id) REFERENCES public.sellers (id)
);
ALTER TABLE public.customer_return_requests ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.product_taxonomy_nodes (
  tenant_id uuid,
  product_id uuid NOT NULL,
  taxonomy_node_id uuid NOT NULL,
  is_primary boolean DEFAULT false NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT product_taxonomy_nodes_pkey PRIMARY KEY (product_id, taxonomy_node_id),
  CONSTRAINT product_taxonomy_nodes_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants (id),
  CONSTRAINT product_taxonomy_nodes_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.erp_products (id),
  CONSTRAINT product_taxonomy_nodes_taxonomy_node_id_fkey FOREIGN KEY (taxonomy_node_id) REFERENCES public.taxonomy_nodes (id)
);
ALTER TABLE public.product_taxonomy_nodes ENABLE ROW LEVEL SECURITY;

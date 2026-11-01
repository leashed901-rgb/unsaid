-- Rule C — multi-supplier payload translation layer (Sunny's spec).
--
-- supplier_product_mappings: one row per storefront variant mapping,
-- carrying the supplier's own SKU (Gelato productUid / Prodigi sku /
-- Printful catalog variant id) and the print-job configuration the
-- supplier's payload needs (print area / placement). Printful's sync
-- hierarchy gets its two tracking columns per Sunny's migration.
--
-- order_fulfillment_logs: the audit trail of every Rule C dispatch —
-- payload sent, provider response, outcome.

create table if not exists public.supplier_product_mappings (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  supplier_id uuid not null references public.suppliers(id),
  supplier_catalog_variant_id uuid references public.supplier_catalog_variants(id),
  product_sku text not null,
  supplier_sku text not null,
  print_job_config jsonb not null default '{}'::jsonb,
  printful_sync_product_id bigint,
  printful_external_id varchar(255),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, product_sku)
);

create index if not exists supplier_product_mappings_variant_idx
  on public.supplier_product_mappings (supplier_catalog_variant_id);

create table if not exists public.order_fulfillment_logs (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid,
  order_id uuid,
  order_item_id uuid,
  sku text,
  supplier text not null,
  status text not null,
  payload jsonb,
  response jsonb,
  error text,
  created_at timestamptz not null default now()
);

create index if not exists order_fulfillment_logs_order_idx
  on public.order_fulfillment_logs (order_id, created_at desc);

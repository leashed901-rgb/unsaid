-- Supplier cost capture (owner architecture 2026-10-30): prices are
-- harvested into Supabase on a schedule like specs and templates; the
-- admin reads only this table. One row per supplier VARIANT — an S and a
-- 2XL do not cost the same, so the unique key carries the variant id
-- (refinement of the owner's sketch, which keyed per supplier only).
create table if not exists supplier_product_costs (
  id uuid primary key default gen_random_uuid(),
  canonical_product_id uuid not null references canonical_products(id) on delete cascade,
  supplier_name varchar(100) not null,
  supplier_variant_id varchar(255) not null,
  base_cost_usd numeric(10,2) not null,
  shipping_estimate_usd numeric(10,2) not null default 0,
  is_in_stock boolean not null default true,
  last_checked_at timestamptz not null default now(),
  unique (canonical_product_id, supplier_name, supplier_variant_id)
);
create index if not exists idx_cost_ranking
  on supplier_product_costs (canonical_product_id, base_cost_usd asc);
alter table supplier_product_costs enable row level security;

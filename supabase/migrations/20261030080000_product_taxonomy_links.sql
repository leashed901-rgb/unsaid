-- Taxonomy completion (build/taxonomy-completion, 2026-10-30):
-- AAPAWZ-style secondary category assignment for the static shop tree.
--
-- supplier_catalog_products carries a single category_id (its PRIMARY
-- category — the page it belongs to). Derived sidebar children whose
-- members are carved out of a parent category by product-name rules
-- (Apparel for Babies product types, Business & commercial families,
-- Framed prints by frame material) must NOT steal products from that
-- primary category. Instead the classifier
-- (scripts/classify-taxonomy-links.cjs) records a secondary link here,
-- keyed by the STATIC taxonomy slug path, mirroring AAPAWZ's
-- product_taxonomy_nodes semantics: one primary assignment per product
-- (category_id itself) plus any number of is_primary = false facet
-- attachments. The catalog resolver (src/lib/static-catalog.ts) reads
-- primary category_id membership + these links for node membership.
--
-- RLS follows the F1 convention (20261030070000): enabled, no policies —
-- the app reads only through the service-role server client.

create table if not exists public.product_taxonomy_links (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  path text not null,
  product_id uuid not null references public.supplier_catalog_products (id) on delete cascade,
  is_primary boolean not null default false,
  rule text,
  created_at timestamptz not null default now(),
  unique (path, product_id)
);

create index if not exists product_taxonomy_links_path_idx
  on public.product_taxonomy_links (path);
create index if not exists product_taxonomy_links_product_idx
  on public.product_taxonomy_links (product_id);

alter table public.product_taxonomy_links enable row level security;

-- Exact link count for a static path (resolver totals).
create or replace function public.taxonomy_link_count(p_path text)
returns bigint
language sql
stable
as $$
  select count(*)
  from public.product_taxonomy_links
  where path = p_path
$$;

-- Paged linked products for a static path, newest first (resolver
-- windows). Hidden products never surface, matching the primary path.
create or replace function public.taxonomy_link_products(
  p_path text,
  p_limit integer,
  p_offset integer
)
returns setof public.supplier_catalog_products
language sql
stable
as $$
  select p.*
  from public.product_taxonomy_links l
  join public.supplier_catalog_products p on p.id = l.product_id
  where l.path = p_path
    and p.is_hidden = false
  order by p.created_at desc
  limit p_limit
  offset p_offset
$$;

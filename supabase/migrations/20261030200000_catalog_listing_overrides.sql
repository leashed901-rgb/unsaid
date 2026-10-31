-- Catalog listing overrides (2026-10-30, admin catalog join build).
--
-- WHY: supplier_catalog_products is a supplier MIRROR — a supplier re-sync
-- rewrites its name/category from the supplier feed, so an owner's edits
-- can never live on the mirror row itself (the old admin name editor wrote
-- straight to the mirror and a re-sync would silently erase it). No
-- existing table models an owner edit of a catalog listing:
--   * products — the published-product record; linked to a catalog item
--     only in reverse (publish creates a mirror row with the product id),
--     and most catalog items have no products row at all.
--   * supplier_product_mappings — variant-level Rule C dispatch payloads
--     (supplier_catalog_variant_id), not listing data.
-- So the owner's edits live here, keyed to the catalog product, and the
-- joined catalog read (lib/supabase.ts fetchSupplierProducts /
-- fetchProductsByCategoryRecursive, shared by the storefront feed and the
-- admin catalog) prefers these values over the mirrored supplier values.
-- A supplier re-sync never touches this table, so her edits survive it.
--
-- Every column is nullable: NULL means "keep the supplier's value".
-- Deleting the row resets the listing to the supplier values entirely.

create table if not exists public.catalog_listing_overrides (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  supplier_catalog_product_id uuid not null
    references public.supplier_catalog_products (id) on delete cascade,
  name text,
  description text,
  price numeric(10, 2),
  category_id uuid references public.categories (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, supplier_catalog_product_id)
);

alter table public.catalog_listing_overrides enable row level security;

comment on table public.catalog_listing_overrides is
  'Owner edits of supplier-catalog listings (name/description/price/category). The joined catalog read prefers these over the mirrored supplier values; supplier re-syncs never write here.';

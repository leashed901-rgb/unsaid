-- Supplier catalog visibility: staff can hide a supplier-catalog
-- product from the storefront without deleting it (the catalog
-- table had no status/visibility field at all, so every one of
-- the ~20k supplier products was unconditionally shoppable).
-- Default false = visible, so existing rows and readers are
-- unaffected until someone hides a product.
alter table public.supplier_catalog_products
  add column if not exists is_hidden boolean not null default false;

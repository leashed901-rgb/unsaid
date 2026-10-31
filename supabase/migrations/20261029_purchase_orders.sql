-- Dedicated purchase-order tables for the Orders module.
-- Until this migration is applied, purchasing runs on acct_vendors +
-- acct_ap_bills (a PO is an AP bill with source_system='purchase_order',
-- its SKU link in acct_ap_bill_lines.item_ref). These tables give POs a
-- first-class lifecycle (ordered → in_transit → received/closed) without
-- overloading the accounting ledger. Apply at merge; backfill from
-- acct_ap_bills where source_system='purchase_order'.

create table if not exists public.erp_purchase_orders (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  po_number text not null,
  vendor_id uuid references public.acct_vendors(id),
  status text not null default 'ordered', -- ordered | in_transit | received | closed | cancelled
  order_date timestamptz not null default now(),
  expected_at timestamptz,
  received_at timestamptz,
  currency text not null default 'USD',
  subtotal numeric not null default 0,
  tax_total numeric not null default 0,
  total numeric not null default 0,
  ap_bill_id uuid references public.acct_ap_bills(id),
  notes text,
  created_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, po_number)
);

create table if not exists public.erp_purchase_order_lines (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  purchase_order_id uuid not null references public.erp_purchase_orders(id) on delete cascade,
  sku_id uuid, -- product_variants.id in Unsaid's schema
  description text not null,
  quantity numeric not null default 0,
  quantity_received numeric not null default 0,
  unit_cost numeric not null default 0,
  line_total numeric not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_erp_po_tenant_status on public.erp_purchase_orders (tenant_id, status);
create index if not exists idx_erp_po_lines_po on public.erp_purchase_order_lines (purchase_order_id);

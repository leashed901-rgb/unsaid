-- Fabric as first-class order data (W3, 2026-10-31).
--
-- Gap: an order line carried only design_publication_id (a loose
-- reference) plus design_file_snapshot_url (a rendered file). The
-- design DATA itself — the canvas node tree the studio saved — lived
-- only on the designs row, reachable through the publication, so a
-- later edit or deletion of the design changed or erased what the
-- order was for. The ERP twin (erp_orders) carried no design link at
-- all, and fulfillment_items carried only file URLs.
--
-- Fix (wiring, not a new model): snapshot the design data onto the
-- order line at checkout time, copy it onto the ERP twin's lines at
-- payment time, and carry it onto fulfillment items at push time.
-- The snapshot is frozen at order time: later studio edits never
-- rewrite what a customer bought or what fulfillment must print.
-- All three adds are idempotent (IF NOT EXISTS) so re-running this
-- migration is safe.

alter table public.order_items
  add column if not exists design_snapshot jsonb;

alter table public.erp_order_lines
  add column if not exists design_publication_id uuid,
  add column if not exists design_snapshot jsonb;

alter table public.fulfillment_items
  add column if not exists design_snapshot jsonb;

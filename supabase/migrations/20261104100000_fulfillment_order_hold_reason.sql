-- Fulfillment orders can be held when offer routing finds no
-- dispatchable provider for a line; the reason is recorded so the
-- hold is never silent.
alter table fulfillment_orders
  add column if not exists hold_reason text;

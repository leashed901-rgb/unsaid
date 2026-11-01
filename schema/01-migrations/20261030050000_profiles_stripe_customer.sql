-- Saved payment methods: link each customer profile to its Stripe
-- Customer so cards can be saved, listed, and removed from /account.
-- Card data itself never touches this database — Stripe holds it.
alter table public.profiles add column if not exists stripe_customer_id text;

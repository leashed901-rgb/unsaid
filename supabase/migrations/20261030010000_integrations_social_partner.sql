-- Integrations: native social OAuth (Postiz pattern) + partner portal pushes.
-- The pre-existing social_* tables were shaped for Metricool (metricool_*
-- columns are kept for compatibility). This migration adds what native
-- per-network OAuth needs: the connected account's external id, profile,
-- encrypted tokens + expiry on social_accounts; per-network delivery
-- results on social_post_networks; and partner portal registry + pushes.

alter table public.social_accounts
  add column if not exists external_account_id text,
  add column if not exists display_name text,
  add column if not exists avatar_url text,
  add column if not exists access_token_encrypted text,
  add column if not exists refresh_token_encrypted text,
  add column if not exists token_expires_at timestamptz,
  add column if not exists scopes text[],
  add column if not exists connected_by uuid,
  add column if not exists metadata jsonb not null default '{}'::jsonb,
  add column if not exists updated_at timestamptz not null default now();

create unique index if not exists social_accounts_tenant_network_external_key
  on public.social_accounts (tenant_id, network, external_account_id)
  where external_account_id is not null;

alter table public.social_post_networks
  add column if not exists social_account_id uuid references public.social_accounts(id) on delete set null,
  add column if not exists external_post_id text,
  add column if not exists external_url text,
  add column if not exists error text,
  add column if not exists published_at timestamptz,
  add column if not exists updated_at timestamptz not null default now();

create unique index if not exists social_post_networks_post_network_account_key
  on public.social_post_networks (social_post_id, network, social_account_id);

create index if not exists social_posts_tenant_schedule_idx
  on public.social_posts (tenant_id, status, scheduled_at);

-- Partner portals: external storefronts/showcases a published product can
-- be pushed to. A push is an HTTP POST of the product payload to the
-- portal's ingest_url (when configured) and is always recorded.
create table if not exists public.partner_portals (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  name text not null,
  slug text not null,
  kind text not null default 'storefront',
  ingest_url text,
  site_url text,
  status text not null default 'active',
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, slug)
);

create table if not exists public.partner_pushes (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  portal_id uuid not null references public.partner_portals(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  status text not null default 'queued',
  external_id text,
  external_url text,
  error text,
  payload jsonb,
  pushed_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists partner_pushes_tenant_product_idx
  on public.partner_pushes (tenant_id, product_id, created_at desc);

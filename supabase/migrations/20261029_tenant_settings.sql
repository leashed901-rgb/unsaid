-- tenant_settings — per-tenant settings sections for the admin System /
-- Ecommerce / Website modules.
--
-- Why: the `tenants` table carries identity columns only (id, name,
-- slug, type, is_active, created_at). Organization extras, branding,
-- website, ecommerce, financial, operations, governance, documents and
-- CMS content need a home; this table stores one jsonb document per
-- (tenant, section), read/written through src/lib/admin/data.ts behind
-- the admin gate (service role). RLS is enabled with no public
-- policies: only the service role (gated admin APIs) can touch it.
--
-- Applied to the Unsaid Supabase project 2026-10-29 via the Supabase
-- Management API (direct Postgres is unreachable from the build VM).
-- Idempotent.

create table if not exists public.tenant_settings (
  tenant_id uuid not null,
  section text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text,
  primary key (tenant_id, section)
);

alter table public.tenant_settings enable row level security;

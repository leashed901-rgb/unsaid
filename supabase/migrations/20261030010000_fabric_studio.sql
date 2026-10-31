-- Fabric Design Studio — schema alignment with the architecture doc model.
-- Additive only: creates the three missing studio tables (projects,
-- design_assets, provider_jobs), adds the product/publish columns the
-- studio needs on the existing designs table, folder columns on
-- collections, and the three studio storage buckets.
-- Safe to run more than once.

create extension if not exists pgcrypto;

-- ── projects ────────────────────────────────────────────────────────
-- A studio working file. Owns the canvas state; a project designs one
-- supplier catalog product at a time and produces `designs` snapshots
-- that flow through review → publish.
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid,
  owner_id uuid,
  name text not null,
  collection_id uuid,
  canvas_state jsonb not null default '{}'::jsonb,
  active_supplier_catalog_product_id uuid,
  status text not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists projects_owner_idx on public.projects (owner_id);
create index if not exists projects_collection_idx on public.projects (collection_id);
create index if not exists projects_updated_idx on public.projects (updated_at desc);

-- ── design_assets ───────────────────────────────────────────────────
-- Every file the studio produces or ingests: uploaded artwork, AI
-- inspiration, print exports, mockups, SVG sources, post-processed
-- print files. Binaries live in Supabase Storage; this is the index.
create table if not exists public.design_assets (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid,
  project_id uuid,
  design_id uuid,
  kind text not null, -- artwork | inspiration | print | mockup | svg-source | postprocessed
  surface text,       -- Front | Back | null
  storage_path text not null,
  bucket text not null default 'design-assets',
  mime_type text,
  width int,
  height int,
  print_dpi int,
  provider text,      -- pollinations | upload | studio | fabric-postprocess
  prompt text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists design_assets_design_idx on public.design_assets (design_id);
create index if not exists design_assets_project_idx on public.design_assets (project_id);
create index if not exists design_assets_kind_idx on public.design_assets (kind);

-- ── provider_jobs ───────────────────────────────────────────────────
-- Audit trail for publish / provider operations (architecture doc §12).
create table if not exists public.provider_jobs (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid,
  product_id uuid,
  design_id uuid,
  provider text,
  job_type text not null, -- publish | unpublish | mockup | print-export | postprocess
  status text not null default 'queued', -- queued | running | succeeded | failed
  request_payload jsonb,
  response_payload jsonb,
  error_message text,
  created_at timestamptz not null default now(),
  finished_at timestamptz
);
create index if not exists provider_jobs_design_idx on public.provider_jobs (design_id);
create index if not exists provider_jobs_product_idx on public.provider_jobs (product_id);
create index if not exists provider_jobs_status_idx on public.provider_jobs (status);

-- ── designs: product + lifecycle columns ────────────────────────────
-- The studio canvas_state keeps the editable node tree; these columns
-- carry the product setup the publish pipeline reads so a design is a
-- product-in-waiting, not an orphan blob.
alter table public.designs add column if not exists tenant_id uuid;
alter table public.designs add column if not exists project_id uuid;
alter table public.designs add column if not exists product_title text;
alter table public.designs add column if not exists description text;
alter table public.designs add column if not exists retail_price numeric;
alter table public.designs add column if not exists category_id uuid;
alter table public.designs add column if not exists collection_id uuid;
alter table public.designs add column if not exists garment_color text;
alter table public.designs add column if not exists product_type text;
alter table public.designs add column if not exists print_file_path text;
alter table public.designs add column if not exists mockup_path text;
alter table public.designs add column if not exists published_product_id uuid;
alter table public.designs add column if not exists owner_id uuid;
create index if not exists designs_project_idx on public.designs (project_id);
create index if not exists designs_collection_idx on public.designs (collection_id);
create index if not exists designs_status_idx on public.designs (status);

-- ── collections: folder semantics ───────────────────────────────────
alter table public.collections add column if not exists parent_id uuid;
alter table public.collections add column if not exists owner_id uuid;

-- ── storage buckets ─────────────────────────────────────────────────
insert into storage.buckets (id, name, public)
values ('design-assets', 'design-assets', false)
on conflict (id) do nothing;
insert into storage.buckets (id, name, public)
values ('print-files', 'print-files', false)
on conflict (id) do nothing;
insert into storage.buckets (id, name, public)
values ('mockups', 'mockups', false)
on conflict (id) do nothing;

-- ── designs status lifecycle ────────────────────────────────────────
-- The live constraint only allowed draft|approved|archived, which
-- rejects the studio review lifecycle from the architecture doc
-- (draft → needs_review → ready_to_publish → published, publish_failed,
-- archived). Widen it, keeping the original values valid.
alter table public.designs drop constraint if exists designs_status_check;
alter table public.designs add constraint designs_status_check
  check (status in ('draft','needs_review','ready_to_publish','publishing',
                    'published','publish_failed','approved','archived'));

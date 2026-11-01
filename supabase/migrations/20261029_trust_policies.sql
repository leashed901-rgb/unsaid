-- Trust & Safety policy management (Trust+Support build, 2026-10-29).
-- AAPAWZ kept policies as admin pages over scattered stores; Unsaid gets one
-- versioned table the violations desk can cite. Applied by Muse at merge.
create table if not exists public.trust_policies (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  code text not null,
  title text not null,
  body text not null,
  status text not null default 'active' check (status in ('active', 'draft', 'archived')),
  version int not null default 1,
  updated_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, code)
);

create index if not exists trust_policies_tenant_idx on public.trust_policies (tenant_id, status);

alter table public.trust_policies enable row level security;

-- Connections & Keys hub storage + cloud-synced workspace tabs.
--
-- integration_keys: one encrypted value per (tenant, key_name).
-- Values are AES-256-GCM encrypted by the app (lib/integrations/
-- crypto.ts); plaintext never touches the database. key_name is the
-- env-style name (e.g. STRIPE_SECRET_KEY) so the app can resolve
-- DB-first with env fallback in one helper.
--
-- user_workspace_sessions / user_session_tabs: Sunny's cloud tab
-- persistence schema — the admin shell's browser-style tabs restore
-- across devices. Form state itself lives in the mounted tab frames;
-- the cloud copy restores the tab SET (paths, titles, order, active).

create table if not exists public.integration_keys (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  key_name varchar(120) not null,
  encrypted_value text not null,
  updated_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, key_name)
);

create table if not exists public.user_workspace_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  active_tab_id varchar(255),
  max_tabs int not null default 15,
  updated_at timestamptz not null default now(),
  constraint unique_user_session unique (user_id)
);

create table if not exists public.user_session_tabs (
  id uuid primary key default gen_random_uuid(),
  session_id uuid references public.user_workspace_sessions(id) on delete cascade,
  tab_id varchar(255) not null,
  title varchar(255) not null,
  module_path varchar(512) not null,
  params jsonb not null default '{}'::jsonb,
  form_data_cache jsonb not null default '{}'::jsonb,
  scroll_position int not null default 0,
  tab_order int not null,
  group_id varchar(255),
  group_title varchar(255),
  created_at timestamptz not null default now(),
  constraint unique_tab_per_session unique (session_id, tab_id)
);

create index if not exists idx_user_session_tabs_lookup
  on public.user_session_tabs (session_id, tab_order);
create index if not exists idx_user_session_tabs_groups
  on public.user_session_tabs (session_id, group_id);

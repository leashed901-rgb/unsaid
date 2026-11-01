-- Tree 1.2 Filters > Saved Views: persist each signed-in admin's saved
-- customer-list views server-side (per admin, synced across devices)
-- instead of per-browser localStorage. Additive only — one new table.
-- RLS follows the house pattern from 20261030070000: enabled with no
-- policies; the app reads/writes through the service-role server client
-- scoped to the signed-in admin's user_id in the API route.

create table if not exists public."crm_saved_views" (
  "id" uuid not null default gen_random_uuid(),
  "tenant_id" uuid not null,
  "user_id" uuid not null,
  "name" text not null,
  "query" text not null,
  "created_at" timestamp with time zone not null default now(),
  constraint "crm_saved_views_pkey" primary key ("id"),
  constraint "crm_saved_views_user_name_key" unique ("user_id", "name")
);

alter table public."crm_saved_views" enable row level security;

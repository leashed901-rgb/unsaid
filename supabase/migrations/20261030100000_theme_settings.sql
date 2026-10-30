-- Design Studio theme settings (owner order 2026-10-30): per-theme AI
-- prompts plus one brand profile per tenant, filled in from the Theme
-- settings box in the studio's Designs panel and consumed by
-- /api/admin/inspire when it composes Pollinations prompts, so the AI
-- returns on-theme, on-brand images. Additive only — two new tables.
-- RLS follows the house pattern from 20261030070000: enabled with no
-- policies; the app reads/writes through the service-role server client
-- scoped to the resolved tenant in the API route.

create table if not exists public."brand_profiles" (
  "tenant_id" uuid not null,
  "brand_summary" text,
  "brand_colors" text,
  "brand_voice" text,
  "prompt_guidance" text,
  "updated_at" timestamp with time zone not null default now(),
  "updated_by" uuid,
  constraint "brand_profiles_pkey" primary key ("tenant_id")
);

create table if not exists public."theme_prompts" (
  "tenant_id" uuid not null,
  "theme_name" text not null,
  "prompt" text not null,
  "updated_at" timestamp with time zone not null default now(),
  "updated_by" uuid,
  constraint "theme_prompts_pkey" primary key ("tenant_id", "theme_name"),
  constraint "theme_prompts_tenant_theme_key" unique ("tenant_id", "theme_name")
);

alter table public."brand_profiles" enable row level security;
alter table public."theme_prompts" enable row level security;

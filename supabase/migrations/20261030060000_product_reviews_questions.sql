-- F2/F3 from the database wiring audit: two storefront features
-- referenced tables that were never migrated.
--
-- product_reviews: POST /api/reviews inserts (product_id,
-- author_name, rating, title, body, visible) and the PDP reads
-- visible rows — the table did not exist, so submissions 503'd and
-- the PDP's review section rendered empty forever.
create table if not exists public.product_reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null,
  author_name text not null,
  rating integer not null check (rating between 1 and 5),
  title text,
  body text not null,
  visible boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists product_reviews_product_idx
  on public.product_reviews (product_id, visible, created_at desc);
alter table public.product_reviews enable row level security;

-- product_questions: the route used to CREATE TABLE at runtime over
-- a pooled connection (prod-only self-heal, no RLS). Same shape,
-- now a real migration; the runtime fallback stays harmless.
create table if not exists public.product_questions (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null,
  product_name text,
  author_name text not null default 'Guest',
  body text not null,
  answer text,
  answered_at timestamptz,
  visible boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists product_questions_product_idx
  on public.product_questions (product_id, visible, created_at desc);
alter table public.product_questions enable row level security;

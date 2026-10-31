-- 2026-10-30 (W4, website CMS): banners and pop-ups composed for the
-- storefront. Payload CMS (unsaid-cms project) owns pages/posts/header/
-- footer/redirects/forms/media in the `payload` schema; it has NO banner
-- or pop-up collection, so these two tables live in `public` and are the
-- storefront's banner/pop-up record. Placement is a page path chosen from
-- the placement list (every generated page, including shop category
-- pages); exactly one published banner and one published pop-up may
-- exist per placement, so a page can never show boxed or stacked
-- banners. Idempotent: safe to re-run.

CREATE TABLE IF NOT EXISTS public.website_banners (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  placement text NOT NULL,
  placement_label text NOT NULL DEFAULT '',
  title text NOT NULL DEFAULT '',
  body text NOT NULL DEFAULT '',
  cta_label text NOT NULL DEFAULT '',
  cta_href text NOT NULL DEFAULT '',
  bg_color text NOT NULL DEFAULT '#23212b',
  text_color text NOT NULL DEFAULT '#ffffff',
  image_url text NOT NULL DEFAULT '',
  image_source text NOT NULL DEFAULT 'upload' CHECK (image_source IN ('upload', 'pollinations', 'media')),
  image_prompt text NOT NULL DEFAULT '',
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
  starts_at timestamptz,
  ends_at timestamptz,
  dismissible boolean NOT NULL DEFAULT true,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT website_banners_placement_path CHECK (placement LIKE '/%'),
  CONSTRAINT website_banners_window CHECK (starts_at IS NULL OR ends_at IS NULL OR starts_at <= ends_at)
);

CREATE TABLE IF NOT EXISTS public.website_popups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  placement text NOT NULL,
  placement_label text NOT NULL DEFAULT '',
  title text NOT NULL DEFAULT '',
  body text NOT NULL DEFAULT '',
  cta_label text NOT NULL DEFAULT '',
  cta_href text NOT NULL DEFAULT '',
  bg_color text NOT NULL DEFAULT '#ffffff',
  text_color text NOT NULL DEFAULT '#23212b',
  image_url text NOT NULL DEFAULT '',
  image_source text NOT NULL DEFAULT 'upload' CHECK (image_source IN ('upload', 'pollinations', 'media')),
  image_prompt text NOT NULL DEFAULT '',
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
  starts_at timestamptz,
  ends_at timestamptz,
  trigger_type text NOT NULL DEFAULT 'delay' CHECK (trigger_type IN ('delay', 'exit_intent', 'scroll', 'immediate')),
  trigger_value integer NOT NULL DEFAULT 5,
  frequency text NOT NULL DEFAULT 'once_per_session' CHECK (frequency IN ('once_per_session', 'once_per_day', 'every_visit')),
  form_id integer,
  show_on_mobile boolean NOT NULL DEFAULT true,
  dismissible boolean NOT NULL DEFAULT true,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT website_popups_placement_path CHECK (placement LIKE '/%'),
  CONSTRAINT website_popups_window CHECK (starts_at IS NULL OR ends_at IS NULL OR starts_at <= ends_at)
);

-- One published banner / one published pop-up per placement. Publishing
-- a second row for the same placement fails until the first is
-- unpublished — the API unpublishes the old one first, so publish is a
-- swap, never a stack.
CREATE UNIQUE INDEX IF NOT EXISTS website_banners_one_published_per_placement
  ON public.website_banners (placement) WHERE status = 'published';
CREATE UNIQUE INDEX IF NOT EXISTS website_popups_one_published_per_placement
  ON public.website_popups (placement) WHERE status = 'published';
CREATE INDEX IF NOT EXISTS website_banners_placement_idx ON public.website_banners (placement);
CREATE INDEX IF NOT EXISTS website_popups_placement_idx ON public.website_popups (placement);

ALTER TABLE public.website_banners ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.website_popups ENABLE ROW LEVEL SECURITY;

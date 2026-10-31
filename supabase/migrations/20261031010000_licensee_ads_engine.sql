-- ============================================================================
-- Kinnect licensee ad engine (W5, 2026-10-30) — FRESH engine, additive only.
-- This is NOT the old AAPAWZ advertising portal (which stays cut): these
-- tables are the licensee-facing account/key layer for advertisers who
-- self-serve in Unsaid and are served through an API from this stack.
-- The OLTP ad tables (ad_advertisers / ad_campaigns / ad_creatives /
-- ad_campaign_placements / ad_campaign_rates / ad_campaign_groups) are
-- reused unchanged; each licensee_advertisers row owns exactly one
-- ad_advertisers row (ad_advertiser_id) so the deterministic serve core
-- (src/lib/ads/serve-core.ts) sees a normal active advertiser.
-- The OLAP layer is untouched here: partitioned ad_events + the
-- ad_event_counters rollup + increment_ad_event RPC (migration
-- 20261030210000) remain the only counter writers.
-- API keys: only a SHA-256 hash is stored; the raw key is shown once
-- at creation and never again. No affiliate tables, routes, or payout
-- logic exist in this engine (licensee API, not an affiliate system).
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.licensee_advertisers (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ad_advertiser_id bigint NOT NULL UNIQUE REFERENCES public.ad_advertisers(id),
  display_name     text NOT NULL,
  contact_email    text NOT NULL,
  status           text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended')),
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS licensee_advertisers_email_idx
  ON public.licensee_advertisers (contact_email);

CREATE TABLE IF NOT EXISTS public.licensee_api_keys (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  advertiser_id uuid NOT NULL REFERENCES public.licensee_advertisers(id) ON DELETE CASCADE,
  key_prefix    text NOT NULL,
  key_hash      text NOT NULL UNIQUE,
  name          text NOT NULL DEFAULT 'Default key',
  scopes        text[] NOT NULL DEFAULT ARRAY['ads:read', 'ads:write', 'store:read'],
  last_used_at  timestamptz,
  revoked_at    timestamptz,
  created_at    timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS licensee_api_keys_advertiser_idx
  ON public.licensee_api_keys (advertiser_id);

-- Creative designs made INSIDE the Ad Center (not the product studio).
-- A design is the advertiser's draft; publishing it creates/updates the
-- servable ad_creatives row (creative_id) inside the campaign's default
-- group. product_id points at a FINISHED supplier_catalog_products row:
-- design of the product itself lives in this studio, never on the
-- licensee side.
CREATE TABLE IF NOT EXISTS public.licensee_creative_designs (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  advertiser_id uuid NOT NULL REFERENCES public.licensee_advertisers(id) ON DELETE CASCADE,
  campaign_id   bigint REFERENCES public.ad_campaigns(id) ON DELETE SET NULL,
  creative_id   bigint REFERENCES public.ad_creatives(id) ON DELETE SET NULL,
  product_id    uuid REFERENCES public.supplier_catalog_products(id) ON DELETE SET NULL,
  headline      text,
  body          text,
  cta           text,
  image_url     text,
  click_url     text,
  background    text NOT NULL DEFAULT '#ffffff',
  layout        text NOT NULL DEFAULT 'card',
  status        text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS licensee_creative_designs_advertiser_idx
  ON public.licensee_creative_designs (advertiser_id);
CREATE INDEX IF NOT EXISTS licensee_creative_designs_campaign_idx
  ON public.licensee_creative_designs (campaign_id);

ALTER TABLE public.licensee_advertisers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.licensee_api_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.licensee_creative_designs ENABLE ROW LEVEL SECURITY;

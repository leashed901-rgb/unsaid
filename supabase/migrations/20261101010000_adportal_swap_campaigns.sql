-- AdPortal swap: Sunny's ad_campaigns + ad_creatives take the canonical names.
-- PREPARED 2026-11-01 — NOT APPLIED. Applies with the port landing,
-- in the same window as the serve-adapter rewiring (the v2 serving
-- stack in src/lib/ads + /api/ads reads the substitute pair).
-- The substitute pair is renamed aside (archive), never dropped:
-- it holds 1 test campaign + 1 creative + their satellite rows.

ALTER TABLE public.ad_campaigns RENAME TO ad_campaigns_v2sub;
ALTER TABLE public.ad_creatives RENAME TO ad_creatives_v2sub;

CREATE TABLE IF NOT EXISTS ad_campaigns (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    objective ad_campaign_objective NOT NULL,
    delivery_goal TEXT NOT NULL,
    status ad_campaign_status DEFAULT 'draft',
    budget_strategy TEXT DEFAULT 'auto',
    daily_budget FLOAT,
    lifetime_budget FLOAT,
    spent FLOAT DEFAULT 0,
    split_test BOOLEAN DEFAULT false,
    cbo BOOLEAN DEFAULT true,
    special_category TEXT,
    start_date TIMESTAMPTZ,
    end_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS ad_creatives (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    campaign_id UUID NOT NULL REFERENCES ad_campaigns(id) ON DELETE CASCADE,
    audio_url TEXT NOT NULL,
    companion_image TEXT,
    logo TEXT,
    cta TEXT NOT NULL,
    destination_url TEXT NOT NULL,
    status TEXT DEFAULT 'draft',
    impressions INT DEFAULT 0,
    clicks INT DEFAULT 0,
    ctr FLOAT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ad_campaigns_organization_id ON ad_campaigns(organization_id);
CREATE INDEX IF NOT EXISTS idx_ad_campaigns_status ON ad_campaigns(status);
CREATE INDEX IF NOT EXISTS idx_ad_creatives_campaign_id ON ad_creatives(campaign_id);
ALTER TABLE public.ad_campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ad_creatives ENABLE ROW LEVEL SECURITY;

-- Deferred campaign FKs from the foundation migration attach now:
ALTER TABLE public.ad_groups ADD CONSTRAINT ad_groups_campaign_fk
  FOREIGN KEY (campaign_id) REFERENCES public.ad_campaigns(id) ON DELETE CASCADE;
ALTER TABLE public.ad_leads ADD CONSTRAINT ad_leads_campaign_fk
  FOREIGN KEY (campaign_id) REFERENCES public.ad_campaigns(id) ON DELETE CASCADE;
ALTER TABLE public.ad_analytics ADD CONSTRAINT ad_analytics_campaign_fk
  FOREIGN KEY (campaign_id) REFERENCES public.ad_campaigns(id) ON DELETE CASCADE;

-- ============================================================================
-- Ad event pipeline (OLAP side) — owner spec 2026-10-30.
--
-- The imported Ad Center schema is the OLTP layer (ad_advertisers,
-- ad_campaigns, ad_creatives, ad_placements, ad_campaign_daily) and it
-- already carries its own raw event log, public.ad_events (event_time,
-- event_type, request_id, tracking_id, campaign_id, creative_id,
-- placement_id, page_id, ad_uid, device_type, cpm_cents) — but nothing
-- writes to it and no counter writer exists. This migration adds only
-- the missing writer pieces, additively, on the imported shapes:
--
--   public.ad_event_counters  — granular daily rollup per
--                               (day, campaign, creative, placement code)
--   public.increment_ad_event — the ONLY writer: appends the raw event
--                               to ad_events (resolving the placement
--                               code to ad_placements.id) and atomically
--                               increments the rollup AND the imported
--                               ad_campaign_daily impressions/clicks in
--                               one transaction (single upsert
--                               increments — no read-modify-write race).
--
-- Spend is NOT incremented here: spend derives from delivered events x
-- the campaign's rate at billing time, so counters can never disagree
-- with the rate card.
--
-- Writers: the ad-events Supabase Edge Function (service role).
-- Readers: admin reporting via the imported Ad Center APIs.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.ad_event_counters (
  day           date NOT NULL DEFAULT CURRENT_DATE,
  campaign_id   bigint NOT NULL,
  creative_id   bigint NOT NULL DEFAULT 0,
  placement_key text NOT NULL,
  impressions   bigint NOT NULL DEFAULT 0,
  clicks        bigint NOT NULL DEFAULT 0,
  conversions   bigint NOT NULL DEFAULT 0,
  PRIMARY KEY (day, campaign_id, creative_id, placement_key)
);
ALTER TABLE public.ad_event_counters ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.increment_ad_event(
  p_type          text,
  p_campaign_id   bigint,
  p_creative_id   bigint DEFAULT NULL,
  p_placement_key text DEFAULT NULL
) RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_placement_id smallint;
BEGIN
  IF p_type NOT IN ('impression', 'click', 'conversion') THEN
    RAISE EXCEPTION 'invalid ad event type: %', p_type;
  END IF;

  SELECT id INTO v_placement_id
    FROM public.ad_placements
   WHERE code = p_placement_key;

  INSERT INTO public.ad_events (
    event_type, request_id, tracking_id, campaign_id, creative_id,
    placement_id, device_type
  ) VALUES (
    p_type, gen_random_uuid(), gen_random_uuid(), p_campaign_id, p_creative_id,
    v_placement_id, NULL
  );

  INSERT INTO public.ad_event_counters (day, campaign_id, creative_id, placement_key, impressions, clicks, conversions)
  VALUES (
    CURRENT_DATE, p_campaign_id, COALESCE(p_creative_id, 0), COALESCE(p_placement_key, ''),
    CASE WHEN p_type = 'impression' THEN 1 ELSE 0 END,
    CASE WHEN p_type = 'click' THEN 1 ELSE 0 END,
    CASE WHEN p_type = 'conversion' THEN 1 ELSE 0 END
  )
  ON CONFLICT (day, campaign_id, creative_id, placement_key)
  DO UPDATE SET
    impressions = public.ad_event_counters.impressions + EXCLUDED.impressions,
    clicks      = public.ad_event_counters.clicks + EXCLUDED.clicks,
    conversions = public.ad_event_counters.conversions + EXCLUDED.conversions;

  -- spend_cents is a GENERATED column (from spend_millicents) — never inserted.
  INSERT INTO public.ad_campaign_daily (campaign_id, delivery_date, impressions, clicks, spend_millicents)
  VALUES (
    p_campaign_id, CURRENT_DATE,
    CASE WHEN p_type = 'impression' THEN 1 ELSE 0 END,
    CASE WHEN p_type = 'click' THEN 1 ELSE 0 END,
    0
  )
  ON CONFLICT (campaign_id, delivery_date)
  DO UPDATE SET
    impressions = public.ad_campaign_daily.impressions + EXCLUDED.impressions,
    clicks      = public.ad_campaign_daily.clicks + EXCLUDED.clicks;
END;
$$;

-- ----------------------------------------------------------------------------
-- Partition maintenance: ad_events is RANGE-partitioned by event_time and
-- shipped with ZERO partitions — no event could ever be inserted. Create
-- the current window now and keep it ahead of the calendar with a
-- pg_cron job (pg_cron is installed on this project).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.ensure_ad_events_partition(p_month date)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_start date := date_trunc('month', p_month)::date;
  v_end   date := (date_trunc('month', p_month) + interval '1 month')::date;
  v_name  text := 'ad_events_' || to_char(v_start, 'YYYY_MM');
BEGIN
  EXECUTE format(
    'CREATE TABLE IF NOT EXISTS public.%I PARTITION OF public.ad_events FOR VALUES FROM (%L) TO (%L)',
    v_name, v_start, v_end
  );
END;
$$;

SELECT public.ensure_ad_events_partition(date '2026-10-01');
SELECT public.ensure_ad_events_partition(date '2026-11-01');
SELECT public.ensure_ad_events_partition(date '2026-12-01');
SELECT public.ensure_ad_events_partition(date '2027-01-01');

SELECT cron.schedule(
  'ad-events-partition-ahead',
  '10 0 1 * *',
  $$SELECT public.ensure_ad_events_partition((CURRENT_DATE + interval '2 months')::date)$$
);

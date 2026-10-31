-- Ad config seed rows (SCHEMA+CONFIG tables only; no business data)
-- Lane 3 schema import (owner order 2026-10-30 18:48 CDT): additive only.
-- Source of record: AAPawZ supabase/schema.sql + supabase/migrations.

INSERT INTO public.ad_placements (key, name, surface, slot, dimensions) VALUES
  ('shop_grid_top', 'Shop — Above Product Grid', 'shop', 'grid_top', 'full-width banner'),
  ('shop_sidebar', 'Shop — Sidebar', 'shop', 'sidebar', 'sidebar rail'),
  ('pdp_below_gallery', 'Product Page — Below Gallery', 'pdp', 'below_gallery', 'full-width banner'),
  ('pdp_sidebar', 'Product Page — Sidebar', 'pdp', 'sidebar', 'sidebar rail'),
  ('cart_cross_sell', 'Bag — Cross-sell', 'cart', 'cross_sell', 'full-width banner'),
  ('home_hero_secondary', 'Home — Secondary Hero', 'home', 'hero_secondary', 'hero companion')
ON CONFLICT (key) DO NOTHING;

INSERT INTO public.ad_rate_card (placement_key, cpm_cents) VALUES
  ('shop_grid_top', 1200), ('shop_sidebar', 800), ('pdp_below_gallery', 1500),
  ('pdp_sidebar', 1000), ('cart_cross_sell', 1800), ('home_hero_secondary', 2000),
  ('default', 1000)
ON CONFLICT (placement_key) DO NOTHING;

INSERT INTO public.ad_placements (key, name, surface, slot, active) VALUES
  ('plp_right_rail', 'Shop — Right Rail', 'shop', 'right_rail', true),
  ('plp_in_grid',     'Shop — In Grid',    'shop', 'in_grid',    true),
  ('plp_below_grid', 'Shop — Below Grid', 'shop', 'below_grid', true)
ON CONFLICT (key) DO NOTHING;

INSERT INTO public.ad_rate_card (placement_key, model, cpm_cents, currency, active) VALUES
  ('plp_right_rail', 'cpm', 1200, 'USD', true),
  ('plp_in_grid',    'cpm', 1000, 'USD', true),
  ('plp_below_grid', 'cpm', 1000, 'USD', true)
ON CONFLICT DO NOTHING;

INSERT INTO public.ad_budget_tiers (name, min_daily_budget, max_daily_budget, recommendation, features, sort_order) VALUES
  ('Starter',    5,   24.99, 'For a first campaign: one or two placements, broad local targeting, standard delivery.', '["Daily budget $5 to $25","Core placements","Standard delivery","Basic reporting"]'::jsonb, 1),
  ('Growth',     25,  99.99, 'For proven offers: more placements, saved audiences, and frequency headroom.', '["Daily budget $25 to $100","All placements","Saved audiences","Split testing"]'::jsonb, 2),
  ('Scale',      100, 499.99, 'For sustained demand: full inventory, automation rules, and priority pacing.', '["Daily budget $100 to $500","Full inventory access","Automation rules","Advanced analytics"]'::jsonb, 3),
  ('Enterprise', 500, NULL,   'For always-on programs: sponsor placements, programmatic deals, and dedicated support.', '["Daily budget $500 and up","Sponsor campaigns","Programmatic deals","Dedicated support"]'::jsonb, 4);

INSERT INTO public.ad_account_tiers (name, spend_threshold, benefits, sort_order) VALUES
  ('Bronze',   0,     '["Standard placements","Email support"]'::jsonb, 1),
  ('Silver',   1000,  '["All placements","Split testing","Priority review"]'::jsonb, 2),
  ('Gold',     5000,  '["Automation rules","Smart links","Audience insights"]'::jsonb, 3),
  ('Platinum', 25000, '["Sponsor campaigns","Programmatic deals","Dedicated support"]'::jsonb, 4);

INSERT INTO public.ad_tiers (code, name, priority, max_ads_per_page, frequency_cap_daily) VALUES
    ('platinum', 'Platinum', 1,  2, 3),
    ('gold',     'Gold',     2,  1, 2),
    ('silver',   'Silver',   3,  1, 1),
    ('house',    'House',    99, 99, 32767);

INSERT INTO public.ad_placements (code, name, max_per_page, active)
SELECT p.key,
       p.name,
       CASE p.key
         WHEN 'plp_in_grid'       THEN 3
         WHEN 'plp_below_grid'    THEN 3
         WHEN 'plp_right_rail'    THEN 1
         WHEN 'pdp_below_gallery' THEN 1
         WHEN 'pdp_sidebar'       THEN 1
         WHEN 'shop_sidebar'      THEN 1
         WHEN 'home_hero_secondary' THEN 1
         WHEN 'cart_cross_sell'   THEN 1
         ELSE 1
       END,
       COALESCE(p.active, true)
  FROM public.ad_legacy_placements p
 WHERE p.key <> 'shop_grid_top'
ON CONFLICT (code) DO NOTHING;

INSERT INTO public.ad_placements (code, name, max_per_page) VALUES
    ('plp_in_grid',         'Shop — In Grid',          3),
    ('plp_below_grid',      'Shop — Below Grid',       3),
    ('plp_right_rail',      'Shop — Right Rail',       1),
    ('pdp_below_gallery',   'Product Page — Below Gallery', 1),
    ('pdp_sidebar',         'Product Page — Sidebar',  1),
    ('shop_sidebar',        'Shop — Sidebar',          1),
    ('home_hero_secondary', 'Home — Secondary Hero',   1),
    ('cart_cross_sell',     'Bag — Cross-sell',        1)
ON CONFLICT (code) DO NOTHING;

INSERT INTO public.ad_rate_cards (name, active)
VALUES ('Standard (migrated 2026-10-23)', true);

INSERT INTO public.ad_rate_card_items (rate_card_id, tier_id, placement_id, cpm_cents)
SELECT rc.id, t.id, p.id,
       COALESCE(
         (SELECT r.cpm_cents FROM public.ad_rate_card r
           WHERE r.placement_key = p.code AND r.active = true),
         (SELECT r.cpm_cents FROM public.ad_rate_card r
           WHERE r.placement_key = 'default' AND r.active = true),
         1000)
  FROM public.ad_rate_cards rc
 CROSS JOIN public.ad_tiers t
 CROSS JOIN public.ad_placements p
 WHERE rc.name = 'Standard (migrated 2026-10-23)'
   AND t.code IN ('platinum','gold','silver')
ON CONFLICT (rate_card_id, tier_id, placement_id) DO NOTHING;

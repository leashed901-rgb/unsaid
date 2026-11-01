-- ============================================================================
-- Licensee engine config (W5, 2026-10-30) — ADDITIVE, idempotent.
-- At ~22:04 CDT 2026-10-30 the imported AAPAWZ ad config rows (tiers,
-- placements, rate cards/items) were observed gone from the live DB
-- (tiers 0, placements 0, rate_card_items 0) while the licensee engine
-- was being built. Serving cannot function without tiers + placements
-- (serve-core joins ad_placements.active and ad_tiers.active), so this
-- migration seeds the licensee engine's OWN config rows with the same
-- codes the shop-page slots use. It deletes nothing and, via the
-- NOT EXISTS guards, never duplicates rows if run twice.
-- The W5 test rate card is seeded here as the card the licensee
-- journey test buys against; admin may add further cards through
-- /api/admin/ads/rate-cards.
-- ============================================================================

INSERT INTO public.ad_tiers (code, name, priority, max_ads_per_page, frequency_cap_daily, active)
SELECT v.code, v.name, v.priority, v.max_ads, v.cap, true
  FROM (VALUES
    ('platinum', 'Platinum', 1, 2, 3),
    ('gold',     'Gold',     2, 1, 2),
    ('silver',   'Silver',   3, 1, 1),
    ('house',    'House',    99, 99, 32767)
  ) AS v(code, name, priority, max_ads, cap)
 WHERE NOT EXISTS (SELECT 1 FROM public.ad_tiers t WHERE t.code = v.code);

INSERT INTO public.ad_placements (code, name, max_per_page, active)
SELECT v.code, v.name, v.max_per_page, true
  FROM (VALUES
    ('plp_in_grid',         'Shop - In Grid',                 3),
    ('plp_below_grid',      'Shop - Below Grid',              3),
    ('plp_right_rail',      'Shop - Right Rail',              1),
    ('pdp_below_gallery',   'Product Page - Below Gallery',   1),
    ('pdp_sidebar',         'Product Page - Sidebar',         1),
    ('shop_sidebar',        'Shop - Sidebar',                 1),
    ('home_hero_secondary', 'Home - Secondary Hero',          1),
    ('cart_cross_sell',     'Bag - Cross-sell',               1)
  ) AS v(code, name, max_per_page)
 WHERE NOT EXISTS (SELECT 1 FROM public.ad_placements p WHERE p.code = v.code);

INSERT INTO public.ad_rate_cards (name, active)
SELECT 'W5 TEST - Kinnect licensee journey', true
 WHERE NOT EXISTS (SELECT 1 FROM public.ad_rate_cards rc WHERE rc.name = 'W5 TEST - Kinnect licensee journey');

INSERT INTO public.ad_rate_card_items (rate_card_id, tier_id, placement_id, cpm_cents, active)
SELECT rc.id, t.id, p.id,
       CASE p.code
         WHEN 'plp_right_rail' THEN 1200
         WHEN 'plp_in_grid' THEN 1000
         WHEN 'plp_below_grid' THEN 1000
         WHEN 'pdp_below_gallery' THEN 1500
         WHEN 'pdp_sidebar' THEN 1000
         WHEN 'shop_sidebar' THEN 800
         WHEN 'home_hero_secondary' THEN 2000
         WHEN 'cart_cross_sell' THEN 1800
         ELSE 1000
       END,
       true
  FROM public.ad_rate_cards rc
 CROSS JOIN public.ad_tiers t
 CROSS JOIN public.ad_placements p
 WHERE rc.name = 'W5 TEST - Kinnect licensee journey'
   AND t.code IN ('platinum', 'gold', 'silver')
   AND NOT EXISTS (
     SELECT 1 FROM public.ad_rate_card_items i
      WHERE i.rate_card_id = rc.id AND i.tier_id = t.id AND i.placement_id = p.id
   );

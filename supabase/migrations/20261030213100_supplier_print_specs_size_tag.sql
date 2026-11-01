-- =====================================================================
-- APPLIED in harvest CP2a (2026-10-30) via the Supabase Management API.
-- Proposed in harvest CP1 (2026-10-30, scripts/capture-printful-harvest.mjs
-- dry-run evidence: verify/harvest-cp1-dryrun.md). CP2a finalizes this
-- file, applies it once, updates both capture scripts to the 4-column
-- on_conflict key, and recaptures the 4 anchor products.
-- =====================================================================
--
-- Problem (proven by live Printful payloads, not hypothetical):
-- supplier_print_specs is UNIQUE on
--   (canonical_product_id, supplier_name, placement_tag)
-- with NO size discriminator, but Printful's mockup-styles endpoint
-- returns one spec per SIZE GROUP under the same placement_tag:
--
--   * Printful 403 (White Ceramic Mug with Color Inside), placement
--     "default": 9×3.5in @300 (2700×1050px, 11 oz variants),
--     9×3.8in @300 (2700×1140px, 15 oz variants), plus two
--     "Placeholder"-category fallbacks 8.25×3.85in and 8.25×4.25in.
--     Four distinct specs, one survives an upsert.
--   * Already corrupted in production data: White Glossy Mug (19)
--     stores default = 2475×1275px — the 8.25×4.25in PLACEHOLDER —
--     while the real per-size specs (11 oz 2700×1050, 15 oz
--     2700×1140, 20 oz 3071×1205) were overwritten. Black Glossy Mug
--     (300) stores only the 15 oz spec (2253×1084); the 11 oz spec
--     (2250×925) is gone.
--   * Apparel labels: label_inside / label_inside_dtf carries two
--     distinct specs on 5 of 6 apparel targets (3×1.13in @300 =
--     900×339px vs 3×3in @150 = 450×450px).
--
-- Fix (additive): a size_tag discriminator column becomes part of the
-- unique key. Capture-side contract for size_tag values:
--   * style entry restricted to variants of one size → that size name
--     ('11 oz', '15 oz', '20 oz', …)
--   * "Placeholder"-category style entry → 'placeholder'
--   * otherwise (product-wide entry) → geometry tag
--     '<w>x<h>in@<dpi>' (e.g. '3x1.13in@300', '3x3in@150',
--     '12x16in@150')
-- Exact-duplicate spec tuples are deduped at capture time (Printful
-- repeats some label entries verbatim), so they need no key room.
--
-- After applying: EVERY product already in supplier_print_specs must
-- be RECAPTURED — stored rows are collapsed survivors and cannot be
-- split retroactively (their raw_payload holds only the survivor).

-- 1. Add the discriminator (nullable first for a safe backfill).
ALTER TABLE supplier_print_specs
  ADD COLUMN IF NOT EXISTS size_tag VARCHAR(100);

-- 2. Backfill existing rows conservatively: placeholder survivors are
--    identifiable from raw_payload; everything else is marked as
--    needing recapture rather than guessed at.
UPDATE supplier_print_specs
SET size_tag = 'placeholder'
WHERE size_tag IS NULL
  AND raw_payload IS NOT NULL
  AND raw_payload -> 'mockup_styles' IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM jsonb_array_elements(raw_payload -> 'mockup_styles') AS ms
    WHERE ms ->> 'category_name' IS DISTINCT FROM 'Placeholder'
  );

UPDATE supplier_print_specs
SET size_tag = 'unsized'
WHERE size_tag IS NULL;

-- 3. Lock it down: NOT NULL with the 'unsized' default so the unique
--    key never sees NULLs (Postgres treats NULLs as distinct, which
--    would silently reopen the collapse).
ALTER TABLE supplier_print_specs
  ALTER COLUMN size_tag SET NOT NULL,
  ALTER COLUMN size_tag SET DEFAULT 'unsized';

-- 4. Swap the unique key: drop whatever 3-column unique constraint
--    currently exists on (canonical_product_id, supplier_name,
--    placement_tag) — its name was auto-generated at CREATE TABLE —
--    then add the 4-column key.
DO $$
DECLARE
  con_name text;
BEGIN
  SELECT c.conname INTO con_name
  FROM pg_constraint c
  JOIN pg_class t ON t.oid = c.conrelid
  WHERE t.relname = 'supplier_print_specs'
    AND c.contype = 'u'
    AND (
      SELECT array_agg(a.attname::text ORDER BY a.attname)
      FROM unnest(c.conkey) AS k
      JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k
    ) = ARRAY['canonical_product_id', 'placement_tag', 'supplier_name'];
  IF con_name IS NOT NULL THEN
    EXECUTE format('ALTER TABLE supplier_print_specs DROP CONSTRAINT %I', con_name);
  END IF;
END $$;

ALTER TABLE supplier_print_specs
  ADD CONSTRAINT supplier_print_specs_canonical_supplier_placement_size_key
  UNIQUE (canonical_product_id, supplier_name, placement_tag, size_tag);

-- 5. Capture upserts must switch their on_conflict target to
--    (canonical_product_id, supplier_name, placement_tag, size_tag)
--    in the same checkpoint that applies this migration
--    (scripts/capture-printful-stage.mjs + capture-printful-harvest.mjs).

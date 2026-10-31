# Harvest Breadth — Checkpoint 1 Dry-Run Report

**Date:** Fri 2026-10-30, ~20:10–20:25 CDT · **Branch:** `build/harvest-breadth` (worktree `~/workspace/unsaid/wt-harvest`, fast-forward merged to main `5c125fa` before work — clean, no conflicts)
**Mode:** DRY RUN ONLY. No database writes of any kind were made (Supabase was read via GET only). No push. No React components touched. `--write` was never run.
**Tooling:** new `scripts/capture-printful-harvest.mjs` (the existing `scripts/capture-printful-stage.mjs` is untouched; anchor behavior intact).

## Baseline verified before the run (live reads)

- `supplier_print_specs` = **18 rows**, `supplier_mockup_templates` = **23 rows**, `supplier_product_costs` = **0 rows** — matches the brief.
- `canonical_products` holds exactly the 4 anchors: `bella-canvas-3001` (Printful 71, 8 spec rows), `gildan-64000` (12, 8 spec rows), `white-glossy-mug` (19, 1 spec row), `black-glossy-mug` (300, 1 spec row).

## Target mapping (verified against `supplier_catalog_products`, supplier = Printful)

| Candidate target | Printful id | Catalog name (as stored) | Variants (stored / live) | Canonical row? | Proposed slug |
|---|---|---|---|---|---|
| Gildan 5000 | **438** | Unisex Classic Tee \| Gildan 5000 | 276 / 276 | **GAP** | `gildan-5000` |
| Gildan 18500 | **146** | Unisex Heavy Blend Hoodie \| Gildan 18500 | 192 / 192 | **GAP** | `gildan-18500` |
| Gildan 18000 | **145** | Unisex Crew Neck Sweatshirt \| Gildan 18000 | 177 / 177 | **GAP** | `gildan-18000` |
| Comfort Colors 1717 | **586** | Unisex Garment-Dyed Heavyweight T-Shirt \| Comfort Colors 1717 | 350 / 350 | **GAP** | `comfort-colors-1717` |
| Bella + Canvas 6400 | **360** | Women's Relaxed T-Shirt \| Bella + Canvas 6400 | 132 / 132 | **GAP** | `bella-canvas-6400` |
| Bella + Canvas 3501 | **356** | Unisex Long Sleeve Tee \| Bella + Canvas 3501 | 95 / 95 | **GAP** | `bella-canvas-3501` |
| Enamel Mug | **407** | Enamel Mug | 1 / 1 | **GAP** | `enamel-mug` |
| White Ceramic Mug | **403** | White Ceramic Mug with Color Inside | 16 / 16 | **GAP** | `white-ceramic-mug-with-color-inside` |

**GAP verdict: all 8 targets have NO `canonical_products` row.** CP1 created none (per brief). Until a later checkpoint seeds these 8 rows, nothing can be written for the breadth targets — specs/templates/costs all key off `canonical_product_id`.

Mapping notes:
- "Bella + Canvas 6400" is Printful **360** — not to be confused with Gildan 64000 (Printful 12), which is already the `gildan-64000` anchor.
- "White Ceramic Mug" = Printful **403** (the standard ceramic mug, 11 oz / 15 oz). Printful 19 "White Glossy Mug" is already the `white-glossy-mug` anchor; Printful 1716 "White Ceramic Latte Mug, 25oz" exists but is a specialty latte shape, noted as an alternate only.

## Per-target dry-run counts (rows that WOULD be written)

Specs columns: raw API entries → exact-duplicate entries deduped (Printful repeats some label entries verbatim; deduping loses nothing) → **distinct spec rows** a size-aware table would hold → rows the **current** unique key `(canonical_product_id, supplier_name, placement_tag)` would leave → **distinct specs lost**.

| Target (Printful id) | Specs raw | Dupes | Distinct | Current key | **Lost** | Templates scanned → rows | Cost rows | Primary technique | Base cost range |
|---|---|---|---|---|---|---|---|---|---|
| Gildan 5000 (438) | 10 | 1 | 9 | 8 | **1** | 910 → 6 | 276 | dtg | $7.50–$17.44 |
| Comfort Colors 1717 (586) | 10 | 0 | 10 | 10 | 0 | 1,100 → 20 | 420 ⚠ | dtg | $15.60–$22.50 |
| Bella + Canvas 6400 (360) | 10 | 2 | 8 | 7 | **1** | 484 → 25 | 132 | dtg | $13.96–$17.96 |
| Bella + Canvas 3501 (356) | 10 | 1 | 9 | 8 | **1** | 352 → 4 | 95 | dtg | $18.66–$20.66 |
| Gildan 18500 (146) | 10 | 1 | 9 | 8 | **1** | 520 → 4 | 192 | dtg | $22.63–$30.63 |
| Gildan 18000 (145) | 10 | 1 | 9 | 8 | **1** | 524 → 5 | 233 | dtg | $17.25–$27.17 |
| Enamel Mug (407) | 1 | 0 | 1 | 1 | 0 | 1 → 1 | 1 | sublimation | $12.67 |
| White Ceramic Mug w/ Color Inside (403) | 4 | 0 | 4 | 1 | **3** | 16 → 2 | 16 | sublimation | $8.11–$10.25 |
| **Totals** | **65** | **6** | **59** | **51** | **8** | **3,907 → 67** | **1,365** | | |

Template rows by placement — 438: front 1, back 1, sleeve_left 2, sleeve_right 2 · 586: front 5, back 4, sleeve_left 5, sleeve_right 6 · 360: front 12, back 13 · 356: front/back/sleeve_left/sleeve_right 1 each · 146: front/back/sleeve_left/sleeve_right 1 each · 145: front 2, back 1, sleeve_left 1, sleeve_right 1 · 407: default 1 · 403: default 2. (Templates have no unique-key problem — capture is replace-set per product.)

Cost mapping (per brief): `base_cost_usd` = the **primary technique's** `discounted_price` per variant from `GET /v2/catalog-products/{id}/prices` (paged, limit 100). Primary technique = the technique flagged `is_default` on the catalog product (dtg for all apparel here, sublimation for both mugs). `shipping_estimate_usd` = 0 — Printful's catalog API exposes no shipping rates; shipping is calculated at order time. 0 means "not captured", never free shipping (also documented in the script). `is_in_stock` = `!is_discontinued` (the prices payload has no per-variant stock flag).

⚠ **586 cost anomaly:** the prices endpoint returns **420** variant rows (`paging.total` = 420) while the catalog product reports **350** variants (v1 variant list also = 350). The extra 70 are presumably discontinued/legacy variants the prices endpoint still prices. CP2 must decide: write all 420, or filter to the 350 live variants. CP1 counts them all and flags it.

**Not folded into base cost (CP2 decision):** Printful also charges per-placement print fees (`data.product.placements[].discounted_price`) on top of the variant technique price — e.g. Gildan 5000's `front` DTG placement is $6.95, its embroidery placements $2.95. Per the CP1 brief, `base_cost_usd` is the variant technique price only; whether placement fees compose into base cost is a later-checkpoint decision, flagged here so it is not silently dropped.

## COLLAPSE VERDICT: REAL — and it has already corrupted the two mug anchors in production data

The unique key `(canonical_product_id, supplier_name, placement_tag)` has no size discriminator, but Printful returns one spec per size group under a single placement. Evidence, quoted from the live API payloads:

### 1. Printful 403 — White Ceramic Mug with Color Inside, placement `default` (4 distinct specs → 1 row)

| Print size (in) | Pixels @300 DPI | Variants (from `restricted_to_variants`, sized via v1) |
|---|---|---|
| 9 × 3.5 | 2700×1050 | 10 variants — all **11 oz** (Black, Blue, Orange, Pink, Red, Yellow, Dark Blue, Dark Green, Golden Yellow, Green) |
| 9 × 3.8 | 2700×1140 | 6 variants — all **15 oz** (Black, Blue, Dark Blue, Red, Pink, Dark Green) |
| 8.25 × 3.85 | 2475×1155 | `restricted_to_variants: null`, mockup-style category **"Placeholder"** |
| 8.25 × 4.25 | 2475×1275 | `restricted_to_variants: null`, mockup-style category **"Placeholder"** |

An upsert keeps exactly one of these four; which one survives is entry order, not correctness.

### 2. Already lost — White Glossy Mug (Printful 19, existing anchor)

Live API returns **5** `default` entries: 9×3.5in → 2700×1050 (11 oz, variant 1320), 9×3.8in → 2700×1140 (15 oz, variant 4830), 10.2367×4.0167in → 3071×1205 (20 oz, variant 16586), plus the two Placeholder entries 8.25×3.85in and 8.25×4.25in.
**The row stored in `supplier_print_specs` today is `default` 2475×1275 @300 — the 8.25×4.25in PLACEHOLDER.** Every real size spec was overwritten; the studio's mug print area is currently a generic fallback, not any real mug size.

### 3. Already lost — Black Glossy Mug (Printful 300, existing anchor)

Live API returns **2** `default` entries: 7.5×3.0833in @300 → 2250×925 (11 oz, variant 9323) and 7.51×3.6133in @300 → 2253×1084 (15 oz, variant 9324).
**Stored row: 2253×1084 — only the 15 oz spec survived; the 11 oz spec (2250×925) is gone.**

### 4. Apparel labels — same flaw, smaller blast radius (5 of 8 targets, 1 distinct spec lost each)

On 438, 360, 356 the placement `label_inside` — and on 146, 145 the placement `label_inside_dtf` — each carries two distinct specs, both product-wide (no variant restriction): **3×1.13in @300 → 900×339px** (`print_area_type` null) and **3×3in @150 → 450×450px** (`print_area_type` "color_group"). One of the pair is lost per product under the current key. (The same placements also carry verbatim-duplicate entries — e.g. 438's 450×450 "color_group" entry appears twice — which dedupe harmlessly; the counts above separate the two effects.)

### 5. Clean targets

Comfort Colors 1717 (586) and Enamel Mug (407) have exactly one size per placement — no collapse today. Enamel Mug is a single 12 oz variant: `default` 8×2.4in @300 → 2400×720px.

## Proposed migration (DRAFT — not applied, not run)

`supabase/migrations/20261030213000_supplier_print_specs_size_tag_DRAFT.sql` (in the worktree, committed with this checkpoint):

- Adds `size_tag VARCHAR(100)` to `supplier_print_specs` (additive only), backfills placeholder survivors from `raw_payload` and marks the rest `'unsized'`, sets `NOT NULL` + default (so the unique key never sees NULLs, which Postgres treats as distinct).
- Drops the existing auto-named 3-column unique constraint (located dynamically via `pg_constraint`) and adds `UNIQUE (canonical_product_id, supplier_name, placement_tag, size_tag)`.
- Capture contract for `size_tag`: variant size name when the style entry is variant-restricted (`'11 oz'`, `'15 oz'`, `'20 oz'`), `'placeholder'` for Placeholder-category styles, otherwise a geometry tag (`'3x1.13in@300'`, `'12x16in@150'`).
- After any application, **all captured products must be recaptured** — stored rows are collapsed survivors and cannot be split retroactively.

## What CP2 needs (in order)

1. Owner checkpoint on the draft migration (apply or amend), then recapture the 4 anchors with the size-aware key to repair 19 and 300.
2. Seed the 8 canonical rows (proposed slugs above; categories: apparel ×6, drinkware ×2) — no writes are possible for breadth targets before this.
3. Decide the two cost questions: placement-fee composition, and the 586 prices-vs-catalog variant filter (420 vs 350).
4. Then run `scripts/capture-printful-harvest.mjs --write` (the write path already refuses targets whose canonical row is missing).

## Files

- `scripts/capture-printful-harvest.mjs` — NEW, in repo (worktree). Dry-run by default; `--target <id|slug>` filter; `--json-out` analysis dump; `--write` implemented for a later checkpoint but not run.
- `supabase/migrations/20261030213000_supplier_print_specs_size_tag_DRAFT.sql` — NEW draft, not applied.
- This report: `~/workspace/unsaid/verify/harvest-cp1-dryrun.md` (identical copy committed in the worktree at `verify/harvest-cp1-dryrun.md`).
- `scripts/capture-printful-stage.mjs` — untouched.

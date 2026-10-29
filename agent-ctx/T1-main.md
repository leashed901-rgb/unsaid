# T1 — Rebuild static taxonomy & Shop mega menu

**Task ID:** T1
**Agent:** main
**Date:** 2025

## Scope
- Rewrite `/home/z/my-project/src/lib/taxonomy.ts` with the re-parented 13-department / 251-node structure.
- Update `/home/z/my-project/src/lib/catalog.ts` `menus.Shop` to a flat 8-department list.
- Preserve helper functions (`findCategoryByPath`, `getChildren`, `getTopDepartments`) exactly.
- Run `bun run lint`.

## Files touched
- `src/lib/taxonomy.ts` — full rewrite
- `src/lib/catalog.ts` — only the `menus.Shop` entry changed (groups array + comment); other menus (Relationships, Collections, Our world) unchanged.

## Taxonomy result (verified via bun script)
- L1 departments: **13**
- Total nodes: **251**
- Max depth: **4**
- All same-named siblings preserved as separate nodes:
  - Apparel > Bottoms: 3× "Bottoms"
  - Apparel > Hoodies & Sweatshirts: 4× "Hoodies"
  - Apparel > Outerwear: 2× "Outerwear"
  - Apparel > Swimwear: 3× "Swimwear"
  - Apparel > T-Shirts & Polo Shirts: 3× "T-Shirts" + (Tops subtree has 2× "Tops")
  - Accessories > Footwear: 2× "Socks"
  - Headwear: 4× "Hats" (1 with child "All hats", 3 leaf)
  - Wall Art: 2× "Framed prints", 2× "Wall art"/"Wall Art", 2× "Posters", 2× "Metal prints"
  - Drinkware: 2× "Glassware", 2× "Mugs", 2× "Tumblers", 2× "Water bottles"
  - Wellness > Self-Care: 2× "Candles"
  - Technology: 2× "Phone cases"
  - Keepsakes > Books & magazines > "Journals" appears as separate leaf (and "Journals" also under Memory Gifts)

## Slug rules applied
- lowercase → replace `&` with `and` → replace space and `/` with `-` → collapse multiple `-` → strip leading/trailing `-`.
- Examples produced: `t-shirts-and-polo-shirts`, `hoodies-and-sweatshirts`, `kids-and-babies` (was `kids-babies` in old file), `cards-and-stationery`, `business-and-commercial`, `home-and-living`, `collections-and-occasions`, `games-and-puzzles`, `puzzles-and-cards`, `toys-and-games`, `office-and-desk`, `sticker-and-magnets`, `drinkware-and-coasters`, `mugs-and-drinkware`, `caps-and-hats`, `all-home-and-living-products`, `dad-hats-baseball-caps` (the `/` collapses), `digital-and-memory`, `books-and-magazines`, `qr-and-nfc-cards`, `christmas-decoration-and-gifts`, `flags-and-signs`, `cushions-and-pillows`, `pillows-and-pillow-cases`, `rugs-and-blankets`, `laptop-and-computer-cases`, `poster-and-wallart`, `prints-and-posters`, `zip-jackets-and-outwear`.
- `+` (in "Tee + mug + cap") preserved per literal rules → slug `tee-+-mug-+-cap`.
- `Décor` lowercased to `décor` (accent preserved; rules don't strip diacritics).

## catalog.ts Shop mega menu — before vs after
**Before:** 19 departments across 4 column groups (Apparel & Accessories, Art & Prints, Lifestyle & Tech, Collections & More) with nested children including a "Shop all products" link.

**After:** Flat single group titled `"Departments"` with 8 links (highest product counts):
1. Apparel → `/shop/apparel`
2. Wall Art → `/shop/wall-art`
3. Headwear → `/shop/headwear`
4. Cards & stationery → `/shop/cards-and-stationery`
5. Business & commercial → `/shop/business-and-commercial`
6. Accessories → `/shop/accessories`
7. Home & Living → `/shop/home-and-living`
8. Drinkware → `/shop/drinkware`

Hrefs use the new slugs (`cards-and-stationery`, `business-and-commercial`, `home-and-living` — not the old hyphen-stripped versions). `cta: { label: "See all shop", href: "/shop" }` and `feature` retained unchanged.

## Lint result
`bun run lint` → **0 errors, 3 warnings** (all pre-existing, none in modified files):
- `src/app/admin/studio/canvas-editor.tsx:29` — unused eslint-disable directive
- `src/app/layout.tsx:25` — custom font in app layout (Next.js page-custom-font rule)
- `src/app/shop/shop-app.tsx:36` — img missing alt

No new lint issues introduced by `taxonomy.ts` or `catalog.ts`.

## Notes for downstream agents
- Helper functions in `taxonomy.ts` are byte-identical to the previous version — `findCategoryByPath`, `getChildren`, `getTopDepartments`.
- The `taxonomy` const is typed as `TaxonomyNode[]` and exported alongside the `TaxonomyNode` interface; shape unchanged.
- `catalog.ts` `menus` object type is unchanged; only the `Shop` value's `groups` array shape changed (1 group instead of 4). Consumers that iterate `groups` will continue to work.
- Routes such as `/shop/cards-and-stationery` may need to be wired up if they were not already (out of scope for T1).

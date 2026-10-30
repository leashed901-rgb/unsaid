# Task 3 — Marketplace catch-all routes for all 250 Supabase categories

**Task ID:** 3
**Agent:** main agent (single-agent execution)
**Date:** 2026-10-29
**Phase:** Marketplace expansion on top of the storefront refactor

## Scope

Replace the old static `/shop` + `/shop/[category]` routes with a single
optional catch-all (`/shop/[[...slug]]`) that resolves every one of the 250
Supabase categories by its slug path — `/shop`, `/shop/apparel`,
`/shop/apparel/t-shirts-polo-shirts`, and 3-level paths like
`/shop/accessories/headwear/caps`.

## Files created / modified / deleted

### Deleted
- `src/app/shop/page.tsx` — old static landing (8-product catalog).
- `src/app/shop/[category]/page.tsx` — old single-slug category route.

### Created
- `src/app/shop/[[...slug]]/page.tsx` — server component catch-all. Uses
  `generateStaticParams()` calling `fetchAllCategoryPaths()` to pre-render
  every Supabase category path; renders breadcrumb + hero + child
  category cards + product grid + empty state; calls `notFound()` when
  the slug path doesn't resolve.
- `src/components/shop-breadcrumb.tsx` — Home → Shop → ancestor chain →
  current, every crumb links to its own `/shop/...` route.
- `src/components/category-card.tsx` — deterministic gradient art + name +
  description + product count, links to the child's own `/shop/[...slugs]`
  route.
- `src/components/marketplace-product-card.tsx` — works with the Supabase
  `Product` type augmented with `minPrice`, `compareAtPrice`,
  `variantCount`. Renders a slug-derived gradient placeholder (no images
  in the Supabase products table yet) and shows the real price pulled from
  `product_variants`.

### Modified
- `src/lib/supabase.ts`:
  - Corrected `ProductVariant` type to match the actual table schema
    (`price`, `compare_at_price`, `is_active`, `created_at` instead of
    `supplier_cost`/`retail_price`/`options`).
  - Added `ProductWithPricing` type.
  - Added `fetchProductsByCategoryWithPricing()` — fetches products +
    lowest active variant price + compare_at_price + variant count.
  - Added `fetchFeaturedProducts(limit)` — for the `/shop` landing.
  - Added `fetchProductCountsByCategory(ids)` — for the "N products"
    badge on each category card.
- `src/app/globals.css`:
  - Appended a marketplace stylesheet scoped under `.marketplace` so it
    never leaks into existing storefront pages. Includes
    `.shop-breadcrumb`, `.marketplace-cat-grid`, `.marketplace-cat-card`,
    `.marketplace-cat-art`, `.marketplace-cat-body`,
    `.marketplace-product-card`, `.marketplace-product-media`,
    `.marketplace-product-glyph`, `.marketplace-product-name-mark`,
    `.marketplace-product-desc`, `.marketplace-product-cta`,
    `.marketplace-empty` and responsive breakpoints down to 480px.
    Reuses the storefront's `.section`, `.product-grid`, `.product-card`,
    `.product-image-wrap`, `.product-details`, `.product-category`,
    `.product-price`, `.product-swatch`, `.product-toolbar`,
    `.product-count`, `.filter-link`, `.eyebrow`, `.text-link`,
    `.button-dark`, `.hero.page-hero`, `.section-heading` etc.

## Verification

- `bun run lint` → exit 0 (clean).
- HTTP status checks:
  - `/shop` → **200** (landing with 19 top-level department cards + 8 featured products)
  - `/shop/apparel` → **200** (top-level category, shows 13 subcategory cards)
  - `/shop/apparel/t-shirts-polo-shirts` → **200** (leaf, empty state — "We're working on this category")
  - `/shop/apparel/tops` → **200**
  - `/shop/drinkware` → **200**
  - `/shop/accessories/headwear/caps` → **200** (3-level deep leaf with 1 product, price $26.00 pulled from `product_variants`)
  - `/shop/nonexistent` → **404** (`notFound()` triggered)
- Dev server log shows `Compiled in 654ms` / `Compiled in 394ms` and no
  errors or warnings after the new routes were added.

## Design notes

- The marketplace pages live inside the existing `SiteShell` chrome
  (announcement bar + header + mega menu + footer) so they don't feel
  like a separate app. The catch-all page just renders `<main
  className="marketplace">` and the existing layout does the rest.
- Color system uses the storefront's existing `--lav:#8d78b4` accent
  (lavender). The category card and product card thumbnails are
  deterministic HSL gradients derived from the slug so each card is
  visually distinct without needing real images (which the products
  table doesn't have yet).
- All Supabase calls happen server-side via `createServerClient()` —
  the service role key never touches the browser.
- `generateStaticParams()` returns one entry per category PLUS
  `{ slug: [] }` for the landing so `/shop` is also pre-rendered.

## Issues encountered / decisions

- The existing `ProductVariant` type in `src/lib/supabase.ts` was
  defined as `supplier_cost` / `retail_price` / `availability_status` —
  the actual Supabase table uses `price` / `compare_at_price` /
  `is_active`. Updated the type to match.
- The Supabase products table has no `image` column, so the marketplace
  product card renders a slug-derived gradient + first-letter glyph as a
  placeholder thumbnail. When real images land, swap the gradient for an
  `<img>` inside `.marketplace-product-media` — the rest of the card
  works unchanged.
- The first VLM pass showed the status pill ("Available") overlapping
  visually with the centered first-letter glyph. Removed the redundant
  status pill (every displayed product is `status=published` anyway,
  so "Available" was noise) and replaced it with a subtle
  `.marketplace-product-name-mark` showing the product name at the
  bottom-left of the gradient — keeps the cards scannable and gives the
  placeholder more semantic weight.
- `dynamicParams = true` is left on so newly added categories in Supabase
  are reachable without a rebuild (rendered on first request).

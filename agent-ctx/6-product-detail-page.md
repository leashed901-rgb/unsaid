# Task 6 — Premium product detail page `/product/[id]`

**Task ID:** 6
**Agent:** product-detail agent (single-agent execution)
**Date:** 2026-10-29
**Scope:** Build a premium product detail page + a recommendations API route for the UnSaid Memories Next.js 16 storefront.

## What was built

### 1. `src/app/api/recommendations/route.ts` (new)
- `GET /api/recommendations?productId=xxx&category=xxx` → `{ products: SupplierProduct[] }`.
- **Category resolution:** `?category` wins; otherwise the product's own `category_id` is fetched from Supabase by `productId`. If neither resolves, returns `{ products: [] }` with HTTP 200 (always a stable shape).
- **Algolia fast path (optional):** if `ALGOLIA_APP_ID` + `ALGOLIA_SEARCH_API_KEY` + `ALGOLIA_PRODUCTS_INDEX` env vars are all set, queries the Algolia REST `/query` endpoint directly via `fetch` (`algoliasearch` is NOT installed — checked `package.json`). Capped at a 2.5s timeout. On any error / empty result → falls back to Supabase.
- **Supabase fallback (the realistic path, since no Algolia product index exists yet):** `supplier_catalog_products` filtered by `category_id`, excluding the current `productId`, limit 4, ordered "image first, then name" — same convention as `fetchSupplierProducts`.
- `runtime = "nodejs"`, `dynamic = "force-dynamic"`. Algolia search key read from `process.env` server-side only — never sent to the browser.

### 2. `src/app/product/[id]/page.tsx` (new, server component)
- `export default async function ProductPage({ params }: { params: Promise<{ id: string }> })` — Next.js 16 async-params pattern.
- Fetches the product row via `createServerClient().from("supplier_catalog_products").select("*").eq("id", id).single()`.
- Calls `fetchVariantsForProduct(id)`; computes `minPrice` = lowest positive `price_snapshot`.
- `notFound()` (from `next/navigation`) when the row is missing or errored.
- `generateStaticParams()` returns `{ id }` for the first 48 `supplier_catalog_products` (ordered by `created_at desc`) — keeps the Turbopack build fast.
- Renders `<ProductDetail product variants minPrice />` (the client component). No header/footer — `SiteShell` (in `layout.tsx`) already wraps every page.

### 3. `src/app/product/[id]/product-detail.tsx` (new, `"use client"`)
Premium two-column layout rendered inside `<main className="product-detail-wrap">`:

- **Gallery (left):** large square main image (`product.image_url` or first of `images`), with a thumbnail strip shown only when there are multiple images. Thumbnails are real `<button role="tab">`s with `aria-selected`/`aria-label`; active one outlined in `--accent`. A lavender gradient placeholder fills the frame when there's no image. The gallery is `position: sticky` on desktop so it follows the buy box as you scroll.
- **Info column (right):**
  - **Eyebrow** = `brand_name` (uppercase, letter-spaced) via the existing `.eyebrow` class.
  - **Title** = `product.name` in `var(--serif)` (Georgia), 34px.
  - **Price row:** "From $X.XX" (formatted from `minPrice`); "Price upon selection" muted fallback when no priced variants; an "N options" counter.
  - **Description** — placeholder `"Thoughtfully made. Designed to mean more."` (no description field exists on `SupplierProduct`).
  - **Size selector** — derived from distinct `variant.size` values. Rendered as `.size-chip` buttons. **Wired to the cart store's `setSize`** (selected state read from `useStore(s => s.size)`). Auto-selects the first size on mount if the store's stale `size` isn't in this product's set.
  - **Color selector** — distinct `variant.color` values, rendered as `.color-dot` swatches with a small named-color → hex palette (so "Chalk", "Heather grey", "Lilac" etc. render as real colors; unknown names pass through as CSS color strings). Local state (the store has no color action).
  - **Materials** block — placeholder `"Premium fabric blend. Made for everyday living."` separated by a hairline rule.
  - **Buy box:** a `− [qty] +` stepper (`qty-btn`s clamped 1..99) + an "Add to bag — $X.XX" button that uses **`useStore` `addToBag`**. Button label = line total (`minPrice * qty`). On click: calls `addToBag()` (bumps global `cartCount` + sets `store.added`), then shows **"Added to your bag ✓"** with a `Check` icon and an `--accent` background. The confirmation auto-dismisses after 2.4s via a local timer (so the global cart count + selected size are preserved for other UI reading them). Button is disabled (with a "Select a size to add to your bag." hint) until a size is chosen.
  - **Trust line:** `Complimentary shipping on orders $75+` · `Returns within 30 days` · `Made to mean more`, each with a Lucide icon (`Truck`, `RotateCcw`, `ShieldCheck`) in `--accent`.
  - A small "N items in your bag · Keep shopping" line appears when `cartCount > 0`.

- **"Things you may like" rail** (below the buy box, full-width):
  - `<ThingsYouMayLike productId categoryId />` subcomponent. On mount, `fetch("/api/recommendations?productId=…&category=…")`, renders up to 4 `<RecommendationCard>`s in a 4-col grid (2-col on tablet, 1-col on mobile).
  - Loading state: 4 shimmering skeleton blocks. Empty state: the whole section is omitted (`return null`).
  - `RecommendationCard` reuses the existing `.product-card` / `.product-image-wrap` / `.product-details` / `.product-category` / `.product-colors` classes for visual consistency with the rest of the storefront, and links each card to `/product/{id}`.

### 4. `src/app/globals.css` (appended)
Appended a single self-contained block (~95 lines) of new classes — `.product-detail-wrap`, `.product-detail`, `.product-gallery`, `.product-image-wrap-lg`, `.product-hero-img`, `.product-hero-placeholder`, `.product-thumbs`/`.product-thumb`, `.product-info`, `.product-title`, `.product-price-row`/`.product-price-large`/`.product-price-muted`/`.product-variant-count`, `.product-description`, `.variant-block`/`.variant-head`/`.variant-label`/`.variant-current`/`.variant-chips`/`.size-chip`/`.color-dot`, `.product-materials`, `.buy-box`/`.qty-stepper`/`.qty-btn`/`.qty-value`/`.buy-btn`/`.buy-note`, `.trust-line`/`.cart-count-line`, `.reco-section`/`.reco-head`/`.reco-title`/`.reco-grid`/`.reco-card`/`.reco-skeleton` (with `@keyframes skelShimmer`), plus responsive breakpoints at 900px and 540px.

Reuses existing classes everywhere they fit: `.button`, `.button-dark`, `.eyebrow`, `.product-image-wrap`, `.product-image-link`, `.product-card`, `.product-details`, `.product-category`, `.product-colors`. Same aesthetic as the rest of the storefront: serif (`var(--serif)` = Georgia) headings, lavender `--accent` (`#7860a8`) / `--lilac`, `--ink` text, `--line` hairlines. **No indigo or blue.**

## Files created
- `src/app/api/recommendations/route.ts`
- `src/app/product/[id]/page.tsx`
- `src/app/product/[id]/product-detail.tsx`

## Files updated
- `src/app/globals.css` — appended the product-detail CSS block (existing styles untouched).

## Constraints honored
1. ✅ Used `import { createServerClient, fetchVariantsForProduct } from "@/lib/supabase"` for all server-side queries.
2. ✅ Did NOT add a header/footer — `SiteShell` already wraps every page via `layout.tsx`. The product page renders only `<main>` content.
3. ✅ Reused existing CSS classes; added only the minimal new layout classes for the PDP.
4. ✅ Algolia keys read SERVER-SIDE only (`process.env` in the route handler). The `algoliasearch` package is not installed — used `fetch` to the Algolia REST API as the task instructed, with a Supabase fallback.
5. ✅ `generateStaticParams` returns the first 48 supplier products.
6. ✅ Did NOT create test files.
7. ✅ Did NOT run `bun run build`.
8. ✅ Did NOT commit or push.
9. ✅ TypeScript throughout; Next.js 16 async-params pattern; `"use client"` only on the interactive component.

## Lint result
```
$ bun run lint
$ eslint .

/home/z/my-project/src/app/admin/studio/canvas-editor.tsx
  29:1  warning  Unused eslint-disable directive  (pre-existing, not my file)

/home/z/my-project/src/app/layout.tsx
  25:9  warning  Custom fonts not added in pages/_document.js  (pre-existing, not my file)

/home/z/my-project/src/app/shop/shop-app.tsx
  34:38  warning  img elements must have an alt prop  (pre-existing, not my file)

✖ 3 problems (0 errors, 3 warnings)
```
**0 errors.** All 3 remaining warnings are pre-existing in files I did not touch (`canvas-editor.tsx`, `layout.tsx`, `shop-app.tsx`). My three new/edited files produce **zero** lint diagnostics.

## Notes for downstream agents

- The recommendations API always returns HTTP 200 with `{ products: SupplierProduct[] }` (possibly empty). The client handles empty by hiding the whole rail — no janky "no results" copy.
- The `SupplierProduct` type from `@/lib/supabase` is reused end-to-end (server fetch → client prop → recommendations card). No bespoke recommendation type was introduced; the API contract is just `{ products: SupplierProduct[] }`.
- The cart store (`@/lib/store`) has `setSize` + `size` (global) and `addToBag` (bumps `cartCount`, sets `store.added`). The PDP wires the size selector to `setSize`/`size` and the button to `addToBag`. The "Added ✓" confirmation uses a **local** 2.4s timer rather than resetting the store, so the global `cartCount` and selected `size` are preserved for the site header's bag badge and any other UI reading them. The `store.added` flag IS set (by `addToBag`) but is intentionally not used for the dismiss logic because the store exposes no reset action.
- The existing `ProductCard` (`src/components/product-card.tsx`) takes a `Product` (numeric id, `category`, `price`, `color`, `image`) from `@/lib/catalog` — incompatible with `SupplierProduct`. Rather than fork it, the recommendations rail uses a small inline `RecommendationCard` that reuses the same `.product-card` CSS classes for visual consistency.
- The dev server (`next dev -p 3000`) was intermittently down at the end of this task — the `dev-watchdog.sh` process was not running and port 3000 had no listener. Per task rules ("Do NOT touch the dev server") I did NOT restart it. The system should bring it back automatically. Compilation will be triggered on the first request to `/product/[id]` once the server is back up.

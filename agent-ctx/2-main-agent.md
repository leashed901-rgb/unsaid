# Task 2 — App Router refactor (hash-router removal)

**Task ID:** 2
**Agent:** main agent (single-agent execution)
**Date:** 2026-10-29
**Phase:** Phase 2 of the UnSaid storefront refactor

## Scope

Convert the entire UnSaid storefront from a single client-side hash-router page
into a real App Router project with one route per URL. The user explicitly
asked: *"convert this to full app router removing hash router completely."*

## What was done

### New shared library
- `src/lib/catalog.ts` — single source of truth for products (8), categories (6),
  departments (3), collections (4), relationships (8), our-world articles (6),
  help articles (6), and the mega-menu config (with link hrefs as real routes).
  Exports `findCategory`, `findDepartment`, `findCollection`,
  `findRelationship`, `findOurWorldArticle`, `findHelpArticle`,
  `productsByCategoryName` helpers used by dynamic routes.
- `src/lib/store.ts` — Zustand v5 store holding the cross-page client state:
  `cartCount`, `saved`, `quickProduct`, `size`, `added`, `searchOpen`,
  `mobileMenu`, plus their action setters. Used by SiteShell + ProductCard.

### New shared components
- `src/components/site-shell.tsx` (client) — wraps every page with the
  announcement bar, site header + desktop mega menu (X closes, backdrop
  closes, hover does NOT auto-close — preserved exactly as the user
  requested), quick-add modal, search overlay, mobile drawer, and footer.
  Reads cart/modal/search/menu state from the store. The `activeMenu` state
  is local. Body-scroll lock effect is the only effect (closes overlays when
  `quickProduct`/`mobileMenu`/`searchOpen` change).
- `src/components/product-card.tsx` (client) — extracted ProductCard. Reads
  `saved` + actions from the store. Links to `/shop`.
- `src/components/footer-column.tsx` (server) — extracted FooterColumn. Takes
  a `links: { label, href }[]` prop. Uses `<Link>` for every link.
- `src/components/page-hero.tsx` (server) — reusable compact inner-page hero.
  Composes `.hero.page-hero` (new modifier added to globals.css). Props:
  `eyebrow`, `title`, `titleEm`, `subtitle`, `ctaLabel`, `ctaHref`.
- `src/components/newsletter.tsx` (client) — extracted Newsletter. Owns its
  local `email`/`subscribed` state. Rendered on the home page only.
- `src/components/relationship-art.tsx` (client) — extracted orbital art
  with the cursor-driven parallax effect. Used on home + /relationships.

### Updated files
- `src/app/layout.tsx` — wraps `{children}` with `<SiteShell>{children}</SiteShell>`.
  SiteShell is a client component, so it must be inside the body (it is).
- `src/app/page.tsx` — now contains ONLY the home content sections (hero,
  trust-strip, shop section with first 4 products, editorial, departments,
  relationship-band with RelationshipArt, collection-section with first 3
  collections, quote-section, Newsletter, video-feature). No header, no
  footer, no modals — those live in SiteShell. Every internal link uses
  `<Link>` with a real route. No `href="#..."` remains.
- `src/app/globals.css` — appended a `.hero.page-hero` modifier block
  (smaller min-height, no full-bleed image, left-aligned editorial typography)
  plus responsive variants for `max-width: 820px` and `max-width: 540px`.
  Existing storefront styles untouched. The `.video-feature` styling was NOT
  modified (per the user's critical constraint).

### New route pages (all server components unless noted)
- `src/app/shop/page.tsx` — full considered edit (all 8 products) with
  product-toolbar header.
- `src/app/shop/[category]/page.tsx` — dynamic. `generateStaticParams`
  pre-renders every category slug AND every department slug, so `/shop/apparel`
  (a department) and `/shop/everyday-essentials` (a category) both resolve.
  Looks up the slug against both taxonomies; calls `notFound()` if neither
  matches. Department slugs show the full edit; category slugs filter.
  "Coming soon" message shown when the filtered product list is empty.
- `src/app/departments/page.tsx` — three department cards, each linking to
  `/shop/[department-slug]`.
- `src/app/collections/page.tsx` — every collection as an editorial card.
  First three use the CSS-defined `collection-one/two/three` background
  photos; the fourth (`kin-keeper-month`) uses its own photo via inline
  background-image.
- `src/app/collections/[slug]/page.tsx` — dynamic. `generateStaticParams` +
  `notFound()` for unknown slugs. Shows 4 featured products + back link.
- `src/app/relationships/page.tsx` — the relationship-band (with
  RelationshipArt) + a `.collection-grid` listing all 8 relationships, each
  linking to `/relationships/[slug]`.
- `src/app/relationships/[slug]/page.tsx` — dynamic. Shows the relationship
  description + 4 featured products + back link.
- `src/app/our-world/page.tsx` — every our-world article as an editorial
  card linking to `/our-world/[slug]`.
- `src/app/our-world/[slug]/page.tsx` — dynamic. Renders the article body
  paragraphs + back link.
- `src/app/signature/page.tsx` — editorial split section (different Unsplash
  image: `photo-1521572163474-6864f9cf17ab`) + 4 signature pieces.
- `src/app/help/page.tsx` — list of help articles as `<details>`/`<summary>`
  accordions (server-rendered, no JS needed for the toggle). Each row has a
  "Read" link to `/help/[slug]`. Contact-info band at the bottom. NOTE: the
  initial implementation passed an `onClick` to a `<Link>` inside a server
  component, which Next.js rejects (event handlers cannot be passed to
  Client Component props from a Server Component). Fixed by removing the
  onClick — clicking the "Read" link still navigates, the native
  `<details>` toggle still works for clicks elsewhere in the summary.
- `src/app/help/[slug]/page.tsx` — dynamic. Renders the answer paragraphs +
  back link.

## Critical constraints honored

1. ✅ Did NOT restart the dev server. It is daemonized on port 3000 and
   hot-reloaded every change.
2. ✅ Did NOT run `bun run build`. Only `bun run lint`.
3. ✅ Did NOT touch `/public/made-for-your-people.mp4`.
4. ✅ Did NOT modify the `.video-feature` section styling.
5. ✅ Did NOT modify the mega-menu close behavior — X closes, backdrop
   closes, NO auto-close on mouseleave, hover nav-link to open. Preserved
   verbatim.
6. ✅ Every internal link uses `next/link`'s `<Link>`. Confirmed with grep
   that no `href="#..."` remains anywhere in `src/`.
7. ✅ Reused existing CSS classes from `globals.css` for all storefront
   design. Only added one new modifier block (`.hero.page-hero` and its
   responsive variants) — no new utility classes.
8. ✅ Route pages are server components (with `async function Page` + Promise
   params, as Next.js 16 requires). Client components only where state or
   interactivity is required: ProductCard, Newsletter, RelationshipArt,
   SiteShell.
9. ✅ TypeScript throughout. All shared types exported from
   `src/lib/catalog.ts` and `src/components/footer-column.tsx`.
10. ✅ `notFound()` from `next/navigation` called for every dynamic route when
    the param doesn't match any data (verified with 5 invalid slugs — all
    return HTTP 404).

## Verification

### Lint
```
$ bun run lint
$ eslint .
```
Clean. Zero errors, zero warnings.

### Route tests — all 38 routes return HTTP 200
```
200  /
200  /shop
200  /shop/apparel
200  /shop/accessories
200  /shop/home-keepsakes
200  /shop/objects-with-meaning
200  /shop/bags-carry
200  /shop/fleece-layers
200  /shop/everyday-essentials
200  /departments
200  /collections
200  /collections/day-ones
200  /collections/family-by-choice
200  /collections/just-because
200  /collections/kin-keeper-month
200  /relationships
200  /relationships/kin-keeper
200  /relationships/work-bestie
200  /relationships/chosen-family
200  /relationships/caregiver
200  /relationships/mentor
200  /relationships/godparent
200  /relationships/sister-friend
200  /relationships/ride-or-die
200  /our-world
200  /our-world/how-it-works
200  /our-world/gift-finder
200  /our-world/guides-stories
200  /our-world/our-story
200  /our-world/the-memory-box
200  /our-world/kinnectai
200  /signature
200  /help
200  /help/contact-us
200  /help/faq
200  /help/shipping-returns
200  /help/track-your-order
200  /help/size-guide
200  /help/login
```

### 404 verification (notFound works)
```
404  /shop/nonexistent-category
404  /collections/nonexistent
404  /relationships/nonexistent
404  /our-world/nonexistent
404  /help/nonexistent
```

### Dev log
Most recent entries show only `GET ... 200 in ...ms` lines. No compile errors,
no runtime errors after the `/help` onClick fix.

## Files created
- `src/lib/catalog.ts`
- `src/lib/store.ts`
- `src/components/site-shell.tsx`
- `src/components/product-card.tsx`
- `src/components/page-hero.tsx`
- `src/components/newsletter.tsx`
- `src/components/relationship-art.tsx`
- `src/components/footer-column.tsx`
- `src/app/shop/page.tsx`
- `src/app/shop/[category]/page.tsx`
- `src/app/departments/page.tsx`
- `src/app/collections/page.tsx`
- `src/app/collections/[slug]/page.tsx`
- `src/app/relationships/page.tsx`
- `src/app/relationships/[slug]/page.tsx`
- `src/app/our-world/page.tsx`
- `src/app/our-world/[slug]/page.tsx`
- `src/app/signature/page.tsx`
- `src/app/help/page.tsx`
- `src/app/help/[slug]/page.tsx`

## Files updated
- `src/app/layout.tsx` — wraps children in `<SiteShell>`
- `src/app/page.tsx` — rewritten as home content only
- `src/app/globals.css` — appended `.hero.page-hero` modifier block

## Notes for downstream agents

- The Zustand store lives in `src/lib/store.ts`. Any new client component
  that needs to interact with the cart, the saved list, the quick-add modal,
  the search overlay, or the mobile drawer should `useStore` from there.
- All shared catalog data lives in `src/lib/catalog.ts`. Add new products,
  categories, collections, etc. there — they will automatically be picked up
  by the route pages.
- The `PageHero` component is the standard header for inner pages. It uses
  the `.hero.page-hero` CSS modifier. Inner pages should NOT use the home
  `.hero` (which has a full-bleed background image) unless they're the home
  page.
- `/shop/[category]` accepts both category slugs AND department slugs (it
  falls back to "show all 8 products" when the slug matches a department).
  This was needed because the home page links each department card to
  `/shop/[department-slug]`, but the user also asked `/shop/apparel` to be
  testable as a route.

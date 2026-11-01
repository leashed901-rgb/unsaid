# ROUTE RECONCILIATION CENSUS — the two admin faces

**Purpose.** Master map for executing the owner ruling of 2026-10-31 05:52 CDT:
mega-menu cards land on the OLD (original Fabric / native `/admin`) pages for
modules that also exist in the imported `(portals)` face, while module
sidebars serve the imported-design pages. Owner's order: *"Update those
routes and deprecate the fabric routes. The only thing that remains fabric
is the design studio."*

**Census basis.** `origin/main` @ `97cb183` (includes CRM CP2, `7098423`).
Every claim cites a file path or href verifiable in the repo. Docs only —
no source file was changed to produce this census.

---

## 0. The structural fact everything else follows from

There is **one** `/admin/*` URL space served by **two disjoint file trees**:

| Face | File tree | Pages | Shell (layout chain) |
|---|---|---|---|
| Native ("Fabric") | `src/app/admin/**` | **89** `page.tsx` | `src/app/admin/layout.tsx` → `FabricShell` (`src/components/admin/FabricShell.tsx`) + per-module shells (`src/components/admin/*Shell.tsx`), CSS `src/app/admin/fabric-shell.css` + `src/app/admin/admin.css` |
| Imported ("portals") | `src/app/(portals)/admin/**` | **142** `page.tsx` | `src/app/(portals)/layout.tsx` → `src/app/(portals)/admin/layout.tsx` → pawz `Sidebar`/`Header` (`src/components/pawz/`), CSS `src/app/(portals)/portals.css` |

The `(portals)` route group adds no URL segment, so the trees partition the
same URLs: **zero URLs are defined in both trees** (verified by mapping every
`page.tsx` to its URL). The split is therefore invisible in the address bar —
the same `/admin/...` prefix flips shell, design system, and sometimes data
source from one route to the next.

Two navigation systems ride on top:

- **Mega menu + section strip** — `src/lib/admin/nav-tree.ts`
  (`ADMIN_NAV_TREE`), rendered by `FabricShell`. A card's landing is
  `sectionHref(s) = s.href ?? s.children?.[0]?.href`
  (`src/components/admin/FabricShell.tsx:402`; grid rendered :648-682).
  This menu exists **only** on native-face pages — `FabricShell`'s sole
  consumer is `src/app/admin/layout.tsx` (grep: no other importer).
- **Portals sidebar** — `src/app/(portals)/admin/layout.tsx` (pawz `Sidebar`,
  `ModuleNav`, `PortalChildrenNav`), gated by
  `src/lib/admin/portal-nav.ts` (`SECTION_MODULE`, whose header states it was
  "audited against the real route tree in src/app/(portals)/admin/"). It
  exists only on portals-face pages and points at portals-face routes.

So "which face am I in?" is decided per-route by which tree owns the URL,
and each shell's links prefer its own face. That is the whole defect.

---

## 1. MEGA MENU INVENTORY

Every section of `ADMIN_NAV_TREE` (`src/lib/admin/nav-tree.ts`), its card
landing (per `sectionHref`, FabricShell.tsx:402), and the face serving it.

| # | Card (nav-tree id) | Card landing href | Face serving the landing | Serving file |
|---|---|---|---|---|
| 1 | Dashboard (`dashboard`) | `/admin` | **Native** | `src/app/admin/page.tsx` |
| 2 | Design Studio (`studio`) | `/admin/studio` | Portals | `src/app/(portals)/admin/studio/page.tsx` |
| 3 | CRM (`crm`) | `/admin/crm` | **Native** | `src/app/admin/crm/page.tsx` |
| 4 | Orders (`orders`) | `/admin/orders` | Portals | `src/app/(portals)/admin/orders/page.tsx` |
| 5 | Inventory (`inventory`) | `/admin/inventory` | Portals | `src/app/(portals)/admin/inventory/page.tsx` |
| 6 | Accounting (`accounting`) | `/admin/accounting` | Portals — **index only; all 11 children are native** (§2.2) | `src/app/(portals)/admin/accounting/page.tsx` |
| 7 | Marketplace (`marketplace`) | `/admin/orders` (child 1) | Portals | same as #4 |
| 8 | Ad Center (`ads`) | `/advertise` | Neither tree — advertiser door into `(adportal)` `/ads` | `src/app/advertise/` |
| 9 | Trust & Safety (`trust-safety`) | `/admin/trust` | **Native** — while the imported module lives at `/admin/trust-safety` (§2.6) | `src/app/admin/trust/page.tsx` |
| 10 | Support Desk (`support`) | `/admin/support` | **Native** | `src/app/admin/support/page.tsx` |
| 11 | Integrations (`integrations`) | `/admin/integrations` | Portals | `src/app/(portals)/admin/integrations/page.tsx` |
| 12 | Analytics & Reports (`analytics`) | `/admin/analytics` | Portals (pages) — native shell layout exists but renders nothing (§2.5) | `src/app/(portals)/admin/analytics/page.tsx` |
| 13 | Ecommerce (`ecommerce`) | `/admin/ecommerce` | **Native** | `src/app/admin/ecommerce/page.tsx` |
| 14 | Website (`website`) | `/admin/website` | **Native** | `src/app/admin/website/page.tsx` |
| 15 | Admin Users (`admin-users`) | `/admin/users` | **Native** | `src/app/admin/users/page.tsx` |
| 16 | System (`system`) | `/admin/system` | **Native** | `src/app/admin/system/page.tsx` |
| 17 | Help Center (`help`) | `/admin/help` | Portals | `src/app/(portals)/admin/help/page.tsx` |

**Card-landing tally: 8 of 17 cards land on the native (Fabric) face.**
For both-face modules (orders, accounting) the card and the module's own
children disagree about the face — detailed in §2.

Section children worth singling out (all from `nav-tree.ts`):

- `studio` children mix faces inside one section: `Studio` →
  `/admin/studio` (portals), `Designs` → `/admin/studio` (portals),
  `Collections` → `/admin/collections` (**native**, `src/app/admin/collections/page.tsx`).
- `orders` children mix faces: `Orders` → `/admin/orders` (portals),
  `Fulfillment` → `/admin/fulfillment` (portals), `Returns & Issues` →
  `/admin/returns` (portals), `Inventory` → `/admin/inventory` (portals),
  `Shipping & Labels` → `/admin/shipping` (portals), but
  `Product Catalog` → `/admin/products` (**native**) and
  `Operations Reporting` → `/admin/orders/reports` (**native**).
- `marketplace` children re-point at other sections' routes (`/admin/orders`,
  `/admin/products`, `/admin/catalog`, `/admin/fulfillment`,
  `/admin/accounting/payments`, `/admin/returns`, `/admin/analytics`,
  `/admin/ecommerce`) — a second door onto the same split, faces mixed.

---

## 2. BOTH-FACE MODULES

Same first URL segment in both trees: **4** — `accounting`, `catalog`,
`customers`, `orders`. Plus cross-wired / split-root cases (§2.5–§2.7)
where the competition runs under two different URL roots or across the
page/layout boundary.

### 2.1 Orders — the two-ledger module (4 native routes / 1 portals route)

| Route | Face | File | Data read |
|---|---|---|---|
| `/admin/orders` | Portals | `src/app/(portals)/admin/orders/page.tsx` | Fetches `/api/admin/orders` → `commerce_orders` (`src/app/api/admin/orders/route.ts:9` "Reads from commerce_orders", `:162` `FROM public.commerce_orders o`). **0 rows.** |
| `/admin/orders/[id]` | Native | `src/app/admin/orders/[id]/page.tsx` | `@/lib/orders/erp` → `erp_orders`. **The real ledger (49 rows).** |
| `/admin/orders/[id]/packing-slip` | Native | `src/app/admin/orders/[id]/packing-slip/page.tsx:16` | `sb.from("erp_orders")` directly |
| `/admin/orders/new` | Native | `src/app/admin/orders/new/page.tsx:11` | `product_variants` (ERP side) |
| `/admin/orders/reports` | Native | `src/app/admin/orders/reports/page.tsx` | Native reporting page |

- **Mega menu lands on:** portals (`/admin/orders`, nav-tree `orders` child 1; also `marketplace` child 1).
- **Module-internal links land on:** mixed. The portals list works in-face through `/api/admin/orders/*` (commerce), but the native detail, packing slip, new-order, and reports pages sit **under the same URL prefix** — any link, bookmark, or typed URL to `/admin/orders/<anything>` crosses into the Fabric face reading the other ledger. Nav-tree's own `Operations Reporting` child (`/admin/orders/reports`) is native.
- **Data fork to settle:** `commerce_orders` (0) vs `erp_orders` (49). Re-pointing routes alone does not fix this module: the surviving portals list's API (`src/app/api/admin/orders/route.ts`) must be re-pointed at `erp_orders`, or the list keeps showing an empty store. This is the single hardest data fork in the census.

### 2.2 Accounting — three surfaces for one module (28 native routes / 2 portals routes + a 19-page flat portals suite)

Nested tree, route by route:

| Native route (`src/app/admin/accounting/…`) | Portals equivalent | Notes |
|---|---|---|
| *(no native index)* | `/admin/accounting` — **portals index** (`src/app/(portals)/admin/accounting/page.tsx`, fetches `/api/admin/accounting/summary`) | The section landing is the ONLY portals page in the nested tree |
| *(none)* | `/admin/accounting/customers` — portals only | No native twin |
| `/admin/accounting/books` + `/accounts` `/journal` `/ledger` (4) | `/admin/books` (flat, portals) | Flat suite below |
| `/admin/accounting/invoices` + `/[id]` `/new` (3) | `/admin/invoices` (flat, portals; `InvoicesView`, `src/components/pawz/financial/InvoicesView.tsx`) | |
| `/admin/accounting/deposits` | `/admin/deposits` (flat; `DepositsView`) | |
| `/admin/accounting/payments` + `/[id]` (2) | `/admin/payments` + 2 subpages (flat) | |
| `/admin/accounting/refunds` + `/disputes` (2) | `/admin/refunds` (flat; `RefundsView`) | |
| `/admin/accounting/gift-cards` | `/admin/gift-cards` (flat; `GiftCardsAdmin`) | |
| `/admin/accounting/banking` + `/payouts` (2) | `/admin/banking` (flat; `BankingView`) | |
| `/admin/accounting/taxes` | `/admin/taxes` (flat; `TaxesView`) | |
| `/admin/accounting/purchases` + `/services` `/vendors` (3) | `/admin/purchase-orders` (flat) — approximate, not identical scope | |
| `/admin/accounting/sales` + `/checkouts` `/estimates` `/recurring` `/statements` (5) | `/admin/estimates`, `/admin/recurring-invoices`, `/admin/statements` (all flat, portals) | `sales`/`checkouts` have no flat twin |
| `/admin/accounting/reports/balance-sheet` `profit-loss` `revenue` `trial-balance` (4) | `/admin/reports` (flat, portals) — approximate | Nav-tree's `Financial Reports` child points at the native `trial-balance` |

The **flat portals accounting suite** (all `src/app/(portals)/admin/<seg>/page.tsx`,
rendering `src/components/pawz/financial/*View.tsx`): `banking`, `bills`,
`books`, `deposits`, `estimates`, `fees`, `financial-settings`, `gift-cards`,
`invoices`, `payments` (3 pp.), `payroll`, `purchase-orders`,
`recurring-invoices`, `refunds`, `statements`, `taxes` — **19 pages** the
mega menu never points at (nav-tree accounting children all use the
`/admin/accounting/*` native paths). The portals sidebar does reach them
(`portal-nav.ts` `SECTION_MODULE` carries `books`, `invoices`, `payments`,
`deposits` keys).

- **Mega menu lands on:** the portals index, then every child click crosses to the native face.
- **Module-internal links land on:** whichever face you are standing in — three self-consistent surfaces (portals index, native tree, flat portals suite) with no route-level connection between the latter two.
- **Data fork:** none at the ledger level — both faces read the `acct_*` ledger (portals summary: `src/app/api/admin/accounting/summary/route.ts:54` `FROM public.acct_ar_invoices`; native: `src/lib/accounting/invoice-store.ts`, `acct_*` tables). Accounting's fork is presentational/route-level only. (The `invoices` POST "Database not configured" failure is an env-resolution bug in 7 route files, already fixed on a separate branch — not a face fork.)

### 2.3 Catalog (1 native route / 1 portals route)

| Route | Face | File | Data read |
|---|---|---|---|
| `/admin/catalog` | Native | `src/app/admin/catalog/page.tsx` | `fetchJoinedCatalogPage` — the joined supplier catalog (20,084 rows) |
| `/admin/catalog/bundles` | Portals | `src/app/(portals)/admin/catalog/bundles/page.tsx` | `/api/admin/catalog/bundles`, `/api/admin/catalog/gtin`, `/api/admin/catalog/variants` |

- **Mega menu lands on:** native (`marketplace` child `Supplier Catalog` → `/admin/catalog`).
- **Execution hazard:** the surviving portals face has **no catalog index page** — only `bundles` underneath the native index's URL. Deprecating `/admin/catalog` by redirect has no in-face target today; this module needs its portals index built (or the redirect target chosen) in its own lane. Not trivial: 1 + 1 routes, but one missing page.

### 2.4 Customers (1 native route / 1 portals route — both already redirects)

| Route | Face | Current behavior on main |
|---|---|---|
| `/admin/customers` | Portals file `src/app/(portals)/admin/customers/page.tsx` | **Redirect → `/admin/crm`** (CRM CP2, `7098423`) |
| `/admin/customers/[id]` | Native file `src/app/admin/customers/[id]/page.tsx` | **Redirect → `/admin/crm/customers/[id]`** (pre-existing) |

- **Mega menu lands on:** native CRM (`/admin/crm`, §3) — no card points at `/admin/customers` anymore.
- **State vs ruling:** CP2 retired the portals face INTO the native one — the exact opposite direction from the 05:52 ruling. Both redirect pages currently hard-code the Fabric face as the winner. **This module is IN FLIGHT** (reversal handled in a separate lane) and is listed here only so the map is complete.

### 2.5 Cross-wired: pages in one tree, shell layouts in the other (5 dead native layouts)

These native directories contain a `layout.tsx` and **no pages**, so the
layout never renders — layouts apply only within their own file subtree:

| Native layout (dead) | Wraps | The URLs it claims are served by |
|---|---|---|
| `src/app/admin/analytics/layout.tsx` | `AnalyticsShell` (`src/components/admin/AnalyticsShell.tsx`) | Portals pages `/admin/analytics`, `/admin/analytics/explorer` |
| `src/app/admin/fulfillment/layout.tsx` | `OrdersShell` | Portals page `/admin/fulfillment` |
| `src/app/admin/inventory/layout.tsx` | `OrdersShell` | Portals page `/admin/inventory` |
| `src/app/admin/returns/layout.tsx` | `OrdersShell` | Portals page `/admin/returns` |
| `src/app/admin/shipping/layout.tsx` | `OrdersShell` | Portals page `/admin/shipping` |

This is the analytics defect found in CP1 (sidebar that renders nowhere)
generalized: the native face kept the *frames* for five portals modules.
Under the ruling these five files are retirements, not wiring jobs — the
portals pages already render inside the portals shell.

### 2.6 Split-root: Trust & Safety (native `/admin/trust`, 10 pp. vs portals `/admin/trust-safety`, 13 pp.)

| Native (nav-tree target) | Portals equivalent |
|---|---|
| `/admin/trust` | `/admin/trust-safety` |
| `/admin/trust/appeals` | `/admin/trust-safety/appeals` |
| `/admin/trust/moderation` | `/admin/trust-safety/moderation` (+ `ai-review`, `flags`, `forum`, `photos`) |
| `/admin/trust/fraud` | `/admin/trust-safety/fraud-queue` (approximate) |
| `/admin/trust/policies` | `/admin/policies` (portals, 6 pp. — different root again) |
| `/admin/trust/verification` | **NONE** in portals face |
| `/admin/trust/risk` | **NONE** (`/admin/trust-safety/repeat-offenders` is adjacent, not equivalent) |
| `/admin/trust/disputes` | **NONE** |
| `/admin/trust/compliance` | **NONE** |
| `/admin/trust/audit` | `/admin/audit` (portals, 1 p. — different root) |

Portals-only extras with no native twin: `investigations`, `payouts`,
`violations`, `zero-tolerance`.

- **Mega menu lands on:** native, all 10 children (`nav-tree.ts` `trust-safety` section points at `/admin/trust*`).
- **Module-internal links land on:** portals — the imported module is linked from the portals sidebar, `src/lib/library/site-links.ts:61` (`/admin/trust-safety`), and the help library. **The imported Trust & Safety module is unreachable from the mega menu.**
- **Data fork:** 4 of 10 nav children have no portals equivalent at all — deprecating the native routes by redirect is impossible for them until the portals face grows those pages or the children are dropped from the tree.

### 2.7 Split-root duplicates (one route each, arbitrate in the owning lane)

| Concept | Native route | Portals route | Nav-tree points at |
|---|---|---|---|
| Dashboard | `/admin` (`src/app/admin/page.tsx`) | `/admin/dashboard` (`DashboardView`) | Native |
| Leads | `/admin/crm/leads` | `/admin/leads` | Native (CRM lane) |
| Policies | `/admin/trust/policies` | `/admin/policies` (+5 subpages) | Native |
| Audit log | `/admin/system/audit`, `/admin/trust/audit` | `/admin/audit` | Native (both) |
| Notifications | `/admin/support/notifications` | `/admin/notifications` (+ `customers`, `seller`) | Native |
| Reports | `/admin/orders/reports`, `/admin/accounting/reports/*` | `/admin/reports` | Native |
| Settings | `/admin/system/*` (11 pp.) | `/admin/settings` (7 pp.: `backups`, `locations`, `printing`, `shipping`, `users`, `video`) | Native |
| Staff/Users | `/admin/users/*` (5 pp.) | `/admin/staff`, `/admin/settings/users`, `/admin/profile`, `/admin/identity-grants`, `/admin/impersonation` | Native |

---

## 3. NATIVE-ONLY MODULES (no competing face — keep pages, design restyle only)

First URL segment exists only in `src/app/admin/**`:

| Segment | Pages | Routes |
|---|---|---|
| `crm` | 9 | `/admin/crm`, `automations`, `customers/[id]`, `dedupe`, `leads`, `search`, `segments`, `segments/[id]`, `templates` — **excepted from "keep" by the separate CRM lane: IN FLIGHT** (§2.4, §5) |
| `support` | 6 | `/admin/support`, `[id]`, `config`, `notifications`, `ops`, `reporting` |
| `system` | 11 | `/admin/system`, `audit`, `brand`, `documents`, `financial-settings`, `health`, `integrations`, `locations`, `operations`, `organization`, `security` |
| `users` | 5 | `/admin/users`, `[id]`, `invitations`, `portal-accounts`, `roles` |
| `ecommerce` | 7 | `/admin/ecommerce`, `collections`, `orders`, `publishing`, `returns`, `shipping`, `taxes` |
| `website` | 3 | `/admin/website`, `analytics`, `cms` |
| `products` | 1 | `/admin/products` |
| `purchasing` | 1 | `/admin/purchasing` |
| `collections` | 1 | `/admin/collections` — native, but hangs off the **Studio** nav section (§4) |
| *(root)* | 1 | `/admin` dashboard — split-root duplicate in §2.7 |

## 4. PORTALS-ONLY MODULES (already the surviving face — no action)

First URL segment exists only in `src/app/(portals)/admin/**` (page counts
include the both-face segments' portals pages for completeness):

`advertising` 1 · `ai-ops` 11 · `analytics` 2 · `audit` 1 · `automation` 1 ·
`banking` 1 · `bills` 1 · `books` 1 · `brand-registry` 1 · `brands` 1 ·
`catalog-review` 1 · `categories` 1 · `dashboard` 1 · `deposits` 1 ·
`docs` 9 · `estimates` 1 · `feature-flags` 1 · `fees` 1 · `filters` 1 ·
`financial-settings` 1 · `franchise` 3 · `fulfillment` 1 · `gift-cards` 1 ·
`help` 2 · `identity-grants` 1 · `impersonation` 1 · `integrations` 9 ·
`inventory` 1 · `invoices` 1 · `leads` 1 · `listings` 1 · `media` 1 ·
`messages` 3 · `newsletter` 1 · `notifications` 3 · `onboarding` 2 ·
`order-details` 1 · `overrides` 1 · `payments` 3 · `payouts` 1 ·
`payroll` 1 · `policies` 6 · `pos` 2 · `profile` 1 · `promotions` 1 ·
`purchase-orders` 1 · `recurring-invoices` 1 · `refunds` 1 · `reports` 1 ·
`returns` 1 · `sellers` 11 · `settings` 7 · `shipping` 1 · `social` 1 ·
`staff` 1 · `statements` 1 · `studio` 4 · `subscriptions` 2 ·
`supplier-orders` 1 · `taxes` 1 · `trust-safety` 13 · `vendors` 1 —
plus the portals pages of the §2 segments (`accounting` 2, `catalog` 1,
`customers` 1, `orders` 1). Total portals: **142 pages**.

Caveat: several portals-only segments are flat duplicates of native
modules' children — the accounting suite (§2.2) and the §2.7 split-roots.
"Portals-only" means no same-root native twin, not "no conceptual twin."

---

## 5. THE STUDIO EXCEPTION

**Confirmed.** The design studio is portals-served and keeps its own
Fabric design language — the sole survivor under the ruling:

| Route | File |
|---|---|
| `/admin/studio` | `src/app/(portals)/admin/studio/page.tsx` → `studio-client.tsx` → `design-studio.tsx` |
| `/admin/studio/collection-builder` | `src/app/(portals)/admin/studio/collection-builder/` |
| `/admin/studio/new-design` | `src/app/(portals)/admin/studio/new-design/` |
| `/admin/studio/publish` | `src/app/(portals)/admin/studio/publish/` |

Its design system is its own: `src/app/(portals)/admin/studio/studio-fabric.css`,
with `fabric-*` classes used inside `design-studio.tsx`, `canvas-editor.tsx`,
`post-processor.tsx` (same directory). It does **not** use `FabricShell`.

**Everything else wearing the original Fabric design is retired by the
ruling:**

- The entire native tree — 89 pages under `src/app/admin/**`, wrapped by
  `FabricShell` (`src/app/admin/layout.tsx`), styled by
  `src/app/admin/fabric-shell.css` + `src/app/admin/admin.css`, using
  `fabric-page-head` / `fabric-card` / `fabric-table` / `fabric-pill`
  classes throughout (e.g. `src/app/admin/orders/[id]/page.tsx`).
- The native module-shell system in `src/components/admin/` —
  `OrdersShell`, `CrmShell`, `ProductsShell`, `SupportShell`, `SystemShell`,
  `WebsiteShell`, `AdminUsersShell`, `AnalyticsShell`, `EcommerceShell`
  (+ their `*-shell.css`) — including the five already-dead layouts in §2.5.
- The native root dashboard `/admin` (duplicate of portals
  `/admin/dashboard`, §2.7).
- One straggler inside the Studio's own nav section: `Collections` →
  `/admin/collections` is a **native** page (`src/app/admin/collections/page.tsx`,
  reads `collections` via Supabase). The nav section survives; that child's
  target does not — it needs a portals target or removal from the section
  in the Studio lane.

---

## 6. EXECUTION ORDER (per-module checklist)

Direction for every item: **nav-tree re-pointed to the portals-served URL;
native route deprecated by redirect to the portals equivalent; data fork
settled on the surviving face.** CRM is excluded from sequencing — it is
being reversed in a separate lane.

| # | Module | Nav-tree re-points | Native routes to deprecate-by-redirect | Data fork to settle |
|---|---|---|---|---|
| 0 | **CRM / Customers — IN FLIGHT** (separate lane) | `crm` section (6 children → `/admin/crm*` today) | CP2's two redirects (`/admin/customers`, `/admin/customers/[id]`) point the wrong way under the ruling and are being reversed there. Owner-flagged in the same message: the CRM quick actions (`src/config/quickActionRegistry.ts`, `QuickActionModals`) still offer appointments / cash payments / add-a-pet actions that do not exist in this business — that cleanup rides the CRM lane. | `crm_customers` is read by both faces' APIs (`src/app/api/admin/crm/customers/directory/route.ts` also touches `commerce_orders` for lifetime value — expects truthful $0s until the orders fork settles) |
| 1 | **Orders** (4 native / 1 portals) | `Operations Reporting` → portals target (`/admin/reports` or `/admin/order-details` — lane picks); `Product Catalog` child stays native-only module (§3) | `/admin/orders/[id]`, `/admin/orders/[id]/packing-slip`, `/admin/orders/new`, `/admin/orders/reports` → portals equivalents (**detail has no portals page twin** — `/admin/order-details` is the nearest; lane must choose target or build it) | **THE fork:** `/api/admin/orders` must read `erp_orders` (49) instead of `commerce_orders` (0), or the surviving list stays empty |
| 2 | **Accounting** (28 native / 2 portals + 19 flat) | All 12 `accounting` children → flat portals equivalents: `books`→`/admin/books`, `invoices`→`/admin/invoices`, `deposits`→`/admin/deposits`, `payments`→`/admin/payments`, `refunds`→`/admin/refunds`, `gift-cards`→`/admin/gift-cards`, `banking`→`/admin/banking`, `taxes`→`/admin/taxes`, `purchases`→`/admin/purchase-orders` (approx), `sales`→`/admin/statements`+`/admin/estimates`+`/admin/recurring-invoices` (split), `reports/trial-balance`→`/admin/reports` (approx), `Dashboard`→`/admin/accounting` (already portals) | 28 native routes → their flat equivalents; `books/accounts|journal|ledger`, `sales/checkouts`, `reports/balance-sheet|profit-loss|revenue` have **no flat twin** — redirect to the flat parent or drop from tree | None — both faces read `acct_*`; presentational only |
| 3 | **Trust & Safety** (10 native / 13 portals, split-root) | All 10 `trust-safety` children: `trust`→`/admin/trust-safety`, `appeals`→`/admin/trust-safety/appeals`, `moderation`→`/admin/trust-safety/moderation`, `fraud`→`/admin/trust-safety/fraud-queue` (approx), `policies`→`/admin/policies`, `audit`→`/admin/audit`; `verification`, `risk`, `disputes`, `compliance` have **no portals target** — portals pages must be built or the children dropped | 10 native `/admin/trust/*` routes → portals equivalents where they exist (6 of 10) | None known — enforcement records are portals-side (`lib/trust/`); native pages are the second surface, not a second ledger |
| 4 | **Analytics + dead layouts** (0 native pages / 2 portals) | None — nav already points at portals URLs | Retire the 5 dead native layouts (§2.5): `admin/analytics`, `admin/fulfillment`, `admin/inventory`, `admin/returns`, `admin/shipping` layout.tsx files + the `AnalyticsShell`/`OrdersShell` frames they wrap | None — CP1 already re-pointed the dashboard API to `erp_orders` |
| 5 | **Catalog** (1 native / 1 portals) | `Supplier Catalog` (`/admin/catalog`) — **no portals target exists** | Cannot redirect until the portals face has a catalog index (only `/admin/catalog/bundles` exists). Lane order: build portals index first, then deprecate | None — both read the catalog APIs; the native page reads the joined catalog directly (`fetchJoinedCatalogPage`) |
| 6 | **Split-root leftovers** (§2.7) | Dashboard: `dashboard` section → `/admin/dashboard` (portals) when the native root retires; `Reports`/`Audit`/`Notifications` children inside native-only sections stay with their owning modules (§3 rule) unless the owning lane arbitrates otherwise | `/admin` root page (1) retires last — it carries the mega menu's home; `src/app/admin/layout.tsx` + `FabricShell` retire with it | None |
| 7 | **Native-only restyle set** (§3: support 6, system 11, users 5, ecommerce 7, website 3, products 1, purchasing 1 = 34 pages) | None — these sections' hrefs are already the only face | None — no redirects; pages keep their URLs and receive the imported design treatment in place | None |

**Retirement tail (after the last native page goes):** `src/app/admin/layout.tsx`,
`src/components/admin/FabricShell.tsx`, `src/app/admin/fabric-shell.css`,
`src/app/admin/admin.css`, the `src/components/admin/*Shell.tsx` set, and
`src/lib/admin/nav-tree.ts`'s native hrefs — the Fabric shell system itself.
The Studio's `studio-fabric.css` is **not** in this tail (§5).

---

## 7. THE WORST THREE NAVIGATION CONTRADICTIONS (summary)

1. **Orders (§2.1).** One URL prefix, two shells, two ledgers: the menu's
   front door (`/admin/orders`, portals) lists `commerce_orders` — an empty
   store — while detail, packing slip, new-order, and reports under the
   same prefix are Fabric pages reading `erp_orders`, where the real 49
   orders live.
2. **Accounting (§2.2).** Three surfaces, one module: the card lands on a
   portals index, all 11 children are Fabric pages, and a complete third
   accounting suite (19 flat portals pages) exists that the menu never
   points at.
3. **Trust & Safety (§2.6).** The mega menu sends 100% of traffic to the
   native `/admin/trust` tree; the imported module at `/admin/trust-safety`
   — the one the portals sidebar, site-links, and help library point to —
   cannot be reached from the menu at all. (Close fourth: CRM §2.4, where
   the currently-shipped redirects hard-code the opposite winner from the
   ruling — in flight separately.)

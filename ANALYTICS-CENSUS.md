# Analytics & Reports — Census (Checkpoint 1, 2026-10-31)

Owner ruling (2026-10-30 21:32 CDT): the imported Orders + Accounting design is THE
admin design system; every module converts to it. Audit task T030 verdict on this
module: FAIL — AAPawZ bookings-era reports on the landing page and a live
"DB unavailable" state. This census names, for every Analytics surface, the actual
data source in code (file + table), a verdict, and what the surface should read.
Live row counts were taken from the production database on 2026-10-31 (Supabase
management API) and are stated next to each table.

## Module boundary

- Owner's tree §"Analytics & Reports (4.3)" has exactly ONE child: **Dashboard**
  (its listed contents are AAPawZ-era: Today's Appointments, No-Show Rate, Rebook
  Rate, Bookings Funnel, Recent Grooming Records — none of those concepts exist in
  Unsaid). The tree's second entry under 4.3, "CMS Management", is Website-module
  content, not Analytics. `src/lib/admin/nav-tree.ts` (the nav the shells render)
  lists the module's children as: Dashboard `/admin/analytics` and Reports
  Explorer `/admin/analytics/explorer`.
- The nav-tree's leftover "Marketplace" section also carries a "Marketplace
  Analytics" item pointing at `/admin/analytics` (flagged for the owner in prior
  ledgers; NOT touched here).
- The Ad Center's ~35 analytics pages under `src/app/(adportal)/ads/analytics/**`
  belong to the Ads module, not this one — out of scope for this census.
- `src/app/admin/website/analytics/page.tsx` is the Website module's child
  (tree §9.5 Website Analytics) — censused below for completeness, not changed.

## Live database census (2026-10-31, production)

| Table | Rows | Note |
|---|---|---|
| `erp_orders` | 49 | THE real order ledger (all 49 rows carry the Unsaid tenant id). Revenue: all-time $5,294.70 · last 30d $4,511.20 · today $67.50. Columns include `order_number`, `status`, `order_date`, `total`. |
| `orders` | 21 | Separate native-storefront ledger, $911.76 total. Real rows, but it is NOT the ledger the admin Orders module or the customer account runs on — the two ledgers are the open owner decision (orders fork). |
| `commerce_orders` | 2 | The imported module's ledger. Was 0 at audit time. |
| `products` | 36 | All 36 have status `published`. |
| `supplier_catalog_products` | 20,084 | The joined supplier catalog (what /admin/products and /admin/inventory read). |
| `publications` | — | **This table does not exist** (SQLSTATE 42P01). "Published products" in Unsaid = `products` rows with status `published` (36). Any plan that reads a publications table is reading air. |
| `crm_customers` | 32 | Real CRM directory population. |
| `carts` | 27 | Real storefront carts. |
| `support_tickets` | 21 | 9 open, 7 pending, 4 resolved, 1 closed. |
| `erp_inventory_balances` | 7 | 1 row at on_hand ≤ 5. |
| `crm_appointments`, `crm_pets` | 0 | Empty seam tables created for the imported CRM directory route. Every appointment/pet report computes over zero rows forever — the concepts do not exist in this business. |
| `seller_listings` | no DDL | Never created in Unsaid (one of the 15 AAPawZ tables with no repo DDL). Queries against it fail. |

## Page / route inventory

### 1. `/admin/analytics` — the Dashboard (module landing page)
- **Served by:** `src/app/(portals)/admin/analytics/page.tsx` (the native
  `src/app/admin/analytics/` folder holds only a layout — see §Shell).
- **Before CP1 it rendered two stacked faces:**
  - `PlatformAnalyticsView` (`src/components/pawz/PlatformAnalyticsView.tsx`) —
    "I1 Platform Metrics · I2 Seller Analytics · I3 Customer Analytics" fed by
    `/api/admin/analytics/platform|sellers|customers` → `src/lib/analytics/platform.ts`
    (857 lines of raw pg SQL). I1 reads the **commerce spine**
    (`commerce_orders`, `commerce_order_items`, `commerce_catalog_items`,
    `commerce_prices` — the 0–2-row fork tables), so its GMV/orders/revenue are
    zeros over the wrong ledger. I2 reads `sellers`, `seller_listings` (no DDL —
    the query fails), `seller_disputes`, `seller_violations`, `seller_refunds`,
    `seller_kpi_definitions`, `seller_metric_facts`. I3 reads `crm_customers` +
    `search_events`. All three routes return **503 `{error:"DB unavailable"}`**
    whenever `withPg` yields no client — this is the exact "DB unavailable" the
    T030 audit hit. **Verdict: WRONG LEDGER + DEAD TABLES + the DB-unavailable
    path. Not fixable by styling.**
  - `AnalyticsView` (`src/components/pawz/AnalyticsView.tsx`) — the AAPawZ salon
    report runner: 13 report cards (Bookings Funnel, Daily Revenue, No-Show Rate
    (30d), Rebook Rate (30d), **Groomer Commission Report**, Service Report,
    Product Report, Multi-Location, Customer Metrics, AR Aging, Deposit
    Liability, Gift Card Liability, Store Credit Liability), each POSTing to
    `/api/admin/analytics/actions`. **Verdict: AAPAWZ-ERA. Bookings, groomers,
    no-shows and rebooks do not exist in Unsaid.**
- **After CP1:** the page renders only the new `AnalyticsDashboard`
  (`src/components/admin/AnalyticsDashboard.tsx`), fed by the fixed
  `GET /api/admin/analytics` (see API §1). Real Unsaid numbers, unified pattern.
  The two old component files are **untouched on disk** (component preservation
  law) but are no longer mounted on the landing page — that unmounting is the
  CP1 fix the ruling requires, and it is stated here plainly so the gate can
  judge it. Their APIs remain live (nothing else breaks).

### 2. `/admin/analytics/explorer` — Reports Explorer
- **Served by:** `src/app/(portals)/admin/analytics/explorer/page.tsx` →
  `AnalyticsExplorerView` (`src/components/pawz/AnalyticsExplorerView.tsx`) →
  `GET/POST /api/admin/analytics/explorer` + `/runs/[id]` (governed NL→SQL with
  run history and CSV download of runs).
- **Verdict: REAL machinery** (governed, audited, reads live tables at query
  time). Not changed in CP1. It is the module's second tree child and the
  Dashboard links to it.

### 3. `/admin/website/analytics` — Website Analytics (Website module child)
- **Served by:** `src/app/admin/website/analytics/page.tsx` — server component,
  `PageHead`/`Kpi` from `src/components/admin/ui.tsx`, reads
  `newsletter_subscribers`, `carts`, `orders`, and auth users; honestly labels
  that page-view tracking is not stored, so no visit numbers are invented.
- **Verdict: REAL and already on the native pattern.** One flaw: its funnel
  counts orders from the `orders` table (21 rows), not `erp_orders` (49).
  Not changed in CP1 (different module); recorded here as a known inconsistency
  for the Website checkpoint / the orders-fork decision.

## API inventory

| Route | Reads (in code) | Verdict |
|---|---|---|
| `GET /api/admin/analytics` (dashboard + `?report=` series + CSV) | **Before CP1:** dashboard revenue/orders from `orders` (21-row side ledger); `erp_orders` counted into the total only; series orders/revenue from `orders`. Also `crm_customers`, `products`, `carts`, `erp_inventory_balances`, `support_tickets`, auth users. **After CP1:** revenue, order counts, daily series and recent orders all read `erp_orders`; catalog count added (`supplier_catalog_products`). | FIXED in CP1. Series consumer: `src/components/admin/EcommerceWidgets.tsx` (Ecommerce dashboard chart + CSV export) — it now charts the real ledger too. |
| `GET /api/admin/analytics/platform` | `lib/analytics/platform.ts` → commerce spine + `analytics_events` via pg; 503 "DB unavailable" when pg is down. | WRONG LEDGER (fork tables). Left live; its only consumer was the unmounted I1 face. Disposition = CP2 / orders-fork decision. |
| `GET /api/admin/analytics/sellers` | `lib/analytics/platform.ts` seller machinery → `sellers`, `seller_listings` (no DDL), `seller_*` tables via pg; same 503 path. | DEAD TABLES. Left live; consumer unmounted with I2. CP2 disposition. |
| `GET /api/admin/analytics/customers` | `lib/analytics/platform.ts` → `crm_customers`, `search_events` via pg; same 503 path. | MIXED (real CRM rows, pg/503 path). Left live; consumer unmounted with I3. CP2 disposition. |
| `GET /api/admin/analytics/insights` | Comparisons/forecasts/locations computed from `crm_appointments` (0 rows), no-show/repeat-booking rates, groomer-days, `analytics_events`. Consumer: `src/components/pawz/settings/screens/AnalyticsReportingScreen.tsx` (a Settings face). | AAPAWZ-ERA (appointments/groomers). Not this module's landing surface; not changed in CP1. Recorded for the Settings checkpoint. |
| `POST /api/admin/analytics/actions` (810 lines) | The report-runner backend: `crm_appointments` ×8, `crm_customers`, `crm_appointment_services`, `crm_pets`, `commerce_payments`, `commerce_order_items`, `commerce_deposits`, `commerce_gift_cards`, `commerce_store_credits`, `acct_ar_invoices`. Consumer: `src/hooks/admin/useActions.ts` → `AnalyticsView` cards. | AAPAWZ-ERA. With `AnalyticsView` unmounted from the landing page it has no mounted consumer there. Not deleted (preservation); CP2 disposition. |
| `GET/POST /api/admin/analytics/explorer`, `GET …/explorer/runs/[id]` | Governed NL→SQL over live tables; run records + CSV. | REAL. Unchanged. |
| `GET /api/public/analytics-config` | Storefront analytics config (GA4/PostHog keys state). | Not an admin-analytics surface; listed so the census is complete. Unchanged. |

## Shell / sidebar

- `src/components/admin/AnalyticsShell.tsx` exists and its NAV enumerates
  **exactly** the module's two routed tree children — Dashboard
  (`/admin/analytics`) and Reports Explorer (`/admin/analytics/explorer`) —
  with plain-language tips and full-ink labels. **The enumeration is correct;
  no change was needed or made.**
- **Gap (recorded, not faked):** the shell's only renderer is
  `src/app/admin/analytics/layout.tsx`, and there are no native pages under
  `src/app/admin/analytics/` — the live pages sit in the `(portals)` route
  group, whose layout does not render this shell. So in production the module
  sidebar does not appear on the Analytics pages at all. Wiring the shell into
  the portals face (or moving the pages natively) is a chrome change beyond
  CP1's gate; it is CP2's first item.

## What the Dashboard reads now (after CP1)

All figures from `GET /api/admin/analytics`, computed at read from real rows:

- Revenue today / Revenue (30d) / Orders total / Orders (30d) / Recent orders —
  `erp_orders` (`total`, `order_date`, `status`, `order_number`), tenant-scoped.
- New customers (30d) / Total customers — `crm_customers`.
- Accounts created (30d) / Total accounts — Supabase auth users (`listAuthUsers`).
- Carts (30d) / Checkout conversion (30d) — `carts` vs `erp_orders`.
- Published products / Products total — `products` (status = published).
- Catalog products — `supplier_catalog_products` count (20,084).
- Low stock count — `erp_inventory_balances` (on_hand ≤ 5).
- Open support tickets — `support_tickets` (status not resolved/closed).

**Cards deliberately omitted** (no real source exists — per orders, a card with
no real source does not ship): Website Visits (no visit tracking stored in this
database), Today's Appointments, No-Show Rate, Rebook Rate, Bookings Funnel,
Recent Grooming Records (appointments/grooming do not exist in Unsaid),
seller/GMV platform metrics (they read the undecided commerce fork — CP2,
after the owner's orders-ledger decision).

## CP1 changes (this branch)

1. `ANALYTICS-CENSUS.md` — this file.
2. `src/app/api/admin/analytics/route.ts` — plumbing only: dashboard aggregates,
   daily series (orders/revenue) and recent orders re-pointed from the `orders`
   side ledger to `erp_orders`; catalog count added. Response shape unchanged
   (`{kpis, recentOrders}`; series `{report, days, rows}`; CSV unchanged).
3. `src/components/admin/AnalyticsDashboard.tsx` — NEW component (nothing
   existing modified): KPI tiles + recent-orders table in the unified pattern,
   header band on the table, full-ink labels, honest load-error state with a
   retry (the words "DB unavailable" appear nowhere).
4. `src/app/(portals)/admin/analytics/page.tsx` — page composition only:
   renders `AnalyticsDashboard`; the bookings-era runner and the commerce-spine
   face are no longer mounted on the landing page (files untouched).

## Open after CP1 (for the next checkpoints)

- Wire `AnalyticsShell` into the live (portals) Analytics pages (or native page
  move) so the module sidebar actually renders.
- Disposition of `lib/analytics/platform.ts` + platform/sellers/customers
  routes after the owner's orders-ledger decision (commerce fork).
- `insights` + `actions` AAPawZ-era machinery: retirement decision (owner) —
  appointments/groomers have no Unsaid meaning.
- Website Analytics funnel still counts the `orders` side ledger.
- Triple-verification walks of the new Dashboard in production (post-merge):
  numbers against the DB, explorer link, error state.

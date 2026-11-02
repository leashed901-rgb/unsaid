# Ad chrome component census — 2026-11-02 (after CP26, prompted by Sunny's flag)

Scope: all 47 files under src/components/ads/ (incl. the nested ads/ duplicates).
Method: import graph (who renders it), data calls, invented-content scan, my own read
of every file that is actually mounted. Page files were CP1–CP26; this is the
component layer the page census could not see — the layout renders chrome on
every page regardless of what the page does.

## Mounted (10) — verdicts

| component | verdict |
|---|---|
| ui.tsx (kit, 83 importers) | presentational kit — clean |
| v2-ui.tsx (kit, 37 importers) | presentational kit — clean |
| ads-data.ts (24 importers) | real data layer (8 data fns) — clean; the one scan hit is the objective label map |
| profile-dropdown.tsx (3) | reads the real user via useAuth — clean |
| settings-form.tsx (5) | the generic settings form — wired (CP15–CP18) |
| templates-manager.tsx (1) | wired — the CP1 correction case |
| automations-ui.tsx (3) | CP24 — wired |
| create-step.tsx (23) | CP20 — wired |
| licensee-ad-slot.tsx (1) | storefront slot, fetches the serve route — clean |
| **right-rail.tsx (layout)** | **WAS FAKE**: invented default estimates (45K–62K), 78% likelihood, fake policy warnings, fake recommendations, a fake "Alex R." activity feed — rendered on every create page because the layout passed only `visible`. **Fixed in CP27** (rail-context + real estimates/policy; honest empty states; activity panel states no store exists) |
| **top-bar.tsx (layout)** | **WAS FAKE in three places**: global search returned 4 static results incl. "Summer Launch 2026" → dead route; notification drawer held 8 tabs of invented notifications; bell showed a permanent unread dot. PlanBadge fell back to a plan label rather than the real tier; Help menu had 4 dead "#" links. **Fixed in CP27** (real search index, real notification inbox grouped by type, unread-driven dot, tier from /api/ads/tiers, help links to real pages only) |

## Named gaps in mounted chrome (not fake data — controls without consumers)

- TopBar **DateRangeFilter**: picking a range changes only its own label; no page
  consumes a shared range (pages fetch fixed windows). Needs a cross-page
  decision before wiring.
- TopBar **AccountSwitcher modes** (Advertiser/Business/Agency): switch local
  state only; the account shown is real (one account per login — see CP25).

## Orphaned (37) — mounted by nothing, so no user ever sees them

ads/ duplicates: ads/ui.tsx, ads/top-bar.tsx, ads/right-rail.tsx (a second copy of
the fake rail), ads/profile-dropdown.tsx.
Managers/views built with real data code but never mounted: automations-manager,
caps-manager, catalog-feeds-manager, groups-manager, rebates-manager,
smart-links-manager, splits-manager, sponsors-manager, team-manager,
audience-detail, audience-insights-view, budget-tiers-view, creative-detail,
drafts-view, estimates-tool, formats-view, group-detail, leads-methods,
library-tools, member-view, metric-view, notifications-list, programmatic-view
(367 lines), revenue-view, studio-hub, tiers-view, ai-studio, campaign-action,
campaign-strategy, ad-slot (storefront variant, unmounted).

Pattern worth naming: for several sections the platform had a WIRED manager
component sitting unmounted while the page above it was a mock (automations,
smart links, catalog feeds, sponsors, team). The CP sweep wired the pages
directly; these orphans now duplicate working surfaces. Deleting them is a
hygiene call for Sunny — not done here.

## The compile claim

"App won't compile (dual-admin-tree)" does NOT reproduce in the Unsaid tree:
one admin route tree ((portals)/admin) + (adportal); no src/app/admin; tsc exit 0
on every checkpoint CP2–CP27; the last Vercel build of this tree compiled READY.
The nested components/ads/ads/ duplicates are unimported and cannot break a
build. If the claim belongs to another app/branch, it needs that pointer.

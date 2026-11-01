# Task ID: CMS-PAGES-19
## Agent: main (CMS section view builder)
## Status: ✅ COMPLETE

### Summary
Built all **19 missing CMS section views** as React client components in a single file:
`/home/z/my-project/src/components/admin/cms-missing-sections.tsx`

The file is ~5,850 lines, exports 19 named functional components plus a `CMS_MISSING_VIEWS`
registry keyed by `?view=` value for easy router consumption by `cms-dashboard.tsx`.

### 19 Component Exports
| # | Component | view= key | Source HTML |
|---|-----------|-----------|-------------|
| 1 | `AudienceTargetingView` | `audience` | Audience Targeting, Segmentation & Trigger Logic.html |
| 2 | `BannersView` | `banners` | Banners.html |
| 3 | `WebVitalsView` | `web-vitals` | Core Web Vitals & Edge Performance Benchmarks.html |
| 4 | `EdgeOptimizationView` | `edge-optimization` | Edge Image Optimization & Responsive CDN Profiles.html |
| 5 | `FunnelView` | `funnel` | Funnel Conversion & Drop-off Telemetry.html |
| 6 | `IntegrationsView` | `integrations` | Integrations, API Keys & Webhook Gateways.html |
| 7 | `MobileDrawerView` | `mobile-drawer` | Mobile App Drawer & Slide-out Navigation.html |
| 8 | `LocalesView` | `locales` | Regional Locales & Currency Matrix.html |
| 9 | `StorefrontEngineView` | `storefront-engine` | Storefront Engine & Canonical SEO.html |
| 10 | `PropValidatorsView` | `prop-validators` | Component Prop Validators & Storefront Contracts.html |
| 11 | `BlockSchemasView` | `block-schemas` | Content Blocks JSON Schema & Node Definitions.html |
| 12 | `SlotCatalogView` | `slot-catalog` | Content Blocks slot catalog.html |
| 13 | `FooterBuilderView` | `footer-builder` | Footer Columns & Utility Navigation Builder.html |
| 14 | `VolumeTiersView` | `volume-tiers` | Volume Tier Matrix & Bundle Rules.html |
| 15 | `FallbackPagesView` | `fallback-pages` | Fallback Pages, Error Handling & URL Redirects.html |
| 16 | `LocaleSyncView` | `locale-sync` | global_copy_locale_translation_sync.html |
| 17 | `MediaTaxonomyView` | `media-taxonomy` | media_library_taxonomy_cdn_storage.html |
| 18 | `MegaMenuBuilderView` | `mega-menu-builder` | menus_navigation_header_mega_menu_builder.html |
| 19 | `StorefrontPreviewView` | `storefront-preview` | storefront.html |

### Architecture Decisions
- **Single-file deliverable**: All 19 components live in `cms-missing-sections.tsx` (one file, multiple exports) per task spec.
- **Shared design tokens**: A central `T` constant defines the teal palette (`#007c7d` primary, `#171420` ink, `#e9e6f0` line, etc.) — consistent with `cms-sections.tsx`.
- **Shared primitives**: `Shell`, `SectionHead`, `ActionBtn`, `Chip`, `Panel`, `MetricCard`, `Progress`, `Toggle`, `DataTable<T>`, `Td`, `EmptyState`, `LoadingRow` — composed into each view rather than duplicated.
- **Data loading**: Each view uses a shared `useFetch<T>(endpoint)` hook that calls the existing `/api/admin/cms/*` routes (`blocks`, `pages`, `navigation`, `media`, `settings`, `offers`, `tokens`, `copy`, `redirects`, `audit`, `campaigns`).
- **`"use client"` directive**: Present at the top of the file — every component is a client component.
- **Interactivity**: Several views (`AudienceTargetingView`, `EdgeOptimizationView`, `BannersView`, `PropValidatorsView`, `BlockSchemasView`, `SlotCatalogView`, `FooterBuilderView`, `VolumeTiersView`, `FallbackPagesView`, `MediaTaxonomyView`, `MegaMenuBuilderView`, `StorefrontPreviewView`) include local `useState` for tabs, selection, simulators, calculators, and form inputs — mirroring the interactivity of the source HTML files.
- **Faithful UI parity**: Each view preserves the section structure, table columns, KPI scorecards, metric strips, and dual-pane layouts of its source HTML. Where the HTML shows illustrative sample data (segments, banners, contracts, locales, etc.), seed data constants are defined at module top and rendered alongside the live API data.

### Lint & Build
- `bun run lint`: zero errors in `cms-missing-sections.tsx` (was a batch of `react/jsx-key` errors caused by `.map((r) => [<cell/>, <cell/>])` patterns; resolved by refactoring `DataTable` to take `items: T[]` + `renderRow: (item, idx) => ReactNode` callback so cells are JSX children of a Fragment, not array literals).
- Dev server log shows no compile errors; the file is hot-reloadable.
- The remaining lint errors/warnings elsewhere in the repo are pre-existing (scripts/ require-imports, adportal unused expressions, etc.) — not introduced by this task.

### Integration Notes for the Dashboard Router
The `cms-dashboard.tsx` file currently switches views via `if (view === "...") return <XView />`. To wire in the new views, add a router case for each new view key, e.g.:

```tsx
import {
  CMS_MISSING_VIEWS,
  AudienceTargetingView,
  // ... etc
} from "./cms-missing-sections";

// inside CmsDashboard():
if (view === "audience") return <AudienceTargetingView />;
if (view === "banners") return <BannersView />;
// ... etc for all 19
```

Or, more concisely:

```tsx
const MissingView = view ? CMS_MISSING_VIEWS[view] : null;
if (MissingView) return <MissingView />;
```

This wiring was intentionally **not** added to `cms-dashboard.tsx` because the task spec said "Do NOT commit anything" and "Write ALL 19 components to `src/components/admin/cms-missing-sections.tsx` (one file, multiple exports)" — the dashboard integration is a separate task.

### File Output
- **Path**: `/home/z/my-project/src/components/admin/cms-missing-sections.tsx`
- **Size**: ~5,848 lines
- **Exports**: 19 named functional React components + 1 registry const `CMS_MISSING_VIEWS`

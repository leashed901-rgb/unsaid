# ERP Publishing page — actions plan (Checkpoint 1, plan only)

Branch: `build/erp-publishing-actions` (worktree `wt-publishing`, base e44e1d5).
Page: `src/app/(portals)/admin/accounting/catalog/publishing/page.tsx`
Spec: `accounting-pkg/UNSAID ACCOUNTING/product_design_publishing.html`
Status: NO code written. This file is the whole checkpoint-1 delivery.

## 1. What the page is today

- Read-only table over `design_publications`, fed by
  `GET /api/admin/accounting/catalog-publishing` (pgQuery; joins designs →
  product_variants/products, collections, supplier_catalog_products →
  suppliers, and averages `supplier_catalog_variants.price_snapshot` as
  supplier cost). Columns: Design / Sells As / Collection / Supplier /
  Retail / Supplier Cost / Margin / Status / Published.
- Tabs are in-page state: All Publications / Published / Drafts. The only
  button on the page is the tab switcher. No actions exist.
- Live data behind it (queried 2026-11-01): 166 `design_publications`
  (165 published, 1 draft) from 28 `designs`.

## 2. What the spec actually shows

An NPI (new-product-introduction) pipeline for manufactured furniture —
mock rows (DES-204…207: walnut bench, task chair) with:

- Header actions: **CAD Spec Vault**, **BOM Cost Rollup**,
  **New Product Design** (add icon).
- KPI strip (designs in flight, prototyping spend, lead time, readiness %)
  — all mock numbers in the spec; nothing here maps to real data except
  counts we can compute honestly.
- Stage tabs with counts: **All Projects (6) / Concept & CAD (2) /
  Material Sourcing (1) / Prototype Testing (2) / Ready to Publish (1)**.
- Project cards: DES-code + "SKU PENDING", product name, note, Target
  Margin with "BOM: $x / Ret: $y", phase progress ("Stage 4 of 4:
  Channel Syndication"), supplier/vendor, spec-file status, REV number.
- A **Publishing Inspector** for the selected project: publication
  readiness checklist (renders, CAD spec sheet, BOM costed, certification,
  GL bindings, UPC), a BOM tree preview with line-item costs, publishing
  destinations (Shopify / B2B portal), signoffs, and the
  **Publish to Commerce Channels** button (rocket icon).

The spec's furniture content (CAD/DXF/STEP files, material BOM line items,
lab certifications, GL 5010/4010 bindings, UPC generation) is the owner's
generic accounting-package mock. Unsaid is print-on-demand: most of those
artifacts have no data counterpart (see §6, gaps). What DOES map is the
pipeline shape: projects moving through stages toward a gated publish.

## 3. The real design lifecycle (already built — reuse, don't invent)

`designs.status` is a state machine, enforced by
`POST /api/admin/designs/[id]/review` with a server-side preflight
(`runPreflight`, `src/lib/fabric/preflight.ts` — the DPI/spec gate):

```
draft ──submit──▶ needs_review ──approve──▶ ready_to_publish ──publish──▶ published
published ──unpublish──▶ ready_to_publish        any ──archive──▶ archived
```

- `publish` calls `publishDesign` (`src/lib/fabric/publish.ts`): requires
  supplier_catalog_product_id + product_title + retail_price > 0, runs
  preflight (422 on failure), creates products/variants/
  design_publications, records a provider_jobs row, revalidates the shop.
- `GET /api/admin/designs/[id]/review` returns the design + template +
  **preflight result** — the authoritative readiness checklist, reusable
  by an inspector panel as-is.
- `POST /api/admin/designs` creates a design draft (+ a `projects` row —
  the reopenable working file). The Studio's own wizard at
  `/admin/studio/new-design` already drives this.
- `GET /api/admin/designs/[id]` returns design + `design_assets`
  (print/mockup/artwork files in Supabase Storage) + publications +
  `design_files` (print-ready files of record: placement, file_url,
  width_px, height_px, **dpi**, version).
- `POST /api/admin/publish` is a different thing (publishes a catalog
  product into a category, optionally linking a design). NOT the design
  publish path — do not wire the ERP button to it.

## 4. Stage tabs — derivation (no stage column exists)

There is no stage/phase column on `designs` or `projects` anywhere in the
migrations. Stage must be **derived** from status + readiness fields.
Proposed derivation, with counts on today's live data (28 designs):

| Spec tab | Derivation | Today |
|---|---|---|
| All Projects | all non-archived designs | 27 (+1 legacy, §6) |
| Concept & CAD | status=draft AND supplier_catalog_product_id IS NULL | 2 |
| Material Sourcing | status=draft AND supplier set AND print_file_path IS NULL | 17 |
| Prototype Testing | (status=draft AND print_file_path NOT NULL) OR status=needs_review | 6 |
| Ready to Publish | status=ready_to_publish | 0 |
| (Published — spec's pipeline ends at Ready; keep the page's existing Published view for status=published + the publications table) | status=published | 2 |

Semantics: for POD, "material sourcing" ≈ the blank (supplier catalog
product) is chosen and priced but the artwork isn't print-ready yet;
"prototype testing" ≈ a print file exists and the design is in (or ready
for) the preflight/review gate. This is a derivation, not stored truth —
if the owner wants real stored stages, that is a schema migration and his
call, out of this build. Tab counts must be computed from the same
derivation server-side (no mock counts like the spec's).

Per hard rule 2 (every tab a real route): propose `?stage=` query-param
URLs on the existing route (`/admin/accounting/catalog/publishing?stage=concept`
etc.), server-filtered — real, shareable URLs without new route files.
(Alternative: sub-routes `/publishing/[stage]`. Query param recommended;
parent to confirm at the next gate.)

## 5. Action-by-action mapping

### New Product Design (header, add icon)
- **Reuse:** link-button to the existing wizard route
  `/admin/studio/new-design` (real route, owner's existing component,
  fold-in principle). It creates the design via `POST /api/admin/designs`;
  the draft then appears under Concept & CAD / Material Sourcing.
- Do NOT build an in-page create form — it would duplicate the wizard.
- New endpoint needed: none.

### Publish to Commerce Channels (inspector, rocket icon)
- **Reuse:** `POST /api/admin/designs/[id]/review` with
  `{action: "publish"}` — the one true publish path (preflight-gated,
  creates the storefront product + publications). "Commerce channels" in
  Unsaid = its own storefront + the design's collection; there is no
  Shopify/B2B syndication and the UI must not claim there is.
- Gate honestly: the button is enabled only when status=ready_to_publish.
  For earlier stages, the inspector shows the design's real next actions —
  **Submit for review** and **Approve** — wired to the same endpoint's
  `submit` / `approve` actions, plus **Unpublish** for published designs.
  Never chain submit+approve+publish into one click: that would bypass
  the owner's review/DPI gate.
- Surface the endpoint's 409/422 responses (incl. preflight failures)
  verbatim in the inspector. No fake success states.
- New endpoint needed: none.

### Publishing Inspector (row selection)
- **Reuse:** `GET /api/admin/designs/[id]/review` (design + preflight)
  for the readiness checklist — the checklist items are the real
  preflight checks, not the spec's invented ones (no "CAL TB 133 Pass",
  no UPC, no GL-binding check exists).
- Plus design facts from `GET /api/admin/designs/[id]`: supplier product,
  retail price, collection, print file + DPI (from design_files),
  publications. Lifecycle buttons per §5 above live here.
- New endpoint needed: none (two existing GETs).

### CAD Spec Vault (header, folder_zip icon)
- **Real counterpart:** print-spec files of record — `design_files`
  (11 rows: placement, dimensions, DPI, version, file_url) +
  `design_assets` (28 rows: print/mockup/artwork/svg-source in Storage,
  served via signed URLs, `src/lib/fabric/storage.ts`).
- **Honest gap:** there are no CAD files (no DXF/STEP/DWG anywhere).
  The truthful label is a spec/print-file vault; renaming the owner's
  button is a copy change — flag for the parent, do not silently rename
  or silently ship a "CAD" vault containing PNG print files. Recommend
  keeping the button and titling the view "CAD Spec Vault — print-spec
  files of record" with file kinds labeled truthfully (Print file, DPI,
  dimensions, version).
- Shape: a real route `/admin/accounting/catalog/publishing/vault`
  listing every design's design_files + design_assets with signed
  download links, filterable by design.
- New endpoint needed: one read-only GET (e.g.
  `GET /api/admin/accounting/catalog-publishing/vault`) joining
  design_files + design_assets + designs, minting signed URLs server-side.

### BOM Cost Rollup (header, calculate icon)
- **Honest gap:** no BOM exists — zero mentions of bill-of-materials in
  src or migrations, no materials table. A POD design's "materials" are
  the supplier blank + print, costed by the supplier.
- **What the button can truthfully do:** roll up the real cost stack per
  design from data that exists: `supplier_catalog_variants.price_snapshot`
  (the current API already averages it per publication),
  `supplier_product_costs` (2,121 rows; already used by the studio's
  product-stage + new-design wizard), the design's retail_price, and the
  computed margin — per design and totaled, at
  `/admin/accounting/catalog/publishing/costing` (real route), reusing
  the exact cost math the existing page already displays (no second
  margin formula). Label it as supplier cost rollup; do not render a
  fake materials tree.
- New endpoint needed: extend the existing catalog-publishing GET (or a
  sibling GET) to aggregate per-design (not per-publication) cost rows.

### Pipeline data feed (the project list itself)
- The current GET returns publications only. The spec's list is
  pre-publish projects = **designs**. Extend
  `GET /api/admin/accounting/catalog-publishing` to also return
  `projects[]`: one row per non-archived design with name, derived stage
  (§4), status, supplier name, retail, supplier cost + margin (same
  subquery as today), print-file presence + DPI, collection, updated_at,
  and the design id (for inspector + review actions). The existing
  publications table stays exactly as-is below/beside it.
- "DES-2xx" codes and "SKU PENDING": designs have UUIDs and no human
  code; SKUs exist only after publish (on variants). Do not fabricate
  DES-codes — show the design name and, once published, its variant SKU
  (already a column today). Flagged as a spec-vs-data gap.

## 6. Honest gaps & anomalies (for the parent — not blockers)

1. **No BOM, no CAD, no certifications, no UPC, no GL-binding checks.**
   The buttons map to print-file vault + supplier-cost rollup (§5);
   anything more would be mock data, which is banned.
2. **One channel only.** "Publish to Commerce Channels" = Unsaid's own
   storefront. No external channel syndication exists to wire to.
3. **Legacy status anomaly:** 1 design carries status `approved`, a value
   the current review state machine never emits (it also has no supplier,
   print file, or price, so it fails every publish precondition). The
   derivation in §4 doesn't bucket it; the page should show it with its
   real status label rather than silently reclassifying it. Normalizing
   the row is a data decision for the owner — NOT done in this build.
4. **Empty stages today:** 0 designs in needs_review, 0 in
   ready_to_publish — "Ready to Publish (0)" will be the truthful count
   until someone submits a design for review in the Studio.
5. **KPI strip:** the spec's spend/lead-time/readiness-% numbers are
   mock. Only counts derivable from real rows (designs in flight,
   ready count, % of designs with print files) may be shown, computed
   live — or omit the strip. Recommend computing the honest three.

## 7. Proposed build checkpoints (for the parent to release)

- CP2: pipeline feed (extend GET) + stage tabs as `?stage=` routes +
  project list rendering on the page (existing publications table
  untouched). Typecheck + commit.
- CP3: inspector (review GET checklist) + lifecycle buttons
  (submit/approve/publish/unpublish via the review POST), errors
  surfaced verbatim. Typecheck + commit.
- CP4: vault route + costing route (new read-only GETs + pages),
  New Product Design link to the studio wizard. Typecheck + commit.
- CP5: live verification as test admin (create-path proof via an
  existing draft's submit→approve→publish→unpublish cycle only with
  the parent's go — it mutates real data).

## 8. Files touched (planned, none yet)

- `src/app/(portals)/admin/accounting/catalog/publishing/page.tsx` (extend)
- `src/app/api/admin/accounting/catalog-publishing/route.ts` (extend GET)
- new: `src/app/(portals)/admin/accounting/catalog/publishing/vault/page.tsx`
- new: `src/app/(portals)/admin/accounting/catalog/publishing/costing/page.tsx`
- new: `src/app/api/admin/accounting/catalog-publishing/vault/route.ts`
- No schema changes. No component deletions or restyles. No new tables.

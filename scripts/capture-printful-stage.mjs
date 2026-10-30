/**
 * Capture a Printful product's REAL stage into our database
 * (owner order 2026-10-30: the studio mocks up on what suppliers
 * actually deliver — captured once into Supabase, never called live
 * from the editor).
 *
 * Two Printful API v2 reads per product:
 *
 *   GET /v2/catalog-products/{id}/mockup-styles
 *     → supplier_print_specs rows: per placement, print area in
 *       inches × the placement's DPI = print-file pixels + target DPI.
 *
 *   GET /v2/catalog-products/{id}/mockup-templates?limit=100&offset=N
 *     → supplier_mockup_templates rows: the template frame + print-
 *       area rect + template/background images, per variant group.
 *       The endpoint paginates (2,158 rows for product 71) and its
 *       placement filter is ignored, so we scan every page, keep
 *       placements front/back/default/sleeve_left/sleeve_right, and
 *       dedupe by (placement, image_url) — the row covering the most
 *       catalog_variant_ids wins.
 *
 * Writes (only with --write):
 *   - specs: upsert on (canonical_product_id, supplier_name, placement_tag)
 *   - templates: replace-set — delete the product+supplier's existing
 *     rows, insert the fresh deduped set.
 *
 * Usage:
 *   node scripts/capture-printful-stage.mjs --product 71 --slug bella-canvas-3001            # dry run (default)
 *   node scripts/capture-printful-stage.mjs --product 71 --slug bella-canvas-3001 --write    # write to Supabase
 *
 * Keys come from the repo .env (PRINTFUL_API_KEY / PRINTFUL_BASE_URL,
 * SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY) — the same source the app
 * and the other scripts use. Nothing secret is printed.
 */

import { readFileSync } from "node:fs";
import path from "node:path";

const KEEP_PLACEMENTS = new Set(["front", "back", "default", "sleeve_left", "sleeve_right"]);
const PAGE_LIMIT = 100;

// ── args ─────────────────────────────────────────────────────
const args = process.argv.slice(2);
function argValue(name) {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : null;
}
const productId = argValue("--product");
const slug = argValue("--slug");
const write = args.includes("--write");
if (!productId || !slug) {
  console.error("Usage: node scripts/capture-printful-stage.mjs --product <printfulCatalogId> --slug <canonical-slug> [--write]");
  process.exit(1);
}

// ── env ──────────────────────────────────────────────────────
const env = {};
try {
  const envText = readFileSync(path.join(process.cwd(), ".env"), "utf8");
  for (const l of envText.split("\n")) {
    const m = l.match(/^([A-Z_]+)=(.*)$/);
    if (m) env[m[1]] = m[2].trim();
  }
} catch { /* handled by the checks below */ }

const PF_KEY = env.PRINTFUL_API_KEY;
// .env's PRINTFUL_BASE_URL already ends in /v2 — strip any version
// suffix so the /v2/… paths below resolve against the API root.
const PF_BASE = (env.PRINTFUL_BASE_URL || "https://api.printful.com")
  .replace(/\/$/, "")
  .replace(/\/(v1|v2)$/, "");
if (!PF_KEY) throw new Error("PRINTFUL_API_KEY not found in .env");

const SB_URL = env.SUPABASE_URL;
const SB_KEY = env.SUPABASE_SERVICE_ROLE_KEY;
if (write && (!SB_URL || !SB_KEY)) {
  throw new Error("SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY required for --write");
}

// ── Printful reads ───────────────────────────────────────────
async function pfGet(pathname) {
  const r = await fetch(`${PF_BASE}${pathname}`, {
    headers: { Authorization: `Bearer ${PF_KEY}` },
  });
  if (!r.ok) throw new Error(`Printful ${pathname} → HTTP ${r.status}`);
  return r.json();
}

/** mockup-styles → supplier_print_specs row shapes. */
async function fetchSpecs() {
  const j = await pfGet(`/v2/catalog-products/${productId}/mockup-styles`);
  return (j.data ?? []).map((s) => {
    const dpi = s.dpi || 300;
    return {
      supplier_name: "printful",
      supplier_blueprint_id: String(productId),
      placement_tag: s.placement,
      print_width_px: Math.round((s.print_area_width || 0) * dpi),
      print_height_px: Math.round((s.print_area_height || 0) * dpi),
      target_dpi: dpi,
      offset_top_percent: 0,
      offset_left_percent: 0,
      raw_payload: s,
    };
  });
}

/** Paged mockup-templates scan → deduped supplier_mockup_templates row shapes. */
async function fetchTemplates() {
  const byKey = new Map(); // `${placement}|${image_url}` -> row
  let offset = 0;
  let total = Infinity;
  let scanned = 0;
  while (offset < total) {
    const j = await pfGet(
      `/v2/catalog-products/${productId}/mockup-templates?limit=${PAGE_LIMIT}&offset=${offset}`,
    );
    const rows = j.data ?? [];
    total = j.paging?.total ?? rows.length;
    scanned += rows.length;
    for (const t of rows) {
      if (!KEEP_PLACEMENTS.has(t.placement)) continue;
      const row = {
        supplier_name: "printful",
        supplier_blueprint_id: String(productId),
        placement_tag: t.placement,
        technique: t.technique ?? null,
        catalog_variant_ids: t.catalog_variant_ids ?? [],
        template_width: t.template_width,
        template_height: t.template_height,
        print_area_width: t.print_area_width,
        print_area_height: t.print_area_height,
        print_area_top: t.print_area_top,
        print_area_left: t.print_area_left,
        image_url: t.image_url ?? null,
        background_url: t.background_url ?? null,
        background_color: t.background_color ?? null,
        printfile_id: t.printfile_id ?? null,
        raw_payload: t,
      };
      const key = `${row.placement_tag}|${row.image_url}`;
      const prev = byKey.get(key);
      if (!prev || row.catalog_variant_ids.length > prev.catalog_variant_ids.length) {
        byKey.set(key, row);
      }
    }
    offset += PAGE_LIMIT;
    if (rows.length === 0) break;
  }
  return { templates: [...byKey.values()], scanned, total };
}

// ── Supabase writes (only with --write) ──────────────────────
const SB_HEADERS = {
  apikey: SB_KEY,
  Authorization: `Bearer ${SB_KEY}`,
  "Content-Type": "application/json",
};

async function resolveCanonicalId() {
  const r = await fetch(
    `${SB_URL}/rest/v1/canonical_products?select=id&sku_slug=eq.${encodeURIComponent(slug)}`,
    { headers: SB_HEADERS },
  );
  const rows = await r.json();
  if (!Array.isArray(rows) || rows.length === 0) {
    throw new Error(`canonical_products has no row for slug '${slug}' — seed it first.`);
  }
  return rows[0].id;
}

async function writeAll(canonicalId, specs, templates) {
  // Specs: upsert on the unique (canonical, supplier, placement) key.
  const specRows = specs.map((s) => ({ ...s, canonical_product_id: canonicalId }));
  const r1 = await fetch(
    `${SB_URL}/rest/v1/supplier_print_specs?on_conflict=canonical_product_id,supplier_name,placement_tag`,
    {
      method: "POST",
      headers: { ...SB_HEADERS, Prefer: "resolution=merge-duplicates,return=minimal" },
      body: JSON.stringify(specRows),
    },
  );
  if (!r1.ok) throw new Error(`specs upsert → HTTP ${r1.status}: ${await r1.text()}`);

  // Templates: replace-set for this canonical product + supplier.
  const del = await fetch(
    `${SB_URL}/rest/v1/supplier_mockup_templates?canonical_product_id=eq.${canonicalId}&supplier_name=eq.printful`,
    { method: "DELETE", headers: { ...SB_HEADERS, Prefer: "return=minimal" } },
  );
  if (!del.ok) throw new Error(`templates delete → HTTP ${del.status}: ${await del.text()}`);
  const tplRows = templates.map((t) => ({ ...t, canonical_product_id: canonicalId }));
  const r2 = await fetch(`${SB_URL}/rest/v1/supplier_mockup_templates`, {
    method: "POST",
    headers: { ...SB_HEADERS, Prefer: "return=minimal" },
    body: JSON.stringify(tplRows),
  });
  if (!r2.ok) throw new Error(`templates insert → HTTP ${r2.status}: ${await r2.text()}`);
}

// ── run ──────────────────────────────────────────────────────
const specs = await fetchSpecs();
const { templates, scanned, total } = await fetchTemplates();

console.log(`\nPrintful product ${productId} → canonical '${slug}'  (${write ? "WRITE" : "DRY RUN — no database writes"})`);
console.log(`\nSpecs (mockup-styles) — ${specs.length} rows would upsert into supplier_print_specs:`);
for (const s of specs) {
  console.log(`  ${s.placement_tag.padEnd(24)} ${s.print_width_px}×${s.print_height_px}px @ ${s.target_dpi} DPI`);
}
console.log(`\nTemplates (mockup-templates) — scanned ${scanned}/${total} rows, kept ${templates.length} after placement filter + dedupe:`);
for (const t of templates) {
  console.log(
    `  ${t.placement_tag.padEnd(14)} frame ${t.template_width}×${t.template_height}  area ${t.print_area_width}×${t.print_area_height} @ left ${t.print_area_left}, top ${t.print_area_top}  variants ${t.catalog_variant_ids.length}  img …${(t.image_url ?? "").slice(-36)}`,
  );
}

if (write) {
  const canonicalId = await resolveCanonicalId();
  await writeAll(canonicalId, specs, templates);
  console.log(`\nWritten: ${specs.length} spec rows upserted, ${templates.length} template rows replaced for canonical ${canonicalId}.`);
} else {
  console.log("\nDry run only. Re-run with --write to store these rows.");
}

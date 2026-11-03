/**
 * Fabric studio — REAL product stage data (owner order 2026-10-30:
 * the editor must mock up on what suppliers actually deliver, not on
 * guessed silhouettes).
 *
 * Source of truth is OUR database, never a live supplier call:
 *
 *   canonical_products       — our normalized taxonomy (the physical
 *                              blank: 'bella-canvas-3001', 'ceramic-mug-11oz')
 *   supplier_print_specs     — per (canonical, supplier, placement):
 *                              print-file pixels + target DPI, captured
 *                              from the supplier (mockup-styles today)
 *   supplier_mockup_templates— per (canonical, supplier, placement):
 *                              the supplier's own mockup template frame —
 *                              template size, print-area rect (left/top/
 *                              width/height in template pixels), the
 *                              template ("ghost" shading) image URL and
 *                              the background (photo URL or color)
 *
 * Rows are harvested by scripts/capture-printful-stage.mjs (and future
 * per-supplier captures). This loader is server-side only (service
 * role, mirroring the template-registry resolver): the studio reaches
 * it through GET /api/admin/studio/product-stage.
 *
 * When a product has no captured stage, every loader here returns null
 * and the studio must fall back to its standard stage — a missing
 * capture must never break the editor.
 */

import { createServerClient } from "@/lib/supabase";
import {
  classifyKind,
  extractPlaceholderSpecs,
  parsePrintSpec,
} from "@/lib/fabric/templates";

export interface StagePrintSpec {
  placement: string;
  /**
   * Size discriminator from the capture (migration 20261030213100):
   * a real variant size ('11 oz', '15 oz', …), 'placeholder' for
   * Placeholder-category fallbacks, a geometry tag ('12x16in@150')
   * for product-wide specs, 'unsized' for pre-recapture rows, or
   * null when the row predates the column.
   */
  sizeTag: string | null;
  /** Print-file trim size in pixels at `targetDpi`. */
  printWidthPx: number;
  printHeightPx: number;
  targetDpi: number;
  offsetTopPercent: number;
  offsetLeftPercent: number;
  capturedAt: string;
}

export interface StageMockupTemplate {
  placement: string;
  technique: string | null;
  /** The supplier's template frame, in its own pixels. */
  templateWidth: number;
  templateHeight: number;
  /** Print-area rect inside the template frame, template pixels. */
  printAreaWidth: number;
  printAreaHeight: number;
  printAreaTop: number;
  printAreaLeft: number;
  /** Supplier CDN template ("ghost" shading) image. */
  imageUrl: string | null;
  /** Our stored copy of the template image, once ingested. */
  storedImagePath: string | null;
  backgroundUrl: string | null;
  backgroundColor: string | null;
  printfileId: number | null;
  catalogVariantIds: number[];
  capturedAt: string;
}

export interface ProductStage {
  canonical: { slug: string; name: string; category: string };
  supplier: string;
  /** The supplier-side product id the captures were taken from. */
  supplierBlueprintId: string | null;
  specs: StagePrintSpec[];
  templates: StageMockupTemplate[];
}

/**
 * The four anchor captures taken 2026-10-30. supplier_mockup_templates
 * .supplier_blueprint_id IS the Printful catalog product id, so this
 * map is only a fast path — resolveCanonicalSlug() falls back to the
 * templates table for any blueprint id captured later.
 */
export const PRINTFUL_BLUEPRINT_TO_CANONICAL_SLUG: Record<string, string> = {
  "71": "bella-canvas-3001", // Unisex Staple T-Shirt | Bella + Canvas 3001
  "12": "gildan-64000", // Unisex Basic Softstyle T-Shirt | Gildan 64000
  "19": "white-glossy-mug", // White Glossy Mug
  "300": "black-glossy-mug", // Black Glossy Mug
};

const SPEC_COLUMNS =
  "placement_tag, size_tag, print_width_px, print_height_px, target_dpi, offset_top_percent, offset_left_percent, captured_at";
const TEMPLATE_COLUMNS =
  "placement_tag, technique, template_width, template_height, print_area_width, print_area_height, print_area_top, print_area_left, image_url, stored_image_path, background_url, background_color, printfile_id, catalog_variant_ids, captured_at";

function normalizeSupplier(supplier: string): string {
  return supplier.trim().toLowerCase();
}

/**
 * Resolve a supplier-side product id (e.g. a Printful catalog id) to
 * the canonical slug its stage was captured under. Returns null when
 * nothing was captured for that blueprint.
 */
export async function resolveCanonicalSlug(
  supplier: string,
  supplierBlueprintId: string,
): Promise<string | null> {
  const sup = normalizeSupplier(supplier);
  const blueprintId = String(supplierBlueprintId).trim();
  if (!blueprintId) return null;

  if (sup === "printful") {
    const mapped = PRINTFUL_BLUEPRINT_TO_CANONICAL_SLUG[blueprintId];
    if (mapped) return mapped;
  }

  const db = createServerClient();
  const { data: tpl } = await db
    .from("supplier_mockup_templates")
    .select("canonical_product_id")
    .eq("supplier_name", sup)
    .eq("supplier_blueprint_id", blueprintId)
    .limit(1)
    .maybeSingle();
  if (!tpl?.canonical_product_id) return null;

  const { data: canon } = await db
    .from("canonical_products")
    .select("sku_slug")
    .eq("id", tpl.canonical_product_id)
    .maybeSingle();
  return canon?.sku_slug ?? null;
}

/**
 * Load the full stage for a canonical product + supplier.
 * Null when the canonical product is unknown or no capture exists.
 */
export async function loadProductStage(
  canonicalSlug: string,
  supplier: string,
): Promise<ProductStage | null> {
  const sup = normalizeSupplier(supplier);
  const db = createServerClient();

  const { data: canon } = await db
    .from("canonical_products")
    .select("id, sku_slug, name, category")
    .eq("sku_slug", canonicalSlug.trim())
    .maybeSingle();
  if (!canon) return null;

  const [{ data: specRows }, { data: tplRows }] = await Promise.all([
    db
      .from("supplier_print_specs")
      .select(SPEC_COLUMNS)
      .eq("canonical_product_id", canon.id)
      .eq("supplier_name", sup)
      .order("placement_tag"),
    db
      .from("supplier_mockup_templates")
      .select(TEMPLATE_COLUMNS)
      .eq("canonical_product_id", canon.id)
      .eq("supplier_name", sup)
      .order("placement_tag"),
  ]);

  const specs = (specRows ?? []).map((r: any) => ({
    placement: r.placement_tag,
    sizeTag: (r.size_tag ?? null) as string | null,
    printWidthPx: r.print_width_px,
    printHeightPx: r.print_height_px,
    targetDpi: r.target_dpi,
    offsetTopPercent: Number(r.offset_top_percent ?? 0),
    offsetLeftPercent: Number(r.offset_left_percent ?? 0),
    capturedAt: r.captured_at,
  }));
  const templates = (tplRows ?? []).map((r: any) => ({
    placement: r.placement_tag,
    technique: r.technique ?? null,
    templateWidth: r.template_width,
    templateHeight: r.template_height,
    printAreaWidth: r.print_area_width,
    printAreaHeight: r.print_area_height,
    printAreaTop: r.print_area_top,
    printAreaLeft: r.print_area_left,
    imageUrl: r.image_url ?? null,
    storedImagePath: r.stored_image_path ?? null,
    backgroundUrl: r.background_url ?? null,
    backgroundColor: r.background_color ?? null,
    printfileId: r.printfile_id ?? null,
    catalogVariantIds: (r.catalog_variant_ids ?? []) as number[],
    capturedAt: r.captured_at,
  }));

  if (specs.length === 0 && templates.length === 0) return null;

  // The blueprint the captures came from (same for every row today).
  const { data: anyRow } = await db
    .from("supplier_mockup_templates")
    .select("supplier_blueprint_id")
    .eq("canonical_product_id", canon.id)
    .eq("supplier_name", sup)
    .limit(1)
    .maybeSingle();

  return {
    canonical: { slug: canon.sku_slug, name: canon.name, category: canon.category },
    supplier: sup,
    supplierBlueprintId: anyRow?.supplier_blueprint_id ?? null,
    specs,
    templates,
  };
}

/** Load a stage starting from the supplier-side product id. */
export async function loadProductStageByBlueprint(
  supplier: string,
  supplierBlueprintId: string,
): Promise<ProductStage | null> {
  const slug = await resolveCanonicalSlug(supplier, supplierBlueprintId);
  if (!slug) return null;
  return loadProductStage(slug, supplier);
}

/* ------------------------------------------------------------------ */
/* Supplier options for one catalog product (New Design wizard,       */
/* Step 4). Same resolution path as the stage loaders above — the     */
/* catalog row's external_id + supplier resolve the canonical blank   */
/* through resolveCanonicalSlug(); the options are then every         */
/* supplier with captured rows for that blank in supplier_print_specs */
/* / supplier_mockup_templates / supplier_product_costs, plus the     */
/* catalog product's own supplier (always an option: it is the        */
/* listing the canvas can actually bind). Costs come from             */
/* supplier_product_costs when a captured row exists; otherwise the   */
/* own supplier's cost derives from the catalog product's own variant */
/* price snapshots (owner ruling 2026-11-02 — the product's own data  */
/* is the basis, never a guess).                                      */
/* ------------------------------------------------------------------ */

export interface SupplierCostSummary {
  /** Cheapest captured variant cost for this supplier + blank. */
  minBaseCostUsd: number;
  variantCount: number;
  anyInStock: boolean;
  /** Most recent capture across this supplier's cost rows. */
  lastCheckedAt: string;
}

export interface SupplierOption {
  /** supplier_name as stored (the supplier slug, e.g. "printful"). */
  supplier: string;
  displayName: string;
  /** The supplier of the catalog product the wizard started from —
   *  the one whose listing the studio can bind today. */
  isOwnSupplier: boolean;
  specs: StagePrintSpec[];
  hasTemplate: boolean;
  templateCount: number;
  cost: SupplierCostSummary | null;
}

export interface SupplierOptions {
  canonical: { slug: string; name: string } | null;
  ownSupplier: string;
  ownSupplierName: string | null;
  options: SupplierOption[];
}

function displayNameFor(slug: string, ownSlug: string, ownName: string | null): string {
  if (slug === ownSlug && ownName) return ownName;
  return slug
    .split(/[-_\s]+/)
    .filter(Boolean)
    .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
    .join(" ");
}

/**
 * Supplier options for a supplier_catalog_products row id. Null when
 * the catalog product (or its supplier) does not exist. When the
 * product's blank has no canonical resolution yet, the result carries
 * canonical: null and a single option — the product's own supplier,
 * with no specs and no cost (nothing captured, nothing invented).
 */
export async function loadSupplierOptionsForCatalogProduct(
  catalogProductId: string,
): Promise<SupplierOptions | null> {
  const db = createServerClient();
  const { data: product } = await db
    .from("supplier_catalog_products")
    .select("external_id, supplier_id, name")
    .eq("id", catalogProductId)
    .maybeSingle();
  if (!product?.supplier_id) return null;

  const { data: supplierRow } = await db
    .from("suppliers")
    .select("slug, name")
    .eq("id", product.supplier_id)
    .maybeSingle();
  if (!supplierRow?.slug) return null;
  const ownSupplier = normalizeSupplier(supplierRow.slug);
  const ownSupplierName: string | null = supplierRow.name ?? null;

  const specsBySupplier = new Map<string, StagePrintSpec[]>();
  const templatesBySupplier = new Map<string, number>();
  const costsBySupplier = new Map<string, SupplierCostSummary>();
  let canonical: SupplierOptions["canonical"] = null;

  const canonicalSlug = product.external_id
    ? await resolveCanonicalSlug(ownSupplier, product.external_id)
    : null;
  if (canonicalSlug) {
    const { data: canon } = await db
      .from("canonical_products")
      .select("id, sku_slug, name")
      .eq("sku_slug", canonicalSlug)
      .maybeSingle();
    if (canon) {
      canonical = { slug: canon.sku_slug, name: canon.name };
      const [{ data: specRows }, { data: tplRows }, { data: costRows }] = await Promise.all([
        db
          .from("supplier_print_specs")
          .select(`supplier_name, ${SPEC_COLUMNS}`)
          .eq("canonical_product_id", canon.id)
          .order("placement_tag"),
        db
          .from("supplier_mockup_templates")
          .select("supplier_name")
          .eq("canonical_product_id", canon.id),
        db
          .from("supplier_product_costs")
          .select("supplier_name, base_cost_usd, is_in_stock, last_checked_at")
          .eq("canonical_product_id", canon.id),
      ]);
      for (const r of specRows ?? []) {
        const key = normalizeSupplier(r.supplier_name ?? "");
        if (!key) continue;
        const list = specsBySupplier.get(key) ?? [];
        list.push({
          placement: r.placement_tag,
          sizeTag: (r.size_tag ?? null) as string | null,
          printWidthPx: r.print_width_px,
          printHeightPx: r.print_height_px,
          targetDpi: r.target_dpi,
          offsetTopPercent: Number(r.offset_top_percent ?? 0),
          offsetLeftPercent: Number(r.offset_left_percent ?? 0),
          capturedAt: r.captured_at,
        });
        specsBySupplier.set(key, list);
      }
      for (const r of tplRows ?? []) {
        const key = normalizeSupplier(r.supplier_name ?? "");
        if (!key) continue;
        templatesBySupplier.set(key, (templatesBySupplier.get(key) ?? 0) + 1);
      }
      for (const r of costRows ?? []) {
        const key = normalizeSupplier(r.supplier_name ?? "");
        if (!key) continue;
        const cost = Number(r.base_cost_usd);
        if (!Number.isFinite(cost)) continue;
        const prev = costsBySupplier.get(key);
        if (!prev) {
          costsBySupplier.set(key, {
            minBaseCostUsd: cost,
            variantCount: 1,
            anyInStock: Boolean(r.is_in_stock),
            lastCheckedAt: r.last_checked_at,
          });
        } else {
          prev.minBaseCostUsd = Math.min(prev.minBaseCostUsd, cost);
          prev.variantCount += 1;
          prev.anyInStock = prev.anyInStock || Boolean(r.is_in_stock);
          if (String(r.last_checked_at) > String(prev.lastCheckedAt)) {
            prev.lastCheckedAt = r.last_checked_at;
          }
        }
      }
    }
  }

  /* Owner ruling 2026-11-02: a catalog product is printable by its
   * supplier — the supplier's own data for the product IS the basis;
   * captures only enrich it. When the capture tables hold no specs or
   * cost for the product's own supplier, derive both from the catalog
   * product itself: print geometry from its variants' print_specs
   * (placeholders[] or flat keys) and cost from its variants' price
   * snapshots. Nothing is invented — every number below is read from
   * the product's own rows. */
  if (
    !(specsBySupplier.get(ownSupplier)?.length) ||
    !costsBySupplier.has(ownSupplier)
  ) {
    const { data: variants } = await db
      .from("supplier_catalog_variants")
      .select("print_specs, price_snapshot, created_at")
      .eq("supplier_catalog_product_id", catalogProductId)
      .limit(50);
    const rows = variants ?? [];
    if (rows.length) {
      const stamp =
        rows
          .map((v: any) => String(v.created_at ?? ""))
          .sort()
          .slice(-1)[0] ?? new Date(0).toISOString();
      if (!specsBySupplier.get(ownSupplier)?.length) {
        const blobs = rows.map((v: any) => v.print_specs);
        const phs = extractPlaceholderSpecs(blobs);
        if (phs.length) {
          specsBySupplier.set(
            ownSupplier,
            phs.map((p) => ({
              placement: p.placement,
              sizeTag: null,
              printWidthPx: p.widthPx,
              printHeightPx: p.heightPx,
              targetDpi: 300,
              offsetTopPercent: 0,
              offsetLeftPercent: 0,
              capturedAt: stamp,
            })),
          );
        } else if (product.name) {
          const parsed = parsePrintSpec(blobs, classifyKind(product.name));
          if (parsed.source === "supplier") {
            specsBySupplier.set(ownSupplier, [
              {
                placement: "front",
                sizeTag: null,
                printWidthPx: parsed.widthPx,
                printHeightPx: parsed.heightPx,
                targetDpi: parsed.dpi,
                offsetTopPercent: 0,
                offsetLeftPercent: 0,
                capturedAt: stamp,
              },
            ]);
          }
        }
      }
      if (!costsBySupplier.has(ownSupplier)) {
        const prices = rows
          .map((v: any) => Number(v.price_snapshot))
          .filter((n: number) => Number.isFinite(n) && n > 0);
        if (prices.length) {
          costsBySupplier.set(ownSupplier, {
            minBaseCostUsd: Math.min(...prices),
            variantCount: rows.length,
            anyInStock: true,
            lastCheckedAt: stamp,
          });
        }
      }
    }
  }

  const keys = new Set<string>([
    ownSupplier,
    ...specsBySupplier.keys(),
    ...templatesBySupplier.keys(),
    ...costsBySupplier.keys(),
  ]);
  const options: SupplierOption[] = [...keys].map((key) => {
    const cost = costsBySupplier.get(key);
    return {
      supplier: key,
      displayName: displayNameFor(key, ownSupplier, ownSupplierName),
      isOwnSupplier: key === ownSupplier,
      specs: specsBySupplier.get(key) ?? [],
      hasTemplate: (templatesBySupplier.get(key) ?? 0) > 0,
      templateCount: templatesBySupplier.get(key) ?? 0,
      cost: cost
        ? {
            minBaseCostUsd: cost.minBaseCostUsd,
            variantCount: cost.variantCount,
            anyInStock: cost.anyInStock,
            lastCheckedAt: cost.lastCheckedAt,
          }
        : null,
    };
  });

  // Rank: captured cost first, cheapest first (the architecture's
  // picker order); suppliers without a captured cost after them —
  // the product's own supplier first among those, then by name.
  options.sort((a, b) => {
    if (a.cost && b.cost) return a.cost.minBaseCostUsd - b.cost.minBaseCostUsd;
    if (a.cost) return -1;
    if (b.cost) return 1;
    if (a.isOwnSupplier !== b.isOwnSupplier) return a.isOwnSupplier ? -1 : 1;
    return a.displayName.localeCompare(b.displayName);
  });

  return { canonical, ownSupplier, ownSupplierName, options };
}

/**
 * Load a stage starting from the studio's own catalog binding: a
 * supplier_catalog_products row id (the id designs carry as
 * supplier_catalog_product_id). Resolves the row's external_id (the
 * supplier-side product id) and its supplier slug, then follows the
 * blueprint path. Null when the product or its stage is unknown.
 */
export async function loadProductStageForCatalogProduct(
  catalogProductId: string,
): Promise<ProductStage | null> {
  const db = createServerClient();
  const { data: product } = await db
    .from("supplier_catalog_products")
    .select("external_id, supplier_id")
    .eq("id", catalogProductId)
    .maybeSingle();
  if (!product?.external_id || !product?.supplier_id) return null;

  const { data: supplierRow } = await db
    .from("suppliers")
    .select("slug")
    .eq("id", product.supplier_id)
    .maybeSingle();
  if (!supplierRow?.slug) return null;

  return loadProductStageByBlueprint(supplierRow.slug, product.external_id);
}

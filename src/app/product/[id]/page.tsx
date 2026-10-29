/**
 * /product/[id] — premium, Amazon-quality product detail page.
 *
 * Server component. Responsibilities:
 *   - Fetch the `supplier_catalog_products` row by id (404 if missing).
 *   - Fetch its variants via `fetchVariantsForProduct`.
 *   - Compute the price range (min + max positive `price_snapshot`) so the
 *     buy box can show "$A.XX – $B.XX" when variants vary in price, or
 *     "From $X.XX" when they don't.
 *   - Extract real materials / fabric / care info from the variants'
 *     `print_specs` JSON blobs. We aggregate across every variant (first
 *     non-empty value wins per key) rather than trusting a single variant,
 *     so a product whose first variant is missing specs still surfaces
 *     whatever a later variant carries.
 *   - Derive a real, specific description from brand + category + the
 *     distinct sizes/colors + the extracted material — there is no
 *     `description` column on `supplier_catalog_products`.
 *   - Derive a features bullet list from the option/material counts.
 *   - Resolve the category name (one extra lightweight query) so the
 *     description reads naturally.
 *
 * `generateStaticParams` pre-renders the first 48 supplier products so the
 * Turbopack build stays fast.
 */

import { notFound } from "next/navigation";
import {
  createServerClient,
  fetchVariantsForProduct,
  type SupplierProduct,
  type SupplierVariant,
} from "@/lib/supabase";
import { getCachedRecommendations } from "@/lib/catalog-cache";
import { ProductDetail } from "./product-detail";
import { parseProductId, productSlug } from "@/lib/product-slug";

// ── Types passed down to the client ─────────────────────────

/** A single materials/ spec row, e.g. { label: "Fabric weight", value: "180 g/m²" }. */
export type SpecEntry = { label: string; value: string };

/** Structured materials info extracted from variant `print_specs`. */
export type MaterialsInfo = {
  /** Ordered list of { label, value } pairs, preferred keys first. */
  entries: SpecEntry[];
  /** The best material/fabric string we found — used in the description. */
  material: string | null;
  /** The best print-method string we found — used in the features list. */
  printMethod: string | null;
  /** True if at least one spec field was extracted. */
  hasAny: boolean;
};

// ── Static params ───────────────────────────────────────────
// Pre-render the first 48 supplier products. Keeps the build fast while
// still giving the common catalog a static HTML response.
export async function generateStaticParams() {
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("supplier_catalog_products")
    .select("id, name")
    .order("created_at", { ascending: false })
    .limit(48);

  if (error || !data) return [];
  return data.map((row) => ({ id: productSlug(String(row.name), String(row.id)) }));
}

// ── SEO metadata ───────────────────────────────────────────
// Each product page gets a unique, indexable title + description.
export async function generateMetadata({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id: slug } = await params;
  const id = parseProductId(slug);
  const supabase = createServerClient();
  const { data } = await supabase
    .from("supplier_catalog_products")
    .select("name, brand_name")
    .eq("id", id)
    .single();
  if (!data) return { title: "Product — UnSaid" };
  return {
    title: `${data.name} — UnSaid`,
    description: `${data.brand_name ?? "UnSaid"} · ${data.name}`,
  };
}

// ── Materials extraction ────────────────────────────────────

/** Display order for the well-known spec keys. Anything else appends after. */
const PREFERRED_KEYS = [
  "Material",
  "Fabric",
  "Fabric weight",
  "Print method",
  "Print area",
  "Care instructions",
];

/**
 * Map raw `print_specs` keys (in any casing / separator style) to a stable
 * display label. Keys are matched after lowercasing + collapsing separators
 * to underscores, so "Fabric Weight", "fabric_weight", "fabricWeight", and
 * "fabric-weight" all resolve to "Fabric weight".
 */
const KEY_ALIASES: Record<string, string> = {
  material: "Material",
  materials: "Material",
  fabric: "Fabric",
  fabric_material: "Material",
  composition: "Material",
  blend: "Material",
  fabric_weight: "Fabric weight",
  fabricweight: "Fabric weight",
  weight: "Fabric weight",
  gsm: "Fabric weight",
  fabric_gsm: "Fabric weight",
  material_weight: "Fabric weight",
  print_method: "Print method",
  printmethod: "Print method",
  printing: "Print method",
  print_technique: "Print method",
  printtechnique: "Print method",
  print_type: "Print method",
  print_area: "Print area",
  printarea: "Print area",
  printable_area: "Print area",
  care: "Care instructions",
  care_instructions: "Care instructions",
  careinstructions: "Care instructions",
  wash: "Care instructions",
  washing: "Care instructions",
  washing_instructions: "Care instructions",
  laundry: "Care instructions",
  finish: "Finish",
  finishing: "Finish",
  origin: "Origin",
  country_of_origin: "Origin",
  made_in: "Origin",
  sizing: "Sizing",
  size_chart: "Sizing",
  fit: "Fit",
  cut: "Fit",
  dimensions: "Dimensions",
  specs: "Specifications",
  notes: "Notes",
};

/** Normalize a raw key for alias lookup: lowercase, separators → "_". */
function normalizeKey(key: string): string {
  return key
    .trim()
    .toLowerCase()
    .replace(/[\s-]+/g, "_")
    .replace(/([a-z0-9])([A-Z])/g, "$1_$2")
    .toLowerCase();
}

/** Title-case a raw key for display when no alias matches. */
function prettifyKey(key: string): string {
  const cleaned = key
    .replace(/[_-]+/g, " ")
    .replace(/([a-z0-9])([A-Z])/g, "$1 $2")
    .trim();
  return cleaned
    .split(" ")
    .filter(Boolean)
    .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
    .join(" ");
}

/** Stringify any spec value (string / number / bool / array / object). */
function stringifySpecValue(v: unknown): string {
  if (v === null || v === undefined) return "";
  if (typeof v === "string") return v.trim();
  if (typeof v === "number") return Number.isFinite(v) ? String(v) : "";
  if (typeof v === "boolean") return v ? "Yes" : "No";
  if (Array.isArray(v)) {
    return v
      .map(stringifySpecValue)
      .filter(Boolean)
      .join(", ");
  }
  if (typeof v === "object") {
    // Nested object → "key: value; key: value"
    return Object.entries(v as Record<string, unknown>)
      .map(([k, val]) => {
        const s = stringifySpecValue(val);
        return s ? `${prettifyKey(k)}: ${s}` : "";
      })
      .filter(Boolean)
      .join("; ");
  }
  return "";
}

/**
 * Walk every variant's `print_specs`, aggregate the first non-empty value
 * per display label, and return an ordered list. Identical values across
 * variants are not duplicated; genuinely different values are joined.
 */
function extractMaterials(variants: SupplierVariant[]): MaterialsInfo {
  const seen = new Map<string, string>();
  const insertionOrder: string[] = [];

  for (const v of variants) {
    const specs = v.print_specs;
    if (!specs || typeof specs !== "object") continue;
    for (const [rawKey, rawVal] of Object.entries(specs)) {
      const norm = normalizeKey(rawKey);
      // ONLY include keys that map to a known customer-facing label via
      // KEY_ALIASES. Skip unknown/internal keys (hex codes, supplier variant
      // IDs, placement codes, etc.) so the materials section never dumps raw
      // backend data.
      const label = KEY_ALIASES[norm];
      if (!label) continue;
      const value = stringifySpecValue(rawVal);
      if (!value) continue;
      // Skip values that look like raw hex colors or pure numeric IDs.
      if (/^#[0-9a-f]{3,8}$/i.test(value)) continue;
      if (/^\d{5,}$/.test(value)) continue;
      const existing = seen.get(label);
      if (existing === undefined) {
        seen.set(label, value);
        insertionOrder.push(label);
      } else if (
        !existing.toLowerCase().includes(value.toLowerCase()) &&
        !value.toLowerCase().includes(existing.toLowerCase())
      ) {
        // Two genuinely different values for the same label — keep both.
        seen.set(label, `${existing}, ${value}`);
      }
    }
  }

  // Preferred keys first (in their defined order), then the rest in
  // insertion order.
  const entries: SpecEntry[] = [];
  for (const label of PREFERRED_KEYS) {
    const value = seen.get(label);
    if (value) entries.push({ label, value });
  }
  for (const label of insertionOrder) {
    if (PREFERRED_KEYS.includes(label)) continue;
    const value = seen.get(label);
    if (value) entries.push({ label, value });
  }

  const material = seen.get("Material") ?? seen.get("Fabric") ?? null;
  const printMethod = seen.get("Print method") ?? null;

  return { entries, material, printMethod, hasAny: entries.length > 0 };
}

// ── Description + features derivation ───────────────────────

/** Join a list into "a, b and c". */
function listify(items: string[]): string {
  if (items.length === 0) return "";
  if (items.length === 1) return items[0];
  if (items.length === 2) return `${items[0]} and ${items[1]}`;
  return `${items.slice(0, -1).join(", ")} and ${items[items.length - 1]}`;
}

function buildDescription(
  product: SupplierProduct,
  brand: string,
  categoryName: string | null,
  sizes: string[],
  colors: string[],
  material: string | null,
): string {
  const parts: string[] = [];

  // Lead with the brand + name, anchored by the category if we have it.
  const catClause = categoryName ? ` — part of our ${categoryName} edit` : "";
  parts.push(`The ${product.name} by ${brand}${catClause}.`);

  if (sizes.length > 0) {
    const upTo = sizes.length > 5 ? sizes.slice(0, 5).join(", ") + " and more" : listify(sizes);
    parts.push(`Available in ${sizes.length} ${sizes.length === 1 ? "size" : "sizes"}: ${upTo}.`);
  } else if (variantsPlaceholderCount(product) > 1) {
    parts.push("Available in multiple variants.");
  }

  if (colors.length > 1) {
    parts.push(
      `Offered in ${colors.length} colorways, from ${colors[0]} to ${colors[colors.length - 1]}.`,
    );
  } else if (colors.length === 1) {
    parts.push(`Offered in ${colors[0]}.`);
  }

  if (material) {
    parts.push(`Crafted from ${material}.`);
  }

  parts.push(
    "Cut and printed to order for a true-to-you fit, with a finish that holds its colour and shape wash after wash.",
  );

  return parts.join(" ");
}

function buildFeatures(
  variants: SupplierVariant[],
  sizes: string[],
  colors: string[],
  materials: MaterialsInfo,
): string[] {
  const out: string[] = [];

  if (sizes.length > 0) {
    out.push(`Available in ${sizes.length} ${sizes.length === 1 ? "size" : "sizes"}`);
  }
  if (colors.length > 0) {
    out.push(`${colors.length} ${colors.length === 1 ? "color" : "color"} option${colors.length === 1 ? "" : "s"}`);
  }
  if (variants.length > 0) {
    out.push(`${variants.length} ${variants.length === 1 ? "variant" : "variants"} in the line`);
  }
  if (materials.material) {
    out.push(`Crafted from ${materials.material}`);
  }
  if (materials.printMethod) {
    out.push(`Printed using ${materials.printMethod}`);
  }
  out.push("Made to order");
  out.push("Complimentary shipping on orders $75+");

  return out;
}

/** Variant count fallback when there are no size/color values but the
 *  product row advertises a count. */
function variantsPlaceholderCount(product: SupplierProduct): number {
  return product.variant_count ?? 0;
}

// ── Page ────────────────────────────────────────────────────

export default async function ProductPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id: slug } = await params;
  const id = parseProductId(slug);

  const supabase = createServerClient();
  const { data: product, error } = await supabase
    .from("supplier_catalog_products")
    .select("*")
    .eq("id", id)
    .single();

  if (error || !product) {
    notFound();
  }

  const typedProduct = product as SupplierProduct;
  const variants = await fetchVariantsForProduct(id);

  // Price range from positive variant prices.
  const prices = variants
    .map((v) => v.price_snapshot)
    .filter((p): p is number => p !== null && p > 0);
  const minPrice = prices.length ? Math.min(...prices) : null;
  const maxPrice = prices.length ? Math.max(...prices) : null;
  const priceRange =
    minPrice !== null && maxPrice !== null && maxPrice > minPrice
      ? { min: minPrice, max: maxPrice }
      : null;

  // Distinct sizes / colors (in variant order — variants are already
  // ordered by ascending price, so the first occurrence of each size/color
  // is the cheapest one).
  const sizes: string[] = [];
  const colors: string[] = [];
  const seenSize = new Set<string>();
  const seenColor = new Set<string>();
  for (const v of variants) {
    if (v.size && v.size.trim() && !seenSize.has(v.size)) {
      seenSize.add(v.size);
      sizes.push(v.size);
    }
    if (v.color && v.color.trim() && !seenColor.has(v.color)) {
      seenColor.add(v.color);
      colors.push(v.color);
    }
  }

  // Materials — aggregate across all variants' print_specs.
  const materials = extractMaterials(variants);

  // Category name (one extra query) so the description reads naturally.
  let categoryName: string | null = null;
  if (typedProduct.category_id) {
    const { data: cat } = await supabase
      .from("categories")
      .select("name")
      .eq("id", typedProduct.category_id)
      .single();
    categoryName = cat?.name ?? null;
  }

  const brand = typedProduct.brand_name ?? "UnSaid";
  const description = buildDescription(
    typedProduct,
    brand,
    categoryName,
    sizes,
    colors,
    materials.material,
  );
  const features = buildFeatures(variants, sizes, colors, materials);

  // Recommendations — server-fetched (unstable_cache, 5-min revalidate),
  // passed as props. The client seeds useState from these: no useEffect,
  // no fetch, no "Loading…" state on first paint.
  const recommendations = await getCachedRecommendations(
    id,
    typedProduct.category_id,
  );

  return (
    <ProductDetail
      product={typedProduct}
      variants={variants}
      minPrice={minPrice}
      priceRange={priceRange}
      description={description}
      materials={materials}
      features={features}
      categoryName={categoryName}
      recommendations={recommendations}
    />
  );
}

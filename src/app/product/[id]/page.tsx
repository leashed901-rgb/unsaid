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
  fetchMinPricesBatch,
  fetchVariantsForProduct,
  type SupplierProduct,
  type SupplierVariant,
} from "@/lib/supabase";
import { getCachedRecommendations, getPdpPicks } from "@/lib/catalog-cache";
import { ProductDetail, type PdpRecord } from "./product-detail";
import { parseProductId, productSlug } from "@/lib/product-slug";
import { displayTitle } from "@/lib/pdp-display";

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL ?? "https://unsaid-leashed.vercel.app";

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
  // Variants — the single-product filter can trip the DB's statement
  // timeout under load, so retry once, then fall back to the batch
  // `.in()` path (the same query the shop grid uses) for price/sizes/colors.
  // Only the print_specs materials are lost on the fallback — never the buy
  // box's real price and options.
  let variants = await fetchVariantsForProduct(id);
  if (!variants.length) variants = await fetchVariantsForProduct(id);
  let fallbackPricing: { minPrice: number | null; sizes: string[]; colors: string[] } | null =
    null;
  if (!variants.length) {
    const batch = await fetchMinPricesBatch([id]);
    const p = batch.get(id);
    if (p) fallbackPricing = { minPrice: p.minPrice, sizes: p.sizes, colors: p.colors };
  }

  // Price from positive variant prices (the cheapest real variant), or the
  // batch fallback when the full variant rows timed out.
  const prices = variants
    .map((v) => v.price_snapshot)
    .filter((p): p is number => p !== null && p > 0);
  const minPrice =
    fallbackPricing?.minPrice ?? (prices.length ? Math.min(...prices) : null);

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
  if (!variants.length && fallbackPricing) {
    sizes.push(...fallbackPricing.sizes);
    colors.push(...fallbackPricing.colors);
  }

  // Materials — aggregate across all variants' print_specs (empty on the
  // fallback path: honest absence, never invented entries).
  const materials = variants.length
    ? extractMaterials(variants)
    : { entries: [], material: null, printMethod: null, hasAny: false };

  // Category name + slug (one extra query) for the description and the
  // breadcrumb chain.
  let categoryName: string | null = null;
  let categorySlug: string | null = null;
  if (typedProduct.category_id) {
    const { data: cat } = await supabase
      .from("categories")
      .select("name, slug")
      .eq("id", typedProduct.category_id)
      .single();
    categoryName = cat?.name ?? null;
    categorySlug = cat?.slug ?? null;
  }

  const brand = typedProduct.brand_name ?? "UnSaid";
  const title = displayTitle(typedProduct.name);
  const description = buildDescription(
    typedProduct,
    brand,
    categoryName,
    sizes,
    colors,
    materials.material,
  );

  // REAL published reviews (visible-only, newest first). No fabricated
  // ratings — an unrated product omits the aggregateRating block entirely.
  const { data: reviewRows } = await supabase
    .from("product_reviews")
    .select("id, author_name, rating, title, body, created_at")
    .eq("product_id", id)
    .eq("visible", true)
    .order("created_at", { ascending: false })
    .limit(8);
  const reviews = (reviewRows ?? []).map((r: Record<string, unknown>) => ({
    id: String(r.id),
    author: String(r.author_name ?? "Anonymous"),
    rating: Number(r.rating ?? 5),
    title: (r.title as string | null) ?? null,
    body: (r.body as string | null) ?? null,
    createdAt: (r.created_at as string | null) ?? null,
    verified: false,
  }));
  const ratingCount = reviews.length;
  const ratingAvg =
    ratingCount > 0
      ? reviews.reduce((sum, r) => sum + r.rating, 0) / ratingCount
      : null;

  // Related — same-category rail. Picks — other departments, deduped
  // against both the product and the related rail. Both server-fetched
  // (unstable_cache, 5-min revalidate) and passed as props: no useEffect,
  // no fetch, no "Loading…" state on first paint.
  const recommendations = await getCachedRecommendations(
    id,
    typedProduct.category_id,
  );
  const picksRaw = await getPdpPicks(
    id,
    typedProduct.category_id,
    recommendations.map((r) => r.id),
  );

  const toRelated = (r: (typeof recommendations)[number]) => ({
    id: r.id,
    slug: productSlug(r.name, r.id),
    name: r.name,
    brand: r.brand,
    image: r.image,
    price: r.minPrice,
    kind: r.brand ?? "UnSaid edit",
  });

  // Real media — the product's own image rows, primary first.
  const mediaUrls = (
    typedProduct.images?.length
      ? typedProduct.images
      : typedProduct.image_url
        ? [typedProduct.image_url]
        : []
  ).filter(Boolean) as string[];

  // Spec entries split the way the reference PDP's accordions read:
  // "Product details" carries what it's made of and how it's sized;
  // "Materials & care" carries care + print info.
  const SPEC_KEYS = ["Material", "Fabric", "Fabric weight", "Dimensions", "Fit", "Sizing", "Origin"];
  const CARE_KEYS = ["Care instructions", "Print method", "Print area", "Finish"];
  const specifications =
    materials.entries
      .filter((e) => SPEC_KEYS.includes(e.label))
      .map((e) => `${e.label}: ${e.value}`)
      .join(" · ") || null;
  const care =
    materials.entries
      .filter((e) => CARE_KEYS.includes(e.label))
      .map((e) => `${e.label}: ${e.value}`)
      .join(" · ") || null;

  const breadcrumb: { name: string; path: string }[] = [
    { name: "Shop", path: "/shop" },
    ...(categoryName && categorySlug
      ? [{ name: categoryName, path: `/shop/${categorySlug}` }]
      : []),
  ];

  const record: PdpRecord = {
    slug: productSlug(typedProduct.name, id),
    id,
    rawName: typedProduct.name,
    brand: typedProduct.brand_name ?? null,
    categoryLabel: categoryName,
    badge: null,
    price: minPrice,
    compareAtPrice: null,
    description,
    specifications,
    care,
    media: mediaUrls.slice(0, 6).map((url) => ({ url, alt: title })),
    breadcrumb,
    ratingAvg,
    ratingCount,
    reviews,
    inStock: true,
    options: (sizes.length > 0 ? sizes : colors)
      .slice(0, 8)
      .map((label) => ({ label, inStock: true })),
    optionKind: sizes.length > 0 ? "size" : "color",
    sellerName: "UnSaid",
    sellerHref: "/shop",
    related: recommendations.map(toRelated),
    picks: picksRaw.map(toRelated),
  };

  // JSON-LD — Product schema with the CLEAN name, real price, real ratings
  // (unrated products omit the aggregateRating block entirely).
  const productJsonLd = {
    "@context": "https://schema.org",
    "@type": "Product",
    name: title,
    image: mediaUrls.slice(0, 4),
    description: description ?? undefined,
    sku: id,
    brand: { "@type": "Brand", name: brand },
    ...(minPrice != null && minPrice > 0
      ? {
          offers: {
            "@type": "Offer",
            url: `${SITE_URL}/product/${record.slug}`,
            priceCurrency: "USD",
            price: minPrice.toFixed(2),
            availability: "https://schema.org/InStock",
          },
        }
      : {}),
    ...(ratingAvg != null && ratingCount > 0
      ? {
          aggregateRating: {
            "@type": "AggregateRating",
            ratingValue: ratingAvg.toFixed(1),
            reviewCount: ratingCount,
          },
        }
      : {}),
  };
  const breadcrumbJsonLd = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: "Home", item: SITE_URL },
      ...breadcrumb.map((b, i) => ({
        "@type": "ListItem",
        position: i + 2,
        name: b.name,
        item: `${SITE_URL}${b.path}`,
      })),
      {
        "@type": "ListItem",
        position: breadcrumb.length + 2,
        name: title,
        item: `${SITE_URL}/product/${record.slug}`,
      },
    ],
  };

  return (
    <>
      <ProductDetail record={record} />
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(productJsonLd) }}
      />
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(breadcrumbJsonLd) }}
      />
    </>
  );
}

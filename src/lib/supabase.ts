import { createClient } from "@supabase/supabase-js";

/**
 * Server-side Supabase client using the service role key.
 * Use this in server components, route handlers, and server actions.
 * NEVER import this in client components — it bypasses RLS.
 */
export function createServerClient() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY");
  }
  return createClient(url, key, {
    auth: { persistSession: false },
  });
}

/**
 * Public Supabase client using the anon key.
 * Safe to use in client components — respects RLS.
 */
export function createBrowserClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL || process.env.SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || process.env.SUPABASE_ANON_KEY;
  if (!url || !key) {
    throw new Error("Missing NEXT_PUBLIC_SUPABASE_URL or NEXT_PUBLIC_SUPABASE_ANON_KEY");
  }
  return createClient(url, key);
}

// ── Types ────────────────────────────────────────────────────

export type SupplierProduct = {
  id: string;
  supplier_id: string;
  external_id: string;
  external_id_type: string | null;
  name: string;
  brand_name: string | null;
  category_id: string | null;
  variant_count: number | null;
  image_url: string | null;
  images: string[] | null;
  created_at: string;
  is_hidden?: boolean;
  /** Owner's listing edits, merged in by the joined read when present
   *  (lib/catalog-overrides.ts). `name`/`category_id` above already carry
   *  her values when she set them; these carry the rest. */
  description?: string | null;
  /** Her selling price for the listing — wins over the supplier
   *  from-price wherever a single listing price is displayed. */
  listing_price?: number | null;
  /** The supplier's own name, kept when her name replaced it. */
  original_name?: string;
  /** True when the owner has edited this listing. */
  edited?: boolean;
};

export type SupplierVariant = {
  id: string;
  supplier_id: string;
  supplier_catalog_product_id: string;
  external_id: string;
  name: string;
  size: string | null;
  color: string | null;
  print_specs: Record<string, unknown> | null;
  price_snapshot: number | null;
  created_at: string;
};

// ── Query helpers for supplier catalog ───────────────────────

/**
 * Split a free-text catalog search into words for AND-of-ilikes matching:
 * a product matches when EVERY word appears somewhere in its name, in any
 * order. "Bella 3001" must find "Unisex Staple T-Shirt | Bella + Canvas
 * 3001" — a single ilike with the whole phrase ("%Bella 3001%") never
 * would. LIKE wildcards inside a word are escaped so "%" or "_" in a
 * query search for those characters literally. An empty/whitespace-only
 * search yields no words, i.e. no name filter.
 */
function searchWords(search?: string): string[] {
  if (!search) return [];
  return search
    .split(/\s+/)
    .map((w) => w.trim())
    .filter(Boolean)
    .map((w) => w.replace(/[%_\\]/g, (ch) => `\\${ch}`));
}

/** Lite category row — the tree the storefront/marketplace groups by. */
export type CategoryLite = {
  id: string;
  name: string;
  slug: string;
  parent_id: string | null;
};

/** Fetch the whole active category tree (245 nodes) in one query. */
export async function fetchCategoryLite(): Promise<CategoryLite[]> {
  const supabase = createServerClient();
  const { data } = await supabase
    .from("categories")
    .select("id, name, slug, parent_id")
    .eq("is_active", true)
    .order("sort_order");
  return (data ?? []) as CategoryLite[];
}

/** A category id + all its descendant ids (products are tagged at leaves,
 *  so anything grouped by a category means its whole subtree). */
export function descendantCategoryIds(tree: CategoryLite[], id: string): string[] {
  const children = new Map<string, string[]>();
  for (const n of tree) {
    if (n.parent_id) {
      const list = children.get(n.parent_id) ?? [];
      list.push(n.id);
      children.set(n.parent_id, list);
    }
  }
  const out: string[] = [];
  const queue = [id];
  while (queue.length) {
    const cur = queue.shift()!;
    out.push(cur);
    for (const c of children.get(cur) ?? []) queue.push(c);
  }
  return out;
}

/** Root→leaf chain (inclusive) for a category id, from the lite tree. */
export function categoryChain(tree: CategoryLite[], id: string): CategoryLite[] {
  const byId = new Map(tree.map((n) => [n.id, n]));
  const chain: CategoryLite[] = [];
  let cur = byId.get(id);
  while (cur) {
    chain.unshift(cur);
    cur = cur.parent_id ? byId.get(cur.parent_id) : undefined;
  }
  return chain;
}

/**
 * Apply tokenized catalog search to a supplier_catalog_products query:
 * EVERY word must appear in the product's name, its brand, or the name of
 * any category in the product's category path — a word matching a category
 * name expands to that category's whole subtree, since products are
 * tagged at leaf categories. This is the joined read the storefront and
 * the studio share: same table, same category tree, same words.
 */
function applyCatalogSearch(
  query: any,
  tree: CategoryLite[],
  search?: string,
  overrideIdsByWord?: Map<string, string[]>,
): any {
  for (const raw of searchWords(search)) {
    // or() filter grammar cannot carry commas/parens inside a value.
    const word = raw.replace(/[,()]/g, "");
    if (!word) continue;
    const needle = word.toLowerCase();
    const catIds = new Set<string>();
    for (const node of tree) {
      if (node.name.toLowerCase().includes(needle)) {
        for (const d of descendantCategoryIds(tree, node.id)) catIds.add(d);
      }
    }
    const clauses = [`name.ilike.%${word}%`, `brand_name.ilike.%${word}%`];
    if (catIds.size) clauses.push(`category_id.in.(${[...catIds].join(",")})`);
    // A product she renamed is findable by its NEW name too: the SQL runs
    // against the mirrored supplier name, so her name matches by id.
    const renamed = overrideIdsByWord?.get(raw);
    if (renamed?.length) clauses.push(`id.in.(${renamed.join(",")})`);
    query = query.or(clauses.join(","));
  }
  return query;
}

/** Sort orders the admin catalog can ask the joined read for. Absent =
 *  the storefront's own order (imaged products first, then name). */
export type CatalogSort = "name" | "name-desc" | "variants" | "variants-asc" | "newest";

function applyCatalogSort(query: any, sort?: CatalogSort): any {
  switch (sort) {
    case "name":
      return query.order("name", { ascending: true });
    case "name-desc":
      return query.order("name", { ascending: false });
    case "variants":
      return query.order("variant_count", { ascending: false, nullsFirst: false }).order("name", { ascending: true });
    case "variants-asc":
      return query.order("variant_count", { ascending: true, nullsFirst: false }).order("name", { ascending: true });
    case "newest":
      return query.order("created_at", { ascending: false });
    default:
      return query
        .order("image_url", { ascending: false, nullsFirst: false })
        .order("name", { ascending: true });
  }
}

/**
 * Category-membership fix for owner category moves: given the category
 * id set a read is scoped to, split the category overrides into products
 * moved INTO the set (they belong here even though the supplier mirror
 * points elsewhere) and products moved OUT of it (they no longer belong,
 * even though the mirror still points here).
 */
async function categoryMoveSets(scopeIds: Set<string>): Promise<{ movedIn: string[]; movedOut: string[] }> {
  const { fetchCategoryOverrides } = await import("@/lib/catalog-overrides");
  const overrides = await fetchCategoryOverrides();
  const movedIn: string[] = [];
  const movedOut: string[] = [];
  for (const o of overrides) {
    if (!o.category_id) continue;
    (scopeIds.has(o.category_id) ? movedIn : movedOut).push(o.supplier_catalog_product_id);
  }
  return { movedIn, movedOut };
}

/** Post-fetch half of the joined read: merge the owner's listing edits
 *  into a page of mirror rows (her name/shelf/description/price win). */
async function mergeListingOverrides<T extends SupplierProduct>(rows: T[]): Promise<T[]> {
  if (!rows.length) return rows;
  const { fetchListingOverrides, applyListingOverrides } = await import("@/lib/catalog-overrides");
  const overrides = await fetchListingOverrides(rows.map((r) => r.id));
  return applyListingOverrides(rows, overrides);
}

/** Override-name matches for a search, keyed by the raw search word. */
async function overrideNameMatches(search?: string): Promise<Map<string, string[]> | undefined> {
  const words = searchWords(search);
  if (!words.length) return undefined;
  const { fetchOverrideIdsByNameWord } = await import("@/lib/catalog-overrides");
  return fetchOverrideIdsByNameWord(words);
}

/**
 * Fetch supplier catalog products with server-side pagination.
 * Returns products that have images first, then those without.
 */
export async function fetchSupplierProducts(opts: {
  categoryId?: string | null;
  /** Filter to products in ANY of these categories (takes precedence over categoryId). */
  categoryIds?: string[];
  hasImagesOnly?: boolean;
  limit?: number;
  offset?: number;
  /** Search — tokenized: every word must appear in the product name, its
   *  brand, or a category name on its category path. */
  search?: string;
  /** Filter by supplier_id. */
  supplier?: string;
  /** Admin-only: ask for a different column order (see CatalogSort). */
  sort?: CatalogSort;
  /** Admin-only: keep only these product ids (e.g. the designed set). */
  restrictIds?: string[];
  /** Admin-only: drop these product ids (e.g. for "not designed"). */
  excludeIds?: string[];
} = {}): Promise<{ products: SupplierProduct[]; total: number }> {
  const supabase = createServerClient();
  const limit = opts.limit ?? 24;
  const offset = opts.offset ?? 0;
  // Search joins the category tree (words can match category names too).
  const searchTree = searchWords(opts.search).length ? await fetchCategoryLite() : null;

  if (opts.restrictIds && opts.restrictIds.length === 0) {
    return { products: [], total: 0 };
  }

  let query = supabase
    .from("supplier_catalog_products")
    .select("*", { count: "exact" })
    .eq("is_hidden", false);

  const scopeIds = opts.categoryIds?.length
    ? new Set(opts.categoryIds)
    : opts.categoryId
      ? new Set([opts.categoryId])
      : null;
  if (scopeIds) {
    // Her category moves count: products she moved into this scope are
    // in, products she moved out are out — whatever the mirror says.
    const { movedIn, movedOut } = await categoryMoveSets(scopeIds);
    const scope = [...scopeIds].join(",");
    query = movedIn.length
      ? query.or(`category_id.in.(${scope}),id.in.(${movedIn.join(",")})`)
      : query.in("category_id", [...scopeIds]);
    if (movedOut.length) query = query.not("id", "in", `(${movedOut.join(",")})`);
  }

  if (opts.hasImagesOnly) {
    query = query.not("image_url", "is", null);
  }

  if (searchTree) {
    query = applyCatalogSearch(query, searchTree, opts.search, await overrideNameMatches(opts.search));
  }

  if (opts.supplier) {
    query = query.eq("supplier_id", opts.supplier);
  }

  if (opts.restrictIds) {
    query = query.in("id", opts.restrictIds);
  }
  if (opts.excludeIds?.length) {
    query = query.not("id", "in", `(${opts.excludeIds.join(",")})`);
  }

  const { data, count, error } = await applyCatalogSort(query, opts.sort)
    .range(offset, offset + limit - 1);

  if (error || !data) return { products: [], total: 0 };
  const products = await mergeListingOverrides(data as SupplierProduct[]);
  return { products, total: count ?? 0 };
}

/**
 * Collect a category ID + all of its descendant category IDs (breadth-first
 * walk of the categories tree). Used so a department page (e.g. /apparel) can
 * list every product that lives anywhere beneath it — supplier catalog
 * products are tagged with leaf category_ids, not top-level ones.
 */
export async function fetchDescendantCategoryIds(
  parentId: string,
): Promise<string[]> {
  const supabase = createServerClient();
  const ids = [parentId];
  let frontier: string[] = [parentId];
  while (frontier.length) {
    const { data, error } = await supabase
      .from("categories")
      .select("id")
      .in("parent_id", frontier)
      .eq("is_active", true);
    if (error || !data || data.length === 0) break;
    const childIds = data.map((c) => c.id);
    ids.push(...childIds);
    frontier = childIds;
  }
  return ids;
}

/**
 * Fetch variants for a specific supplier catalog product.
 * Returns size/color options and pricing.
 */
export async function fetchVariantsForProduct(productId: string): Promise<SupplierVariant[]> {
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("supplier_catalog_variants")
    .select("*")
    .eq("supplier_catalog_product_id", productId)
    .order("price_snapshot", { ascending: true });

  if (error || !data) return [];
  return data as SupplierVariant[];
}

/**
 * Get the minimum price from variants for a product.
 */
export async function fetchMinPrice(productId: string): Promise<number | null> {
  const variants = await fetchVariantsForProduct(productId);
  const prices = variants
    .map((v) => v.price_snapshot)
    .filter((p): p is number => p !== null && p > 0);
  return prices.length ? Math.min(...prices) : null;
}

/**
 * Batch fetch min prices for multiple products.
 * More efficient than calling fetchMinPrice for each.
 */
export async function fetchMinPricesBatch(productIds: string[]): Promise<Map<string, { minPrice: number | null; variantCount: number; sizes: string[]; colors: string[] }>> {
  const supabase = createServerClient();
  const result = new Map<string, { minPrice: number | null; variantCount: number; sizes: string[]; colors: string[] }>();

  if (!productIds.length) return result;

  const { data, error } = await supabase
    .from("supplier_catalog_variants")
    .select("supplier_catalog_product_id, price_snapshot, size, color")
    .in("supplier_catalog_product_id", productIds);

  if (error || !data) return result;

  for (const v of data) {
    const pid = v.supplier_catalog_product_id;
    if (!result.has(pid)) {
      result.set(pid, { minPrice: null, variantCount: 0, sizes: [], colors: [] });
    }
    const entry = result.get(pid)!;
    entry.variantCount++;
    if (v.price_snapshot && (entry.minPrice === null || v.price_snapshot < entry.minPrice)) {
      entry.minPrice = v.price_snapshot;
    }
    if (v.size && !entry.sizes.includes(v.size)) entry.sizes.push(v.size);
    if (v.color && !entry.colors.includes(v.color)) entry.colors.push(v.color);
  }

  return result;
}

export type ProductPricing = {
  minPrice: number | null;
  variantCount: number;
  sizes: string[];
  colors: string[];
};

/**
 * Fetch pricing (min supplier cost + variant count + distinct sizes/colors)
 * for a set of supplier catalog products.
 *
 * Uses `fetchMinPricesBatch` for the primary fetch (one `.in()` query). Any
 * product ID not represented in that result — which can happen on pages that
 * include a product with thousands of variants (the PostgREST per-request row
 * cap is 1000) — gets a per-product fallback via `fetchMinPrice`, so the grid
 * still shows a real price wherever one exists. The fallback is capped at 12
 * missing IDs to bound latency on the rare mega-variant page.
 */
export async function fetchMarketplacePricing(
  productIds: string[],
): Promise<Map<string, ProductPricing>> {
  if (!productIds.length) return new Map();

  const batch = await fetchMinPricesBatch(productIds);

  const missing = productIds.filter((id) => !batch.has(id)).slice(0, 12);
  if (missing.length) {
    const fallbacks = await Promise.all(
      missing.map(async (id) => {
        const minPrice = await fetchMinPrice(id);
        return [id, minPrice] as const;
      }),
    );
    for (const [id, minPrice] of fallbacks) {
      if (!batch.has(id)) {
        batch.set(id, { minPrice, variantCount: 0, sizes: [], colors: [] });
      }
    }
  }

  return batch;
}

export type Category = {
  id: string;
  tenant_id: string | null;
  parent_id: string | null;
  level: number;
  name: string;
  slug: string;
  description: string | null;
  sort_order: number;
  is_active: boolean;
  created_at: string;
};

export type Product = {
  id: string;
  tenant_id: string | null;
  category_id: string | null;
  brand_id: string | null;
  name: string;
  slug: string;
  description: string | null;
  status: string;
  created_at: string;
};

export type Brand = {
  id: string;
  name: string;
  slug: string;
};

export type ProductVariant = {
  id: string;
  product_id: string;
  sku: string | null;
  size: string | null;
  color: string | null;
  price: number | null;
  compare_at_price: number | null;
  is_active: boolean | null;
  created_at: string | null;
};

/**
 * A product with the lowest active variant price attached, ready for
 * marketplace display. `minPrice` is null when the product has no priced
 * variants yet (which is the case for several UnSaid placeholder rows).
 */
export type ProductWithPricing = Product & {
  minPrice: number | null;
  compareAtPrice: number | null;
  variantCount: number;
};

export type Collection = {
  id: string;
  name: string;
  slug: string;
  description: string | null;
};

// ── Query helpers ────────────────────────────────────────────

/**
 * Fetch a category by its slug path (e.g. ["apparel", "t-shirts-polo-shirts"]).
 * Walks the hierarchy from top-level down, matching slug at each level.
 */
export async function fetchCategoryByPath(
  slugs: string[]
): Promise<{ category: Category; ancestors: Category[] } | null> {
  const supabase = createServerClient();
  let parentId: string | null = null;
  const ancestors: Category[] = [];

  for (const slug of slugs) {
    const query = supabase
      .from("categories")
      .select("*")
      .eq("slug", slug)
      .eq("is_active", true)
      .order("sort_order");

    if (parentId !== null) {
      query.eq("parent_id", parentId);
    } else {
      query.is("parent_id", null);
    }

    const { data, error } = await query.limit(1).single();
    if (error || !data) return null;
    ancestors.push(data);
    parentId = data.id;
  }

  const category = ancestors[ancestors.length - 1];
  return { category, ancestors: ancestors.slice(0, -1) };
}

/**
 * Fetch direct children of a category.
 */
export async function fetchChildren(parentId: string | null): Promise<Category[]> {
  const supabase = createServerClient();
  const query = parentId
    ? supabase.from("categories").select("*").eq("parent_id", parentId).eq("is_active", true).order("sort_order")
    : supabase.from("categories").select("*").is("parent_id", null).eq("is_active", true).order("sort_order");
  const { data, error } = await query;
  if (error || !data) return [];
  return data;
}

/**
 * Fetch products for a category recursively (includes all descendant categories).
 */
export async function fetchProductsByCategoryRecursive(
  categoryId: string,
  limit = 24,
  offset = 0,
  opts: {
    search?: string;
    supplier?: string;
    /** Admin-only: ask for a different column order (see CatalogSort). */
    sort?: CatalogSort;
    /** Admin-only: keep only these product ids (e.g. the designed set). */
    restrictIds?: string[];
    /** Admin-only: drop these product ids (e.g. for "not designed"). */
    excludeIds?: string[];
  } = {}
): Promise<{ products: SupplierProduct[]; total: number }> {
  const supabase = createServerClient();
  const allIds = new Set<string>([categoryId]);
  async function collectChildren(pid: string) {
    const { data } = await supabase.from("categories").select("id").eq("parent_id", pid).eq("is_active", true);
    if (data) for (const c of data) { if (!allIds.has(c.id)) { allIds.add(c.id); await collectChildren(c.id); } }
  }
  await collectChildren(categoryId);
  if (opts.restrictIds && opts.restrictIds.length === 0) {
    return { products: [], total: 0 };
  }
  // Her category moves count toward membership of this shelf's subtree.
  const { movedIn, movedOut } = await categoryMoveSets(allIds);
  let q = supabase
    .from("supplier_catalog_products")
    .select("*", { count: "exact" })
    .eq("is_hidden", false);
  q = movedIn.length
    ? q.or(`category_id.in.(${[...allIds].join(",")}),id.in.(${movedIn.join(",")})`)
    : q.in("category_id", [...allIds]);
  if (movedOut.length) q = q.not("id", "in", `(${movedOut.join(",")})`);
  if (searchWords(opts.search).length) {
    q = applyCatalogSearch(q, await fetchCategoryLite(), opts.search, await overrideNameMatches(opts.search));
  }
  if (opts.supplier) q = q.eq("supplier_id", opts.supplier);
  if (opts.restrictIds) q = q.in("id", opts.restrictIds);
  if (opts.excludeIds?.length) q = q.not("id", "in", `(${opts.excludeIds.join(",")})`);
  const { data, count, error } = await applyCatalogSort(q, opts.sort)
    .range(offset, offset + limit - 1);
  if (error || !data) return { products: [], total: 0 };
  const products = await mergeListingOverrides(data as SupplierProduct[]);
  return { products, total: count ?? 0 };
}

/**
 * Fetch brands for a category (from products in that category).
 */
export async function fetchBrandsByCategory(categoryId: string): Promise<{ brand_name: string; count: number }[]> {
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("supplier_catalog_products")
    .select("brand_name")
    .eq("is_hidden", false)
    .eq("category_id", categoryId)
    .not("brand_name", "is", null);
  if (error || !data) return [];
  const brandMap = new Map<string, number>();
  for (const p of data) {
    if (p.brand_name) { brandMap.set(p.brand_name, (brandMap.get(p.brand_name) || 0) + 1); }
  }
  return Array.from(brandMap.entries()).map(([brand_name, count]) => ({ brand_name, count })).sort((a, b) => b.count - a.count);
}

/**
 * Fetch products for a category (direct match on category_id).
 */
export async function fetchProductsByCategory(categoryId: string): Promise<Product[]> {
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("products")
    .select("*")
    .eq("category_id", categoryId)
    .eq("status", "published")
    .order("name");
  if (error || !data) return [];
  return data;
}

/**
 * Fetch products for a category with the lowest active variant price attached.
 * Used by the marketplace pages so the grid shows a real price when one exists.
 */
export async function fetchProductsByCategoryWithPricing(
  categoryId: string,
): Promise<ProductWithPricing[]> {
  const supabase = createServerClient();
  const { data: products, error } = await supabase
    .from("products")
    .select("*")
    .eq("category_id", categoryId)
    .eq("status", "published")
    .order("name");
  if (error || !products || products.length === 0) return [];

  const productIds = products.map((p) => p.id);
  const { data: variants, error: vErr } = await supabase
    .from("product_variants")
    .select("product_id,price,compare_at_price,is_active")
    .in("product_id", productIds)
    .eq("is_active", true);
  if (vErr || !variants) {
    return products.map((p) => ({
      ...p,
      minPrice: null,
      compareAtPrice: null,
      variantCount: 0,
    }));
  }

  // Group variants by product_id, computing min price + first compare_at_price.
  const byProduct = new Map<
    string,
    { minPrice: number | null; compareAtPrice: number | null; count: number }
  >();
  for (const v of variants) {
    const entry = byProduct.get(v.product_id) ?? {
      minPrice: null,
      compareAtPrice: null,
      count: 0,
    };
    if (v.price != null) {
      entry.minPrice =
        entry.minPrice == null ? v.price : Math.min(entry.minPrice, v.price);
    }
    if (v.compare_at_price != null && entry.compareAtPrice == null) {
      entry.compareAtPrice = v.compare_at_price;
    }
    entry.count += 1;
    byProduct.set(v.product_id, entry);
  }

  return products.map((p) => {
    const e = byProduct.get(p.id);
    return {
      ...p,
      minPrice: e?.minPrice ?? null,
      compareAtPrice: e?.compareAtPrice ?? null,
      variantCount: e?.count ?? 0,
    };
  });
}

/**
 * Fetch a small set of featured products across all categories (used on the
 * `/shop` landing). Returns up to `limit` products (default 8) with the
 * lowest variant price attached.
 */
export async function fetchFeaturedProducts(limit = 8): Promise<ProductWithPricing[]> {
  const supabase = createServerClient();
  const { data: products, error } = await supabase
    .from("products")
    .select("*")
    .eq("status", "published")
    .order("created_at", { ascending: false })
    .limit(limit);
  if (error || !products || products.length === 0) return [];

  const productIds = products.map((p) => p.id);
  const { data: variants } = await supabase
    .from("product_variants")
    .select("product_id,price,compare_at_price,is_active")
    .in("product_id", productIds)
    .eq("is_active", true);

  const byProduct = new Map<
    string,
    { minPrice: number | null; compareAtPrice: number | null; count: number }
  >();
  for (const v of variants ?? []) {
    const entry = byProduct.get(v.product_id) ?? {
      minPrice: null,
      compareAtPrice: null,
      count: 0,
    };
    if (v.price != null) {
      entry.minPrice =
        entry.minPrice == null ? v.price : Math.min(entry.minPrice, v.price);
    }
    if (v.compare_at_price != null && entry.compareAtPrice == null) {
      entry.compareAtPrice = v.compare_at_price;
    }
    entry.count += 1;
    byProduct.set(v.product_id, entry);
  }

  return products.map((p) => {
    const e = byProduct.get(p.id);
    return {
      ...p,
      minPrice: e?.minPrice ?? null,
      compareAtPrice: e?.compareAtPrice ?? null,
      variantCount: e?.count ?? 0,
    };
  });
}

/**
 * Count products directly in each of the given category IDs (used to show a
 * "N products" badge on a category card without an extra round-trip per card).
 */
export async function fetchProductCountsByCategory(
  categoryIds: string[],
): Promise<Map<string, number>> {
  const supabase = createServerClient();
  const result = new Map<string, number>();
  if (categoryIds.length === 0) return result;
  const { data, error } = await supabase
    .from("products")
    .select("category_id")
    .eq("status", "published")
    .in("category_id", categoryIds);
  if (error || !data) return result;
  for (const row of data) {
    if (!row.category_id) continue;
    result.set(row.category_id, (result.get(row.category_id) ?? 0) + 1);
  }
  return result;
}

/**
 * Fetch all top-level categories (parent_id is null).
 */
export async function fetchTopCategories(): Promise<Category[]> {
  return fetchChildren(null);
}

/**
 * Fetch all category slugs for static generation.
 * Returns an array of slug arrays (paths).
 */
export async function fetchAllCategoryPaths(): Promise<string[][]> {
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("categories")
    .select("id,slug,parent_id,level")
    .eq("is_active", true)
    .order("level")
    .order("sort_order");

  if (error || !data) return [];

  // Build a map: id → { slug, parent_id }
  const map = new Map<string, { slug: string; parent_id: string | null }>();
  for (const c of data) {
    map.set(c.id, { slug: c.slug, parent_id: c.parent_id });
  }

  // For each category, walk up the parent chain to build the full path
  const paths: string[][] = [];
  for (const c of data) {
    const path: string[] = [c.slug];
    let parentId = c.parent_id;
    while (parentId) {
      const parent = map.get(parentId);
      if (!parent) break;
      path.unshift(parent.slug);
      parentId = parent.parent_id;
    }
    paths.push(path);
  }

  return paths;
}

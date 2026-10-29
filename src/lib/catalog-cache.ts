/**
 * catalog-cache.ts — cached server-side catalog fetchers.
 *
 * Kim's pattern: "The server component fetches the products (via
 * unstable_cache, 5-min revalidate) and passes them as props to the
 * client grid. The client grid seeds useState from those props — no
 * useEffect, no fetch, no 'Loading…' state on first paint.
 * fetch() is only used for 'Load More' (subsequent pages)."
 *
 * Every fetcher below is wrapped in `unstable_cache` with a 5-minute
 * revalidate. The cache key is derived from the function arguments, so
 * different category paths / pages cache independently.
 */

import { unstable_cache } from "next/cache";
import {
  fetchCategoryByPath,
  fetchProductsByCategoryRecursive,
  fetchSupplierProducts,
  fetchMinPricesBatch,
  createServerClient,
  type SupplierProduct,
} from "./supabase";
import type { CatalogProduct } from "@/components/catalog-card";

/** 5 minutes — matches Kim's revalidate requirement. */
const REVALIDATE_SECONDS = 300;

/** Enriched product shape returned to grids (matches /api/products). */
export type EnrichedProduct = CatalogProduct;

async function enrichProducts(
  rawProducts: SupplierProduct[],
): Promise<EnrichedProduct[]> {
  if (!rawProducts.length) return [];
  const ids = rawProducts.map((p) => p.id);
  const pricing = await fetchMinPricesBatch(ids);
  return rawProducts.map((p) => {
    const pr = pricing.get(p.id);
    return {
      id: p.id,
      name: p.name,
      brand: p.brand_name,
      image: p.image_url || (p.images?.[0] ?? null),
      images: p.images,
      variantCount: pr?.variantCount ?? p.variant_count ?? 0,
      minPrice: pr?.minPrice ?? null,
      sizes: pr?.sizes ?? [],
      colors: pr?.colors ?? [],
    };
  });
}

/**
 * Fetch enriched products for a category slug path (e.g. "apparel/hoodies").
 * Empty path = shop root (broad fetch). Cached 5 minutes.
 */
async function fetchCategoryProductsUncached(
  path: string,
  limit: number,
  offset: number,
): Promise<{ products: EnrichedProduct[]; total: number }> {
  const slugs = path.split("/").filter(Boolean);

  let rawProducts: SupplierProduct[];
  let total: number;

  if (!slugs.length) {
    const r = await fetchSupplierProducts({ limit, offset });
    rawProducts = r.products;
    total = r.total;
  } else {
    const result = await fetchCategoryByPath(slugs);
    if (!result) return { products: [], total: 0 };
    const r = await fetchProductsByCategoryRecursive(result.category.id, limit, offset);
    rawProducts = r.products;
    total = r.total;
  }

  return { products: await enrichProducts(rawProducts), total };
}

export const getCachedCategoryProducts = unstable_cache(
  fetchCategoryProductsUncached,
  ["catalog-category-products"],
  { revalidate: REVALIDATE_SECONDS },
);

/**
 * Fetch up to 4 related products for the PDP "Things you may like" rail.
 * Same-category products, excluding the current one. Cached 5 minutes.
 */
async function fetchRecommendationsUncached(
  productId: string,
  categoryId: string | null,
): Promise<EnrichedProduct[]> {
  if (!categoryId) return [];
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("supplier_catalog_products")
    .select("*")
    .eq("category_id", categoryId)
    .neq("id", productId)
    .not("image_url", "is", null)
    .order("created_at", { ascending: false })
    .limit(4);
  if (error || !data) return [];
  return enrichProducts(data as SupplierProduct[]);
}

export const getCachedRecommendations = unstable_cache(
  fetchRecommendationsUncached,
  ["catalog-recommendations"],
  { revalidate: REVALIDATE_SECONDS },
);

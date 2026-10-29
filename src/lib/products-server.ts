import { unstable_cache } from "next/cache";
import {
  createServerClient,
  fetchProductsByCategoryRecursive,
  fetchSupplierProducts,
  fetchMinPricesBatch,
} from "@/lib/supabase";
import { productSlug } from "@/lib/product-slug";
import { taxonomy } from "@/lib/taxonomy";

// Server-only product fetch — cached via unstable_cache (5-min SWR).
// Both the shop page (RSC) and the /api/products route share this, so the
// SSR HTML and the Load-More results are always consistent.
// Pattern lifted from AllAboutPawz (src/lib/shop/market-data.ts).

export type CatalogProduct = {
  id: string;
  name: string;
  brand: string | null;
  image: string | null;
  images: string[] | null;
  variantCount: number;
  minPrice: number | null;
  sizes: string[];
  colors: string[];
  slug: string;
};

// Map a slug path to a NAME path via the static taxonomy. Supabase slugs
// don't always match the static taxonomy slugs (e.g. "wall-art" vs
// "wall-art-2", "cards-and-stationery" vs "cards-stationery"), but the
// NAMES always match — so we resolve Supabase categories by name.
function slugsToNames(slugs: string[]): string[] | null {
  let nodes: any[] = taxonomy;
  const names: string[] = [];
  for (const slug of slugs) {
    const found = nodes.find((n: any) => n.slug === slug);
    if (!found) return null;
    names.push(found.name);
    nodes = found.children || [];
  }
  return names;
}

// Resolve a Supabase category id by walking the tree by NAME (top → leaf).
async function resolveCategoryByNames(names: string[]): Promise<string | null> {
  const supabase = createServerClient();
  let parentId: string | null = null;
  let categoryId: string | null = null;
  for (const name of names) {
    let query = supabase
      .from("categories")
      .select("id")
      .eq("name", name)
      .eq("is_active", true);
    if (parentId !== null) query = query.eq("parent_id", parentId);
    else query = query.is("parent_id", null);
    const { data, error } = await query.limit(1);
    if (error || !data || data.length === 0) return null;
    categoryId = String(data[0].id);
    parentId = data[0].id;
  }
  return categoryId;
}

async function fetchCategoryProductsUncached(
  slugs: string[],
  limit = 32,
  offset = 0,
): Promise<{ products: CatalogProduct[]; total: number }> {
  let rawProducts;
  let total: number;

  if (!slugs.length) {
    const r = await fetchSupplierProducts({ limit, offset });
    rawProducts = r.products;
    total = r.total;
  } else {
    // Resolve by NAME (robust against slug mismatches between the static
    // taxonomy and Supabase).
    const names = slugsToNames(slugs);
    if (!names) return { products: [], total: 0 };
    const categoryId = await resolveCategoryByNames(names);
    if (!categoryId) return { products: [], total: 0 };
    const r = await fetchProductsByCategoryRecursive(categoryId, limit, offset);
    rawProducts = r.products;
    total = r.total;
  }

  if (!rawProducts.length) return { products: [], total };

  const ids = rawProducts.map((p) => p.id);
  const pricing = await fetchMinPricesBatch(ids);

  const products: CatalogProduct[] = rawProducts.map((p) => {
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
      slug: productSlug(String(p.name), String(p.id)),
    };
  });

  return { products, total };
}

// unstable_cache key must be a single serializable arg — join slugs with "/".
export const getCategoryProducts = unstable_cache(
  async (slugsKey: string, limit: number, offset: number): Promise<{ products: CatalogProduct[]; total: number }> => {
    const slugs = slugsKey ? slugsKey.split("/") : [];
    return fetchCategoryProductsUncached(slugs, limit, offset);
  },
  ["category-products-v2"],
  { revalidate: 300, tags: ["catalog"] },
);

// Convenience wrapper — accepts a slugs array directly.
export async function getInitialProducts(slugs: string[], limit = 32): Promise<{ products: CatalogProduct[]; total: number }> {
  return getCategoryProducts(slugs.join("/"), limit, 0);
}

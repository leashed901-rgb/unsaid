import { createServerClient, fetchMinPricesBatch } from "@/lib/supabase";
import type { CatalogProduct } from "@/components/catalog-card";

/**
 * Products of a curated DB collection (the `collections` +
 * `product_collections` tables), shaped for ShopApp. Returns null when
 * no collection row exists for the slug. Shared by /collections/[slug]
 * and the /relationships/[slug] fallback: relationship pages that are
 * not taxonomy children (a-little-encouragement, i-see-you,
 * thank-you-for-showing-up, ride-or-die) live as DB collections.
 */
export async function fetchDbCollectionProducts(
  slug: string,
): Promise<{ products: CatalogProduct[]; total: number } | null> {
  const sb = createServerClient();
  const { data: col } = await sb
    .from("collections")
    .select("id")
    .eq("slug", slug)
    .maybeSingle();
  if (!col) return null;

  const { data: links } = await sb
    .from("product_collections")
    .select("product_id")
    .eq("collection_id", col.id);
  const ids = [...new Set((links ?? []).map((l) => String(l.product_id)))];
  if (!ids.length) return { products: [], total: 0 };

  const { data: rows } = await sb
    .from("supplier_catalog_products")
    .select("id, name, image_url, images, brand_name, variant_count")
    .in("id", ids);
  const pricing = await fetchMinPricesBatch(ids);
  const products: CatalogProduct[] = (rows ?? []).map((p) => {
    const pr = pricing.get(p.id as string);
    return {
      id: p.id as string,
      name: p.name as string,
      brand: p.brand_name as string | null,
      image: (p.image_url as string | null) || (p.images as string[] | null)?.[0] || null,
      images: p.images as string[] | null,
      variantCount: pr?.variantCount ?? (p.variant_count as number | null) ?? 0,
      minPrice: pr?.minPrice ?? null,
      sizes: pr?.sizes ?? [],
      colors: pr?.colors ?? [],
    };
  });
  return { products, total: products.length };
}

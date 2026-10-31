import ShopApp from "@/app/shop/shop-app";
import { findNodePathByName } from "@/lib/taxonomy";
import { fetchProductsForStaticPath } from "@/lib/static-catalog";
import { createServerClient, fetchMinPricesBatch } from "@/lib/supabase";
import type { CatalogProduct } from "@/components/catalog-card";
import { notFound } from "next/navigation";

const PER_PAGE = 32;

export const metadata = { title: "Collections — UnSaid" };

async function renderCollection(slugs: string[]) {
  // Taxonomy-chain collections resolve through the static-path resolver
  // (the same cached fetch /shop and /api/products use for this path):
  // collection membership lives in product_taxonomy_links, which only
  // that resolver merges — the legacy category fetch cannot see it, so
  // these pages rendered empty despite the membership existing.
  const { products, total } = await fetchProductsForStaticPath(slugs.join("/"), PER_PAGE, 0);
  return (
    <ShopApp
      slugs={slugs}
      initialProducts={products}
      initialTotal={total}
      perPage={PER_PAGE}
    />
  );
}

/** Curated DB collections that are not taxonomy categories (e.g. Kin
 *  Score, slug "kin-score") — render their real member products from
 *  product_collections instead of 404ing. */
async function renderDbCollection(slug: string) {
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
  if (!ids.length) {
    return (
      <ShopApp slugs={[]} initialProducts={[]} initialTotal={0} perPage={PER_PAGE} />
    );
  }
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
  return (
    <ShopApp
      slugs={[]}
      initialProducts={products}
      initialTotal={products.length}
      perPage={PER_PAGE}
    />
  );
}

export default async function CollectionDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug: rawSlug } = await params;
  let slug = rawSlug;
  try {
    slug = decodeURIComponent(rawSlug);
  } catch {
    /* keep raw */
  }

  // Taxonomy collections — "UnSaid Holidays" and the Home & Living
  // "Collections" node are both nested below department level; the
  // old top-level find() missed them and every collection page 404'd.
  // /collections/day-ones → Collections & Occasions > UnSaid Holidays > Day Ones
  for (const nodeName of ["UnSaid Holidays", "Collections"]) {
    const chain = findNodePathByName(nodeName);
    const node = chain?.[chain.length - 1];
    const child = node?.children.find((c) => c.slug === slug);
    if (chain && child) {
      return renderCollection([...chain.map((n) => n.slug), child.slug]);
    }
  }

  // Curated DB collections (Kin Score & friends).
  const dbPage = await renderDbCollection(slug);
  if (dbPage) return dbPage;

  notFound();
}

export async function generateStaticParams() {
  const params: { slug: string }[] = [];
  for (const nodeName of ["UnSaid Holidays", "Collections"]) {
    const chain = findNodePathByName(nodeName);
    const node = chain?.[chain.length - 1];
    for (const c of node?.children ?? []) params.push({ slug: c.slug });
  }
  return params;
}

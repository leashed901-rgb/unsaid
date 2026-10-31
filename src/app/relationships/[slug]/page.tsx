import ShopApp from "@/app/shop/shop-app";
import { findNodePathByName } from "@/lib/taxonomy";
import { fetchProductsForStaticPath } from "@/lib/static-catalog";
import { notFound } from "next/navigation";

const PER_PAGE = 32;

export const metadata = { title: "Relationships — UnSaid" };

export default async function RelationshipDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug: rawSlug } = await params;
  let slug = rawSlug;
  try {
    slug = decodeURIComponent(rawSlug);
  } catch {
    /* keep raw */
  }

  // "Relationships" is nested under Collections & Occasions — resolve
  // the full chain (the old top-level find() missed it and 404'd every
  // relationship page) and render that category's real products.
  const chain = findNodePathByName("Relationships");
  if (!chain) notFound();
  const relNode = chain[chain.length - 1];

  const child = relNode.children.find(
    (c) => c.slug === slug || c.name.toLowerCase().replace(/\s+/g, "-") === slug,
  );
  if (!child) notFound();

  const slugs = [...chain.map((n) => n.slug), child.slug];
  // Static-path resolver (as /shop + /api/products): relationship
  // membership lives in product_taxonomy_links, which only that
  // resolver merges; the legacy category fetch rendered these empty.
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

export async function generateStaticParams() {
  const chain = findNodePathByName("Relationships");
  const relNode = chain?.[chain.length - 1];
  return (relNode?.children ?? []).map((c) => ({ slug: c.slug }));
}

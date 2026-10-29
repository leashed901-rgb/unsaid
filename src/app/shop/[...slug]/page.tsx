import ShopApp from "../shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getInitialProducts } from "@/lib/products-server";
import { notFound } from "next/navigation";

// Render per-request (Pawz pattern): the data layer (unstable_cache,
// revalidate 300) serves the products fast, and the page is never frozen
// with stale build-time data. No database-backed page family pre-renders
// at build — this is exactly how AllAboutPawz handles /shop/[...slug].
export const dynamic = "force-dynamic";

export default async function ShopCategoryPage({ params }: { params: Promise<{ slug: string[] }> }) {
  const { slug } = await params;
  // Validate against the real taxonomy
  let nodes: any[] = taxonomy;
  for (const s of slug) {
    const found = nodes.find((n: any) => n.slug === s);
    if (!found) notFound();
    nodes = found.children || [];
  }
  // Server-side fetch — products baked into the HTML, no loading spinner.
  const { products, total } = await getInitialProducts(slug, 32).catch(() => ({ products: [], total: 0 }));
  return <ShopApp slugs={slug} initialItems={products} initialTotal={total} />;
}

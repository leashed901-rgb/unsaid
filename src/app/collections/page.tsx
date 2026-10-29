import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getInitialProducts } from "@/lib/products-server";

export const metadata = { title: "Collections — UnSaid" };

// Collections is under "Collections & Occasions" in the re-parented taxonomy.
export default async function CollectionsPage() {
  const coNode = (taxonomy as any[]).find((n: any) => n.name === "Collections & Occasions");
  const collectionsNode = coNode?.children.find((c: any) => c.name === "Collections");
  const slugs = collectionsNode && coNode ? [coNode.slug, collectionsNode.slug] : [];
  const { products, total } = await getInitialProducts(slugs, 32).catch(() => ({ products: [], total: 0 }));
  return <ShopApp slugs={slugs} initialItems={products} initialTotal={total} />;
}

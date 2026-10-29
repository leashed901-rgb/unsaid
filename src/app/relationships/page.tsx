import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getInitialProducts } from "@/lib/products-server";

export const metadata = { title: "Relationships — UnSaid" };

// Relationships is under "Collections & Occasions" in the re-parented taxonomy.
export default async function RelationshipsPage() {
  const coNode = (taxonomy as any[]).find((n: any) => n.name === "Collections & Occasions");
  const relNode = coNode?.children.find((c: any) => c.name === "Relationships");
  const slugs = relNode && coNode ? [coNode.slug, relNode.slug] : [];
  const { products, total } = await getInitialProducts(slugs, 32).catch(() => ({ products: [], total: 0 }));
  return <ShopApp slugs={slugs} initialItems={products} initialTotal={total} />;
}

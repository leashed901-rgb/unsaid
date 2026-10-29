import ShopApp from "@/app/shop/shop-app";
import { taxonomy, findCategoryByPath } from "@/lib/taxonomy";
import { getCachedCategoryProducts } from "@/lib/catalog-cache";
import { notFound } from "next/navigation";

const PER_PAGE = 32;

export const metadata = { title: "Relationships — UnSaid" };

export default async function RelationshipDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;

  // Map URL slug to taxonomy path: /relationships/kin-keeper → ["relationships", "kin-keeper"]
  const relNode = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  if (!relNode) notFound();

  const child = relNode.children.find((c: any) => c.slug === slug || c.name.toLowerCase().replace(/\s+/g, "-") === slug);
  if (!child) notFound();

  const slugs = [relNode.slug, child.slug];
  const { products, total } = await getCachedCategoryProducts(slugs.join("/"), PER_PAGE, 0);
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
  const relNode = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  return (relNode?.children || []).map((c: any) => ({ slug: c.slug }));
}

import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getInitialProducts } from "@/lib/products-server";
import { notFound } from "next/navigation";

export const metadata = { title: "Relationships — UnSaid" };

export default async function RelationshipDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  // Relationships is under "Collections & Occasions" in the re-parented taxonomy.
  const coNode = (taxonomy as any[]).find((n: any) => n.name === "Collections & Occasions");
  if (!coNode) notFound();
  const relNode = coNode.children.find((c: any) => c.name === "Relationships");
  if (!relNode) notFound();
  const child = relNode.children.find((c: any) => c.slug === slug);
  if (!child) notFound();
  const slugs = [coNode.slug, relNode.slug, child.slug];
  const { products, total } = await getInitialProducts(slugs, 32).catch(() => ({ products: [], total: 0 }));
  return <ShopApp slugs={slugs} initialItems={products} initialTotal={total} />;
}

export async function generateStaticParams() {
  const coNode = (taxonomy as any[]).find((n: any) => n.name === "Collections & Occasions");
  const relNode = coNode?.children.find((c: any) => c.name === "Relationships");
  return (relNode?.children || []).map((c: any) => ({ slug: c.slug }));
}

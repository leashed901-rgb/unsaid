import ShopApp from "@/app/shop/shop-app";
import { taxonomy, findCategoryByPath } from "@/lib/taxonomy";
import { notFound } from "next/navigation";

export const metadata = { title: "Relationships — UnSaid" };

export default async function RelationshipDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;

  // Map URL slug to taxonomy path: /relationships/kin-keeper → ["relationships", "kin-keeper"]
  const relNode = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  if (!relNode) notFound();

  const child = relNode.children.find((c: any) => c.slug === slug || c.name.toLowerCase().replace(/\s+/g, "-") === slug);
  if (!child) notFound();

  return <ShopApp slugs={[relNode.slug, child.slug]} />;
}

export async function generateStaticParams() {
  const relNode = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  return (relNode?.children || []).map((c: any) => ({ slug: c.slug }));
}

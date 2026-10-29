import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getInitialProducts } from "@/lib/products-server";
import { notFound } from "next/navigation";

export const metadata = { title: "Collections — UnSaid" };

export default async function CollectionDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  // Collections live under "Collections & Occasions" > {UnSaid Holidays | Collections}
  const coNode = (taxonomy as any[]).find((n: any) => n.name === "Collections & Occasions");
  if (!coNode) notFound();

  for (const parentName of ["UnSaid Holidays", "Collections"]) {
    const parentNode = coNode.children.find((c: any) => c.name === parentName);
    if (parentNode) {
      const child = parentNode.children.find((c: any) => c.slug === slug);
      if (child) {
        const slugs = [coNode.slug, parentNode.slug, child.slug];
        const { products, total } = await getInitialProducts(slugs, 32).catch(() => ({ products: [], total: 0 }));
        return <ShopApp slugs={slugs} initialItems={products} initialTotal={total} />;
      }
    }
  }
  notFound();
}

export async function generateStaticParams() {
  const coNode = (taxonomy as any[]).find((n: any) => n.name === "Collections & Occasions");
  const params: { slug: string }[] = [];
  for (const parentName of ["UnSaid Holidays", "Collections"]) {
    const parentNode = coNode?.children.find((c: any) => c.name === parentName);
    if (parentNode) {
      for (const c of parentNode.children) params.push({ slug: c.slug });
    }
  }
  return params;
}

import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getCachedCategoryProducts } from "@/lib/catalog-cache";
import { notFound } from "next/navigation";

const PER_PAGE = 32;

export const metadata = { title: "Collections — UnSaid" };

async function renderCollection(slugs: string[]) {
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

export default async function CollectionDetailPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;

  // Collections live under UnSaid Holidays in the taxonomy
  // /collections/day-ones → ["unsaid-holidays", "day-ones"]
  // /collections/kin-keeper-month → ["unsaid-holidays", "kin-keeper-month"]
  const holidaysNode = (taxonomy as any[]).find((n: any) => n.name === "UnSaid Holidays");
  if (holidaysNode) {
    const child = holidaysNode.children.find((c: any) => c.slug === slug);
    if (child) return renderCollection([holidaysNode.slug, child.slug]);
  }

  // Also check Home & Living > Collections
  const homeNode = (taxonomy as any[]).find((n: any) => n.name === "Home & Living");
  if (homeNode) {
    const collectionsNode = homeNode.children.find((c: any) => c.name === "Collections");
    if (collectionsNode) {
      const child = collectionsNode.children.find((c: any) => c.slug === slug);
      if (child) return renderCollection([homeNode.slug, collectionsNode.slug, child.slug]);
    }
  }

  notFound();
}

export async function generateStaticParams() {
  const params: { slug: string }[] = [];
  const holidaysNode = (taxonomy as any[]).find((n: any) => n.name === "UnSaid Holidays");
  if (holidaysNode) {
    for (const c of holidaysNode.children) params.push({ slug: c.slug });
  }
  const homeNode = (taxonomy as any[]).find((n: any) => n.name === "Home & Living");
  const collectionsNode = homeNode?.children.find((c: any) => c.name === "Collections");
  if (collectionsNode) {
    for (const c of collectionsNode.children) params.push({ slug: c.slug });
  }
  return params;
}

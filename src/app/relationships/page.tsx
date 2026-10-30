import ShopApp from "@/app/shop/shop-app";
import { taxonomy } from "@/lib/taxonomy";
import { getCachedCategoryProducts } from "@/lib/catalog-cache";

const PER_PAGE = 32;

export const metadata = { title: "Relationships — UnSaid" };

export default async function RelationshipsPage() {
  const node = (taxonomy as any[]).find((n: any) => n.name === "Relationships");
  const slugs = node ? [node.slug] : [];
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

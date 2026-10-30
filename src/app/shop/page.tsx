import ShopApp from "./shop-app";
import { getCachedCategoryProducts } from "@/lib/catalog-cache";

const PER_PAGE = 32;

export default async function ShopPage() {
  const { products, total } = await getCachedCategoryProducts("", PER_PAGE, 0);
  return (
    <ShopApp
      slugs={[]}
      initialProducts={products}
      initialTotal={total}
      perPage={PER_PAGE}
    />
  );
}

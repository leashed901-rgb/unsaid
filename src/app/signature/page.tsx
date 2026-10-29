import ShopApp from "@/app/shop/shop-app";
import { getInitialProducts } from "@/lib/products-server";

export const metadata = { title: "UnSaid Signature — UnSaid" };

export default async function SignaturePage() {
  const { products, total } = await getInitialProducts([], 32).catch(() => ({ products: [], total: 0 }));
  return <ShopApp slugs={[]} initialItems={products} initialTotal={total} />;
}

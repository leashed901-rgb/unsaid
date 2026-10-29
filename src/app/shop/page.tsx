import ShopApp from "./shop-app";
import { getInitialProducts } from "@/lib/products-server";

// Render per-request (Pawz pattern) — never frozen with stale build-time data.
export const dynamic = "force-dynamic";

// Server Component — fetches products on the server (cached 5-min SWR via
// unstable_cache) and passes them as initialItems. The grid renders
// instantly with products baked into the HTML — no client-side fetch, no
// loading spinner.
export default async function ShopPage() {
  const { products, total } = await getInitialProducts([], 32).catch(() => ({ products: [], total: 0 }));
  return <ShopApp slugs={[]} initialItems={products} initialTotal={total} />;
}

/**
 * /product/[id] — premium product detail page.
 *
 * Server component. Fetches:
 *   - the `supplier_catalog_products` row by id
 *   - its variants via `fetchVariantsForProduct`
 *   - the min price computed from those variants
 *
 * Passes everything to the client `<ProductDetail>` component which owns
 * the interactive gallery, size/color selectors, quantity stepper, add-to-
 * bag wiring, and the "Things you may like" recommendations rail.
 *
 * `generateStaticParams` pre-renders the first 48 supplier products so the
 * Vercel Turbopack build stays fast.
 */

import { notFound } from "next/navigation";
import {
  createServerClient,
  fetchVariantsForProduct,
  type SupplierProduct,
  type SupplierVariant,
} from "@/lib/supabase";
import { ProductDetail } from "./product-detail";

// ── Static params ───────────────────────────────────────────
// Pre-render the first 48 supplier products. Keeps the build fast while
// still giving the common catalog a static HTML response.
export async function generateStaticParams() {
  const supabase = createServerClient();
  const { data, error } = await supabase
    .from("supplier_catalog_products")
    .select("id")
    .order("created_at", { ascending: false })
    .limit(48);

  if (error || !data) return [];
  return data.map((row) => ({ id: String(row.id) }));
}

// ── Page ────────────────────────────────────────────────────

export default async function ProductPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;

  const supabase = createServerClient();
  const { data: product, error } = await supabase
    .from("supplier_catalog_products")
    .select("*")
    .eq("id", id)
    .single();

  if (error || !product) {
    notFound();
  }

  const typedProduct = product as SupplierProduct;
  const variants = await fetchVariantsForProduct(id);

  // Min price = lowest positive variant price_snapshot.
  const prices = variants
    .map((v) => v.price_snapshot)
    .filter((p): p is number => p !== null && p > 0);
  const minPrice = prices.length ? Math.min(...prices) : null;

  return (
    <ProductDetail
      product={typedProduct}
      variants={variants}
      minPrice={minPrice}
    />
  );
}

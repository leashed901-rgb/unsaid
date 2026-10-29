import { NextRequest, NextResponse } from "next/server";
import {
  fetchCategoryByPath,
  fetchProductsByCategoryRecursive,
  fetchSupplierProducts,
  fetchMinPricesBatch,
} from "@/lib/supabase";

// GET /api/products?path=apparel/men
// Returns up to 32 supplier catalog products for the given category slug path,
// each enriched with min price / variant count / sizes / colors.
// If path is empty (shop root), returns a broad set across all categories.
export async function GET(req: NextRequest) {
  try {
  const path = req.nextUrl.searchParams.get("path") || "";
  const slugs = path.split("/").filter(Boolean);

  let rawProducts;
  let total: number;

  if (!slugs.length) {
    // Root — broad fetch across all categories
    const r = await fetchSupplierProducts({ limit: 32, offset: 0 });
    rawProducts = r.products;
    total = r.total;
  } else {
    const result = await fetchCategoryByPath(slugs);
    if (!result) {
      return NextResponse.json({ products: [], total: 0 });
    }
    const r = await fetchProductsByCategoryRecursive(result.category.id, 32, 0);
    rawProducts = r.products;
    total = r.total;
  }

  if (!rawProducts.length) {
    return NextResponse.json({ products: [], total });
  }

  const ids = rawProducts.map((p) => p.id);
  const pricing = await fetchMinPricesBatch(ids);

  const products = rawProducts.map((p) => {
    const pr = pricing.get(p.id);
    return {
      id: p.id,
      name: p.name,
      brand: p.brand_name,
      image: p.image_url || (p.images?.[0] ?? null),
      images: p.images,
      variantCount: pr?.variantCount ?? p.variant_count ?? 0,
      minPrice: pr?.minPrice ?? null,
      sizes: pr?.sizes ?? [],
      colors: pr?.colors ?? [],
    };
  });

  return NextResponse.json({ products, total });
  } catch (e) {
    // Missing Supabase env vars at runtime (Vercel dashboard needs
    // SUPABASE_URL + SUPABASE_SERVICE_ROLE_KEY set) — return empty so the
    // grid shows "No products here yet" instead of a 500.
    return NextResponse.json({ products: [], total: 0, error: "catalog-unavailable" });
  }
}

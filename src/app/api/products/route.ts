import { NextRequest, NextResponse } from "next/server";
import {
  fetchCategoryByPath,
  fetchProductsByCategoryRecursive,
  fetchSupplierProducts,
  fetchMinPricesBatch,
} from "@/lib/supabase";

// GET /api/products?path=apparel/men&page=2&perPage=32
//   &search=mug&supplier=<supplier_id>&category=<category_id>
// Returns enriched supplier catalog products for the given category slug path.
// Supports pagination for the client "Load More" (page 1 = first perPage items).
// If path is empty (shop root), returns a broad set across all categories.
// New filters (adapted contract): search (name match), supplier (supplier_id),
// category (category_id — takes precedence over path).
export async function GET(req: NextRequest) {
  try {
  const path = req.nextUrl.searchParams.get("path") || "";
  const slugs = path.split("/").filter(Boolean);
  const search = req.nextUrl.searchParams.get("search") || "";
  const supplier = req.nextUrl.searchParams.get("supplier") || "";
  const categoryId = req.nextUrl.searchParams.get("category") || "";
  const page = Math.max(1, parseInt(req.nextUrl.searchParams.get("page") || "1", 10) || 1);
  const perPage = Math.min(100, Math.max(1, parseInt(req.nextUrl.searchParams.get("perPage") || "32", 10) || 32));
  const offset = (page - 1) * perPage;

  let rawProducts;
  let total: number;

  if (categoryId) {
    // Direct category filter (takes precedence over path).
    const r = await fetchProductsByCategoryRecursive(categoryId, perPage, offset, { search, supplier });
    rawProducts = r.products;
    total = r.total;
  } else if (!slugs.length) {
    // Root — broad fetch across all categories
    const r = await fetchSupplierProducts({ limit: perPage, offset, search, supplier });
    rawProducts = r.products;
    total = r.total;
  } else {
    const result = await fetchCategoryByPath(slugs);
    if (!result) {
      return NextResponse.json({ products: [], total: 0 });
    }
    const r = await fetchProductsByCategoryRecursive(result.category.id, perPage, offset);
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

import { NextRequest, NextResponse } from "next/server";
import {
  createServerClient,
  fetchMinPricesBatch,
  fetchSupplierProducts,
} from "@/lib/supabase";
import { requireAdmin } from "@/lib/admin/gate";
import { classifyKind, KIND_TO_PRODUCT_TYPE_FALLBACK } from "@/lib/fabric/catalog-shared";

export const dynamic = "force-dynamic";

/**
 * GET /api/admin/studio/catalog — the Product Library (architecture
 * doc §9): server-side search + filters + pagination over the 20k-row
 * supplier catalog. The studio is product-first: a design starts by
 * choosing one of these real catalog products.
 *
 * Query: search, supplier (supplier_id), category (category_id),
 * limit (<=100), offset.
 */
export async function GET(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  try {
    const { searchParams } = new URL(req.url);
    const search = searchParams.get("search") ?? undefined;
    const supplier = searchParams.get("supplier") ?? undefined;
    const categoryId = searchParams.get("category") ?? undefined;
    const limit = Math.min(parseInt(searchParams.get("limit") ?? "24", 10) || 24, 100);
    const offset = Math.max(parseInt(searchParams.get("offset") ?? "0", 10) || 0, 0);

    const { products, total } = await fetchSupplierProducts({
      search,
      supplier,
      categoryId,
      limit,
      offset,
    });

    const prices = await fetchMinPricesBatch(products.map((p) => p.id));

    const db = createServerClient();
    const { data: suppliers } = await db
      .from("suppliers")
      .select("id, name, slug");
    const supplierById = new Map((suppliers ?? []).map((s: any) => [s.id, s]));

    return NextResponse.json({
      total,
      products: products.map((p) => {
        const kind = classifyKind(p.name);
        const pricing = prices.get(p.id);
        return {
          id: p.id,
          name: p.name,
          brand_name: p.brand_name,
          supplier_id: p.supplier_id,
          supplier_name: supplierById.get(p.supplier_id)?.name ?? null,
          supplier_slug: supplierById.get(p.supplier_id)?.slug ?? null,
          category_id: p.category_id,
          image_url: p.image_url,
          variant_count: p.variant_count,
          kind,
          productType: KIND_TO_PRODUCT_TYPE_FALLBACK[kind],
          minPrice: pricing?.minPrice ?? null,
          sizes: pricing?.sizes ?? [],
          colors: pricing?.colors ?? [],
        };
      }),
    });
  } catch (e: any) {
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}

import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import type { BuilderDesign } from "@/lib/collection-builder";
import { requireAdminApi } from "@/lib/admin/gate";

export const dynamic = "force-dynamic";

/**
 * GET /api/admin/collections/builder/designs?q=&limit=&offset=
 *
 * Lists designs with their supplier resolved through
 * designs.supplier_catalog_product_id → supplier_catalog_products →
 * suppliers. Powers the collection builder's design picker.
 */
export async function GET(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const supabase = createServerClient();
    const { searchParams } = new URL(req.url);
    const q = (searchParams.get("q") ?? "").trim();
    const limit = Math.min(parseInt(searchParams.get("limit") ?? "48", 10) || 48, 200);
    const offset = parseInt(searchParams.get("offset") ?? "0", 10) || 0;

    let query = supabase
      .from("designs")
      .select(
        `
        id, name, status, supplier_catalog_product_id, updated_at,
        supplier_catalog_products (
          id, name, supplier_id, category_id, image_url,
          suppliers ( id, name, slug )
        )
      `,
        { count: "exact" },
      )
      .order("updated_at", { ascending: false })
      .range(offset, offset + limit - 1);

    if (q) {
      query = query.ilike("name", `%${q}%`);
    }

    const { data, error, count } = await query;
    if (error) throw error;

    const designs: BuilderDesign[] = (data ?? []).map((d: any) => {
      const cp = d.supplier_catalog_products;
      const s = cp?.suppliers;
      return {
        id: d.id,
        name: d.name,
        status: d.status,
        supplier_catalog_product_id: d.supplier_catalog_product_id,
        supplier_id: s?.id ?? cp?.supplier_id ?? null,
        supplier_name: s?.name ?? null,
        supplier_slug: s?.slug ?? null,
        catalog_product_name: cp?.name ?? null,
        catalog_category_id: cp?.category_id ?? null,
        image_url: cp?.image_url ?? null,
        updated_at: d.updated_at,
      };
    });

    return NextResponse.json({ designs, total: count ?? designs.length });
  } catch (e: any) {
    return NextResponse.json(
      { error: e?.message ?? "Failed to load designs" },
      { status: 500 },
    );
  }
}

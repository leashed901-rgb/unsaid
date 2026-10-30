import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import {
import { requireAdminApi } from "@/lib/admin/gate";
  buildConflictReport,
  type BuilderDesign,
} from "@/lib/collection-builder";

export const dynamic = "force-dynamic";

/**
 * POST /api/admin/collections/builder/conflicts
 * Body: { designIds: string[] }
 *
 * Returns the supplier conflict report for the selected designs:
 * which supplier each design ships from, whether they span multiple
 * suppliers, and any designs with no resolvable supplier.
 */
export async function POST(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const supabase = createServerClient();
    const body = await req.json();
    const designIds: string[] = body?.designIds ?? [];

    if (!designIds.length) {
      return NextResponse.json({
        hasConflict: false,
        supplierCount: 0,
        groups: [],
        unknownSupplier: [],
      });
    }

    const { data, error } = await supabase
      .from("designs")
      .select(
        `
        id, name, status, supplier_catalog_product_id, updated_at,
        supplier_catalog_products (
          id, name, supplier_id, category_id, image_url,
          suppliers ( id, name, slug )
        )
      `,
      )
      .in("id", designIds);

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

    return NextResponse.json(buildConflictReport(designs));
  } catch (e: any) {
    return NextResponse.json(
      { error: e?.message ?? "Failed to check supplier conflicts" },
      { status: 500 },
    );
  }
}

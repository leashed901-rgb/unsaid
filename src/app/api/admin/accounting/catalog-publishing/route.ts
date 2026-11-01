import { NextRequest, NextResponse } from "next/server";
import { resolveTenantId } from "@/lib/admin-api";
import { requireModuleApi } from "@/lib/admin/gate";
import { pgQuery } from "@/lib/pg";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// GET /api/admin/accounting/catalog-publishing
//
// Product Design & Publishing (owner's product_design_publishing.html)
// — the accounting-side view: every design publication the studio has
// made, with the product it sells as, the retail price, the supplier
// behind it and that supplier's catalog cost, so the margin on each
// published design is visible. Sources: design_publications →
// designs → product_variants/products, and the design's supplier
// catalog product → suppliers + supplier_catalog_variants snapshots.

export async function GET(req: NextRequest) {
  const gate = await requireModuleApi("accounting", "read");
  if (gate) return gate;
  try {
    const tenant = resolveTenantId(req);
    const rows = await pgQuery<{
      id: string; status: string | null; published_at: string | null; created_at: string;
      design_name: string | null; design_retail: string | null;
      product_name: string | null; variant_sku: string | null; variant_price: string | null;
      collection_name: string | null; supplier_name: string | null;
      catalog_name: string | null; supplier_cost: string | null;
    }>(
      `SELECT pub.id::text AS id, pub.status, pub.published_at::text AS published_at,
              pub.created_at::text AS created_at,
              COALESCE(d.product_title, d.name) AS design_name,
              d.retail_price::text AS design_retail,
              p.name AS product_name, pv.sku AS variant_sku, pv.price::text AS variant_price,
              col.name AS collection_name,
              s.name AS supplier_name, scp.name AS catalog_name,
              (SELECT AVG(price_snapshot)::text FROM public.supplier_catalog_variants
                WHERE supplier_catalog_product_id = scp.id AND price_snapshot IS NOT NULL) AS supplier_cost
         FROM public.design_publications pub
         LEFT JOIN public.designs d ON d.id = pub.design_id
         LEFT JOIN public.product_variants pv ON pv.id = pub.product_variant_id
         LEFT JOIN public.products p ON p.id = pv.product_id
         LEFT JOIN public.collections col ON col.id = pub.collection_id
         LEFT JOIN public.supplier_catalog_products scp ON scp.id = d.supplier_catalog_product_id
         LEFT JOIN public.suppliers s ON s.id = scp.supplier_id
        WHERE pub.tenant_id = $1
        ORDER BY pub.published_at DESC NULLS LAST, pub.created_at DESC
        LIMIT 500`,
      [tenant],
    );
    const totals = await pgQuery<{ designs: number; with_print_file: number }>(
      `SELECT COUNT(*)::int AS designs,
              COUNT(*) FILTER (WHERE print_file_path IS NOT NULL)::int AS with_print_file
         FROM public.designs WHERE tenant_id = $1`,
      [tenant],
    );
    return NextResponse.json({
      publications: rows.map((r) => {
        const retail = r.variant_price != null ? Number(r.variant_price) : r.design_retail != null ? Number(r.design_retail) : null;
        const cost = r.supplier_cost != null ? Number(r.supplier_cost) : null;
        return {
          id: r.id,
          status: r.status || "draft",
          publishedAt: r.published_at,
          designName: r.design_name || "Untitled design",
          productName: r.product_name,
          variantSku: r.variant_sku,
          collectionName: r.collection_name,
          supplierName: r.supplier_name,
          catalogName: r.catalog_name,
          retail,
          supplierCost: cost,
          margin: retail != null && retail > 0 && cost != null ? (retail - cost) / retail : null,
        };
      }),
      totals: { designs: Number(totals[0]?.designs || 0), withPrintFile: Number(totals[0]?.with_print_file || 0) },
    });
  } catch (e: any) {
    console.error("[GET /api/admin/accounting/catalog-publishing]", e);
    return NextResponse.json({ error: e?.message || "Failed to load publishing" }, { status: 500 });
  }
}

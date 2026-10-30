import { NextRequest, NextResponse } from "next/server";
import { createServerClient, fetchVariantsForProduct } from "@/lib/supabase";
import { requireAdmin } from "@/lib/admin/gate";
import { resolveTemplate } from "@/lib/fabric/templates";

export const dynamic = "force-dynamic";

/**
 * GET /api/admin/studio/catalog/[id] — one catalog product with its
 * variants and the RESOLVED template: real print dimensions from the
 * variants' print_specs, stage guide zones, surfaces, mockup. This is
 * what the editor loads when a product is chosen — the template is the
 * supplier's, not a hardcoded silhouette label.
 */
export async function GET(
  _req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  try {
    const { id } = await params;
    const db = createServerClient();
    // No PostgREST embeds on supplier_catalog_products: the table has
    // more than one FK to suppliers, so embedding is ambiguous
    // (PGRST201). Supplier/category are fetched as separate lookups.
    const { data: product, error } = await db
      .from("supplier_catalog_products")
      .select("*")
      .eq("id", id)
      .single();
    if (error || !product) {
      return NextResponse.json({ error: "Catalog product not found" }, { status: 404 });
    }
    const { data: supplier } = await db
      .from("suppliers")
      .select("id, name, slug")
      .eq("id", product.supplier_id)
      .single();
    const { data: category } = product.category_id
      ? await db
          .from("categories")
          .select("id, name, slug")
          .eq("id", product.category_id)
          .single()
      : { data: null };

    const variants = await fetchVariantsForProduct(id);
    const template = resolveTemplate(
      { name: product.name, image_url: product.image_url },
      variants,
    );

    return NextResponse.json({
      product: {
        id: product.id,
        name: product.name,
        brand_name: product.brand_name,
        supplier_id: product.supplier_id,
        supplier_name: supplier?.name ?? null,
        supplier_slug: supplier?.slug ?? null,
        category_id: product.category_id,
        category_name: category?.name ?? null,
        image_url: product.image_url,
        images: product.images,
      },
      variants: variants.map((v) => ({
        id: v.id,
        external_id: v.external_id,
        name: v.name,
        size: v.size,
        color: v.color,
        price_snapshot: v.price_snapshot,
        has_print_specs: Boolean(v.print_specs),
      })),
      template,
    });
  } catch (e: any) {
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}

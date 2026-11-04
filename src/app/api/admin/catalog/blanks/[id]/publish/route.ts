import type { NextRequest } from "next/server";
import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { renderAssetUrl } from "@/lib/fabric/blanks";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/**
 * POST /api/admin/catalog/blanks/[id]/publish { designId }
 * The review approval from the play, as one action:
 *  1. the batch's front renders (one per color) become the product's
 *     gallery — design_publications rows point at OUR renders, never a
 *     supplier URL;
 *  2. the blank's lifecycle walks designed → ready (the approval);
 *  3. visibility flips through apply_bulk's publish, whose guard now
 *     requires lifecycle = ready AND render_ready.
 */
export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const body = (await req.json().catch(() => ({}))) as { designId?: string };
  if (!body.designId) {
    return NextResponse.json({ error: "Pick a design first." }, { status: 400 });
  }
  const sb = createServerClient();

  const { data: design } = await sb
    .from("designs")
    .select("id, tenant_id")
    .eq("id", body.designId)
    .single();
  if (!design) return NextResponse.json({ error: "Design not found." }, { status: 404 });

  const { data: frontRenders } = await sb
    .from("renders")
    .select("color, storage_path")
    .eq("blank_id", id)
    .eq("design_id", body.designId)
    .eq("purpose", "publish")
    .eq("status", "rendered")
    .eq("view", "front");
  if (!frontRenders?.length) {
    return NextResponse.json(
      { error: "No finished renders for this design on this blank yet — generate them first." },
      { status: 422 }
    );
  }

  // Variants of each rendered color, across every supplier product
  // linked to the blank (the design is offer-agnostic; the offer is
  // picked at order time).
  const { data: products } = await sb
    .from("supplier_catalog_products")
    .select("id")
    .eq("canonical_product_id", id);
  const productIds = (products ?? []).map((p) => p.id);
  let publications = 0;
  let writeError: string | null = null;
  for (const r of frontRenders) {
    const url = renderAssetUrl(r.storage_path);
    if (!url || !r.color) continue;
    const { data: variants } = await sb
      .from("supplier_catalog_variants")
      .select("id")
      .in("supplier_catalog_product_id", productIds)
      .eq("color", r.color);
    for (const v of variants ?? []) {
      const { data: existing } = await sb
        .from("design_publications")
        .select("id")
        .eq("design_id", body.designId)
        .eq("product_variant_id", v.id)
        .limit(1);
      if (existing?.length) {
        const { error } = await sb
          .from("design_publications")
          .update({ mockup_url: url, status: "published", published_at: new Date().toISOString() })
          .eq("id", existing[0].id);
        if (error) { writeError = error.message; break; }
      } else {
        const { error } = await sb.from("design_publications").insert({
          tenant_id: design.tenant_id,
          design_id: body.designId,
          product_variant_id: v.id,
          status: "published",
          mockup_url: url,
          published_at: new Date().toISOString(),
        });
        if (error) { writeError = error.message; break; }
      }
      publications++;
    }
    if (writeError) break;
  }
  if (writeError) {
    return NextResponse.json(
      { error: `Publishing the gallery failed partway (${publications} written): ${writeError}` },
      { status: 502 }
    );
  }
  if (!publications) {
    return NextResponse.json(
      { error: "The renders exist, but no variants match their colors on this blank's supplier products." },
      { status: 422 }
    );
  }

  await sb.from("canonical_products").update({ lifecycle: "designed" }).eq("id", id).in("lifecycle", ["imported", "categorized"]);
  await sb.from("canonical_products").update({ lifecycle: "ready" }).eq("id", id).eq("lifecycle", "designed");
  const { data: bulk, error: bulkErr } = await sb.rpc("apply_bulk", {
    r: { field: "id", op: "eq", value: id },
    action: "publish",
    params: {},
    dry_run: false,
    actor: "admin-ui",
  });
  if (bulkErr) {
    return NextResponse.json(
      { error: "Gallery written, but the publish step failed — the blank may not be render-ready." },
      { status: 502 }
    );
  }
  return NextResponse.json({ publications, publish: bulk });
}

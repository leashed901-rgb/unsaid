/**
 * /api/admin/products/[id]
 *
 * Adapted from allaboutpawz `[id]/route.ts` (adminGet + adminUpdate +
 * adminDelete pattern), married to the UnSaid `products` table.
 *
 * GET    — product detail with variants.
 * PATCH  — update. Body: { name?, slug?, description?, category_id?,
 *          brand_id?, status? }. status must be draft|published|archived.
 * DELETE — archives (status=archived), never hard-deletes, per Kim's rule
 *          "don't delete another motherfucking thing". Pass ?hard=true for
 *          a true delete (still requires explicit opt-in).
 */
import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const TENANT_ID = getTenantId();
const STATUSES = ["draft", "published", "archived"] as const;

export async function GET(
  _req: NextRequest,
  ctx: { params: Promise<{ id: string }> }
) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const { id } = await ctx.params;
    const supabase = createServerClient();
    const { data: product, error } = await supabase
      .from("products")
      .select("id, name, slug, description, status, category_id, brand_id, created_at")
      .eq("id", id)
      .eq("tenant_id", TENANT_ID)
      .single();
    if (error || !product) {
      return NextResponse.json({ error: "Product not found" }, { status: 404 });
    }
    const { data: variants } = await supabase
      .from("product_variants")
      .select("id, sku, size, color, price, compare_at_price, is_active, created_at")
      .eq("product_id", id)
      .eq("tenant_id", TENANT_ID)
      .order("created_at", { ascending: true });
    return NextResponse.json({ product, variants: variants ?? [] });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to load product" },
      { status: 500 }
    );
  }
}

export async function PATCH(
  req: NextRequest,
  ctx: { params: Promise<{ id: string }> }
) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const { id } = await ctx.params;
    const supabase = createServerClient();
    const body = await req.json().catch(() => ({}));

    const patch: Record<string, unknown> = {};
    if (typeof body?.name === "string" && body.name.trim()) patch.name = body.name.trim();
    if (typeof body?.slug === "string" && body.slug.trim()) patch.slug = body.slug.trim();
    if (body?.description !== undefined) patch.description = body.description ?? null;
    if (body?.category_id !== undefined) patch.category_id = body.category_id ?? null;
    if (body?.brand_id !== undefined) patch.brand_id = body.brand_id ?? null;
    if (body?.status !== undefined) {
      if (!STATUSES.includes(body.status)) {
        return NextResponse.json(
          { error: `status must be one of: ${STATUSES.join(", ")}` },
          { status: 400 }
        );
      }
      patch.status = body.status;
    }
    if (!Object.keys(patch).length) {
      return NextResponse.json({ error: "Nothing to update" }, { status: 400 });
    }

    const { data, error } = await supabase
      .from("products")
      .update(patch)
      .eq("id", id)
      .eq("tenant_id", TENANT_ID)
      .select("id, name, slug, description, status, category_id, brand_id")
      .single();
    if (error || !data) {
      return NextResponse.json({ error: "Product not found" }, { status: 404 });
    }
    return NextResponse.json({ ok: true, product: data });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to update product" },
      { status: 500 }
    );
  }
}

export async function DELETE(
  req: NextRequest,
  ctx: { params: Promise<{ id: string }> }
) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const { id } = await ctx.params;
    const supabase = createServerClient();
    const hard = req.nextUrl.searchParams.get("hard") === "true";

    if (hard) {
      const { error } = await supabase
        .from("products")
        .delete()
        .eq("id", id)
        .eq("tenant_id", TENANT_ID);
      if (error) throw error;
      return NextResponse.json({ ok: true, deleted: true });
    }

    // Default: archive, don't destroy.
    const { data, error } = await supabase
      .from("products")
      .update({ status: "archived" })
      .eq("id", id)
      .eq("tenant_id", TENANT_ID)
      .select("id, status")
      .single();
    if (error || !data) {
      return NextResponse.json({ error: "Product not found" }, { status: 404 });
    }
    return NextResponse.json({ ok: true, archived: true, product: data });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to delete product" },
      { status: 500 }
    );
  }
}

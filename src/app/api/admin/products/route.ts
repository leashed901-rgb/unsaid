/**
 * /api/admin/products
 *
 * Adapted from allaboutpawz `admin/inventory/products/route.ts`
 * (adminList + adminCreate pattern), married to the UnSaid `products` table.
 *
 * GET  — list admin products. Query params:
 *        ?search=  (matches name, slug)
 *        ?status=  draft|published|archived
 *        ?category= (category_id)
 *        ?page=1&perPage=48
 * POST — create a product (always starts as draft).
 *        Body: { name, description?, category_id?, slug?, brand_id? }
 */
import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const TENANT_ID = getTenantId();

function slugify(name: string): string {
  return (
    name
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
      .slice(0, 80) || "product"
  );
}

export async function GET(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const supabase = createServerClient();
    const sp = req.nextUrl.searchParams;
    const search = sp.get("search") || "";
    const status = sp.get("status") || "";
    const category = sp.get("category") || "";
    const page = Math.max(1, parseInt(sp.get("page") || "1", 10) || 1);
    const perPage = Math.min(200, Math.max(1, parseInt(sp.get("perPage") || "48", 10) || 48));
    const offset = (page - 1) * perPage;

    let q = supabase
      .from("products")
      .select("id, name, slug, description, status, category_id, brand_id, created_at", { count: "exact" })
      .eq("tenant_id", TENANT_ID)
      .order("created_at", { ascending: false })
      .range(offset, offset + perPage - 1);

    if (search) q = q.or(`name.ilike.%${search}%,slug.ilike.%${search}%`);
    if (status) q = q.eq("status", status);
    if (category) q = q.eq("category_id", category);

    const { data, error, count } = await q;
    if (error) throw error;
    return NextResponse.json({ products: data ?? [], total: count ?? 0, page, perPage });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to list products" },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const supabase = createServerClient();
    const body = await req.json().catch(() => ({}));
    const name: string = (body?.name ?? "").trim();
    if (!name) return NextResponse.json({ error: "name is required" }, { status: 400 });

    // Unique slug
    let slug = (body?.slug ?? "").trim() || slugify(name);
    const { data: taken } = await supabase
      .from("products")
      .select("id")
      .eq("slug", slug)
      .eq("tenant_id", TENANT_ID)
      .limit(1);
    if (taken?.length) slug = `${slug}-${Date.now().toString(36)}`;

    const { data: created, error } = await supabase
      .from("products")
      .insert({
        id: crypto.randomUUID(),
        tenant_id: TENANT_ID,
        name,
        slug,
        description: body?.description ?? null,
        category_id: body?.category_id ?? null,
        brand_id: body?.brand_id ?? null,
        status: "draft",
      })
      .select("id, name, slug, description, status, category_id, created_at")
      .single();
    if (error) throw error;

    return NextResponse.json({ ok: true, product: created }, { status: 201 });
  } catch (e: unknown) {
    return NextResponse.json(
      { error: e instanceof Error ? e.message : "Failed to create product" },
      { status: 500 }
    );
  }
}

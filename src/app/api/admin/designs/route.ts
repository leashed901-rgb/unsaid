import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { requireAdminApi } from "@/lib/admin/gate";

export const dynamic = "force-dynamic";

/** POST /api/admin/designs — save a studio design to Supabase, optionally linked to a product */
export async function POST(req: NextRequest) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const body = await req.json();
    const { name, canvas_state, product_id, supplier_catalog_product_id } = body;
    if (!name) {
      return NextResponse.json({ error: "name is required" }, { status: 400 });
    }
    const db = createServerClient();
    const { data, error } = await db
      .from("designs")
      .insert({
        name,
        canvas_state: canvas_state || {},
        status: "draft",
        supplier_catalog_product_id: supplier_catalog_product_id || null,
      })
      .select("id")
      .single();
    if (error) throw error;

    // Link design to product via design_publications if a product was given
    if (product_id) {
      await db.from("design_publications").insert({
        design_id: data.id,
        product_id,
        status: "draft",
      });
    }

    return NextResponse.json({ ok: true, design_id: data.id });
  } catch (e: any) {
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}

/** GET /api/admin/designs — list designs */
export async function GET() {
  const gate = await requireAdminApi();
  if (gate) return gate;
  try {
    const db = createServerClient();
    const { data, error } = await db
      .from("designs")
      .select("id, name, status, created_at")
      .order("created_at", { ascending: false })
      .limit(100);
    if (error) throw error;
    return NextResponse.json({ designs: data });
  } catch (e: any) {
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}

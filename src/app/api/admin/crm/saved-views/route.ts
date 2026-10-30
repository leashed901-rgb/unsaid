import { NextResponse } from "next/server";
import { requireCrmAdmin } from "@/lib/admin/gate";
import { getDb, getTenantId } from "@/lib/crm/data";

export const dynamic = "force-dynamic";

/**
 * Tree 1.2 Filters > Saved Views — per signed-in admin, stored in
 * crm_saved_views (migration 20261030090000). Until that migration is
 * applied the queries fail and the SavedViews component falls back to its
 * previous per-browser localStorage copy, so nothing breaks in between.
 */
export async function GET(req: Request) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const db = getDb();
  const { data, error } = await db
    .from("crm_saved_views")
    .select("name, query")
    .eq("user_id", gate.admin.userId)
    .order("created_at", { ascending: true });
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ views: data || [] });
}

export async function POST(req: Request) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const body = await req.json().catch(() => null);
  const name = (body?.name as string | undefined)?.trim();
  const query = body?.query as string | undefined;
  if (!name || typeof query !== "string") {
    return NextResponse.json({ error: "name and query are required." }, { status: 400 });
  }
  const db = getDb();
  const tenantId = await getTenantId(db);
  const { error } = await db
    .from("crm_saved_views")
    .upsert(
      { tenant_id: tenantId, user_id: gate.admin.userId, name, query },
      { onConflict: "user_id,name" }
    );
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}

export async function DELETE(req: Request) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const name = new URL(req.url).searchParams.get("name");
  if (!name) return NextResponse.json({ error: "name is required." }, { status: 400 });
  const db = getDb();
  const { error } = await db
    .from("crm_saved_views")
    .delete()
    .eq("user_id", gate.admin.userId)
    .eq("name", name);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}

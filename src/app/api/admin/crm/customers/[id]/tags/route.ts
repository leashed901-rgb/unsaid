import { NextResponse } from "next/server";
import { requireCrmAdmin } from "@/lib/admin/gate";
import { getDb, getTenantId } from "@/lib/crm/data";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const { id } = await params;
  const body = await req.json().catch(() => null);
  const db = getDb();
  const tenantId = await getTenantId(db);

  let tagId: string | null = body?.tag_id || null;
  if (!tagId && body?.name?.trim()) {
    const name = body.name.trim();
    const slug = name.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/(^-|-$)/g, "");
    const { data: existing } = await db
      .from("crm_tags")
      .select("id")
      .eq("tenant_id", tenantId)
      .eq("entity_type", "customer")
      .eq("slug", slug)
      .maybeSingle();
    if (existing) tagId = (existing as { id: string }).id;
    else {
      const { data: created, error } = await db
        .from("crm_tags")
        .insert({ tenant_id: tenantId, entity_type: "customer", name, slug, color: body.color || "#7258e8" })
        .select("id")
        .single();
      if (error) return NextResponse.json({ error: error.message }, { status: 500 });
      tagId = (created as { id: string }).id;
    }
  }
  if (!tagId) return NextResponse.json({ error: "tag_id or name is required." }, { status: 400 });

  const { error } = await db
    .from("crm_customer_tag_assignments")
    .upsert({ tenant_id: tenantId, customer_id: id, tag_id: tagId }, { onConflict: "customer_id,tag_id" });
  if (error) {
    // Assignment table may key uniqueness differently — fall back to a plain insert guarded by a read.
    const { data: dup } = await db
      .from("crm_customer_tag_assignments")
      .select("id")
      .eq("customer_id", id)
      .eq("tag_id", tagId)
      .maybeSingle();
    if (!dup) {
      const retry = await db.from("crm_customer_tag_assignments").insert({ tenant_id: tenantId, customer_id: id, tag_id: tagId });
      if (retry.error) return NextResponse.json({ error: retry.error.message }, { status: 500 });
    }
  }
  await db.from("crm_customer_tags").upsert(
    { tenant_id: tenantId, customer_id: id, tag_id: tagId },
    { onConflict: "tenant_id,customer_id,tag_id", ignoreDuplicates: true }
  );
  return NextResponse.json({ ok: true, tag_id: tagId }, { status: 201 });
}

export async function DELETE(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireCrmAdmin(req);
  if ("response" in gate) return gate.response;
  const { id } = await params;
  const tagId = new URL(req.url).searchParams.get("tag_id");
  if (!tagId) return NextResponse.json({ error: "tag_id is required." }, { status: 400 });
  const db = getDb();
  await db.from("crm_customer_tag_assignments").delete().eq("customer_id", id).eq("tag_id", tagId);
  await db.from("crm_customer_tags").delete().eq("customer_id", id).eq("tag_id", tagId);
  return NextResponse.json({ ok: true });
}

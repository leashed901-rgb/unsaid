import { NextRequest, NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin/gate";
import { createPayloadClient } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/**
 * POST /api/admin/website/nav — add a header or footer nav item to
 * Payload's nav tables (admin only). Body: { section: "header" |
 * "footer", label, url, new_tab? }. The item is appended after the
 * current last item of the singleton header/footer row.
 * DELETE ?section=header|footer&id= — remove a nav item.
 */
async function parentId(db: ReturnType<typeof createPayloadClient>, section: "header" | "footer"): Promise<number | null> {
  const table = section === "header" ? "header" : "footer";
  const { data } = await db.from(table).select("id").order("id").limit(1);
  return data?.[0]?.id ?? null;
}

export async function POST(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const body = await req.json().catch(() => null);
  const section = body?.section === "footer" ? "footer" : body?.section === "header" ? "header" : null;
  const label = typeof body?.label === "string" ? body.label.trim() : "";
  const url = typeof body?.url === "string" ? body.url.trim() : "";
  if (!section || !label || !url || url.includes(" ")) {
    return NextResponse.json({ error: "section (header/footer), label and url are required" }, { status: 400 });
  }
  const db = createPayloadClient();
  const pid = await parentId(db, section);
  if (pid === null) return NextResponse.json({ error: `No Payload ${section} row exists yet — create it in the Payload admin first` }, { status: 409 });
  const table = section === "header" ? "header_nav_items" : "footer_nav_items";
  const { data: existing } = await db.from(table).select("_order").eq("_parent_id", pid).order("_order", { ascending: false }).limit(1);
  const order = (existing?.[0]?._order ?? 0) + 1;
  const { data, error } = await db
    .from(table)
    .insert({ _parent_id: pid, _order: order, link_type: "custom", link_label: label, link_url: url, link_new_tab: body?.new_tab === true })
    .select()
    .single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ item: data }, { status: 201 });
}

export async function DELETE(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const section = req.nextUrl.searchParams.get("section");
  const id = req.nextUrl.searchParams.get("id");
  if ((section !== "header" && section !== "footer") || !id) {
    return NextResponse.json({ error: "section=header|footer and id are required" }, { status: 400 });
  }
  const table = section === "header" ? "header_nav_items" : "footer_nav_items";
  const { error } = await createPayloadClient().from(table).delete().eq("id", id);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ deleted: true });
}

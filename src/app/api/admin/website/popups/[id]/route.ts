import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { requireAdmin } from "@/lib/admin/gate";
import { parsePopup, unpublishOthers } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** GET /api/admin/website/popups/[id] — one pop-up (admin only). */
export async function GET(_req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const { data, error } = await createServerClient().from("website_popups").select("*").eq("id", id).single();
  if (error || !data) return NextResponse.json({ error: "Pop-up not found" }, { status: 404 });
  return NextResponse.json({ popup: data });
}

/** PATCH /api/admin/website/popups/[id] — edit / publish / unpublish. */
export async function PATCH(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const body = await req.json().catch(() => null);
  const { errors, data } = parsePopup(body);
  if (!data) return NextResponse.json({ errors }, { status: 400 });
  const db = createServerClient();
  if (data.status === "published") {
    await unpublishOthers(db, "website_popups", String(data.placement), id);
  }
  const { data: row, error } = await db.from("website_popups").update(data).eq("id", id).select().single();
  if (error || !row) return NextResponse.json({ error: error?.message ?? "Pop-up not found" }, { status: error ? 500 : 404 });
  return NextResponse.json({ popup: row });
}

/** DELETE /api/admin/website/popups/[id] — remove a pop-up. */
export async function DELETE(_req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const { error } = await createServerClient().from("website_popups").delete().eq("id", id);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ deleted: true });
}

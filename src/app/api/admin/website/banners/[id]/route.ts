import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { requireAdmin } from "@/lib/admin/gate";
import { parseBanner, unpublishOthers } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** GET /api/admin/website/banners/[id] — one banner (admin only). */
export async function GET(_req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const { data, error } = await createServerClient().from("website_banners").select("*").eq("id", id).single();
  if (error || !data) return NextResponse.json({ error: "Banner not found" }, { status: 404 });
  return NextResponse.json({ banner: data });
}

/** PATCH /api/admin/website/banners/[id] — edit / publish / unpublish. */
export async function PATCH(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const body = await req.json().catch(() => null);
  const { errors, data } = parseBanner(body);
  if (!data) return NextResponse.json({ errors }, { status: 400 });
  const db = createServerClient();
  if (data.status === "published") {
    await unpublishOthers(db, "website_banners", String(data.placement), id);
  }
  const { data: row, error } = await db.from("website_banners").update(data).eq("id", id).select().single();
  if (error || !row) return NextResponse.json({ error: error?.message ?? "Banner not found" }, { status: error ? 500 : 404 });
  return NextResponse.json({ banner: row });
}

/** DELETE /api/admin/website/banners/[id] — remove a banner. */
export async function DELETE(_req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { id } = await params;
  const { error } = await createServerClient().from("website_banners").delete().eq("id", id);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ deleted: true });
}

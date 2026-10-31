import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { requireAdmin } from "@/lib/admin/gate";
import { parseBanner, unpublishOthers } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** GET /api/admin/website/banners — list banners (admin only). */
export async function GET(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const placement = req.nextUrl.searchParams.get("placement");
  const status = req.nextUrl.searchParams.get("status");
  const db = createServerClient();
  let q = db.from("website_banners").select("*").order("updated_at", { ascending: false }).limit(500);
  if (placement) q = q.eq("placement", placement);
  if (status) q = q.eq("status", status);
  const { data, error } = await q;
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ banners: data ?? [] });
}

/** POST /api/admin/website/banners — create a banner (admin only). */
export async function POST(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const body = await req.json().catch(() => null);
  const { errors, data } = parseBanner(body);
  if (!data) return NextResponse.json({ errors }, { status: 400 });
  const db = createServerClient();
  if (data.status === "published") {
    await unpublishOthers(db, "website_banners", String(data.placement));
  }
  const { data: row, error } = await db
    .from("website_banners")
    .insert({ ...data, created_by: gate.context?.email ?? null })
    .select()
    .single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ banner: row }, { status: 201 });
}

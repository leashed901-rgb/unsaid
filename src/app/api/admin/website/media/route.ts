import { NextRequest, NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin/gate";
import { createPayloadClient } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/**
 * GET /api/admin/website/media — Payload media rows, newest first.
 * POST /api/admin/website/media — record an already-uploaded image as
 * Payload media (admin only). Body: { url, alt?, filename? }. The
 * upload itself goes through /api/admin/website/image (which stores
 * bytes in the design-files bucket) or the Pollinations generation
 * route — this route records the media row so the Payload media
 * library and the banner/pop-up pickers see the same images. Nothing
 * here is ever hotlinked: the URL must be one of this project's
 * Supabase storage URLs.
 */
export async function GET() {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const { data, error } = await createPayloadClient()
    .from("media")
    .select("id, filename, url, alt, mime_type, width, height, created_at")
    .order("created_at", { ascending: false })
    .limit(200);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ media: data ?? [] });
}

export async function POST(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const body = await req.json().catch(() => null);
  const url = typeof body?.url === "string" ? body.url.trim() : "";
  const base = (process.env.NEXT_PUBLIC_SUPABASE_URL ?? "").replace(/\/$/, "");
  if (!url || (base && !url.startsWith(base + "/storage/"))) {
    return NextResponse.json({ error: "url must be a Supabase storage URL from this project" }, { status: 400 });
  }
  const filename = typeof body?.filename === "string" && body.filename ? body.filename : url.split("/").pop() ?? "image";
  const { data, error } = await createPayloadClient()
    .from("media")
    .insert({ url, filename, alt: typeof body?.alt === "string" ? body.alt : null })
    .select()
    .single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ media: data }, { status: 201 });
}

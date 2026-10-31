import { NextRequest, NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin/gate";
import { createPayloadClient } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/**
 * POST /api/admin/website/redirects — add a redirect to Payload's
 * redirects table (admin only). Body: { from: "/old-path", to_url:
 * "/new-path" }. `from` must be a root-relative path; the target is a
 * root-relative path or an https URL. Payload's to_type enum is
 * reference|custom — admin-created redirects are always custom.
 * DELETE ?id= — remove a redirect.
 */
export async function POST(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const body = await req.json().catch(() => null);
  const from = typeof body?.from === "string" ? body.from.trim() : "";
  const to_url = typeof body?.to_url === "string" ? body.to_url.trim() : "";
  if (!from.startsWith("/") || from.includes(" ") || !to_url || to_url.includes(" ")) {
    return NextResponse.json({ error: "from must be a path like /old-page and to_url a path or https URL" }, { status: 400 });
  }
  const db = createPayloadClient();
  const { data, error } = await db.from("redirects").insert({ from, to_type: "custom", to_url }).select().single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ redirect: data }, { status: 201 });
}

export async function DELETE(req: NextRequest) {
  const gate = await requireAdmin();
  if (gate.error) return gate.error;
  const id = req.nextUrl.searchParams.get("id");
  if (!id) return NextResponse.json({ error: "id is required" }, { status: 400 });
  const { error } = await createPayloadClient().from("redirects").delete().eq("id", Number(id));
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ deleted: true });
}

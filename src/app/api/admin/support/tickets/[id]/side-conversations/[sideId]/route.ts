import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string; sideId: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id, sideId } = await params;
  const body = await req.json().catch(() => ({}));
  if (!body.body?.trim()) return NextResponse.json({ error: "body is required" }, { status: 400 });
  await logEvent(id, "side_message", { side_id: sideId, body: body.body, summary: "Side conversation message" },
    { staffId: gate.portalUserId, label: gate.displayName || gate.email }, "internal");
  void T; void db;
  return NextResponse.json({ ok: true }, { status: 201 });
}

export async function PATCH(req: Request, { params }: { params: Promise<{ id: string; sideId: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id, sideId } = await params;
  const body = await req.json().catch(() => ({}));
  const sb = db();
  const patch: Record<string, unknown> = { updated_at: new Date().toISOString() };
  if (body.status === "closed") { patch.status = "closed"; patch.closed_at = new Date().toISOString(); }
  if (body.status === "open") { patch.status = "open"; patch.closed_at = null; }
  const { error } = await sb.from("support_side_conversations").update(patch).eq("id", sideId).eq("ticket_id", id).eq("tenant_id", T());
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  await logEvent(id, "side_conversation_closed", { summary: "Side conversation closed", side_id: sideId }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ ok: true });
}

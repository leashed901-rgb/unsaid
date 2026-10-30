import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  if (!body.subject?.trim()) return NextResponse.json({ error: "subject is required" }, { status: 400 });
  const sb = db();
  const { data, error } = await sb.from("support_side_conversations").insert({
    tenant_id: T(), ticket_id: id, subject: body.subject, status: "open", created_by_staff_id: gate.portalUserId,
  }).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  await logEvent(id, "side_conversation_opened", { summary: `Side conversation opened: ${body.subject}`, side_id: data.id }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ side: data }, { status: 201 });
}

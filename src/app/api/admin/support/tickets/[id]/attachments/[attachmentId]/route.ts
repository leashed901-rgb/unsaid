import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function DELETE(req: Request, { params }: { params: Promise<{ id: string; attachmentId: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id, attachmentId } = await params;
  const sb = db();
  const { data: att } = await sb.from("support_attachments").select("filename").eq("id", attachmentId).eq("ticket_id", id).eq("tenant_id", T()).single();
  if (!att) return NextResponse.json({ error: "attachment not found" }, { status: 404 });
  await sb.from("support_attachments").delete().eq("id", attachmentId);
  await logEvent(id, "attachment_removed", { summary: `Attachment removed: ${att.filename}` }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ ok: true });
}

import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function DELETE(req: Request, { params }: { params: Promise<{ id: string; relationId: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id, relationId } = await params;
  const sb = db();
  const { error } = await sb.from("support_ticket_relations").delete().eq("id", relationId).eq("ticket_id", id).eq("tenant_id", T());
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  await logEvent(id, "relation_removed", { summary: "Relation removed", relation_id: relationId }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ ok: true });
}

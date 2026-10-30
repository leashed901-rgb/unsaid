import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string; actionId: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id, actionId } = await params;
  const body = await req.json().catch(() => ({}));
  const sb = db();
  const { data: action } = await sb.from("support_actions").select("*").eq("id", actionId).eq("ticket_id", id).eq("tenant_id", T()).single();
  if (!action) return NextResponse.json({ error: "action not found" }, { status: 404 });
  const now = new Date().toISOString();
  if (body.decision === "reject") {
    if (action.status !== "pending_approval") return NextResponse.json({ error: "only pending actions can be rejected" }, { status: 409 });
    await sb.from("support_actions").update({ status: "rejected", approved_by: gate.portalUserId, updated_at: now }).eq("id", actionId);
    await logEvent(id, "action_rejected", { summary: `${action.action_type.replace(/_/g, " ")} rejected by approver`, action_id: actionId }, { staffId: gate.portalUserId, label: gate.displayName || gate.email }, "public");
    return NextResponse.json({ ok: true, status: "rejected" });
  }
  if (body.decision === "approve" || body.decision === "execute") {
    if (!["pending_approval", "approved"].includes(action.status)) return NextResponse.json({ error: `action is ${action.status}` }, { status: 409 });
    await sb.from("support_actions").update({ status: "executed", approved_by: gate.portalUserId, executed_at: now, updated_at: now }).eq("id", actionId);
    if (action.action_type === "listing_takedown" && action.target_ref) {
      await sb.from("products").update({ status: "takedown" }).eq("id", action.target_ref).eq("tenant_id", T());
    }
    await logEvent(id, "action_executed", {
      summary: `${action.action_type.replace(/_/g, " ")} approved and executed${action.amount != null ? ` — $${Number(action.amount).toFixed(2)}` : ""}`,
      action_id: actionId,
    }, { staffId: gate.portalUserId, label: gate.displayName || gate.email }, "public");
    return NextResponse.json({ ok: true, status: "executed" });
  }
  return NextResponse.json({ error: "decision must be approve, execute or reject" }, { status: 400 });
}

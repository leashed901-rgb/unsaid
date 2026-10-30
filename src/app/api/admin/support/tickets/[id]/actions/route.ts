import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent, actionNeedsApproval } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

async function executeSideEffects(ticketId: string, action: any, gate: any) {
  const sb = db();
  if (action.action_type === "listing_takedown" && action.target_ref) {
    await sb.from("products").update({ status: "takedown" }).eq("id", action.target_ref).eq("tenant_id", T());
    await sb.from("quarantine").insert({
      tenant_id: T(), source_product_id: action.target_ref, title: action.target_ref,
      reason: `Listing takedown executed from support action ${action.id}`, resolved: true,
      resolved_by: gate.displayName || gate.email, resolved_category: "takedown_via_support",
    });
  }
  // Refunds / store credits: the executed support_actions row is the ledger
  // instruction the Accounting module settles against (acct_*); the full
  // trail stays on this ticket either way.
  await logEvent(ticketId, "action_executed", {
    summary: `${action.action_type.replace(/_/g, " ")} executed${action.amount != null ? ` — $${Number(action.amount).toFixed(2)}` : ""}${action.target_ref ? ` → ${action.target_ref}` : ""}`,
    action_id: action.id,
  }, { staffId: gate.portalUserId, label: gate.displayName || gate.email }, "public");
}

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  if (!body.action_type) return NextResponse.json({ error: "action_type is required" }, { status: 400 });
  const sb = db();
  const { data: ticket } = await sb.from("support_tickets").select("id").eq("id", id).eq("tenant_id", T()).single();
  if (!ticket) return NextResponse.json({ error: "ticket not found" }, { status: 404 });
  const needsApproval = actionNeedsApproval(body.action_type, body.amount != null ? Number(body.amount) : null);
  const { data: action, error } = await sb.from("support_actions").insert({
    tenant_id: T(), ticket_id: id, action_type: body.action_type,
    target_ref: body.target_ref ?? null,
    amount: body.amount != null ? Number(body.amount) : null,
    status: needsApproval ? "pending_approval" : "executed",
    requested_by: gate.portalUserId,
    executed_at: needsApproval ? null : new Date().toISOString(),
    idempotency_key: body.idempotency_key ?? null,
  }).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  await logEvent(id, "action_requested", {
    summary: `${body.action_type.replace(/_/g, " ")} requested${body.amount != null ? ` — $${Number(body.amount).toFixed(2)}` : ""}${needsApproval ? " (≥ $100 — waiting for an approver)" : " (below $100 — executed on request)"}`,
    action_id: action.id,
  }, { staffId: gate.portalUserId, label: gate.displayName || gate.email }, "public");
  if (!needsApproval) await executeSideEffects(id, action, gate);
  return NextResponse.json({ action }, { status: 201 });
}

export { executeSideEffects };

import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, getTicketDetail, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function GET(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const detail = await getTicketDetail(id);
  if (!detail) return NextResponse.json({ error: "ticket not found" }, { status: 404 });
  return NextResponse.json(detail);
}

const FIELDS = ["status", "priority", "category", "assigned_staff_id", "assigned_team_id", "tags", "on_hold", "visibility_level"] as const;

export async function PATCH(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  const sb = db();
  const { data: before } = await sb.from("support_tickets").select("*").eq("id", id).eq("tenant_id", T()).single();
  if (!before) return NextResponse.json({ error: "ticket not found" }, { status: 404 });
  const patch: Record<string, unknown> = {};
  for (const f of FIELDS) if (f in body) patch[f] = body[f];
  const now = new Date().toISOString();
  if (patch.status === "resolved" && before.status !== "resolved") patch.resolved_at = now;
  if (patch.status === "closed" && before.status !== "closed") patch.closed_at = now;
  if (patch.status === "open" && (before.status === "resolved" || before.status === "closed")) {
    patch.reopened_count = (before.reopened_count ?? 0) + 1;
    patch.reopened_at = now; patch.resolved_at = null; patch.closed_at = null;
  }
  patch.updated_at = now;
  const { data, error } = await sb.from("support_tickets").update(patch).eq("id", id).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  const changes = Object.keys(patch).filter((k) => k !== "updated_at").map((k) => `${k}: ${String((before as any)[k] ?? "—")} → ${String((patch as any)[k] ?? "—")}`);
  if (changes.length) {
    await logEvent(id, patch.status && patch.status !== before.status ? "status_changed" : "updated", { summary: changes.join("; "), changes }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
    if (patch.assigned_staff_id && patch.assigned_staff_id !== before.assigned_staff_id) {
      await logEvent(id, "assigned", { summary: `Assigned to staff ${patch.assigned_staff_id}`, staff_id: patch.assigned_staff_id }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
    }
  }
  return NextResponse.json({ ticket: data });
}

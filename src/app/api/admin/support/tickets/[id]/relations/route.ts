import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  if (!body.related_ticket_id || !body.relation_type) return NextResponse.json({ error: "related_ticket_id and relation_type are required" }, { status: 400 });
  const sb = db();
  const { data: rel, error } = await sb.from("support_ticket_relations").insert({
    tenant_id: T(), ticket_id: id, related_ticket_id: body.related_ticket_id, relation_type: body.relation_type,
  }).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  // Problem/incident structure is stored on the ticket itself too.
  if (body.relation_type === "problem") await sb.from("support_tickets").update({ problem_ticket_id: body.related_ticket_id }).eq("id", id);
  if (body.relation_type === "child") await sb.from("support_tickets").update({ parent_ticket_id: id }).eq("id", body.related_ticket_id);
  if (body.relation_type === "duplicate_of") await sb.from("support_tickets").update({ merged_into_id: body.related_ticket_id }).eq("id", id);
  await logEvent(id, "relation_added", { summary: `Relation ${body.relation_type} → ticket ${body.related_ticket_id}`, relation_id: rel.id }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ relation: rel }, { status: 201 });
}

import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

// Links point at this tenant's own orders, payments, listings, customers —
// the target must exist. Stored on ticket.metadata.links (relations to other
// tickets use support_ticket_relations instead).
export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  if (!body.type || !body.ref) return NextResponse.json({ error: "type and ref are required" }, { status: 400 });
  const sb = db();
  const { data: ticket } = await sb.from("support_tickets").select("metadata").eq("id", id).eq("tenant_id", T()).single();
  if (!ticket) return NextResponse.json({ error: "ticket not found" }, { status: 404 });
  let label: string | null = null;
  if (body.type === "order") {
    const { data } = await sb.from("orders").select("id, total, status").eq("tenant_id", T()).or(`id.eq.${body.ref}`).limit(1);
    const erp = data?.length ? data : (await sb.from("erp_orders").select("id, order_number, total, status").eq("tenant_id", T()).or(`order_number.eq.${body.ref},source_order_id.eq.${body.ref}`).limit(1)).data;
    if (!erp?.length) return NextResponse.json({ error: "no such order in this tenant" }, { status: 422 });
    label = `order ${body.ref} — $${Number((erp[0] as any).total ?? 0).toFixed(2)} (${(erp[0] as any).status})`;
  } else if (body.type === "listing") {
    const { data } = await sb.from("products").select("id, name").eq("tenant_id", T()).or(`id.eq.${body.ref},slug.eq.${body.ref}`).limit(1);
    if (!data?.length) return NextResponse.json({ error: "no such listing in this tenant" }, { status: 422 });
    label = (data[0] as any).name;
  } else if (body.type === "customer") {
    const { data } = await sb.from("crm_customers").select("id").eq("tenant_id", T()).eq("id", body.ref).limit(1);
    if (!data?.length) return NextResponse.json({ error: "no such customer in this tenant" }, { status: 422 });
    label = `customer ${body.ref}`;
  }
  const links = [...(((ticket.metadata as any)?.links as any[]) ?? []), { type: body.type, ref: body.ref, label, added_by: gate.displayName || gate.email, at: new Date().toISOString() }];
  const { error } = await sb.from("support_tickets").update({ metadata: { ...(ticket.metadata as object), links }, updated_at: new Date().toISOString() }).eq("id", id);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  await logEvent(id, "link_added", { summary: `Linked ${body.type} ${body.ref}`, link: { type: body.type, ref: body.ref } }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ links }, { status: 201 });
}

export async function DELETE(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  const sb = db();
  const { data: ticket } = await sb.from("support_tickets").select("metadata").eq("id", id).eq("tenant_id", T()).single();
  if (!ticket) return NextResponse.json({ error: "ticket not found" }, { status: 404 });
  const links = [...(((ticket.metadata as any)?.links as any[]) ?? [])];
  const [removed] = links.splice(Number(body.index), 1);
  await sb.from("support_tickets").update({ metadata: { ...(ticket.metadata as object), links }, updated_at: new Date().toISOString() }).eq("id", id);
  await logEvent(id, "link_removed", { summary: `Unlinked ${removed?.type} ${removed?.ref}` }, { staffId: gate.portalUserId, label: gate.displayName || gate.email });
  return NextResponse.json({ links });
}

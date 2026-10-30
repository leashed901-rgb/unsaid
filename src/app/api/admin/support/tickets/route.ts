import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, listTickets, logEvent, nextTicketRef, stampSlaForNewTicket, type TicketFilters } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const u = new URL(req.url);
  const f: TicketFilters = {
    status: u.searchParams.get("status") || undefined,
    requesterType: u.searchParams.get("requester_type") || undefined,
    category: u.searchParams.get("category") || undefined,
    priority: u.searchParams.get("priority") || undefined,
    assignee: u.searchParams.get("assignee") || undefined,
    team: u.searchParams.get("team") || undefined,
    q: u.searchParams.get("q") || undefined,
    sort: u.searchParams.get("sort") || undefined,
    view: u.searchParams.get("view") || undefined,
  };
  try {
    const { tickets, count } = await listTickets(f, gate.portalUserId);
    return NextResponse.json({ tickets, count });
  } catch (e: any) {
    return NextResponse.json({ error: e.message }, { status: 500 });
  }
}

export async function POST(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const body = await req.json().catch(() => ({}));
  if (!body.subject?.trim()) return NextResponse.json({ error: "subject is required" }, { status: 400 });
  const sb = db();
  const { data: conv, error: convErr } = await sb.from("crm_conversations").insert({
    tenant_id: T(), customer_id: body.requester_customer_id ?? null, channel: "web_form", status: "open",
    subject: body.subject, started_at: new Date().toISOString(),
  }).select("id").single();
  if (convErr) return NextResponse.json({ error: convErr.message }, { status: 500 });
  const ref = await nextTicketRef();
  const { data: ticket, error } = await sb.from("support_tickets").insert({
    tenant_id: T(), ticket_ref: ref, conversation_id: conv.id,
    requester_type: body.requester_type || "customer",
    requester_customer_id: body.requester_customer_id ?? null,
    requester_name: body.requester_name || null, requester_email: body.requester_email || null,
    subject: body.subject, status: "open", priority: body.priority || "normal",
    category: body.category || "general", source_channel: "admin",
    assigned_staff_id: body.assigned_staff_id ?? null, assigned_team_id: body.assigned_team_id ?? null,
    tags: [], visibility_level: "standard", on_hold: false, spam_flag: false,
    reopened_count: 0, time_spent_seconds: 0, message_count: 0, public_reply_count: 0,
    metadata: { source: "admin_console" }, last_message_at: new Date().toISOString(),
  }).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  if (body.body?.trim()) {
    await sb.from("crm_messages").insert({
      tenant_id: T(), conversation_id: conv.id, customer_id: body.requester_customer_id ?? null,
      channel: "web_form", direction: "inbound", status: "received",
      from_address: body.requester_email || null, subject: body.subject, body: body.body, body_text: body.body,
      metadata: {}, email_references: [], cc_addresses: [], bcc_addresses: [],
      quoted_content_stripped: false, is_auto_reply: false, is_system_generated: false,
    });
    await sb.from("support_tickets").update({ message_count: 1 }).eq("id", ticket.id);
  }
  await stampSlaForNewTicket(ticket.id, ticket.priority, ticket.category);
  await logEvent(ticket.id, "created", { summary: `Ticket ${ref} created from the admin console` }, { staffId: gate.portalUserId, label: gate.displayName || gate.email, type: "staff" }, "public");
  return NextResponse.json({ ticket }, { status: 201 });
}

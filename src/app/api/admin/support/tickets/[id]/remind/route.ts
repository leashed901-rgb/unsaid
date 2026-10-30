import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { db, T, logEvent } from "@/lib/trust/support";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const sb = db();
  const { data: ticket } = await sb.from("support_tickets").select("id, conversation_id, requester_customer_id, requester_email, subject").eq("id", id).eq("tenant_id", T()).single();
  if (!ticket) return NextResponse.json({ error: "ticket not found" }, { status: 404 });
  await sb.from("crm_messages").insert({
    tenant_id: T(), conversation_id: ticket.conversation_id, customer_id: ticket.requester_customer_id ?? null,
    channel: "email", direction: "outbound", status: "sent",
    from_address: gate.email, to_address: ticket.requester_email,
    subject: `Reminder: ${ticket.subject}`,
    body: "This is a friendly reminder that we're following up on your request. Reply to this thread any time and it will reopen your case with our team.",
    body_text: "This is a friendly reminder that we're following up on your request. Reply to this thread any time and it will reopen your case with our team.",
    cc_addresses: [], bcc_addresses: [], email_references: [],
    authored_by_staff_id: gate.portalUserId, created_by: gate.userId,
    metadata: { reminder: true }, quoted_content_stripped: false, is_auto_reply: false, is_system_generated: true,
    sent_at: new Date().toISOString(),
  });
  await logEvent(id, "reminder_sent", { summary: "Reminder sent to requester" }, { staffId: gate.portalUserId, label: gate.displayName || gate.email }, "public");
  return NextResponse.json({ ok: true });
}

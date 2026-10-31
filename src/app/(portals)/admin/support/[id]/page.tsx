import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getTicketDetail, evaluateSla } from "@/lib/trust/support";
import { getAdminIdentity } from "@/lib/admin/gate";
import { DEPARTMENT_LABELS, REQUESTER_LABELS, fmtDateTime, fmtMoney } from "@/lib/trust/constants";
import { Composer, FieldEditors, ActionPanel, SidePanel, AttachmentPanel, LinksRelations } from "@/components/trust/ticket-widgets";

export const metadata: Metadata = { title: "Ticket — UnSaid Support Desk" };
export const dynamic = "force-dynamic";

export default async function TicketDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const detail = await getTicketDetail(id);
  if (!detail) notFound();
  const identity = await getAdminIdentity();
  const t: any = detail.ticket;
  const sla = evaluateSla(t);
  const staffName = (sid: string | null) => detail.staff.find((s: any) => s.id === sid)?.display_name || detail.staff.find((s: any) => s.id === sid)?.email || null;

  return (
    <div>
      <div className="fabric-page-head">
        <h1>{t.ticket_ref} — {t.subject}</h1>
        <p>
          Opened {fmtDateTime(t.created_at)} · {REQUESTER_LABELS[t.requester_type] || t.requester_type} · {t.source_channel || "web_form"}
          {identity ? ` · you are ${identity.displayName || identity.email}` : ""}
        </p>
      </div>
      <p style={{ margin: "0 0 12px" }}><Link href="/admin/support">← Back to queue</Link></p>
      <div className="ts-grid3">
        <section>
          <div className="ts-card">
            <h3>Conversation</h3>
            {detail.messages.length === 0 && <p style={{ color: "var(--muted)", fontSize: 13 }}>No messages yet.</p>}
            {detail.messages.map((m: any) => {
              const internal = (m.metadata as any)?.internal === true || m.channel === "internal";
              const author = m.authored_by_staff_id ? (staffName(m.authored_by_staff_id) || "Staff") : m.direction === "inbound" ? (t.requester_name || t.requester_email || "Requester") : (m.from_address || "System");
              return (
                <div key={m.id} className={`ts-msg ${internal ? "internal" : ""}`}>
                  <div className="meta">{author} · {m.channel} · {fmtDateTime(m.created_at)}{internal ? " · internal note — requester-invisible" : ""}{(m.cc_addresses?.length ?? 0) > 0 ? ` · CC: ${m.cc_addresses.join(", ")}` : ""}</div>
                  <div className="body">{m.body_text || m.body}</div>
                </div>
              );
            })}
            <h4>Reply / internal note</h4>
            <Composer ticketId={t.id} canned={detail.cannedReplies} />
          </div>

          <div className="ts-card">
            <h3>History</h3>
            {detail.events.filter((e: any) => e.event_type !== "side_message").length === 0 && <p style={{ color: "var(--muted)", fontSize: 13 }}>No history yet.</p>}
            {detail.events.filter((e: any) => e.event_type !== "side_message").map((e: any) => (
              <div key={e.id} style={{ fontSize: 13, padding: "5px 0", borderBottom: "1px solid var(--line)" }}>
                <span style={{ color: "var(--muted)" }}>{fmtDateTime(e.created_at)}</span> — <b>{e.event_type.replace(/_/g, " ")}</b>
                {(e.detail as any)?.summary ? ` · ${(e.detail as any).summary}` : ""} {e.actor_label ? <span style={{ color: "var(--muted)" }}>({e.actor_label})</span> : ""}
              </div>
            ))}
          </div>

          <div className="ts-card">
            <h3>Side conversations — staff &amp; external, requester-invisible</h3>
            <SidePanel ticketId={t.id} sides={detail.sideConversations} />
          </div>

          <div className="ts-card">
            <h3>Attachments</h3>
            <AttachmentPanel ticketId={t.id} attachments={detail.attachments} />
          </div>
        </section>

        <aside>
          <div className="ts-card">
            <h3>Ticket controls</h3>
            <FieldEditors ticket={t} staff={detail.staff} teams={detail.teams} />
          </div>

          <div className="ts-card">
            <h3>Actions &amp; approvals</h3>
            <ActionPanel ticketId={t.id} actions={detail.actions} />
          </div>

          <div className="ts-card">
            <h3>Links &amp; relations</h3>
            <LinksRelations ticket={t} relations={detail.relations} linkable={detail.linkableTickets} />
          </div>

          <div className="ts-card">
            <h3>Requester</h3>
            <p style={{ fontSize: 13.5, margin: "4px 0" }}><b>{t.requester_name || "—"}</b></p>
            <p style={{ fontSize: 13, color: "var(--muted)", margin: "2px 0" }}>{t.requester_email || "no email"}{t.requester_phone ? ` · ${t.requester_phone}` : ""}</p>
            <p style={{ fontSize: 13, margin: "2px 0" }}>Type: {REQUESTER_LABELS[t.requester_type] || t.requester_type}</p>
            {t.order_id && <p style={{ fontSize: 13, margin: "2px 0" }}>Order: {t.order_id}</p>}
            <p style={{ fontSize: 13, margin: "2px 0" }}>CSAT: {t.csat_score != null ? `${t.csat_score}/5${t.csat_comment ? ` — ${t.csat_comment}` : ""}` : "not rated"}</p>
            <p style={{ fontSize: 13, margin: "2px 0" }}>Reopened: {t.reopened_count ?? 0}× · Messages: {t.message_count ?? 0} ({t.public_reply_count ?? 0} public)</p>
          </div>

          <div className="ts-card">
            <h3>SLA &amp; escalation</h3>
            {detail.slaPolicy ? (
              <>
                <p style={{ fontSize: 13, margin: "2px 0" }}>Policy: <b>{detail.slaPolicy.name}</b></p>
                <p style={{ fontSize: 13, margin: "2px 0" }}>First response due: {fmtDateTime(t.first_response_due_at)} — <b>{sla.firstResponse}</b></p>
                <p style={{ fontSize: 13, margin: "2px 0" }}>Resolution due: {fmtDateTime(t.resolution_due_at)} — <b>{sla.resolution}</b></p>
              </>
            ) : (
              <p style={{ fontSize: 13 }}>No SLA policy stamped on this ticket — routing assigns one at intake when a rule or category default names a policy.</p>
            )}
            {sla.warnings.length === 0 ? (
              <p style={{ fontSize: 13, color: "var(--muted)" }}>No warnings, breaches, or escalations on this ticket.</p>
            ) : sla.warnings.map((w, i) => <div key={i} className="ts-err" style={{ marginTop: 6 }}>{w}</div>)}
          </div>

          <div className="ts-card">
            <h3>Compliance &amp; privacy</h3>
            <p style={{ fontSize: 13, margin: "2px 0" }}>Visibility: {t.visibility_level}</p>
            <p style={{ fontSize: 13, margin: "2px 0" }}>Legal hold: {(t.metadata as any)?.legal_hold ? "ON" : "off"}</p>
            <p style={{ fontSize: 13, margin: "2px 0" }}>Spam: {t.spam_flag ? "flagged" : "no"} · On hold: {t.on_hold ? "yes" : "no"}</p>
            <p style={{ fontSize: 13, margin: "2px 0" }}>Department: {DEPARTMENT_LABELS[t.category] || t.category}</p>
            <p style={{ fontSize: 13, color: "var(--muted)" }}>Access grants: this ticket is visible only to its owning tenant unless a grant is recorded in the history. Money actions at or above {fmtMoney(100)} wait for an approver; approved actions execute through the owning module and the full trail stays here.</p>
          </div>
        </aside>
      </div>
    </div>
  );
}

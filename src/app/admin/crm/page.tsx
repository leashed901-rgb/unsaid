import type { Metadata } from "next";
import Link from "next/link";
import CrmNav from "@/components/crm/CrmNav";
import { getDb, getTenantId, getOverview, customerName, fmtMoney, fmtDate, fmtDateTime } from "@/lib/crm/data";

export const metadata: Metadata = { title: "CRM Overview — Admin" };
export const dynamic = "force-dynamic";

export default async function CrmOverviewPage() {
  const db = getDb();
  const tenantId = await getTenantId(db);
  const o = await getOverview(db, tenantId);

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>CRM</h1>
          <p>Customers, segments, leads, automations, and customer data — adapted from the AAPAWZ admin center for a print-on-demand store (no appointments, no pets).</p>
        </div>
        <Link className="crm-btn" href="/admin/customers">Open customer list</Link>
      </div>
      <CrmNav current="/admin/crm" />

      <div className="crm-stats">
        <div className="crm-stat"><div className="crm-stat-label">Total customers</div><div className="crm-stat-value">{o.totalCustomers.toLocaleString()}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Active customers</div><div className="crm-stat-value">{o.activeCustomers.toLocaleString()}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">New customers (30d)</div><div className="crm-stat-value">{o.newCustomers30d.toLocaleString()}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">At risk</div><div className="crm-stat-value">{o.atRisk.toLocaleString()}</div><div className="crm-stat-sub">lifecycle health flagged</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Outstanding balance</div><div className="crm-stat-value">{fmtMoney(o.outstandingBalance)}</div><div className="crm-stat-sub">across {o.customersWithBalance} customer(s)</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Open follow-ups</div><div className="crm-stat-value">{o.openTasks.toLocaleString()}</div><div className="crm-stat-sub">tasks waiting on staff</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Open leads</div><div className="crm-stat-value">{o.openLeads.toLocaleString()}</div><div className="crm-stat-sub"><Link href="/admin/crm/leads">work the pipeline →</Link></div></div>
      </div>

      <div className="crm-grid2">
        <div className="crm-card">
          <h2>Follow-ups due (next 7 days)</h2>
          {(o.dueFollowUps as { id: string; first_name: string | null; last_name: string | null; email: string | null; next_follow_up_at: string }[]).length === 0 && (
            <p className="crm-muted">Nothing due. Follow-ups appear here when a customer&apos;s next follow-up date arrives.</p>
          )}
          <div className="crm-timeline">
            {(o.dueFollowUps as { id: string; first_name: string | null; last_name: string | null; email: string | null; next_follow_up_at: string }[]).map((c) => (
              <div className="crm-tl-item" key={c.id}>
                <span className="crm-tl-dot" />
                <div>
                  <Link href={`/admin/customers/${c.id}`} style={{ fontWeight: 600, color: "inherit" }}>{customerName(c as never)}</Link>
                  <div className="crm-muted crm-small">Follow up by {fmtDate(c.next_follow_up_at)} · {c.email || ""}</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="crm-card">
          <h2>Newest customers</h2>
          <div className="crm-timeline">
            {(o.recentCustomers as { id: string; first_name: string | null; last_name: string | null; email: string | null; created_at: string }[]).map((c) => (
              <div className="crm-tl-item" key={c.id}>
                <span className="crm-tl-dot" />
                <div>
                  <Link href={`/admin/customers/${c.id}`} style={{ fontWeight: 600, color: "inherit" }}>{customerName(c as never)}</Link>
                  <div className="crm-muted crm-small">Joined {fmtDate(c.created_at)} · {c.email || ""}</div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      <div className="crm-grid2">
        <div className="crm-card">
          <h2>Latest notes</h2>
          <div className="crm-timeline">
            {(o.recentNotes as { id: string; customer_id: string; note_type: string; body: string; created_at: string }[]).map((n) => (
              <div className="crm-tl-item" key={n.id}>
                <span className="crm-tl-dot" />
                <div>
                  <Link href={`/admin/customers/${n.customer_id}?tab=notes`} style={{ fontWeight: 600, color: "inherit" }}>Note · {n.note_type}</Link>
                  <div className="crm-small">{n.body.slice(0, 140)}</div>
                  <div className="crm-muted crm-small">{fmtDateTime(n.created_at)}</div>
                </div>
              </div>
            ))}
            {(o.recentNotes as unknown[]).length === 0 && <p className="crm-muted">No notes yet.</p>}
          </div>
        </div>
        <div className="crm-card">
          <h2>Latest messages</h2>
          <div className="crm-timeline">
            {(o.recentMessages as { id: string; customer_id: string; channel: string; direction: string; subject: string | null; body: string | null; created_at: string }[]).map((m) => (
              <div className="crm-tl-item" key={m.id}>
                <span className="crm-tl-dot" />
                <div>
                  <Link href={`/admin/customers/${m.customer_id}?tab=communication`} style={{ fontWeight: 600, color: "inherit" }}>
                    {m.direction === "outbound" ? "Sent" : "Received"} · {m.channel}{m.subject ? ` · ${m.subject}` : ""}
                  </Link>
                  <div className="crm-small">{(m.body || "").slice(0, 140)}</div>
                  <div className="crm-muted crm-small">{fmtDateTime(m.created_at)}</div>
                </div>
              </div>
            ))}
            {(o.recentMessages as unknown[]).length === 0 && <p className="crm-muted">No messages yet.</p>}
          </div>
        </div>
      </div>
    </div>
  );
}

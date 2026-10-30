import type { Metadata } from "next";
import Link from "next/link";
import CrmNav from "@/components/crm/CrmNav";
import CustomerActions, { CustomerLite } from "@/components/crm/CustomerActions";
import NewCustomerButton from "@/components/crm/NewCustomerButton";
import SavedViews from "@/components/crm/SavedViews";
import { getDb, getTenantId, getOverview, listCustomers, customerName, fmtMoney, fmtDate, fmtDateTime } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Customers — CRM" };
export const dynamic = "force-dynamic";

/**
 * Tree 1.2 Customers — the CRM landing page. Customer Overview stats
 * (Total / Active / New / Outstanding Balance / At Risk; Upcoming
 * Appointments is out of scope for a print-on-demand store) sit ABOVE the
 * customer list on the same page, per the owner's tree. The former CRM
 * overview's follow-ups / latest notes / latest messages cards live below
 * the list — nothing from that page was dropped.
 */

const VIEWS = [
  { key: "all", label: "All customers" },
  { key: "active", label: "Active" },
  { key: "new", label: "New" },
  { key: "returning", label: "Returning" },
  { key: "inactive", label: "Inactive" },
  { key: "needs_followup", label: "Needs follow-up" },
];

const STAGE_LABEL: Record<string, string> = {
  new_lead: "New lead", new_customer: "New customer", active: "Active", vip: "VIP",
  returning: "Returning", lapsed: "Lapsed", at_risk: "At risk", lost: "Lost",
};

function stagePill(stage: string | null, status: string | null) {
  const label = STAGE_LABEL[stage || ""] || stage || "—";
  if (stage === "vip") return <span className="crm-pill crm-violet">{label}</span>;
  if (stage === "at_risk" || status === "at_risk") return <span className="crm-pill crm-red">{label}</span>;
  if (stage === "active" || stage === "returning") return <span className="crm-pill crm-green">{label}</span>;
  if (stage === "lapsed" || stage === "lost") return <span className="crm-pill crm-amber">{label}</span>;
  return <span className="crm-pill">{label}</span>;
}

export default async function CrmCustomersPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; page?: string; view?: string; type?: string; stage?: string; sort?: string }>;
}) {
  const params = await searchParams;
  const view = params.view || "all";
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const db = getDb();
  const tenantId = await getTenantId(db);
  const [o, result] = await Promise.all([
    getOverview(db, tenantId),
    listCustomers(db, tenantId, {
      view,
      type: params.type || undefined,
      stage: params.stage || undefined,
      q: params.q || undefined,
      page,
      perPage: 25,
      sort: params.sort || "newest",
    }),
  ]);

  const qs = (patch: Record<string, string | number | undefined>) => {
    const u = new URLSearchParams();
    const merged = { view, type: params.type, stage: params.stage, q: params.q, sort: params.sort, page: String(page), ...patch };
    for (const [k, v] of Object.entries(merged)) if (v !== undefined && v !== "" && v !== null) u.set(k, String(v));
    return `/admin/crm?${u.toString()}`;
  };
  const currentQuery = new URLSearchParams(
    Object.entries({ view, type: params.type || "", stage: params.stage || "", q: params.q || "", sort: params.sort || "" }).filter(([, v]) => v)
  ).toString();

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Customers</h1>
          <p>{result.total.toLocaleString()} customers · view: {VIEWS.find((v) => v.key === view)?.label}</p>
        </div>
        <div style={{ display: "flex", gap: 8, alignItems: "center" }}>
          <a
            className="crm-btn"
            href={`/api/admin/crm/customers/export?${currentQuery}`}
            data-tip="Download this customer list as a CSV file — a simple spreadsheet you can open in Excel or Google Sheets. It uses the same filters you have on screen."
          >
            Export CSV
          </a>
          <NewCustomerButton />
        </div>
      </div>
      <CrmNav current="/admin/crm" />

      {/* 1.2 Customer Overview — the tree's stat row, above the list. */}
      <div className="crm-stats">
        <div className="crm-stat"><div className="crm-stat-label">Total customers</div><div className="crm-stat-value">{o.totalCustomers.toLocaleString()}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Active customers</div><div className="crm-stat-value">{o.activeCustomers.toLocaleString()}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">New customers</div><div className="crm-stat-value">{o.newCustomers30d.toLocaleString()}</div><div className="crm-stat-sub">last 30 days</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Outstanding balance</div><div className="crm-stat-value">{fmtMoney(o.outstandingBalance)}</div><div className="crm-stat-sub">across {o.customersWithBalance} customer(s)</div></div>
        <div className="crm-stat"><div className="crm-stat-label">At risk</div><div className="crm-stat-value">{o.atRisk.toLocaleString()}</div><div className="crm-stat-sub">lifecycle health flagged</div></div>
      </div>

      <div className="crm-toolbar" role="tablist" aria-label="Customer views">
        {VIEWS.map((v) => (
          <Link key={v.key} className={`crm-chip${view === v.key ? " crm-on" : ""}`} href={qs({ view: v.key, page: 1 })}
            data-tip={v.key === "all" ? "Every customer you have, all together." : v.key === "active" ? "Customers who buy from you regularly." : v.key === "new" ? "Brand-new customers — a good list for a welcome message." : v.key === "returning" ? "Customers who have bought more than once." : v.key === "inactive" ? "Customers who have gone quiet. A friendly note can bring them back." : "Customers who need a follow-up — their follow-up date has arrived, or staff still hold an open task for them."}>
            {v.label}
          </Link>
        ))}
      </div>

      <form method="GET" className="crm-toolbar">
        <input type="hidden" name="view" value={view} />
        <input name="q" defaultValue={params.q || ""} placeholder="Search name, email, phone, company…" className="crm-input" style={{ flex: "1 1 240px" }} data-tip="Type any part of a name, email, phone number, or company to find a customer fast." />
        <select name="type" defaultValue={params.type || ""} className="crm-select" aria-label="Customer type" data-tip="Narrow the list by kind of customer — a person, a business, wholesale, or someone buying gifts.">
          <option value="">Customer type: all</option>
          <option value="individual">Individual</option>
          <option value="business">Business</option>
          <option value="wholesale">Wholesale</option>
          <option value="gift_buyer">Gift buyer</option>
        </select>
        <select name="stage" defaultValue={params.stage || ""} className="crm-select" aria-label="More filters — lifecycle stage" data-tip="“Stage” is where a customer is in their journey with you — new, active, VIP, or at risk of drifting away.">
          <option value="">More filters: any stage</option>
          {Object.entries(STAGE_LABEL).map(([k, label]) => (
            <option key={k} value={k}>{label}</option>
          ))}
        </select>
        <select name="sort" defaultValue={params.sort || "newest"} className="crm-select" aria-label="Sort" data-tip="Choose how the list is ordered — newest first, biggest spenders first, and so on.">
          <option value="newest">Newest first</option>
          <option value="oldest">Oldest first</option>
          <option value="ltv">Highest lifetime value</option>
          <option value="balance">Highest balance due</option>
          <option value="activity">Recent activity</option>
          <option value="name">Name A–Z</option>
        </select>
        <button type="submit" className="crm-btn" data-tip="Apply the search and filters above.">Filter</button>
        <SavedViews currentQuery={currentQuery} />
      </form>

      <div className="crm-tablewrap">
        <table className="crm-table">
          <thead>
            <tr>
              <th>Customer</th>
              <th>Last purchase</th>
              <th>Lifetime value</th>
              <th>Balance</th>
              <th>Stage</th>
              <th>Tags</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {result.customers.map((c) => (
              <tr key={c.id}>
                <td>
                  <Link href={`/admin/crm/customers/${c.id}`} data-tip="Open this customer's full record — orders, balance, notes, and contact history.">{customerName(c)}</Link>
                  <div className="crm-muted crm-small">{c.email || "no email"}{c.company_name ? ` · ${c.company_name}` : ""}</div>
                  <div className="crm-muted crm-small">{c.order_count} order{c.order_count === 1 ? "" : "s"}</div>
                </td>
                <td>{fmtDate(c.last_purchase)}</td>
                <td><span data-tip="Lifetime value — everything this customer has ever spent with you, added up.">{fmtMoney(c.lifetime_value)}</span></td>
                <td><span data-tip="Balance — money this customer still owes you. Zero means they're all paid up.">{Number(c.outstanding_balance || 0) > 0 ? <span className="crm-pill crm-amber">{fmtMoney(c.outstanding_balance)}</span> : fmtMoney(0)}</span></td>
                <td><span data-tip="Stage — where this customer is in their journey with you: new, active, VIP, or at risk of drifting away.">{stagePill(c.lifecycle_stage, c.lifecycle_status)}</span></td>
                <td>
                  <span style={{ display: "inline-flex", gap: 4, flexWrap: "wrap" }}>
                    {c.tags.map((t) => <span key={t} className="crm-pill">{t}</span>)}
                  </span>
                </td>
                <td><CustomerActions customer={c as unknown as CustomerLite} /></td>
              </tr>
            ))}
            {result.customers.length === 0 && (
              <tr><td colSpan={7} className="crm-empty">No customers match this view and filters.</td></tr>
            )}
          </tbody>
        </table>
      </div>

      <div className="crm-toolbar" style={{ marginTop: 14, justifyContent: "space-between" }}>
        <span className="crm-muted">Page {result.page} of {result.totalPages}</span>
        <span style={{ display: "inline-flex", gap: 8 }}>
          {page > 1 && <Link className="crm-btn crm-ghost crm-sm" href={qs({ page: page - 1 })} data-tip="The previous page of customers.">← Previous</Link>}
          {page < result.totalPages && <Link className="crm-btn crm-ghost crm-sm" href={qs({ page: page + 1 })} data-tip="The next page of customers.">Next →</Link>}
        </span>
      </div>

      {/* Relocated from the former CRM overview page — follow-ups and the
          latest staff activity across the whole customer base. */}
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
                  <Link href={`/admin/crm/customers/${c.id}`} style={{ fontWeight: 600, color: "inherit" }}>{customerName(c as never)}</Link>
                  <div className="crm-muted crm-small">Follow up by {fmtDate(c.next_follow_up_at)} · {c.email || ""}</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="crm-card">
          <h2>Open follow-ups &amp; leads</h2>
          <div className="crm-stats" style={{ marginBottom: 0 }}>
            <div className="crm-stat"><div className="crm-stat-label">Open follow-ups</div><div className="crm-stat-value">{o.openTasks.toLocaleString()}</div><div className="crm-stat-sub">tasks waiting on staff</div></div>
            <div className="crm-stat"><div className="crm-stat-label">Open leads</div><div className="crm-stat-value">{o.openLeads.toLocaleString()}</div><div className="crm-stat-sub"><Link href="/admin/crm/leads">work the pipeline →</Link></div></div>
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
                  <Link href={`/admin/crm/customers/${n.customer_id}?tab=notes`} style={{ fontWeight: 600, color: "inherit" }}>Note · {n.note_type}</Link>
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
                  <Link href={`/admin/crm/customers/${m.customer_id}?tab=communication`} style={{ fontWeight: 600, color: "inherit" }}>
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

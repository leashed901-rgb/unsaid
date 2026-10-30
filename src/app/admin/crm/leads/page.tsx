import type { Metadata } from "next";
import Link from "next/link";
import CrmNav from "@/components/crm/CrmNav";
import { NewLeadButton, LeadRowControls } from "@/components/crm/LeadTools";
import { LEAD_SOURCES } from "@/lib/crm/constants";
import { getDb, getTenantId, fmtDateTime } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Leads — CRM" };
export const dynamic = "force-dynamic";

type Lead = {
  id: string; contact_name: string | null; email: string | null; phone: string | null;
  lead_source: string | null; lead_type: string | null; status: string;
  lead_owner_id: string | null;
  booking_outcome: string | null; lost_reason: string | null;
  first_contact_at: string | null; last_activity_at: string | null; next_follow_up_at: string | null;
  conversion_date: string | null; customer_id: string | null; notes: string | null; created_at: string;
};

export default async function LeadsPage({
  searchParams,
}: {
  searchParams: Promise<{ status?: string; source?: string; outcome?: string; q?: string }>;
}) {
  const sp = await searchParams;
  const db = getDb();
  const tenantId = await getTenantId(db);
  const { data } = await db
    .from("crm_leads")
    .select("*")
    .eq("tenant_id", tenantId)
    .order("created_at", { ascending: false })
    .limit(500);
  const all = (data || []) as unknown as Lead[];
  // Tree 1.7 Lead Fields include Lead Owner — crm_leads.lead_owner_id,
  // resolved to the staff member's name from portal_users.
  const ownerName = new Map<string, string>();
  const ownerIds = [...new Set(all.map((l) => l.lead_owner_id).filter((x): x is string => Boolean(x)))];
  if (ownerIds.length) {
    const { data: owners } = await db
      .from("portal_users")
      .select("user_id, display_name, email")
      .in("user_id", ownerIds);
    for (const ow of (owners || []) as { user_id: string; display_name: string | null; email: string | null }[]) {
      ownerName.set(ow.user_id, ow.display_name || ow.email || "Staff member");
    }
  }
  const leads = all.filter((l) =>
    (!sp.status || l.status === sp.status) &&
    (!sp.source || l.lead_source === sp.source) &&
    (!sp.outcome || l.booking_outcome === sp.outcome) &&
    (!sp.q || [l.contact_name, l.email, l.phone].some((v) => (v || "").toLowerCase().includes(sp.q!.toLowerCase())))
  );

  const sourceCounts = LEAD_SOURCES.map((s) => ({ source: s, count: all.filter((l) => l.lead_source === s).length })).filter((s) => s.count > 0);
  const outcomes = ["booked", "pending", "canceled", "lost", "no_response"].map((o) => ({
    outcome: o, count: all.filter((l) => l.booking_outcome === o).length,
  }));

  const qs = (patch: Record<string, string>) => {
    const u = new URLSearchParams({ ...(sp as Record<string, string>), ...patch });
    for (const [k, v] of [...u.entries()]) if (!v) u.delete(k);
    return `/admin/crm/leads?${u.toString()}`;
  };

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Leads</h1>
          <p>{all.length} leads · {all.filter((l) => !["converted", "lost"].includes(l.status)).length} open · {all.filter((l) => l.status === "converted").length} converted</p>
        </div>
        <NewLeadButton />
      </div>
      <CrmNav current="/admin/crm/leads" />

      <div className="crm-grid2">
        <div className="crm-card">
          <h3>Lead sources</h3>
          <div className="crm-chips">
            {sourceCounts.map((s) => (
              <Link key={s.source} className={`crm-chip${sp.source === s.source ? " crm-on" : ""}`} href={qs({ source: sp.source === s.source ? "" : s.source })}>
                {s.source.replace(/_/g, " ")} · {s.count}
              </Link>
            ))}
            {sourceCounts.length === 0 && <span className="crm-muted">No leads yet.</span>}
          </div>
        </div>
        <div className="crm-card">
          <h3>Booking outcomes</h3>
          <div className="crm-chips">
            {outcomes.map((o) => (
              <Link key={o.outcome} className={`crm-chip${sp.outcome === o.outcome ? " crm-on" : ""}`} href={qs({ outcome: sp.outcome === o.outcome ? "" : o.outcome })}>
                {o.outcome.replace(/_/g, " ")} · {o.count}
              </Link>
            ))}
          </div>
        </div>
      </div>

      <form method="GET" className="crm-toolbar">
        <input name="q" defaultValue={sp.q || ""} placeholder="Search leads…" className="crm-input" style={{ flex: "1 1 220px" }} />
        <select name="status" defaultValue={sp.status || ""} className="crm-select">
          <option value="">Any status</option>
          {["new", "contacted", "working", "qualified", "converted", "lost"].map((s) => <option key={s} value={s}>{s}</option>)}
        </select>
        <select name="source" defaultValue={sp.source || ""} className="crm-select">
          <option value="">Any source</option>
          {LEAD_SOURCES.map((s) => <option key={s} value={s}>{s.replace(/_/g, " ")}</option>)}
        </select>
        <button className="crm-btn" type="submit">Filter</button>
      </form>

      <div className="crm-tablewrap">
        <table className="crm-table">
          <thead>
            <tr><th>Lead</th><th>Owner</th><th>Source</th><th>First contact</th><th>Last activity</th><th>Next follow-up</th><th>Status</th><th>Outcome</th><th>Converted</th><th>Actions</th></tr>
          </thead>
          <tbody>
            {leads.map((l) => (
              <tr key={l.id}>
                <td>
                  <span style={{ fontWeight: 600 }}>{l.contact_name || "Unnamed lead"}</span>
                  <div className="crm-muted crm-small">{l.email || ""}{l.phone ? ` · ${l.phone}` : ""}</div>
                  {l.notes && <div className="crm-small">{l.notes.slice(0, 90)}</div>}
                  {l.lost_reason && <div className="crm-small" style={{ color: "#c62f3b" }}>Lost: {l.lost_reason.replace(/_/g, " ")}</div>}
                </td>
                <td>{l.lead_owner_id ? ownerName.get(l.lead_owner_id) || "Staff member" : <span className="crm-muted">Unassigned</span>}</td>
                <td>{(l.lead_source || "—").replace(/_/g, " ")}</td>
                <td>{fmtDateTime(l.first_contact_at || l.created_at)}</td>
                <td>{fmtDateTime(l.last_activity_at)}</td>
                <td>{l.next_follow_up_at ? fmtDateTime(l.next_follow_up_at) : "—"}</td>
                <td><span className="crm-pill">{l.status}</span></td>
                <td>{l.booking_outcome ? l.booking_outcome.replace(/_/g, " ") : "—"}</td>
                <td>{l.conversion_date ? fmtDateTime(l.conversion_date) : "—"}</td>
                <td><LeadRowControls lead={l} /></td>
              </tr>
            ))}
            {leads.length === 0 && <tr><td colSpan={10} className="crm-empty">No leads match. Create one or clear the filters.</td></tr>}
          </tbody>
        </table>
      </div>
    </div>
  );
}

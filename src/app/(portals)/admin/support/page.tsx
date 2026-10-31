import type { Metadata } from "next";
import Link from "next/link";
import { db, T, listTickets, evaluateSla, type TicketFilters } from "@/lib/trust/support";
import { getAdminIdentity } from "@/lib/admin/gate";
import { DEPARTMENTS, REQUESTER_LABELS, SORTS, fmtDateTime, timeAgo } from "@/lib/trust/constants";
import { SaveViewForm, DeleteViewButton, NewTicketForm } from "@/components/trust/admin-widgets";

export const metadata: Metadata = { title: "Support Desk — UnSaid Admin" };
export const dynamic = "force-dynamic";

const STATUS_PILL: Record<string, string> = { open: "amber", pending: "", resolved: "green", closed: "gray" };
const PRIO_PILL: Record<string, string> = { urgent: "red", high: "amber", normal: "gray", low: "gray" };

export default async function SupportQueuePage({ searchParams }: { searchParams: Promise<Record<string, string | undefined>> }) {
  const sp = await searchParams;
  const identity = await getAdminIdentity();
  const sb = db();
  const f: TicketFilters = {
    status: sp.status, requesterType: sp.requester_type, category: sp.category,
    priority: sp.priority, assignee: sp.assignee, team: sp.team, q: sp.q, sort: sp.sort, view: sp.view,
  };
  const [{ tickets, count }, queuesRes, teamsRes, staffRes, allRes] = await Promise.all([
    listTickets(f, identity?.portalUserId),
    sb.from("support_queues").select("*").order("sort_order"),
    sb.from("support_teams").select("id, name").eq("is_active", true).order("name"),
    sb.from("portal_users").select("id, display_name, email").eq("tenant_id", T()).eq("is_active", true).order("display_name"),
    sb.from("support_tickets").select("status, assigned_staff_id, requester_type").eq("tenant_id", T()).is("deleted_at", null).limit(5000),
  ]);
  const queues = queuesRes.data ?? [];
  const teams = teamsRes.data ?? [];
  const staff = staffRes.data ?? [];
  const all = allRes.data ?? [];
  const openCount = all.filter((t: any) => t.status === "open" || t.status === "pending").length;
  const unassigned = all.filter((t: any) => (t.status === "open" || t.status === "pending") && !t.assigned_staff_id).length;
  const mine = identity ? all.filter((t: any) => (t.status === "open" || t.status === "pending") && t.assigned_staff_id === identity.portalUserId).length : 0;
  const awaiting = all.filter((t: any) => t.status === "pending").length;
  const resolved = all.filter((t: any) => t.status === "resolved").length;
  const byType = (t: string) => all.filter((x: any) => x.requester_type === t && (x.status === "open" || x.status === "pending")).length;
  const staffName = (id: string | null) => staff.find((s: any) => s.id === id)?.display_name || staff.find((s: any) => s.id === id)?.email || null;
  const viewHref = (patch: Record<string, string>) => {
    const p = new URLSearchParams();
    Object.entries(patch).forEach(([k, v]) => v && p.set(k, v));
    return `/admin/support${p.toString() ? `?${p}` : ""}`;
  };
  const currentFilter = Object.fromEntries(Object.entries(f).filter(([, v]) => v));

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Support Desk</h1>
        <p>{openCount} open across every user type · {count} in this view{identity ? ` · signed in as ${identity.displayName || identity.email}` : " · sign in for personal views"}</p>
      </div>
      <div style={{ marginBottom: 14 }}><NewTicketForm staff={staff} teams={teams} /></div>
      <div className="ts-grid">
        <aside>
          <div className="ts-card">
            <h3>Views</h3>
            <Link className={`ts-side-link ${!sp.status && !sp.view ? "on" : ""}`} href={viewHref({})} data-tip="Every ticket that still needs an answer or a fix.">All open<span className="n">{openCount}</span></Link>
            <Link className={`ts-side-link ${sp.status === "open" ? "on" : ""}`} href={viewHref({ status: "open" })} data-tip="Tickets marked “open” — work in progress.">Open<span className="n">{all.filter((t: any) => t.status === "open").length}</span></Link>
            <Link className={`ts-side-link ${sp.assignee === "unassigned" ? "on" : ""}`} href={viewHref({ assignee: "unassigned" })} data-tip="Tickets nobody has claimed yet. These need someone — maybe you.">Unassigned<span className="n">{unassigned}</span></Link>
            <Link className={`ts-side-link ${sp.assignee === "me" ? "on" : ""}`} href={viewHref({ assignee: "me" })} data-tip="Tickets assigned to you personally.">Mine<span className="n">{mine}</span></Link>
            <Link className={`ts-side-link ${sp.status === "pending" ? "on" : ""}`} href={viewHref({ status: "pending" })} data-tip="You've replied and you're waiting for the person to answer back. The ball is in their court.">Awaiting requester<span className="n">{awaiting}</span></Link>
            <Link className={`ts-side-link ${sp.status === "resolved" ? "on" : ""}`} href={viewHref({ status: "resolved" })} data-tip="Finished tickets — the person's problem was solved.">Resolved<span className="n">{resolved}</span></Link>
            <Link className={`ts-side-link ${sp.status === "any" ? "on" : ""}`} href={viewHref({ status: "any" })} data-tip="Absolutely every ticket, open and finished alike.">All statuses</Link>
            <h4>By user type</h4>
            {["customer", "employee", "partner", "franchise", "external"].map((t) => (
              <Link key={t} className={`ts-side-link ${sp.requester_type === t ? "on" : ""}`} href={viewHref({ requester_type: t })} data-tip="Show only tickets from this kind of person.">
                {REQUESTER_LABELS[t]}<span className="n">{byType(t)}</span>
              </Link>
            ))}
            <h4>Saved views</h4>
            {queues.length === 0 && <p style={{ fontSize: 12.5, color: "var(--muted)" }}>No saved views yet — filter the queue, name it below, and it lives here.</p>}
            {queues.map((q: any) => (
              <div key={q.id} className="ts-row" style={{ justifyContent: "space-between" }}>
                <Link className={`ts-side-link ${sp.view === q.id ? "on" : ""}`} href={viewHref({ view: q.id })}>{q.name}{q.scope === "master" ? " (master)" : ""}</Link>
                {q.scope !== "master" && <DeleteViewButton id={q.id} />}
              </div>
            ))}
            <SaveViewForm filter={currentFilter} />
            <p style={{ fontSize: 12, color: "var(--muted)", marginTop: 10 }}>Scope: this tenant. Master-scope views are shared by the platform desk.</p>
          </div>
        </aside>
        <section>
          <form className="ts-card" method="get">
            <h3>Ticket filters</h3>
            <div className="ts-filters">
              <select className="ts-select" name="status" defaultValue={sp.status ?? ""}>
                <option value="">Open + pending</option>
                <option value="any">Any status</option>
                {["open", "pending", "resolved", "closed"].map((s) => <option key={s} value={s}>{s}</option>)}
              </select>
              <select className="ts-select" name="requester_type" defaultValue={sp.requester_type ?? ""}>
                <option value="">All user types</option>
                {["customer", "employee", "partner", "franchise", "external"].map((s) => <option key={s} value={s}>{REQUESTER_LABELS[s]}</option>)}
              </select>
              <select className="ts-select" name="category" defaultValue={sp.category ?? ""}>
                <option value="">All departments</option>
                {DEPARTMENTS.map((d) => <option key={d.code} value={d.code}>{d.label}</option>)}
              </select>
              <select className="ts-select" name="priority" defaultValue={sp.priority ?? ""}>
                <option value="">Any priority</option>
                {["urgent", "high", "normal", "low"].map((s) => <option key={s} value={s}>{s}</option>)}
              </select>
              <select className="ts-select" name="assignee" defaultValue={sp.assignee ?? ""}>
                <option value="">Anyone</option>
                <option value="me">Mine</option>
                <option value="unassigned">Unassigned</option>
                {staff.map((s: any) => <option key={s.id} value={s.id}>{s.display_name || s.email}</option>)}
              </select>
              <select className="ts-select" name="team" defaultValue={sp.team ?? ""}>
                <option value="">All teams</option>
                {teams.map((t: any) => <option key={t.id} value={t.id}>{t.name}</option>)}
              </select>
              <select className="ts-select" name="sort" defaultValue={sp.sort ?? "recent"}>
                {SORTS.map((s) => <option key={s.code} value={s.code}>{s.label}</option>)}
              </select>
              <input className="ts-input" name="q" placeholder="Search subject, ref, email…" defaultValue={sp.q ?? ""} />
            </div>
            <div className="ts-row" style={{ marginTop: 10 }}>
              <button className="ts-btn sm" type="submit" data-tip="Filter the ticket list using the choices above.">Apply filters</button>
              <Link className="ts-btn sm gray" href="/admin/support" data-tip="Clear every filter and go back to the full open-ticket list.">Reset</Link>
            </div>
          </form>
          <div className="ts-card" style={{ padding: 0, overflow: "hidden" }}>
            {tickets.length === 0 ? (
              <div className="ts-empty">No tickets match this view.</div>
            ) : (
              <table className="ts-table">
                <thead><tr><th>Ticket</th><th>Requester</th><th>Status</th><th>Priority</th><th>Department</th><th>Assignee</th><th>SLA</th><th>Last activity</th></tr></thead>
                <tbody>
                  {tickets.map((t: any) => {
                    const sla = evaluateSla(t);
                    return (
                      <tr key={t.id}>
                        <td><Link href={`/admin/support/${t.id}`} data-tip="Open this ticket — read the conversation and reply from here."><b>{t.ticket_ref}</b></Link><br /><span style={{ color: "var(--muted)" }}>{t.subject}</span></td>
                        <td>{t.requester_name || t.requester_email || "—"}<br /><span className="ts-pill gray">{REQUESTER_LABELS[t.requester_type] || t.requester_type}</span></td>
                        <td><span className={`ts-pill ${STATUS_PILL[t.status] ?? ""}`} data-tip={t.status === "open" ? "Open — needs work." : t.status === "pending" ? "Waiting on the requester to reply." : t.status === "resolved" ? "Solved." : t.status === "closed" ? "Closed and filed away." : "Where this ticket stands right now."}>{t.status}</span></td>
                        <td><span className={`ts-pill ${PRIO_PILL[t.priority] ?? ""}`} data-tip="How urgent this ticket is. Urgent and high should be answered first.">{t.priority}</span></td>
                        <td>{DEPARTMENTS.find((d) => d.code === t.category)?.label || t.category}</td>
                        <td>{staffName(t.assigned_staff_id) || <span style={{ color: "var(--muted)" }}>Unassigned</span>}</td>
                        <td>{sla.resolution === "breached" || sla.firstResponse === "breached" ? <span className="ts-pill red" data-tip="“SLA” is your promised reply time. Breached means this ticket waited longer than promised — answer it first.">breached</span> : sla.resolution === "due" || sla.firstResponse === "due" ? <span className="ts-pill amber" data-tip="“SLA” is your promised reply time. This ticket is getting close to the deadline — answer it soon.">due soon</span> : <span style={{ color: "var(--muted)" }}>—</span>}</td>
                        <td title={fmtDateTime(t.last_message_at || t.created_at)}>{timeAgo(t.last_message_at || t.created_at)}</td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            )}
          </div>
        </section>
      </div>
    </div>
  );
}

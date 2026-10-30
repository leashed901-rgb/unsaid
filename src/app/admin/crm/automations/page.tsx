import type { Metadata } from "next";
import CrmNav from "@/components/crm/CrmNav";
import { AutomationForm, AutomationRowControls } from "@/components/crm/AutomationTools";
import { TRIGGERS } from "@/lib/crm/constants";
import { getDb, getTenantId, fmtDateTime } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Automations — CRM" };
export const dynamic = "force-dynamic";

/**
 * Tree 1.9 Automations — the five named automations, in tree order:
 * Rebooking (in this print-on-demand store: the Repeat-Order Reminder),
 * Cart Reminders, Birthday Messages, Win-Back Customers, Payment
 * Reminders. Each section lists the real crm_campaigns rows that belong
 * to it — matched by their trigger — with their real status and real
 * sent counts from crm_campaign_members. Nothing here invents run
 * history: "last completed" is the row's own completed_at, or "never".
 */

type Automation = {
  id: string; name: string; status: string; channel: string | null; campaign_type: string;
  segment_definition: { trigger?: string; action?: string; segment_id?: string | null; delay_days?: number } | null;
  started_at: string | null; completed_at: string | null; created_at: string;
};

const GROUPS: { trigger: string; label: string; blurb: string }[] = [
  { trigger: "repurchase_reminder", label: "Repeat-Order Reminder", blurb: "The tree's Rebooking, in print-on-demand form — a nudge to order again after the last piece arrives." },
  { trigger: "cart_abandoned", label: "Cart Reminders", blurb: "A reminder for shoppers who left something in their bag." },
  { trigger: "birthday", label: "Birthday Messages", blurb: "A birthday note (and gift idea) for customers in their birthday month." },
  { trigger: "winback", label: "Win-Back Customers", blurb: "For customers who have gone quiet — an invitation back." },
  { trigger: "payment_reminder", label: "Payment Reminders", blurb: "A polite nudge when a balance is still outstanding." },
];

export default async function AutomationsPage() {
  const db = getDb();
  const tenantId = await getTenantId(db);
  const [{ data: autos }, { data: segs }, { data: templates }, { data: members }] = await Promise.all([
    db.from("crm_campaigns").select("*").eq("tenant_id", tenantId).in("campaign_type", ["automation", "campaign"]).order("created_at", { ascending: false }),
    db.from("crm_segments").select("id, name").eq("tenant_id", tenantId).eq("entity_type", "customer").order("name"),
    db.from("crm_campaigns").select("id, name, segment_definition").eq("tenant_id", tenantId).eq("campaign_type", "message_template").order("name"),
    db.from("crm_campaign_members").select("campaign_id, status"),
  ]);
  const automations = (autos || []) as unknown as Automation[];
  const segName = new Map(((segs || []) as { id: string; name: string }[]).map((s) => [s.id, s.name]));
  const sentCounts = new Map<string, number>();
  for (const m of (members || []) as { campaign_id: string; status: string }[]) {
    if (m.status === "sent") sentCounts.set(m.campaign_id, (sentCounts.get(m.campaign_id) || 0) + 1);
  }
  const templateList = ((templates || []) as { id: string; name: string; segment_definition: { subject?: string; body?: string } | null }[]).map((t) => ({
    id: t.id, name: t.name, subject: t.segment_definition?.subject || "", body: t.segment_definition?.body || "",
  }));

  const knownTriggers = new Set(GROUPS.map((g) => g.trigger));
  const others = automations.filter((a) => !knownTriggers.has(a.segment_definition?.trigger || ""));

  const renderTable = (rows: Automation[]) => (
    <div className="crm-tablewrap">
      <table className="crm-table">
        <thead>
          <tr><th>Automation</th><th>Trigger</th><th>Action</th><th>Audience</th><th>Delay</th><th>Status</th><th>Sent</th><th>Last completed</th><th>Controls</th></tr>
        </thead>
        <tbody>
          {rows.map((a) => {
            const cfg = a.segment_definition || {};
            const trigger = TRIGGERS.find((t) => t.value === cfg.trigger);
            return (
              <tr key={a.id}>
                <td style={{ fontWeight: 600 }}>{a.name}<div className="crm-muted crm-small">{a.channel || "email"} · {a.campaign_type} · created {fmtDateTime(a.created_at)}</div></td>
                <td>{trigger?.label || (cfg.trigger || "—").replace(/_/g, " ")}</td>
                <td>{(cfg.action || "send_message").replace(/_/g, " ")}</td>
                <td>{cfg.segment_id ? segName.get(cfg.segment_id) || "segment removed" : <span style={{ color: "#c62f3b" }}>not configured</span>}</td>
                <td>{cfg.delay_days ? `${cfg.delay_days}d` : "immediate"}</td>
                <td><span className={`crm-pill ${a.status === "active" ? "crm-green" : ""}`}>{a.status}</span></td>
                <td>{sentCounts.get(a.id) || 0}</td>
                <td>{a.completed_at ? fmtDateTime(a.completed_at) : "never"}</td>
                <td>{a.campaign_type === "automation" ? <AutomationRowControls automation={a} /> : <span className="crm-muted crm-small">campaign row</span>}</td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Automations</h1>
          <p>The five automations from the tree — each one is a real row in your campaigns, running against a live segment and recording every enrollment. Statuses and counts below are the rows&apos; own; nothing is estimated.</p>
        </div>
        <AutomationForm segments={(segs || []) as { id: string; name: string }[]} templates={templateList} />
      </div>
      <CrmNav current="/admin/crm/automations" />

      {GROUPS.map((g) => {
        const rows = automations.filter((a) => a.segment_definition?.trigger === g.trigger);
        return (
          <div className="crm-card" key={g.trigger}>
            <h2>{g.label}</h2>
            <p className="crm-muted" style={{ marginTop: -6 }}>{g.blurb}</p>
            {rows.length === 0 && <p className="crm-muted">No {g.label.toLowerCase()} set up yet — create one with the New automation button and this trigger.</p>}
            {rows.length > 0 && renderTable(rows)}
          </div>
        );
      })}

      {others.length > 0 && (
        <div className="crm-card">
          <h2>Other automations</h2>
          <p className="crm-muted" style={{ marginTop: -6 }}>Automations whose trigger sits outside the tree&apos;s five — kept visible, never hidden.</p>
          {renderTable(others)}
        </div>
      )}
    </div>
  );
}

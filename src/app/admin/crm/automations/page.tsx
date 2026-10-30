import type { Metadata } from "next";
import CrmNav from "@/components/crm/CrmNav";
import { AutomationForm, AutomationRowControls } from "@/components/crm/AutomationTools";
import { TRIGGERS } from "@/lib/crm/constants";
import { getDb, getTenantId, fmtDateTime } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Automations — CRM" };
export const dynamic = "force-dynamic";

type Automation = {
  id: string; name: string; status: string; channel: string | null;
  segment_definition: { trigger?: string; action?: string; segment_id?: string | null; delay_days?: number } | null;
  started_at: string | null; completed_at: string | null; created_at: string;
};

export default async function AutomationsPage() {
  const db = getDb();
  const tenantId = await getTenantId(db);
  const [{ data: autos }, { data: segs }, { data: templates }, { data: members }] = await Promise.all([
    db.from("crm_campaigns").select("*").eq("tenant_id", tenantId).eq("campaign_type", "automation").order("created_at", { ascending: false }),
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

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Automations</h1>
          <p>Repurchase reminders, cart reminders, birthday messages, win-backs, and payment reminders — each runs against a live segment and records every enrollment.</p>
        </div>
        <AutomationForm segments={(segs || []) as { id: string; name: string }[]} templates={templateList} />
      </div>
      <CrmNav current="/admin/crm/automations" />

      <div className="crm-tablewrap">
        <table className="crm-table">
          <thead>
            <tr><th>Automation</th><th>Trigger</th><th>Action</th><th>Audience</th><th>Delay</th><th>Status</th><th>Sent</th><th>Last run</th><th>Controls</th></tr>
          </thead>
          <tbody>
            {automations.map((a) => {
              const cfg = a.segment_definition || {};
              const trigger = TRIGGERS.find((t) => t.value === cfg.trigger);
              return (
                <tr key={a.id}>
                  <td style={{ fontWeight: 600 }}>{a.name}<div className="crm-muted crm-small">{a.channel || "email"} · created {fmtDateTime(a.created_at)}</div></td>
                  <td>{trigger?.label || (cfg.trigger || "—").replace(/_/g, " ")}</td>
                  <td>{(cfg.action || "send_message").replace(/_/g, " ")}</td>
                  <td>{cfg.segment_id ? segName.get(cfg.segment_id) || "segment removed" : <span style={{ color: "#c62f3b" }}>not configured</span>}</td>
                  <td>{cfg.delay_days ? `${cfg.delay_days}d` : "immediate"}</td>
                  <td><span className={`crm-pill ${a.status === "active" ? "crm-green" : ""}`}>{a.status}</span></td>
                  <td>{sentCounts.get(a.id) || 0}</td>
                  <td>{a.completed_at ? fmtDateTime(a.completed_at) : "never"}</td>
                  <td><AutomationRowControls automation={a} /></td>
                </tr>
              );
            })}
            {automations.length === 0 && <tr><td colSpan={9} className="crm-empty">No automations yet — create the first one.</td></tr>}
          </tbody>
        </table>
      </div>
    </div>
  );
}

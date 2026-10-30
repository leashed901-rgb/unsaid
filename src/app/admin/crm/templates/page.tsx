import type { Metadata } from "next";
import CrmNav from "@/components/crm/CrmNav";
import { TemplateForm, DeleteTemplateButton } from "@/components/crm/TemplateTools";
import { getDb, getTenantId, fmtDate } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Message Templates — CRM" };
export const dynamic = "force-dynamic";

type Template = {
  id: string; name: string; channel: string;
  segment_definition: { subject?: string; body?: string } | null; created_at: string;
};

export default async function TemplatesPage({
  searchParams,
}: {
  searchParams: Promise<{ channel?: string }>;
}) {
  const sp = await searchParams;
  const db = getDb();
  const tenantId = await getTenantId(db);
  let query = db
    .from("crm_campaigns")
    .select("*")
    .eq("tenant_id", tenantId)
    .eq("campaign_type", "message_template")
    .order("name");
  if (sp.channel) query = query.eq("channel", sp.channel);
  const { data } = await query;
  const templates = (data || []) as unknown as Template[];

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Message templates</h1>
          <p>Reusable email and SMS copy for the profile composer, automations, and campaigns. The tree (1.3) files templates inside each customer profile&apos;s Communication section — they live there too; this page remains as the all-templates manager. Filter by channel below.</p>
        </div>
        <TemplateForm />
      </div>
      <CrmNav current="/admin/crm/templates" />

      <div className="crm-toolbar">
        <a className={`crm-chip${!sp.channel ? " crm-on" : ""}`} href="/admin/crm/templates">All channels</a>
        <a className={`crm-chip${sp.channel === "email" ? " crm-on" : ""}`} href="/admin/crm/templates?channel=email">Email</a>
        <a className={`crm-chip${sp.channel === "sms" ? " crm-on" : ""}`} href="/admin/crm/templates?channel=sms">SMS</a>
      </div>

      <div className="crm-grid2">
        {templates.map((t) => (
          <div className="crm-card" key={t.id}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 10 }}>
              <h3 style={{ margin: 0 }}>{t.name}</h3>
              <span className="crm-pill">{t.channel}</span>
            </div>
            {t.segment_definition?.subject && <div style={{ fontWeight: 600, marginTop: 8 }}>{t.segment_definition.subject}</div>}
            <p className="crm-small" style={{ whiteSpace: "pre-wrap" }}>{t.segment_definition?.body || ""}</p>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span className="crm-muted crm-small">Created {fmtDate(t.created_at)}</span>
              <DeleteTemplateButton id={t.id} />
            </div>
          </div>
        ))}
        {templates.length === 0 && (
          <div className="crm-card crm-empty">No templates for this channel yet.</div>
        )}
      </div>
    </div>
  );
}

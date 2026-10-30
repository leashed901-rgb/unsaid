import type { Metadata } from "next";
import Link from "next/link";
import CrmNav from "@/components/crm/CrmNav";
import { NewSegmentButton } from "@/components/crm/SegmentTools";
import { getDb, getTenantId, evaluateSegment, type SegmentDefinition } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Customer Segments — CRM" };
export const dynamic = "force-dynamic";

const GROUPS: { key: string; label: string; blurb: string }[] = [
  { key: "lifecycle", label: "Lifecycle stages", blurb: "New lead → new customer → active → VIP → returning → lapsed → at risk → lost." },
  { key: "health", label: "Lifecycle health", blurb: "Healthy, needs attention, at risk." },
  { key: "behavioral", label: "Behavioral segments", blurb: "Frequent buyers, high lifetime value, price sensitive, online-only shoppers." },
  { key: "operational", label: "Operational segments", blurb: "Missing documents or contact details, outstanding balance, no recent purchase." },
  { key: "marketing", label: "Marketing segments", blurb: "Birthday this month, win-back candidates, nurture, inactive 90+ days." },
  { key: "tag", label: "Tags", blurb: "Tag-driven groupings — VIP, referral partner, staff, wholesale, high maintenance." },
];

type Segment = {
  id: string; name: string; description: string | null; segment_type: string;
  definition: SegmentDefinition; is_active: boolean;
};

export default async function SegmentsPage() {
  const db = getDb();
  const tenantId = await getTenantId(db);
  const { data } = await db
    .from("crm_segments")
    .select("*")
    .eq("tenant_id", tenantId)
    .eq("entity_type", "customer")
    .order("name");
  const segments = (data || []) as unknown as Segment[];
  const counts = new Map<string, number>();
  for (const s of segments) {
    const members = await evaluateSegment(db, tenantId, s.definition || { rules: [] });
    counts.set(s.id, members.length);
  }
  const { data: tagData } = await db
    .from("crm_tags")
    .select("id, name, color")
    .eq("tenant_id", tenantId)
    .eq("entity_type", "customer")
    .order("name");
  const tags = (tagData || []) as { id: string; name: string; color: string | null }[];
  const { data: assignData } = await db.from("crm_customer_tag_assignments").select("tag_id");
  const tagCounts = new Map<string, number>();
  for (const a of (assignData || []) as { tag_id: string }[]) tagCounts.set(a.tag_id, (tagCounts.get(a.tag_id) || 0) + 1);

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Customer segments</h1>
          <p>Rule-based segments, evaluated live against real customer data. Refresh writes membership rows for campaigns and automations.</p>
        </div>
        <NewSegmentButton />
      </div>
      <CrmNav current="/admin/crm/segments" />

      {GROUPS.map((g) => {
        const inGroup = segments.filter((s) => s.segment_type === g.key);
        if (g.key === "tag") {
          return (
            <div className="crm-card" key={g.key}>
              <h2>{g.label}</h2>
              <p className="crm-muted" style={{ marginTop: -6 }}>{g.blurb}</p>
              <div className="crm-chips">
                {tags.map((t) => (
                  <span key={t.id} className="crm-chip">{t.name} · {tagCounts.get(t.id) || 0}</span>
                ))}
                {tags.length === 0 && <span className="crm-muted">No customer tags yet — create them from a customer profile.</span>}
              </div>
              {inGroup.length > 0 && (
                <div className="crm-tablewrap" style={{ marginTop: 12 }}>
                  <table className="crm-table">
                    <thead><tr><th>Segment</th><th>Members</th><th>Status</th><th></th></tr></thead>
                    <tbody>
                      {inGroup.map((s) => (
                        <tr key={s.id}>
                          <td><Link href={`/admin/crm/segments/${s.id}`}>{s.name}</Link></td>
                          <td>{counts.get(s.id) ?? 0}</td>
                          <td><span className={`crm-pill ${s.is_active ? "crm-green" : ""}`}>{s.is_active ? "active" : "paused"}</span></td>
                          <td><Link className="crm-btn crm-ghost crm-sm" href={`/admin/crm/segments/${s.id}`}>Open</Link></td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          );
        }
        return (
          <div className="crm-card" key={g.key}>
            <h2>{g.label}</h2>
            <p className="crm-muted" style={{ marginTop: -6 }}>{g.blurb}</p>
            {inGroup.length === 0 && <p className="crm-muted">No segments in this group yet — create one with the builder.</p>}
            {inGroup.length > 0 && (
              <div className="crm-tablewrap">
                <table className="crm-table">
                  <thead><tr><th>Segment</th><th>Description</th><th>Members</th><th>Status</th><th></th></tr></thead>
                  <tbody>
                    {inGroup.map((s) => (
                      <tr key={s.id}>
                        <td><Link href={`/admin/crm/segments/${s.id}`}>{s.name}</Link></td>
                        <td className="crm-muted">{s.description || "—"}</td>
                        <td>{counts.get(s.id) ?? 0}</td>
                        <td><span className={`crm-pill ${s.is_active ? "crm-green" : ""}`}>{s.is_active ? "active" : "paused"}</span></td>
                        <td><Link className="crm-btn crm-ghost crm-sm" href={`/admin/crm/segments/${s.id}`}>Open</Link></td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
}

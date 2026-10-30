import type { Metadata } from "next";
import CrmNav from "@/components/crm/CrmNav";
import MergeTool from "@/components/crm/MergeTool";
import { getDb, getTenantId, customerName } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Customer Data Management — CRM" };
export const dynamic = "force-dynamic";

type Row = {
  id: string; first_name: string | null; last_name: string | null; company_name: string | null;
  email: string | null; phone: string | null; mobile_phone: string | null;
  created_at: string; lifetime_value: number | null; last_activity_at: string | null;
};

export default async function DedupePage() {
  const db = getDb();
  const tenantId = await getTenantId(db);
  const { data } = await db
    .from("crm_customers")
    .select("id, first_name, last_name, company_name, email, phone, mobile_phone, created_at, lifetime_value, last_activity_at")
    .eq("tenant_id", tenantId)
    .is("merged_into_customer_id", null)
    .order("created_at", { ascending: true })
    .limit(2000);
  const rows = (data || []) as unknown as Row[];

  const byKey = new Map<string, Row[]>();
  const missingContact: Row[] = [];
  for (const r of rows) {
    const email = (r.email || "").trim().toLowerCase();
    const phone = (r.mobile_phone || r.phone || "").replace(/\D/g, "");
    if (email) byKey.set(`email:${email}`, [...(byKey.get(`email:${email}`) || []), r]);
    if (phone.length >= 7) byKey.set(`phone:${phone}`, [...(byKey.get(`phone:${phone}`) || []), r]);
    if (!email && !phone) missingContact.push(r);
  }
  const groups = [...byKey.entries()].filter(([, arr]) => arr.length > 1);
  const missingEmail = rows.filter((r) => !r.email);
  const missingPhone = rows.filter((r) => !r.phone && !r.mobile_phone);

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>Customer data management</h1>
          <p>Duplicate detection and merges. Merging re-points every note, message, document, order, invoice, and tag to the surviving record and combines lifetime value and balance.</p>
        </div>
      </div>
      <CrmNav current="/admin/crm/dedupe" />

      <div className="crm-stats">
        <div className="crm-stat"><div className="crm-stat-label">Customers scanned</div><div className="crm-stat-value">{rows.length}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Duplicate groups</div><div className="crm-stat-value">{groups.length}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Missing email</div><div className="crm-stat-value">{missingEmail.length}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Missing phone</div><div className="crm-stat-value">{missingPhone.length}</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Missing both</div><div className="crm-stat-value">{missingContact.length}</div></div>
      </div>

      {groups.map(([key, arr]) => (
        <div className="crm-card" key={key}>
          <h2>Possible duplicates — same {key.split(":")[0]}: <span style={{ fontWeight: 400 }}>{key.slice(key.indexOf(":") + 1)}</span></h2>
          <MergeTool
            groupKey={key}
            customers={arr.map((r) => ({ ...r, name: customerName(r as never) }))}
          />
        </div>
      ))}
      {groups.length === 0 && (
        <div className="crm-card crm-empty">No duplicate groups found in the current customer base.</div>
      )}

      <div className="crm-grid2">
        <div className="crm-card">
          <h2>Missing email ({missingEmail.length})</h2>
          {missingEmail.slice(0, 25).map((r) => (
            <div key={r.id} className="crm-small" style={{ padding: "4px 0" }}>
              <a href={`/admin/crm/customers/${r.id}`} style={{ fontWeight: 600, color: "inherit" }}>{customerName(r as never)}</a>
              <span className="crm-muted"> · {r.mobile_phone || r.phone || "no phone either"}</span>
            </div>
          ))}
          {missingEmail.length === 0 && <p className="crm-muted">Every customer has an email on file.</p>}
        </div>
        <div className="crm-card">
          <h2>Missing phone ({missingPhone.length})</h2>
          {missingPhone.slice(0, 25).map((r) => (
            <div key={r.id} className="crm-small" style={{ padding: "4px 0" }}>
              <a href={`/admin/crm/customers/${r.id}`} style={{ fontWeight: 600, color: "inherit" }}>{customerName(r as never)}</a>
              <span className="crm-muted"> · {r.email || "no email either"}</span>
            </div>
          ))}
          {missingPhone.length === 0 && <p className="crm-muted">Every customer has a phone on file.</p>}
        </div>
      </div>
    </div>
  );
}

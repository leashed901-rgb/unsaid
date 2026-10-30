import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import CrmNav from "@/components/crm/CrmNav";
import CustomerActions, { CustomerLite } from "@/components/crm/CustomerActions";
import { SegmentRowControls, EditSegmentButton, DeleteSegmentButton } from "@/components/crm/SegmentTools";
import { getDb, getTenantId, evaluateSegment, customerName, fmtMoney, fmtDate, type SegmentDefinition } from "@/lib/crm/data";

export const metadata: Metadata = { title: "Segment — CRM" };
export const dynamic = "force-dynamic";

export default async function SegmentDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const db = getDb();
  const tenantId = await getTenantId(db);
  const { data } = await db.from("crm_segments").select("*").eq("tenant_id", tenantId).eq("id", id).maybeSingle();
  if (!data) notFound();
  const segment = data as {
    id: string; name: string; description: string | null; segment_type: string;
    definition: SegmentDefinition; is_active: boolean; created_at: string; updated_at: string | null;
  };
  const members = await evaluateSegment(db, tenantId, segment.definition || { rules: [] });
  const { data: stored } = await db
    .from("crm_segment_memberships")
    .select("customer_id")
    .eq("segment_id", id)
    .is("exited_at", null);
  const storedCount = (stored || []).length;

  return (
    <div>
      <div className="crm-head">
        <div>
          <h1>{segment.name}</h1>
          <p>{segment.description || ""} · {(segment.segment_type || "").replace(/_/g, " ")} segment · {segment.is_active ? "active" : "paused"}</p>
        </div>
        <span style={{ display: "inline-flex", gap: 8 }}>
          <EditSegmentButton segment={{ ...segment, definition: { match: segment.definition?.match, rules: (segment.definition?.rules || []).map((r) => ({ field: r.field, op: r.op, value: String(r.value) })) } }} />
          <DeleteSegmentButton segmentId={segment.id} />
        </span>
      </div>
      <CrmNav current="/admin/crm/segments" />

      <div className="crm-stats">
        <div className="crm-stat"><div className="crm-stat-label">Live members</div><div className="crm-stat-value">{members.length}</div><div className="crm-stat-sub">evaluated from rules right now</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Stored memberships</div><div className="crm-stat-value">{storedCount}</div><div className="crm-stat-sub">rows automations read</div></div>
        <div className="crm-stat"><div className="crm-stat-label">Rules</div><div className="crm-stat-value">{(segment.definition?.rules || []).length}</div><div className="crm-stat-sub">match: {segment.definition?.match || "all"}</div></div>
      </div>

      <div className="crm-card">
        <h2>Definition</h2>
        {(segment.definition?.rules || []).length === 0 && <p className="crm-muted">No rules — this segment matches nobody until rules are added.</p>}
        <div className="crm-chips">
          {(segment.definition?.rules || []).map((r, i) => (
            <span key={i} className="crm-chip">{r.field.replace(/_/g, " ")} {r.op} {String(r.value)}</span>
          ))}
        </div>
        <div style={{ marginTop: 14 }}>
          <SegmentRowControls segmentId={segment.id} />
          <span className="crm-muted crm-small" style={{ marginLeft: 10 }}>Refresh materializes the live evaluation into membership rows.</span>
        </div>
      </div>

      <div className="crm-card">
        <h2>Members</h2>
        <div className="crm-tablewrap">
          <table className="crm-table">
            <thead><tr><th>Customer</th><th>Stage</th><th>Last purchase</th><th>Lifetime value</th><th>Balance</th><th>Actions</th></tr></thead>
            <tbody>
              {members.map((m) => (
                <tr key={m.id}>
                  <td><Link href={`/admin/crm/customers/${m.id}`}>{customerName(m)}</Link><div className="crm-muted crm-small">{m.email || ""}</div></td>
                  <td><span className="crm-pill">{(m.lifecycle_stage || "—").replace(/_/g, " ")}</span></td>
                  <td>{fmtDate(m.last_purchase)}</td>
                  <td>{fmtMoney(m.lifetime_value)}</td>
                  <td>{fmtMoney(m.outstanding_balance)}</td>
                  <td><CustomerActions customer={m as unknown as CustomerLite} /></td>
                </tr>
              ))}
              {members.length === 0 && <tr><td colSpan={6} className="crm-empty">No customers match this segment&apos;s rules.</td></tr>}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}

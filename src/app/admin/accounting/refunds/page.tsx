import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate, custName } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function RefundsPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: refunds } = await db.from("acct_refunds").select("*, crm_customers(first_name, last_name, company_name)")
    .eq("tenant_id", tenant).order("created_at", { ascending: false }).limit(300);
  const { data: policy } = await db.from("acct_refund_policies").select("*").eq("tenant_id", tenant).limit(1).single();
  const { data: disputes } = await db.from("acct_disputes").select("id, status, amount").eq("tenant_id", tenant);
  const rows = refunds || [];
  const url = "/api/admin/accounting/refunds";
  const totalIssued = round2(rows.filter(r => r.status === "issued").reduce((s, r) => s + Number(r.amount), 0));
  const byType = (t: string) => round2(rows.filter(r => r.refund_type === t).reduce((s, r) => s + Number(r.amount), 0));
  return (
    <div>
      <PageHead title="Refunds & Adjustments" sub="Refunds post against Refunds & Discounts (4090) and clear through Stripe Clearing (1010)." />
      <Kpis items={[
        { label: "Refunds Issued", value: money(totalIssued), foot: `${rows.filter(r => r.status === "issued").length} refunds` },
        { label: "Awaiting Approval", value: money(round2(rows.filter(r => r.status === "requested").reduce((s, r) => s + Number(r.amount), 0))), foot: `${rows.filter(r => r.status === "requested").length} requests` },
        { label: "Adjustments", value: money(byType("adjustment")) },
        { label: "Open Disputes", value: money(round2((disputes || []).filter(d => d.status === "open").reduce((s, d) => s + Number(d.amount), 0))), foot: `${(disputes || []).filter(d => d.status === "open").length} chargebacks / inquiries` },
      ]} />
      <Card title="Issue a Refund">
        <MiniForm url={url} submitLabel="Submit Refund" fields={[
          { name: "order_ref", label: "Order / invoice reference", placeholder: "ORD-1001 or INV-1001" },
          { name: "amount", label: "Amount", type: "number", step: "0.01", required: true },
          { name: "refund_type", label: "Type", options: [{ value: "refund", label: "Refund" }, { value: "adjustment", label: "Adjustment" }] },
          { name: "reason", label: "Reason", placeholder: "Damaged print, wrong size…" },
          { name: "payment_method", label: "Method", options: [{ value: "card", label: "Original card" }, { value: "ach", label: "ACH" }] },
        ]} actionValue="issue" />
        <p style={{ color: "var(--muted)", fontSize: 12, marginTop: 8 }}>
          Policy: refunds at or below {money(policy?.auto_approve_below ?? 25)} issue immediately; above {money(policy?.require_approval_above ?? 100)} an approval is required first.
        </p>
      </Card>
      <Card title="Refund Register">
        <DataTable empty="No refunds yet." cols={[
          { key: "refund_number", label: "Refund" },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "order_ref", label: "Order Ref", render: (r) => r.order_ref || "—" },
          { key: "refund_type", label: "Type" },
          { key: "reason", label: "Reason", render: (r) => r.reason || "—" },
          { key: "created", label: "Requested", render: (r) => fmtDate(r.created_at) },
          { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => (
              <span className="acct-row-actions">
                {r.status === "requested" ? <>
                  <ApiButton url={url} body={{ action: "approve", id: r.id }} className="fabric-btn fabric-btn-sm fabric-btn-primary" confirm="Approve and issue this refund? The journal entry posts now.">Approve & Issue</ApiButton>
                  <ApiButton url={url} body={{ action: "reject", id: r.id }}>Reject</ApiButton>
                </> : null}
                {["requested", "approved"].includes(r.status) ? <ApiButton url={url} body={{ action: "void", id: r.id }} confirm="Void this refund?">Void</ApiButton> : null}
                {r.status === "issued" ? <span style={{ fontSize: 12, color: "var(--muted)" }}>Receipt: refund confirmation {r.refund_number} issued {fmtDate(r.issued_at)}</span> : null}
              </span>
            ),
          },
        ]} rows={rows} />
      </Card>
      <Card title="Refund Policy Settings">
        <MiniForm url={url} submitLabel="Save Policy" initial={policy || {}} fields={[
          { name: "window_days", label: "Refund window (days)", type: "number" },
          { name: "restocking_fee_percent", label: "Restocking fee %", type: "number", step: "0.01" },
          { name: "auto_approve_below", label: "Auto-issue at or below ($)", type: "number", step: "0.01" },
          { name: "require_approval_above", label: "Approval required above ($)", type: "number", step: "0.01" },
          { name: "notes", label: "Policy notes" },
        ]} actionValue="policy" />
      </Card>
    </div>
  );
}

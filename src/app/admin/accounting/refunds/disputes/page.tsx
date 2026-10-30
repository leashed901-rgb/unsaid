import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate, custName } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function DisputesPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: disputes } = await db.from("acct_disputes").select("*, crm_customers(first_name, last_name, company_name)")
    .eq("tenant_id", tenant).order("created_at", { ascending: false }).limit(300);
  const rows = disputes || [];
  const url = "/api/admin/accounting/disputes";
  const ytdChargebacks = round2(rows.filter(d => d.kind === "chargeback").reduce((s, d) => s + Number(d.amount), 0));
  return (
    <div>
      <PageHead title="Disputes & Chargebacks" sub="The dispute center. Accepting or losing a chargeback posts DR Chargeback Expense (6040) / CR Stripe Clearing (1010)." />
      <Kpis items={[
        { label: "Open", value: String(rows.filter(d => d.status === "open").length), foot: money(round2(rows.filter(d => d.status === "open").reduce((s, d) => s + Number(d.amount), 0))) },
        { label: "Evidence Submitted", value: String(rows.filter(d => d.status === "evidence_submitted").length) },
        { label: "Chargebacks (all time)", value: money(ytdChargebacks) },
        { label: "Won / Lost", value: `${rows.filter(d => d.status === "won").length} / ${rows.filter(d => d.status === "lost").length}` },
      ]} />
      <Card title="Log a Dispute">
        <MiniForm url={url} submitLabel="Log Dispute" fields={[
          { name: "order_ref", label: "Order reference", placeholder: "ORD-1001" },
          { name: "processor_dispute_id", label: "Processor dispute ID", placeholder: "dp_…" },
          { name: "kind", label: "Kind", options: [{ value: "chargeback", label: "Chargeback" }, { value: "inquiry", label: "Inquiry" }] },
          { name: "amount", label: "Amount", type: "number", step: "0.01", required: true },
          { name: "reason", label: "Reason", placeholder: "fraudulent, product_not_received…" },
          { name: "evidence_due_at", label: "Evidence due", type: "date" },
        ]} actionValue="create" />
      </Card>
      <Card title="Dispute Center">
        <DataTable empty="No disputes logged." cols={[
          { key: "dispute_number", label: "Dispute" },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "kind", label: "Kind" },
          { key: "reason", label: "Reason", render: (r) => r.reason || "—" },
          { key: "evidence_due_at", label: "Evidence Due", render: (r) => fmtDate(r.evidence_due_at) },
          { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => (
              <span className="acct-row-actions">
                {r.status === "open" ? <>
                  <ApiButton url={url} body={{ action: "submit_evidence", id: r.id }} promptField="notes" promptLabel="Evidence summary (tracking, delivery proof, communications)">Submit Evidence</ApiButton>
                  <ApiButton url={url} body={{ action: "accept", id: r.id }} confirm="Accept this chargeback? Funds are conceded and the expense posts.">Accept</ApiButton>
                </> : null}
                {r.status === "evidence_submitted" ? <>
                  <ApiButton url={url} body={{ action: "won", id: r.id }}>Mark Won</ApiButton>
                  <ApiButton url={url} body={{ action: "lost", id: r.id }} confirm="Mark lost? The chargeback expense posts.">Mark Lost</ApiButton>
                </> : null}
                {r.evidence_notes ? <span style={{ fontSize: 12, color: "var(--muted)" }}>{r.evidence_notes}</span> : null}
              </span>
            ),
          },
        ]} rows={rows} />
      </Card>
    </div>
  );
}

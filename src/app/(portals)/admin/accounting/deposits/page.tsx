import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate, custName } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { MiniForm, ApiButton, CsvButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function DepositsPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: receipts } = await db.from("acct_ar_receipts").select("*, crm_customers(first_name, last_name, company_name)")
    .eq("tenant_id", tenant).like("reference", "DEPOSIT%").order("receipt_date", { ascending: false }).limit(300);
  const deps = receipts || [];
  const held = deps.filter(d => d.status === "held");
  const { data: customers } = await db.from("crm_customers").select("id, first_name, last_name, company_name").eq("tenant_id", tenant).eq("is_active", true);
  const { data: openInvoices } = await db.from("acct_ar_invoices").select("id, invoice_number")
    .eq("tenant_id", tenant).in("status", ["sent", "partially_paid", "draft"]).limit(100);
  const url = "/api/admin/accounting/deposits";
  return (
    <div>
      <PageHead title="Deposits" sub="Customer deposits are held in GL 2350 until applied, released, refunded, or forfeited.">
        <CsvButton filename="deposits.csv" rows={deps.map(d => ({ receipt: d.receipt_number, customer: custName(d.crm_customers), date: d.receipt_date, amount: d.amount, status: d.status }))}>Export</CsvButton>
      </PageHead>
      <Kpis items={[
        { label: "Deposits Held", value: money(round2(held.reduce((s, d) => s + Number(d.amount), 0))), foot: `${held.length} deposits` },
        { label: "Applied", value: money(round2(deps.filter(d => d.status === "applied").reduce((s, d) => s + Number(d.amount), 0))) },
        { label: "Released / Refunded", value: money(round2(deps.filter(d => d.status === "released").reduce((s, d) => s + Number(d.amount), 0))) },
        { label: "Forfeited", value: money(round2(deps.filter(d => d.status === "forfeited").reduce((s, d) => s + Number(d.amount), 0))) },
      ]} />
      <Card title="Collect a Deposit">
        <MiniForm url={url} submitLabel="Collect Deposit" fields={[
          { name: "customer_id", label: "Customer", options: (customers || []).map((c: any) => ({ value: c.id, label: custName(c) })) },
          { name: "invoice_id", label: "For invoice (optional)", options: [{ value: "", label: "Unapplied" }, ...(openInvoices || []).map((i: any) => ({ value: i.id, label: i.invoice_number }))] },
          { name: "amount", label: "Amount", type: "number", step: "0.01", required: true },
          { name: "payment_method", label: "Method", options: [{ value: "card", label: "Card" }, { value: "ach", label: "ACH" }, { value: "cash", label: "Cash" }] },
        ]} actionValue="collect" omitEmpty={["invoice_id"]} />
      </Card>
      <Card title="Deposit Register">
        <DataTable empty="No deposits recorded." cols={[
          { key: "receipt_number", label: "Receipt" },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "receipt_date", label: "Date", render: (r) => fmtDate(r.receipt_date) },
          { key: "payment_method", label: "Method" },
          { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status === "held" ? "sent" : r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => r.status === "held" ? (
              <span className="acct-row-actions">
                <ApiButton url={url} body={{ action: "apply", id: r.id }}>Apply to Invoice</ApiButton>
                <ApiButton url={url} body={{ action: "transfer", id: r.id }} promptField="to_invoice_id" promptLabel="Target invoice ID">Transfer</ApiButton>
                <ApiButton url={url} body={{ action: "release", id: r.id }} confirm="Release this deposit back to the customer?">Release</ApiButton>
                <ApiButton url={url} body={{ action: "refund_deposit", id: r.id }} confirm="Refund this deposit?">Refund</ApiButton>
                <ApiButton url={url} body={{ action: "forfeit", id: r.id }} confirm="Forfeit this deposit to revenue?">Forfeit</ApiButton>
              </span>
            ) : "—",
          },
        ]} rows={deps} />
      </Card>
      <Card title="Deposit Policy">
        <p style={{ margin: 0, color: "var(--muted)", fontSize: 13 }}>
          Deposits are collected against GL 2350 (Customer Deposits liability) and never counted as revenue while held.
          Applying a deposit settles the linked invoice through Accounts Receivable; forfeits recognize the amount as
          Other Income (4010) only when the deposit terms are breached; releases and refunds return cash from the
          operating account. Every movement posts a balanced journal entry.
        </p>
      </Card>
    </div>
  );
}

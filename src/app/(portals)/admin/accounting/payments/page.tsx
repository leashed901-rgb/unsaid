import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate, custName } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { MiniForm, CsvButton } from "@/components/accounting/actions";
import Link from "next/link";

export const dynamic = "force-dynamic";

export default async function PaymentsPage({ searchParams }: { searchParams: Promise<{ view?: string }> }) {
  const { view } = await searchParams;
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: receipts } = await db.from("acct_ar_receipts").select("*, crm_customers(first_name, last_name, company_name)")
    .eq("tenant_id", tenant).order("receipt_date", { ascending: false }).limit(500);
  const all = (receipts || []).filter(r => !String(r.reference || "").startsWith("DEPOSIT"));
  const retail = all.filter(r => !r.processor);
  const ecom = all.filter(r => r.processor);
  const rows = view === "retail" ? retail : view === "ecommerce" ? ecom : all;
  const total = round2(all.reduce((s, r) => s + Number(r.amount), 0));
  const { data: customers } = await db.from("crm_customers").select("id, first_name, last_name, company_name").eq("tenant_id", tenant).eq("is_active", true);
  const { data: openInvoices } = await db.from("acct_ar_invoices").select("id, invoice_number, crm_customers(first_name, last_name, company_name)")
    .eq("tenant_id", tenant).in("status", ["sent", "partially_paid"]).limit(100);
  return (
    <div>
      <PageHead title="Payments" sub="The payment register — every customer receipt, retail and ecommerce.">
        <CsvButton filename="payments.csv" rows={rows.map(r => ({ receipt: r.receipt_number, customer: custName(r.crm_customers), date: r.receipt_date, method: r.payment_method, amount: r.amount, status: r.status }))}>Batch Export</CsvButton>
      </PageHead>
      <Kpis items={[
        { label: "Total Receipts", value: money(total), foot: `${all.length} payments` },
        { label: "Retail Payments", value: money(round2(retail.reduce((s, r) => s + Number(r.amount), 0))), foot: `${retail.length} payments` },
        { label: "Ecommerce Payments", value: money(round2(ecom.reduce((s, r) => s + Number(r.amount), 0))), foot: `${ecom.length} payments` },
        { label: "Largest Payment", value: money(all.length ? Math.max(...all.map(r => Number(r.amount))) : 0) },
      ]} />
      <div className="acct-filterbar">
        <a href="/admin/accounting/payments" className={!view ? "active" : ""}>All Payments</a>
        <a href="/admin/accounting/payments?view=retail" className={view === "retail" ? "active" : ""}>Retail</a>
        <a href="/admin/accounting/payments?view=ecommerce" className={view === "ecommerce" ? "active" : ""}>Ecommerce</a>
      </div>
      <Card title="Record a Payment">
        <MiniForm url="/api/admin/accounting/payments" submitLabel="Record Payment" fields={[
          { name: "customer_id", label: "Customer", options: (customers || []).map((c: any) => ({ value: c.id, label: custName(c) })) },
          { name: "invoice_id", label: "Apply to invoice (optional)", options: [{ value: "", label: "Unapplied" }, ...(openInvoices || []).map((i: any) => ({ value: i.id, label: `${i.invoice_number} · ${custName(i.crm_customers)}` }))] },
          { name: "amount", label: "Amount", type: "number", step: "0.01", required: true },
          { name: "payment_method", label: "Method", options: [{ value: "card", label: "Card" }, { value: "ach", label: "ACH" }, { value: "cash", label: "Cash" }, { value: "check", label: "Check" }] },
          { name: "reference", label: "Reference", placeholder: "INV number or order ref" },
        ]} omitEmpty={["invoice_id"]} />
      </Card>
      <Card title="Payment Register">
        <DataTable empty="No payments in this view." cols={[
          { key: "receipt_number", label: "Receipt", render: (r) => <Link className="acct-link" href={`/admin/accounting/payments/${r.id}`}>{r.receipt_number}</Link> },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "receipt_date", label: "Date", render: (r) => fmtDate(r.receipt_date) },
          { key: "payment_method", label: "Method" },
          { key: "channel", label: "Channel", render: (r) => (r.processor ? "Ecommerce" : "Retail") },
          { key: "reference", label: "Reference", render: (r) => r.reference || "—" },
          { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
        ]} rows={rows} />
      </Card>
    </div>
  );
}

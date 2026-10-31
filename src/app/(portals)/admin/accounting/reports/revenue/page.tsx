import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";

export const dynamic = "force-dynamic";

export default async function RevenueReportPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const [{ data: receipts }, { data: invoices }, { data: disputes }, { data: apPayments }, { data: refunds }] = await Promise.all([
    db.from("acct_ar_receipts").select("*").eq("tenant_id", tenant).limit(2000),
    db.from("acct_ar_invoices").select("*").eq("tenant_id", tenant).neq("status", "voided").limit(2000),
    db.from("acct_disputes").select("*").eq("tenant_id", tenant),
    db.from("acct_ap_payments").select("*").eq("tenant_id", tenant).order("payment_date", { ascending: false }).limit(50),
    db.from("acct_refunds").select("*").eq("tenant_id", tenant).eq("status", "issued"),
  ]);
  const rc = receipts || [], inv = invoices || [];
  const today = new Date().toISOString().slice(0, 10);
  const weekAgo = new Date(Date.now() - 7 * 864e5).toISOString().slice(0, 10);
  const monthStart = today.slice(0, 8) + "01";
  const sum = (rows: any[], col: string, from: string) => round2(rows.filter(r => (r.receipt_date || r.invoice_date) >= from).reduce((s, r) => s + Number(r[col] || 0), 0));
  const grossDay = sum(rc, "amount", today), grossWeek = sum(rc, "amount", weekAgo), grossMonth = sum(rc, "amount", monthStart);
  const chargebacksYTD = round2((disputes || []).filter(d => d.kind === "chargeback").reduce((s, d) => s + Number(d.amount), 0));
  const refundsIssued = round2((refunds || []).reduce((s, r) => s + Number(r.amount), 0));
  // Daily series for the current month
  const byDay = new Map<string, number>();
  for (const r of rc) if (r.receipt_date >= monthStart) byDay.set(r.receipt_date, round2((byDay.get(r.receipt_date) || 0) + Number(r.amount)));
  const days = [...byDay.entries()].sort((a, b) => a[0].localeCompare(b[0])).map(([date, amount], i) => ({ id: i, date, amount }));
  return (
    <div>
      <PageHead title="Revenue Report" sub="Gross receipts by day, week, and month — against payouts, refunds, and chargebacks." />
      <Kpis items={[
        { label: "Gross Receipts — Today", value: money(grossDay) },
        { label: "Gross Receipts — Week", value: money(grossWeek) },
        { label: "Gross Receipts — Month", value: money(grossMonth), foot: `Invoiced ${money(sum(inv, "total", monthStart))} MTD` },
        { label: "Chargebacks (all time)", value: money(chargebacksYTD), foot: `Refunds issued ${money(refundsIssued)}` },
      ]} />
      <div className="acct-grid2">
        <Card title="Daily Gross Receipts (This Month)">
          <DataTable empty="No receipts this month." cols={[
            { key: "date", label: "Day", render: (r) => fmtDate(r.date) },
            { key: "amount", label: "Gross Receipts", align: "right", render: (r) => money(r.amount) },
          ]} rows={days} />
        </Card>
        <Card title="Scheduled Payouts — Vendor Payments">
          <DataTable empty="No vendor payouts yet." cols={[
            { key: "payment_number", label: "Payment" },
            { key: "payment_date", label: "Date", render: (r) => fmtDate(r.payment_date) },
            { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
            { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          ]} rows={apPayments || []} />
        </Card>
      </div>
      <Card title="Disputes & Chargebacks">
        <DataTable empty="No disputes on record." cols={[
          { key: "dispute_number", label: "Dispute" },
          { key: "kind", label: "Kind" },
          { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
        ]} rows={disputes || []} />
      </Card>
    </div>
  );
}

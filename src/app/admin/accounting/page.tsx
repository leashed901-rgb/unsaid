import { createServerClient } from "@/lib/supabase";
import { tenantId, ledgerBalances, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import Link from "next/link";

export const dynamic = "force-dynamic";

export default async function AccountingDashboard() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const monthStart = new Date(); monthStart.setDate(1);
  const ms = monthStart.toISOString().slice(0, 10);

  const [{ data: invoices }, { data: bills }, { data: receipts }, { data: entries }, { data: refunds }, balances] = await Promise.all([
    db.from("acct_ar_invoices").select("*").eq("tenant_id", tenant).neq("status", "voided").limit(1000),
    db.from("acct_ap_bills").select("*").eq("tenant_id", tenant).limit(1000),
    db.from("acct_ar_receipts").select("*").eq("tenant_id", tenant).limit(1000),
    db.from("acct_journal_entries").select("*").eq("tenant_id", tenant).order("entry_date", { ascending: false }).limit(8),
    db.from("acct_refunds").select("*").eq("tenant_id", tenant).eq("status", "requested"),
    ledgerBalances(db, tenant),
  ]);
  const inv = invoices || [], bl = bills || [], rc = receipts || [];
  const outstanding = round2(inv.filter(i => ["sent", "partially_paid"].includes(i.status)).reduce((s, i) => s + Number(i.total) - Number(i.amount_paid) - Number(i.amount_credited), 0));
  const overdue = round2(inv.filter(i => ["sent", "partially_paid"].includes(i.status) && i.due_date < new Date().toISOString().slice(0, 10)).reduce((s, i) => s + Number(i.total) - Number(i.amount_paid) - Number(i.amount_credited), 0));
  const invoicedMTD = round2(inv.filter(i => i.invoice_date >= ms).reduce((s, i) => s + Number(i.total), 0));
  const collectedMTD = round2(rc.filter(r => r.receipt_date >= ms).reduce((s, r) => s + Number(r.amount), 0));
  const apDue = round2(bl.filter(b => ["open", "partially_paid"].includes(b.status)).reduce((s, b) => s + Number(b.total) - Number(b.amount_paid), 0));
  const { byId } = await (async () => {
    const { data } = await db.from("acct_chart_of_accounts").select("*").eq("tenant_id", tenant);
    return { byId: new Map((data || []).map((a: any) => [a.id, a])) };
  })();
  let cashTotal = 0;
  for (const [acctId, bal] of balances) {
    const a: any = byId.get(acctId);
    if (a && ["1000", "1010", "1020"].includes(String(a.code))) cashTotal += bal.debit - bal.credit;
  }

  return (
    <div>
      <PageHead title="Accounting Dashboard" sub="Books for UnSaid Memories — live from the general ledger." />
      <Kpis items={[
        { label: "Cash & Clearing", value: money(cashTotal), foot: "GL 1000 · 1010 · 1020" },
        { label: "AR Outstanding", value: money(outstanding), foot: `${money(overdue)} overdue` },
        { label: "Invoiced (MTD)", value: money(invoicedMTD), foot: `${money(collectedMTD)} collected MTD` },
        { label: "AP Due", value: money(apDue), foot: `${(refunds || []).length} refunds awaiting approval` },
      ]} />
      <div className="acct-grid2">
        <Card title="Recent Journal Entries" href="/admin/accounting/books/journal">
          <DataTable empty="No journal entries yet." cols={[
            { key: "entry_no", label: "#" },
            { key: "entry_date", label: "Date" },
            { key: "memo", label: "Memo", render: (r) => r.memo || r.source },
            { key: "total_debit", label: "Debit", align: "right", render: (r) => money(r.total_debit) },
            { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          ]} rows={entries || []} />
        </Card>
        <Card title="Needs Attention" href="/admin/accounting/invoices">
          <DataTable empty="Nothing overdue." cols={[
            { key: "invoice_number", label: "Invoice", render: (r) => <Link className="acct-link" href={`/admin/accounting/invoices/${r.id}`}>{r.invoice_number}</Link> },
            { key: "due_date", label: "Due" },
            { key: "balance", label: "Balance", align: "right", render: (r) => money(Number(r.total) - Number(r.amount_paid) - Number(r.amount_credited)) },
            { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          ]} rows={inv.filter(i => ["sent", "partially_paid"].includes(i.status) && i.due_date < new Date().toISOString().slice(0, 10)).slice(0, 8)} />
        </Card>
      </div>
      <Card title="Quick Actions">
        <div className="acct-row-actions">
          <Link className="fabric-btn" href="/admin/accounting/invoices/new" data-tip="Create a bill to send a customer. It starts as a draft — nothing is sent until you press Send.">New Invoice</Link>
          <Link className="fabric-btn" href="/admin/accounting/books/journal" data-tip="Record a money movement by hand in the books. Accountants call this a journal entry — the form keeps both sides equal.">Post Journal Entry</Link>
          <Link className="fabric-btn" href="/admin/accounting/payments" data-tip="Record money that came in or went out, and match it to its invoice or bill.">Record Payment</Link>
          <Link className="fabric-btn" href="/admin/accounting/purchases" data-tip="Enter a bill a supplier sent you, so you can track paying it on time.">Enter Bill</Link>
          <Link className="fabric-btn" href="/admin/accounting/reports/profit-loss" data-tip="See what the business earned and what it spent over a period — and what's left.">Profit & Loss</Link>
          <Link className="fabric-btn" href="/admin/accounting/reports/balance-sheet" data-tip="See what the business owns and what it owes, as of today.">Balance Sheet</Link>
        </div>
      </Card>
    </div>
  );
}

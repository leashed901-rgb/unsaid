import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate, custName } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { ApiButton, CsvButton } from "@/components/accounting/actions";
import Link from "next/link";

export const dynamic = "force-dynamic";

const FILTERS = ["", "draft", "sent", "partially_paid", "paid", "voided"];

export default async function InvoicesPage({ searchParams }: { searchParams: Promise<{ status?: string }> }) {
  const { status } = await searchParams;
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: all } = await db.from("acct_ar_invoices").select("*, crm_customers(first_name, last_name, company_name)")
    .eq("tenant_id", tenant).order("invoice_date", { ascending: false }).limit(500);
  const inv = all || [];
  const today = new Date().toISOString().slice(0, 10);
  const monthStart = today.slice(0, 8) + "01";
  const open = inv.filter(i => ["sent", "partially_paid"].includes(i.status));
  const summary = {
    mtd: round2(inv.filter(i => i.invoice_date >= monthStart && i.status !== "voided").reduce((s, i) => s + Number(i.total), 0)),
    outstanding: round2(open.reduce((s, i) => s + Number(i.total) - Number(i.amount_paid) - Number(i.amount_credited), 0)),
    overdue30: round2(open.filter(i => i.due_date < new Date(Date.now() - 30 * 864e5).toISOString().slice(0, 10)).reduce((s, i) => s + Number(i.total) - Number(i.amount_paid) - Number(i.amount_credited), 0)),
    paidMTD: round2(inv.filter(i => i.paid_at && i.paid_at >= monthStart).reduce((s, i) => s + Number(i.amount_paid), 0)),
    drafts: inv.filter(i => i.status === "draft").length,
    avgDays: (() => {
      const paid = inv.filter(i => i.paid_at);
      if (!paid.length) return 0;
      return Math.round(paid.reduce((s, i) => s + (new Date(i.paid_at).getTime() - new Date(i.invoice_date).getTime()) / 864e5, 0) / paid.length);
    })(),
  };
  const rows = status ? inv.filter(i => i.status === status) : inv;
  return (
    <div>
      <PageHead title="Invoices" sub="Accounts receivable — issue, send, remind, collect.">
        <Link className="fabric-btn fabric-btn-primary" href="/admin/accounting/invoices/new" data-tip="Start a new invoice — a bill for a customer. It begins as a draft; nothing is sent until you press Send.">New Invoice</Link>
        <CsvButton filename="invoices.csv" rows={rows.map(r => ({ number: r.invoice_number, customer: custName(r.crm_customers), date: r.invoice_date, due: r.due_date, total: r.total, paid: r.amount_paid, status: r.status }))}>Export CSV</CsvButton>
      </PageHead>
      <Kpis items={[
        { label: "Total Invoiced (MTD)", value: money(summary.mtd) },
        { label: "Outstanding Balance", value: money(summary.outstanding) },
        { label: "Overdue (30+ days)", value: money(summary.overdue30) },
        { label: "Paid This Month", value: money(summary.paidMTD), foot: `${summary.drafts} drafts · avg ${summary.avgDays} days to pay` },
      ]} />
      <div className="acct-filterbar">
        {FILTERS.map((f) => (
          <a key={f || "all"} href={f ? `/admin/accounting/invoices?status=${f}` : "/admin/accounting/invoices"} className={(status || "") === f ? "active" : ""}
            data-tip={f === "" ? "Show every invoice, whatever its status." : f === "draft" ? "Drafts — written but not sent yet. Only you can see these." : f === "sent" ? "Sent to the customer, waiting to be paid." : f === "partially_paid" ? "Partly paid — some money in, some still owed." : f === "paid" ? "Paid in full. Nothing left to collect." : "Voided — cancelled invoices, kept for the record."}>
            {f ? f.replace("_", " ") : "All Invoices"}
          </a>
        ))}
      </div>
      <Card title={`${rows.length} invoices`}>
        <DataTable empty="No invoices in this view." cols={[
          { key: "invoice_number", label: "Invoice", render: (r) => <Link className="acct-link" href={`/admin/accounting/invoices/${r.id}`}>{r.invoice_number}</Link> },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "invoice_date", label: "Issued", render: (r) => fmtDate(r.invoice_date) },
          { key: "due_date", label: "Due", render: (r) => fmtDate(r.due_date) },
          { key: "total", label: "Total", align: "right", render: (r) => money(r.total) },
          { key: "balance", label: "Balance Due", align: "right", render: (r) => money(Number(r.total) - Number(r.amount_paid) - Number(r.amount_credited)) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => (
              <span className="acct-row-actions">
                {r.status === "draft" ? <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "send" }} className="fabric-btn fabric-btn-sm fabric-btn-primary">Send</ApiButton> : null}
                {["sent", "partially_paid"].includes(r.status) ? <>
                  <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "mark_paid" }}>Mark Paid</ApiButton>
                  <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "remind" }}>Remind</ApiButton>
                  <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "resend" }}>Resend</ApiButton>
                </> : null}
                <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "duplicate" }}>Duplicate</ApiButton>
                {r.status !== "voided" && r.status !== "paid" ? <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "void" }} promptField="reason" promptLabel="Void reason" confirm="Void this invoice? A reversing journal entry will post.">Void</ApiButton> : null}
                {r.status === "draft" ? <ApiButton url={`/api/admin/accounting/invoices/${r.id}`} body={{ action: "delete" }} confirm="Delete this draft invoice?">Delete</ApiButton> : null}
              </span>
            ),
          },
        ]} rows={rows} />
      </Card>
    </div>
  );
}

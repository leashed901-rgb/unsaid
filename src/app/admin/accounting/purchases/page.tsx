import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { LinesForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function PurchasesPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: bills } = await db.from("acct_ap_bills").select("*, acct_vendors(legal_name)")
    .eq("tenant_id", tenant).order("bill_date", { ascending: false }).limit(300);
  const { data: vendors } = await db.from("acct_vendors").select("id, legal_name").eq("tenant_id", tenant).eq("is_active", true).order("legal_name");
  const { data: expenseAccounts } = await db.from("acct_chart_of_accounts")
    .select("id, code, name").eq("tenant_id", tenant).in("account_type", ["expense"]).eq("is_active", true).order("code");
  const rows = bills || [];
  const open = rows.filter(b => ["open", "partially_paid"].includes(b.status));
  return (
    <div>
      <PageHead title="Bills & Purchases" sub="Accounts payable — entering a bill posts DR expense / CR Accounts Payable (2050)." />
      <Kpis items={[
        { label: "AP Outstanding", value: money(round2(open.reduce((s, b) => s + Number(b.total) - Number(b.amount_paid), 0))), foot: `${open.length} open bills` },
        { label: "Bills Entered", value: String(rows.length) },
        { label: "Paid (all time)", value: money(round2(rows.reduce((s, b) => s + Number(b.amount_paid), 0))) },
        { label: "Vendors", value: String((vendors || []).length) },
      ]} />
      <Card title="Enter a Bill">
        <LinesForm
          url="/api/admin/accounting/bills"
          redirectTo="/admin/accounting/purchases"
          submitLabel="Enter Bill"
          extraFields={[
            { name: "vendor_id", label: "Vendor", options: (vendors || []).map((v: any) => ({ value: v.id, label: v.legal_name })) },
            { name: "bill_date", label: "Bill date", type: "date" },
            { name: "due_date", label: "Due date", type: "date" },
            { name: "account_code", label: "Expense account", options: (expenseAccounts || []).map((a: any) => ({ value: String(a.code), label: `${a.code} · ${a.name}` })) },
          ]}
        />
      </Card>
      <Card title="Bills Register">
        <DataTable empty="No bills entered yet." cols={[
          { key: "bill_number", label: "Bill" },
          { key: "vendor", label: "Vendor", render: (r) => r.acct_vendors?.legal_name || "—" },
          { key: "bill_date", label: "Date", render: (r) => fmtDate(r.bill_date) },
          { key: "due_date", label: "Due", render: (r) => fmtDate(r.due_date) },
          { key: "total", label: "Total", align: "right", render: (r) => money(r.total) },
          { key: "balance", label: "Balance", align: "right", render: (r) => money(Number(r.total) - Number(r.amount_paid) - Number(r.amount_credited)) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status === "open" ? "sent" : r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => ["open", "partially_paid"].includes(r.status) ? (
              <ApiButton url={`/api/admin/accounting/bills/${r.id}`} body={{ action: "pay" }} className="fabric-btn fabric-btn-sm fabric-btn-primary" confirm="Pay this bill in full from the operating account?">Pay Bill</ApiButton>
            ) : "—",
          },
        ]} rows={rows} />
      </Card>
      <Card title="Suppliers on the Books" href="/admin/accounting/purchases/vendors">
        <DataTable empty="No vendors yet." cols={[
          { key: "legal_name", label: "Vendor" },
        ]} rows={(vendors || []).slice(0, 6)} />
      </Card>
    </div>
  );
}

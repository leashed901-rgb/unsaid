import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate, ledgerBalances } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function TaxesPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const [{ data: rates }, { data: filings }, { data: invoices }, balances] = await Promise.all([
    db.from("acct_tax_rates").select("*").eq("tenant_id", tenant).order("name"),
    db.from("acct_tax_filings").select("*").eq("tenant_id", tenant).order("period_start", { ascending: false }),
    db.from("acct_ar_invoices").select("subtotal, tax_total, invoice_date, status").eq("tenant_id", tenant).neq("status", "voided"),
    ledgerBalances(db, tenant),
  ]);
  const { data: taxAcct } = await db.from("acct_chart_of_accounts").select("id").eq("tenant_id", tenant).eq("code", "2100").single();
  const taxBal = taxAcct ? balances.get(taxAcct.id) : undefined;
  const taxOwed = taxBal ? round2(taxBal.credit - taxBal.debit) : 0;
  const taxableSales = round2((invoices || []).reduce((s, i) => s + Number(i.subtotal), 0));
  const collected = round2((invoices || []).reduce((s, i) => s + Number(i.tax_total), 0));
  const url = "/api/admin/accounting/taxes";
  const monthLabel = new Date().toLocaleDateString("en-US", { month: "long", year: "numeric" });
  const monthStart = new Date(); monthStart.setDate(1);
  return (
    <div>
      <PageHead title="Taxes" sub="Sales tax collected sits in GL 2100 until filed and remitted." />
      <Kpis items={[
        { label: "Tax Owed (GL 2100)", value: money(taxOwed) },
        { label: "Taxable Sales (all time)", value: money(taxableSales) },
        { label: "Tax Collected (all time)", value: money(collected) },
        { label: "Filings", value: String((filings || []).length), foot: `${(filings || []).filter(f => f.status === "draft").length} drafts` },
      ]} />
      <div className="acct-grid2">
        <Card title="Tax Rates">
          <MiniForm url={url} submitLabel="Save Rate" fields={[
            { name: "name", label: "Name", required: true, placeholder: "Tennessee Sales Tax" },
            { name: "jurisdiction", label: "Jurisdiction", placeholder: "TN · Shelby County" },
            { name: "rate_percent", label: "Rate %", type: "number", step: "0.0001", required: true, placeholder: "9.25" },
          ]} actionValue="upsert_rate" />
          <div style={{ marginTop: 14 }}>
            <DataTable empty="No tax rates configured." cols={[
              { key: "name", label: "Rate" },
              { key: "jurisdiction", label: "Jurisdiction", render: (r) => r.jurisdiction || "—" },
              { key: "rate_percent", label: "Rate", align: "right", render: (r) => `${Number(r.rate_percent)}%` },
              { key: "is_active", label: "Status", render: (r) => <Pill tone={r.is_active ? "green" : "gray"}>{r.is_active ? "Active" : "Inactive"}</Pill> },
              { key: "actions", label: "Actions", render: (r) => <ApiButton url={url} body={{ action: "toggle_rate", id: r.id, is_active: !r.is_active }}>{r.is_active ? "Deactivate" : "Activate"}</ApiButton> },
            ]} rows={rates || []} />
          </div>
        </Card>
        <Card title="Create Filing">
          <MiniForm url={url} submitLabel="Create Filing" fields={[
            { name: "tax_rate_id", label: "Tax rate", options: [{ value: "", label: "All jurisdictions" }, ...(rates || []).map((r: any) => ({ value: r.id, label: r.name }))] },
            { name: "period_label", label: "Period label", required: true, placeholder: monthLabel },
            { name: "period_start", label: "Period start", type: "date" },
            { name: "period_end", label: "Period end", type: "date" },
            { name: "taxable_sales", label: "Taxable sales", type: "number", step: "0.01" },
            { name: "tax_collected", label: "Tax collected", type: "number", step: "0.01" },
          ]} actionValue="create_filing" omitEmpty={["tax_rate_id"]} />
          <p style={{ color: "var(--muted)", fontSize: 12 }}>Current open period: {monthLabel} · collected so far {money(collected)} across {money(taxableSales)} of taxable sales.</p>
        </Card>
      </div>
      <Card title="Tax Filings & Forms">
        <DataTable empty="No filings yet." cols={[
          { key: "period_label", label: "Period" },
          { key: "period_start", label: "From", render: (r) => fmtDate(r.period_start) },
          { key: "period_end", label: "To", render: (r) => fmtDate(r.period_end) },
          { key: "taxable_sales", label: "Taxable Sales", align: "right", render: (r) => money(r.taxable_sales) },
          { key: "tax_collected", label: "Collected", align: "right", render: (r) => money(r.tax_collected) },
          { key: "tax_remitted", label: "Remitted", align: "right", render: (r) => money(r.tax_remitted) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => r.status === "draft" ? (
              <ApiButton url={url} body={{ action: "file_filing", id: r.id }} promptField="confirmation_ref" promptLabel="Filing confirmation reference" className="fabric-btn fabric-btn-sm fabric-btn-primary">File & Remit</ApiButton>
            ) : <span style={{ fontSize: 12, color: "var(--muted)" }}>{r.confirmation_ref ? `Conf ${r.confirmation_ref}` : ""}</span>,
          },
        ]} rows={filings || []} />
      </Card>
    </div>
  );
}

import { createServerClient } from "@/lib/supabase";
import { tenantId, money, fmtDate, custName, attachCustomerNames } from "@/lib/accounting";
import { PageHead, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { LinesForm, ApiButton } from "@/components/accounting/actions";
import Link from "next/link";

export const dynamic = "force-dynamic";

export default async function RecurringPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: templates } = await db.from("acct_recurring_invoices").select("*")
    .eq("tenant_id", tenant).order("next_run_date").limit(300);
  const templateRows = await attachCustomerNames(db, templates);
  const { data: customers } = await db.from("crm_customers").select("id, first_name, last_name, company_name").eq("tenant_id", tenant).eq("is_active", true).order("legal_name");
  return (
    <div>
      <PageHead title="Recurring Invoices" sub="Templates that generate real, journal-posted invoices on schedule — generate on demand here." />
      <Card title="New Recurring Template">
        <LinesForm url="/api/admin/accounting/recurring" submitLabel="Create Template" extraFields={[
          { name: "name", label: "Template name", required: true, placeholder: "Monthly memory-box subscription" },
          { name: "customer_id", label: "Customer", options: (customers || []).map((c: any) => ({ value: c.id, label: custName(c) })) },
          { name: "frequency", label: "Frequency", options: [{ value: "weekly", label: "Weekly" }, { value: "monthly", label: "Monthly" }, { value: "quarterly", label: "Quarterly" }, { value: "yearly", label: "Yearly" }] },
          { name: "next_run_date", label: "First run", type: "date" },
          { name: "end_date", label: "End date (optional)", type: "date" },
        ]} />
      </Card>
      <Card title="Templates">
        <DataTable empty="No recurring templates yet." cols={[
          { key: "template_number", label: "Template" },
          { key: "name", label: "Name" },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "frequency", label: "Frequency" },
          { key: "total", label: "Amount", align: "right", render: (r) => money(r.total) },
          { key: "next_run_date", label: "Next Run", render: (r) => fmtDate(r.next_run_date) },
          { key: "run_count", label: "Runs", align: "right" },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => {
              const url = `/api/admin/accounting/recurring/${r.id}`;
              return (
                <span className="acct-row-actions">
                  {r.status === "active" ? <>
                    <ApiButton url={url} body={{ action: "generate" }} className="fabric-btn fabric-btn-sm fabric-btn-primary">Generate Invoice</ApiButton>
                    <ApiButton url={url} body={{ action: "pause" }}>Pause</ApiButton>
                    <ApiButton url={url} body={{ action: "end" }} confirm="End this template?">End</ApiButton>
                  </> : null}
                  {r.status === "paused" ? <ApiButton url={url} body={{ action: "resume" }}>Resume</ApiButton> : null}
                  {r.last_invoice_id ? <Link className="acct-link" href={`/admin/accounting/invoices/${r.last_invoice_id}`}>Last Invoice →</Link> : null}
                </span>
              );
            },
          },
        ]} rows={templateRows} />
      </Card>
    </div>
  );
}

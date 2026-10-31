import { createServerClient } from "@/lib/supabase";
import { tenantId, money, fmtDate, custName, attachCustomerNames } from "@/lib/accounting";
import { PageHead, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { LinesForm, ApiButton } from "@/components/accounting/actions";
import Link from "next/link";

export const dynamic = "force-dynamic";

export default async function EstimatesPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: estimates } = await db.from("acct_estimates").select("*")
    .eq("tenant_id", tenant).order("created_at", { ascending: false }).limit(300);
  const estimateRows = await attachCustomerNames(db, estimates);
  const { data: customers } = await db.from("crm_customers").select("id, first_name, last_name, company_name").eq("tenant_id", tenant).eq("is_active", true).order("legal_name");
  return (
    <div>
      <PageHead title="Estimates" sub="Quotes that convert to invoices with one action — no re-typing." />
      <Card title="New Estimate">
        <LinesForm url="/api/admin/accounting/estimates" submitLabel="Create Estimate" extraFields={[
          { name: "customer_id", label: "Customer", options: (customers || []).map((c: any) => ({ value: c.id, label: custName(c) })) },
          { name: "estimate_date", label: "Date", type: "date" },
          { name: "expiry_date", label: "Expires", type: "date" },
          { name: "terms", label: "Terms", placeholder: "Net 30" },
        ]} />
      </Card>
      <Card title="Estimate Register">
        <DataTable empty="No estimates yet." cols={[
          { key: "estimate_number", label: "Estimate" },
          { key: "customer", label: "Customer", render: (r) => custName(r.crm_customers) },
          { key: "estimate_date", label: "Date", render: (r) => fmtDate(r.estimate_date) },
          { key: "expiry_date", label: "Expires", render: (r) => fmtDate(r.expiry_date) },
          { key: "total", label: "Total", align: "right", render: (r) => money(r.total) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => {
              const url = `/api/admin/accounting/estimates/${r.id}`;
              return (
                <span className="acct-row-actions">
                  {r.status === "draft" ? <ApiButton url={url} body={{ action: "send" }} className="fabric-btn fabric-btn-sm fabric-btn-primary">Send</ApiButton> : null}
                  {r.status === "sent" ? <>
                    <ApiButton url={url} body={{ action: "accept" }}>Accept</ApiButton>
                    <ApiButton url={url} body={{ action: "decline" }}>Decline</ApiButton>
                  </> : null}
                  {["sent", "accepted"].includes(r.status) ? <ApiButton url={url} body={{ action: "convert" }} className="fabric-btn fabric-btn-sm fabric-btn-primary">Convert to Invoice</ApiButton> : null}
                  {r.status === "converted" && r.converted_invoice_id ? <Link className="acct-link" href={`/admin/accounting/invoices/${r.converted_invoice_id}`}>View Invoice →</Link> : null}
                </span>
              );
            },
          },
        ]} rows={estimateRows} />
      </Card>
    </div>
  );
}

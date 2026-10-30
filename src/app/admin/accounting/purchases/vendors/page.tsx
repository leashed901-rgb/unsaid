import { createServerClient } from "@/lib/supabase";
import { tenantId } from "@/lib/accounting";
import { PageHead, Card, DataTable, Pill } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function VendorsPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: vendors } = await db.from("acct_vendors").select("*").eq("tenant_id", tenant).order("legal_name");
  const url = "/api/admin/accounting/vendors";
  return (
    <div>
      <PageHead title="Vendors & Suppliers" sub="Print partners and service vendors the business pays." />
      <Card title="Add Vendor">
        <MiniForm url={url} submitLabel="Create Vendor" fields={[
          { name: "legal_name", label: "Legal name", required: true, placeholder: "Printful Inc." },
          { name: "email", label: "Email", type: "email" },
          { name: "phone", label: "Phone" },
          { name: "payment_terms_days", label: "Terms (days)", type: "number", placeholder: "30" },
          { name: "tax_number", label: "Tax ID" },
          { name: "tax_form_type", label: "Tax form", options: [{ value: "", label: "None" }, { value: "W-9", label: "W-9" }, { value: "1099-NEC", label: "1099-NEC" }, { value: "W-8BEN", label: "W-8BEN" }] },
        ]} />
      </Card>
      <Card title="Vendor Register">
        <DataTable empty="No vendors yet." cols={[
          { key: "vendor_number", label: "Vendor #" },
          { key: "legal_name", label: "Name" },
          { key: "email", label: "Email", render: (r) => r.email || "—" },
          { key: "payment_terms_days", label: "Terms", render: (r) => `Net ${r.payment_terms_days}` },
          { key: "tax_form_type", label: "Tax Form", render: (r) => r.tax_form_type || "—" },
          { key: "is_1099_vendor", label: "1099", render: (r) => (r.is_1099_vendor ? "Yes" : "No") },
          { key: "is_active", label: "Status", render: (r) => <Pill tone={r.is_active ? "green" : "gray"}>{r.is_active ? "Active" : "Inactive"}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => (
              <ApiButton url={url} body={{ action: "toggle_active", id: r.id, is_active: !r.is_active }}>{r.is_active ? "Deactivate" : "Activate"}</ApiButton>
            ),
          },
        ]} rows={vendors || []} />
      </Card>
    </div>
  );
}

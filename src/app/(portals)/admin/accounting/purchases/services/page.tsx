import { createServerClient } from "@/lib/supabase";
import { tenantId, money, ledgerBalances, signedBalance } from "@/lib/accounting";
import { PageHead, Card, DataTable } from "@/components/accounting/ui";

export const dynamic = "force-dynamic";

/** Products & Services the business buys and sells, as carried on the books (GL catalog). */
export default async function ProductsServicesPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: accounts } = await db.from("acct_chart_of_accounts").select("*")
    .eq("tenant_id", tenant).in("account_type", ["expense", "revenue"]).eq("is_active", true).order("code");
  const balances = await ledgerBalances(db, tenant);
  const rows = (accounts || []).map((a: any) => ({ ...a, activity: signedBalance(a, balances.get(a.id)) }));
  return (
    <div>
      <PageHead title="Products & Services (Books Catalog)" sub="The buy/sell catalog as the ledger sees it — print costs, shipping, and the service lines that land on bills and invoices." />
      <Card title="Purchased Services & Cost Lines (Expenses)">
        <DataTable empty="No expense catalog lines." cols={[
          { key: "code", label: "Code" },
          { key: "name", label: "Item" },
          { key: "subtype", label: "Category", render: (r) => r.subtype || "—" },
          { key: "activity", label: "Booked Activity", align: "right", render: (r) => money(r.activity) },
        ]} rows={rows.filter(r => r.account_type === "expense")} />
      </Card>
      <Card title="Sold Products & Services (Revenue)">
        <DataTable empty="No revenue catalog lines." cols={[
          { key: "code", label: "Code" },
          { key: "name", label: "Item" },
          { key: "subtype", label: "Category", render: (r) => r.subtype || "—" },
          { key: "activity", label: "Booked Activity", align: "right", render: (r) => money(r.activity) },
        ]} rows={rows.filter(r => r.account_type === "revenue")} />
      </Card>
    </div>
  );
}

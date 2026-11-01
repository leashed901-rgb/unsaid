import { createServerClient } from "@/lib/supabase";
import { tenantId, accountMap, ledgerBalances, signedBalance, money } from "@/lib/accounting";
import { PageHead, Card, DataTable, Pill } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

const TYPES = ["asset", "liability", "equity", "revenue", "expense"];

export default async function ChartOfAccountsPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { rows } = await accountMap(db, tenant);
  const balances = await ledgerBalances(db, tenant);
  const enriched = rows.map((a: any) => ({ ...a, balance: signedBalance(a, balances.get(a.id)) }));
  return (
    <div>
      <PageHead title="Chart of Accounts" sub="The GL skeleton. Balances are live from posted journal lines." />
      <Card title="Add Account">
        <MiniForm
          url="/api/admin/accounting/accounts"
          submitLabel="Create Account"
          fields={[
            { name: "code", label: "Code", required: true, placeholder: "6050" },
            { name: "name", label: "Name", required: true, placeholder: "Office Supplies" },
            { name: "account_type", label: "Type", options: TYPES.map((t) => ({ value: t, label: t })) },
            { name: "normal_balance", label: "Normal balance", options: [{ value: "debit", label: "Debit" }, { value: "credit", label: "Credit" }] },
            { name: "subtype", label: "Subtype", placeholder: "current_asset" },
            { name: "description", label: "Description" },
          ]}
          actionValue="create"
        />
      </Card>
      {TYPES.map((t) => (
        <Card key={t} title={t[0].toUpperCase() + t.slice(1)}>
          <DataTable empty={`No ${t} accounts.`} cols={[
            { key: "code", label: "Code" },
            { key: "name", label: "Name" },
            { key: "subtype", label: "Subtype", render: (r) => r.subtype || "—" },
            { key: "balance", label: "Balance", align: "right", render: (r) => money(r.balance) },
            { key: "is_active", label: "Active", render: (r) => <Pill tone={r.is_active ? "green" : "gray"}>{r.is_active ? "Active" : "Inactive"}</Pill> },
            {
              key: "actions", label: "Actions", render: (r) => (
                <ApiButton url="/api/admin/accounting/accounts" body={{ action: "toggle_active", id: r.id, is_active: !r.is_active }}>
                  {r.is_active ? "Deactivate" : "Activate"}
                </ApiButton>
              ),
            },
          ]} rows={enriched.filter((a: any) => a.account_type === t)} />
        </Card>
      ))}
    </div>
  );
}

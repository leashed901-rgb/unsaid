import { createServerClient } from "@/lib/supabase";
import { tenantId, ledgerBalances, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Card, DataTable, Pill } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function BankingPage({ searchParams }: { searchParams: Promise<{ account?: string }> }) {
  const { account } = await searchParams;
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: accounts } = await db.from("acct_bank_accounts").select("*, acct_chart_of_accounts(code, name)")
    .eq("tenant_id", tenant).order("name");
  const balances = await ledgerBalances(db, tenant);
  const acctRows = (accounts || []).map((a: any) => {
    const bal = a.gl_account_id ? balances.get(a.gl_account_id) : undefined;
    return { ...a, balance: bal ? round2(bal.debit - bal.credit) : 0 };
  });
  const selected = account || acctRows[0]?.id;
  const { data: txns } = selected
    ? await db.from("acct_bank_transactions").select("*").eq("tenant_id", tenant).eq("bank_account_id", selected)
        .order("transaction_date", { ascending: false }).limit(300)
    : { data: [] as any[] };
  const { data: glAccounts } = await db.from("acct_chart_of_accounts").select("id, code, name")
    .eq("tenant_id", tenant).eq("account_type", "asset").eq("is_active", true).order("code");
  const url = "/api/admin/accounting/banking";
  const unmatched = (txns || []).filter(t => t.match_status === "unmatched").length;
  return (
    <div>
      <PageHead title="Banking" sub="Connected and manual bank accounts. Balances come from each account's GL account; transactions reconcile against journal lines." />
      <div className="acct-grid3">
        {acctRows.map((a: any) => (
          <a key={a.id} href={`/admin/accounting/banking?account=${a.id}`} style={{ textDecoration: "none", color: "inherit" }}>
            <div className="fabric-kpi">
              <div className="fabric-kpi-label">{a.name} · {a.account_type}</div>
              <div className="fabric-kpi-value">{money(a.balance)}</div>
              <div className="fabric-kpi-foot">{a.institution_name || "Manual account"} {a.masked_account_number ? `· ${a.masked_account_number}` : ""} · GL {a.acct_chart_of_accounts?.code || "—"}</div>
            </div>
          </a>
        ))}
      </div>
      <div className="acct-grid2">
        <Card title="Add Bank Account">
          <MiniForm url={url} submitLabel="Add Account" fields={[
            { name: "name", label: "Account name", required: true, placeholder: "Operating Checking" },
            { name: "institution_name", label: "Institution", placeholder: "First Bank of Memphis" },
            { name: "account_type", label: "Type", options: [{ value: "checking", label: "Checking" }, { value: "savings", label: "Savings" }, { value: "clearing", label: "Clearing" }, { value: "credit", label: "Credit Card" }] },
            { name: "masked_account_number", label: "Last 4", placeholder: "••••6789" },
            { name: "gl_account_id", label: "GL account", options: (glAccounts || []).map((g: any) => ({ value: g.id, label: `${g.code} · ${g.name}` })) },
          ]} actionValue="add_account" />
        </Card>
        <Card title="Add Bank Transaction">
          <MiniForm url={url} submitLabel="Add Transaction" fields={[
            { name: "bank_account_id", label: "Bank account", options: acctRows.map((a: any) => ({ value: a.id, label: a.name })) },
            { name: "transaction_date", label: "Date", type: "date" },
            { name: "amount", label: "Amount (+ in / − out)", type: "number", step: "0.01", required: true },
            { name: "description", label: "Description", placeholder: "Stripe payout, Printful charge…" },
            { name: "payee", label: "Payee" },
          ]} actionValue="add_transaction" />
        </Card>
      </div>
      <Card title={`Transactions — ${acctRows.find((a: any) => a.id === selected)?.name || ""} (${unmatched} unmatched)`}>
        <DataTable empty="No transactions for this account." cols={[
          { key: "transaction_date", label: "Date", render: (r) => fmtDate(r.transaction_date) },
          { key: "description", label: "Description", render: (r) => r.description || r.payee || "—" },
          { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
          { key: "match_status", label: "Status", render: (r) => <Pill tone={r.match_status === "reconciled" ? "green" : r.match_status === "matched" ? "amber" : "gray"}>{r.match_status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => (
              <span className="acct-row-actions">
                {r.match_status === "unmatched" ? <ApiButton url={url} body={{ action: "match", id: r.id }}>Auto-Match</ApiButton> : null}
                {r.match_status === "matched" ? <ApiButton url={url} body={{ action: "unmatch", id: r.id }}>Unmatch</ApiButton> : null}
              </span>
            ),
          },
        ]} rows={txns || []} />
        {selected ? (
          <div style={{ marginTop: 12 }}>
            <ApiButton url={url} body={{ action: "reconcile", bank_account_id: selected }} className="fabric-btn fabric-btn-primary" confirm="Mark every matched transaction on this account as reconciled?">
              Reconcile All Matched
            </ApiButton>
          </div>
        ) : null}
      </Card>
    </div>
  );
}

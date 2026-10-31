import { createServerClient } from "@/lib/supabase";
import { tenantId, accountMap, money, fmtDate } from "@/lib/accounting";
import { PageHead, Card, DataTable } from "@/components/accounting/ui";

export const dynamic = "force-dynamic";

/** Transactions register — every posted journal line, newest first. */
export default async function TransactionsPage({ searchParams }: { searchParams: Promise<{ account?: string }> }) {
  const { account } = await searchParams;
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { byId, rows: accounts } = await accountMap(db, tenant);
  let q = db.from("acct_journal_lines")
    .select("*, acct_journal_entries!inner(entry_date, entry_no, memo, status)")
    .eq("tenant_id", tenant).eq("acct_journal_entries.status", "posted")
    .order("created_at", { ascending: false }).limit(500);
  if (account) q = q.eq("account_id", account);
  const { data } = await q;
  const rows = (data || []).map((l: any) => ({
    ...l,
    date: l.acct_journal_entries?.entry_date,
    entry_no: l.acct_journal_entries?.entry_no,
    account_label: byId.get(l.account_id) ? `${byId.get(l.account_id).code} · ${byId.get(l.account_id).name}` : "—",
  }));
  return (
    <div>
      <PageHead title="Transactions" sub="The register: every posted journal line across all accounts." />
      <div className="acct-filterbar">
        <a href="/admin/accounting/books" className={!account ? "active" : ""}>All accounts</a>
        {accounts.filter((a: any) => a.is_active).slice(0, 14).map((a: any) => (
          <a key={a.id} href={`/admin/accounting/books?account=${a.id}`} className={account === a.id ? "active" : ""}>{a.code} {a.name}</a>
        ))}
      </div>
      <Card title={`${rows.length} transactions`}>
        <DataTable empty="No transactions found." cols={[
          { key: "date", label: "Date", render: (r) => fmtDate(r.date) },
          { key: "entry_no", label: "Entry" },
          { key: "account_label", label: "Account" },
          { key: "description", label: "Description" },
          { key: "debit", label: "Debit", align: "right", render: (r) => (Number(r.debit) ? money(r.debit) : "—") },
          { key: "credit", label: "Credit", align: "right", render: (r) => (Number(r.credit) ? money(r.credit) : "—") },
        ]} rows={rows} />
      </Card>
    </div>
  );
}

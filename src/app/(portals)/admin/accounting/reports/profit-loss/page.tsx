import { createServerClient } from "@/lib/supabase";
import { tenantId, accountMap, ledgerBalances, signedBalance, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Card } from "@/components/accounting/ui";

export const dynamic = "force-dynamic";

export default async function ProfitLossPage({ searchParams }: { searchParams: Promise<{ from?: string; to?: string }> }) {
  const sp = await searchParams;
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { rows } = await accountMap(db, tenant);
  // Period P&L: aggregate lines within the window by re-querying lines with entry dates.
  const from = sp.from || new Date(new Date().getFullYear(), 0, 1).toISOString().slice(0, 10);
  const to = sp.to || new Date().toISOString().slice(0, 10);
  const { data: lines } = await db.from("acct_journal_lines")
    .select("account_id, debit, credit, acct_journal_entries!inner(entry_date, status)")
    .eq("tenant_id", tenant).eq("acct_journal_entries.status", "posted")
    .gte("acct_journal_entries.entry_date", from).lte("acct_journal_entries.entry_date", to).limit(10000);
  const agg = new Map<string, { debit: number; credit: number }>();
  for (const l of lines || []) {
    const c = agg.get(l.account_id) || { debit: 0, credit: 0 };
    c.debit += Number(l.debit || 0); c.credit += Number(l.credit || 0); agg.set(l.account_id, c);
  }
  const section = (type: string) => rows.filter((a: any) => a.account_type === type)
    .map((a: any) => ({ ...a, bal: signedBalance(a, agg.get(a.id)) })).filter((a: any) => a.bal !== 0);
  const revenue = section("revenue"), expenses = section("expense");
  const totalRev = round2(revenue.reduce((s, a) => s + a.bal, 0));
  const totalExp = round2(expenses.reduce((s, a) => s + a.bal, 0));
  const cogs = expenses.filter(a => String(a.code).startsWith("5")).reduce((s, a) => s + a.bal, 0);
  const Section = ({ title, items, totalLabel, total }: any) => (
    <Card title={title}>
      <table className="fabric-table acct-table"><tbody>
        {items.map((a: any) => (
          <tr key={a.id}><td>{a.code} · {a.name}</td><td style={{ textAlign: "right" }}>{money(a.bal)}</td></tr>
        ))}
        {!items.length ? <tr><td colSpan={2} style={{ color: "var(--muted)" }}>No activity in this period.</td></tr> : null}
        <tr className="acct-total-row"><td>{totalLabel}</td><td style={{ textAlign: "right" }}>{money(total)}</td></tr>
      </tbody></table>
    </Card>
  );
  return (
    <div>
      <PageHead title="Profit & Loss" sub={`${fmtDate(from)} → ${fmtDate(to)}`} />
      <div className="acct-filterbar">
        <a href="/admin/accounting/reports/profit-loss">Year to Date</a>
        <a href={`/admin/accounting/reports/profit-loss?from=${new Date().toISOString().slice(0, 8)}01`}>This Month</a>
        <a href={`/admin/accounting/reports/profit-loss?from=2026-01-01&to=2026-12-31`}>Full Year 2026</a>
      </div>
      <Section title="Revenue" items={revenue} totalLabel="Total Revenue" total={totalRev} />
      <Section title="Expenses (incl. Cost of Goods Sold)" items={expenses} totalLabel="Total Expenses" total={totalExp} />
      <Card title="Bottom Line">
        <table className="fabric-table acct-table"><tbody>
          <tr><td>Gross Profit (Revenue − COGS)</td><td style={{ textAlign: "right" }}>{money(round2(totalRev - cogs))}</td></tr>
          <tr className="acct-total-row"><td>Net Income</td><td style={{ textAlign: "right" }}>{money(round2(totalRev - totalExp))}</td></tr>
        </tbody></table>
      </Card>
    </div>
  );
}

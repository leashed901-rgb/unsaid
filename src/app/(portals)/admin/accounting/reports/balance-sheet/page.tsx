import { createServerClient } from "@/lib/supabase";
import { tenantId, accountMap, ledgerBalances, signedBalance, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Card } from "@/components/accounting/ui";

export const dynamic = "force-dynamic";

export default async function BalanceSheetPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { rows } = await accountMap(db, tenant);
  const balances = await ledgerBalances(db, tenant);
  const section = (type: string) => rows.filter((a: any) => a.account_type === type)
    .map((a: any) => ({ ...a, bal: signedBalance(a, balances.get(a.id)) })).filter((a: any) => a.bal !== 0);
  const assets = section("asset"), liabs = section("liability"), equity = section("equity");
  const rev = section("revenue").reduce((s, a) => s + a.bal, 0);
  const exp = section("expense").reduce((s, a) => s + a.bal, 0);
  const netIncome = round2(rev - exp);
  const totalAssets = round2(assets.reduce((s, a) => s + a.bal, 0));
  const totalLiabs = round2(liabs.reduce((s, a) => s + a.bal, 0));
  const totalEquity = round2(equity.reduce((s, a) => s + a.bal, 0) + netIncome);
  const Section = ({ title, items, totalLabel, total, extra }: any) => (
    <Card title={title}>
      <table className="fabric-table acct-table"><tbody>
        {items.map((a: any) => (
          <tr key={a.id}><td>{a.code} · {a.name}</td><td style={{ textAlign: "right" }}>{money(a.bal)}</td></tr>
        ))}
        {extra}
        <tr className="acct-total-row"><td>{totalLabel}</td><td style={{ textAlign: "right" }}>{money(total)}</td></tr>
      </tbody></table>
    </Card>
  );
  return (
    <div>
      <PageHead title="Balance Sheet" sub={`As of ${fmtDate(new Date().toISOString().slice(0, 10))} — assets = liabilities + equity, with current-period earnings folded into equity.`} />
      <Section title="Assets" items={assets} totalLabel="Total Assets" total={totalAssets} />
      <Section title="Liabilities" items={liabs} totalLabel="Total Liabilities" total={totalLiabs} />
      <Section title="Equity" items={equity} totalLabel="Total Equity" total={totalEquity}
        extra={<tr><td>Current Period Earnings</td><td style={{ textAlign: "right" }}>{money(netIncome)}</td></tr>} />
      <Card title="Check">
        <p style={{ fontSize: 14, margin: 0 }}>
          {round2(totalAssets) === round2(totalLiabs + totalEquity)
            ? `✓ Balanced — Assets ${money(totalAssets)} = Liabilities ${money(totalLiabs)} + Equity ${money(totalEquity)}.`
            : `⚠ Out of balance by ${money(Math.abs(totalAssets - (totalLiabs + totalEquity)))}.`}
        </p>
      </Card>
    </div>
  );
}

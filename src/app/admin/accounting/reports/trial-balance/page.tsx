import { createServerClient } from "@/lib/supabase";
import { tenantId, accountMap, ledgerBalances, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Card } from "@/components/accounting/ui";

export const dynamic = "force-dynamic";

export default async function TrialBalancePage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { rows } = await accountMap(db, tenant);
  const balances = await ledgerBalances(db, tenant);
  let td = 0, tc = 0;
  const lines = rows.map((a: any) => {
    const b = balances.get(a.id) || { debit: 0, credit: 0 };
    const net = round2(b.debit - b.credit);
    const debitCol = net > 0 ? net : 0, creditCol = net < 0 ? -net : 0;
    td += debitCol; tc += creditCol;
    return { ...a, debitCol, creditCol };
  }).filter((l: any) => l.debitCol || l.creditCol);
  return (
    <div>
      <PageHead title="Trial Balance" sub={`As of ${fmtDate(new Date().toISOString().slice(0, 10))} — proves the books balance before statements are drawn.`} />
      <Card title="Trial Balance">
        <table className="fabric-table acct-table">
          <thead><tr><th>Code</th><th>Account</th><th>Type</th><th style={{ textAlign: "right" }}>Debit</th><th style={{ textAlign: "right" }}>Credit</th></tr></thead>
          <tbody>
            {lines.map((l: any) => (
              <tr key={l.id}><td>{l.code}</td><td>{l.name}</td><td>{l.account_type}</td>
                <td style={{ textAlign: "right" }}>{l.debitCol ? money(l.debitCol) : "—"}</td>
                <td style={{ textAlign: "right" }}>{l.creditCol ? money(l.creditCol) : "—"}</td></tr>
            ))}
            <tr className="acct-total-row"><td colSpan={3}>Totals</td>
              <td style={{ textAlign: "right" }}>{money(td)}</td>
              <td style={{ textAlign: "right" }}>{money(tc)}</td></tr>
          </tbody>
        </table>
        <p style={{ fontSize: 13, marginTop: 10 }}>
          {round2(td) === round2(tc)
            ? "✓ Books are in balance — total debits equal total credits."
            : `⚠ Out of balance by ${money(Math.abs(td - tc))}.`}
        </p>
      </Card>
    </div>
  );
}

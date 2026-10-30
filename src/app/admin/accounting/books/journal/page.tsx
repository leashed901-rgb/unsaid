import { createServerClient } from "@/lib/supabase";
import { tenantId, accountMap, money, fmtDate } from "@/lib/accounting";
import { PageHead, Card, Pill, statusTone } from "@/components/accounting/ui";
import { JournalPairForm } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function JournalPage() {
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { byId, rows: accounts } = await accountMap(db, tenant);
  const { data: entries } = await db.from("acct_journal_entries").select("*")
    .eq("tenant_id", tenant).order("entry_date", { ascending: false }).order("entry_no", { ascending: false }).limit(100);
  const ids = (entries || []).map((e: any) => e.id);
  const { data: lines } = ids.length
    ? await db.from("acct_journal_lines").select("*").in("journal_entry_id", ids).order("line_no")
    : { data: [] as any[] };
  const byEntry = new Map<string, any[]>();
  for (const l of lines || []) { const a = byEntry.get(l.journal_entry_id) || []; a.push(l); byEntry.set(l.journal_entry_id, a); }

  return (
    <div>
      <PageHead title="Journal Entries" sub="Balanced double-entry postings. The engine refuses unbalanced entries." />
      <Card title="Post a Manual Entry (two lines)">
        <JournalPairForm
          url="/api/admin/accounting/journal"
          accounts={accounts.filter((a: any) => a.is_posting_allowed).map((a: any) => ({ value: String(a.code), label: `${a.code} · ${a.name}` }))}
        />
      </Card>
      {(entries || []).map((e: any) => (
        <Card key={e.id} title={`#${e.entry_no} · ${fmtDate(e.entry_date)} · ${e.memo || e.source}`}>
          <table className="fabric-table acct-table">
            <thead><tr><th>Account</th><th>Description</th><th style={{ textAlign: "right" }}>Debit</th><th style={{ textAlign: "right" }}>Credit</th><th>Status</th></tr></thead>
            <tbody>
              {(byEntry.get(e.id) || []).map((l: any) => (
                <tr key={l.id}>
                  <td>{byId.get(l.account_id) ? `${byId.get(l.account_id).code} · ${byId.get(l.account_id).name}` : "—"}</td>
                  <td>{l.description || "—"}</td>
                  <td style={{ textAlign: "right" }}>{Number(l.debit) ? money(l.debit) : "—"}</td>
                  <td style={{ textAlign: "right" }}>{Number(l.credit) ? money(l.credit) : "—"}</td>
                  <td><Pill tone={statusTone(e.status)}>{e.status}</Pill></td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      ))}
      {!entries?.length ? <div className="fabric-empty">No journal entries yet.</div> : null}
    </div>
  );
}

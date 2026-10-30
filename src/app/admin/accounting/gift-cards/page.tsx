import { createServerClient } from "@/lib/supabase";
import { tenantId, money, round2, fmtDate } from "@/lib/accounting";
import { PageHead, Kpis, Card, DataTable, Pill, statusTone } from "@/components/accounting/ui";
import { MiniForm, ApiButton } from "@/components/accounting/actions";

export const dynamic = "force-dynamic";

export default async function GiftCardsPage({ searchParams }: { searchParams: Promise<{ card?: string }> }) {
  const { card: cardId } = await searchParams;
  const db = createServerClient();
  const tenant = await tenantId(db);
  const { data: cards } = await db.from("acct_gift_cards").select("*").eq("tenant_id", tenant)
    .order("created_at", { ascending: false }).limit(300);
  const rows = cards || [];
  const url = "/api/admin/accounting/gift-cards";
  const active = rows.filter(c => c.status === "active");
  const selected = cardId ? rows.find(c => c.id === cardId) : null;
  const { data: txns } = selected
    ? await db.from("acct_gift_card_transactions").select("*").eq("gift_card_id", selected.id).order("created_at", { ascending: false })
    : { data: [] as any[] };
  return (
    <div>
      <PageHead title="Gift Cards & Store Credit" sub="Liability-backed value: gift cards sit in GL 2300, store credit in GL 2310, until redeemed." />
      <Kpis items={[
        { label: "Outstanding Liability", value: money(round2(active.reduce((s, c) => s + Number(c.balance), 0))), foot: `${active.length} active cards` },
        { label: "Gift Cards Issued", value: money(round2(rows.filter(c => c.kind === "gift_card").reduce((s, c) => s + Number(c.initial_amount), 0))) },
        { label: "Store Credit Issued", value: money(round2(rows.filter(c => c.kind === "store_credit").reduce((s, c) => s + Number(c.initial_amount), 0))) },
        { label: "Redeemed (all time)", value: money(round2(rows.reduce((s, c) => s + Number(c.initial_amount) - Number(c.balance), 0))) },
      ]} />
      <div className="acct-grid2">
        <Card title="Issue Gift Card / Store Credit">
          <MiniForm url={url} submitLabel="Issue" fields={[
            { name: "kind", label: "Kind", options: [{ value: "gift_card", label: "Gift Card" }, { value: "store_credit", label: "Store Credit" }] },
            { name: "amount", label: "Amount", type: "number", step: "0.01", required: true },
            { name: "email", label: "Recipient email", type: "email", placeholder: "customer@example.com" },
            { name: "reason", label: "Reason", placeholder: "Goodwill, promotion, refund alternative…" },
            { name: "expires_at", label: "Expires", type: "date" },
          ]} actionValue="issue" />
        </Card>
        <Card title="Check Card Balance">
          <MiniForm url={url} submitLabel="Look Up" fields={[
            { name: "code", label: "Card code", required: true, placeholder: "UNS-XXXX-XXXX-XXXX" },
          ]} actionValue="check_balance" />
          <p style={{ color: "var(--muted)", fontSize: 12 }}>Lookups run against the live card register; the register below shows every balance directly.</p>
        </Card>
      </div>
      <Card title="Card Register">
        <DataTable empty="No cards issued yet." cols={[
          { key: "code", label: "Code", render: (r) => <a className="acct-link" href={`/admin/accounting/gift-cards?card=${r.id}`}>{r.code}</a> },
          { key: "kind", label: "Kind", render: (r) => (r.kind === "store_credit" ? "Store Credit" : "Gift Card") },
          { key: "issued_to_email", label: "Recipient", render: (r) => r.issued_to_email || "—" },
          { key: "initial_amount", label: "Issued", align: "right", render: (r) => money(r.initial_amount) },
          { key: "balance", label: "Balance", align: "right", render: (r) => money(r.balance) },
          { key: "expires_at", label: "Expires", render: (r) => fmtDate(r.expires_at) },
          { key: "status", label: "Status", render: (r) => <Pill tone={statusTone(r.status)}>{r.status}</Pill> },
          {
            key: "actions", label: "Actions", render: (r) => (
              <span className="acct-row-actions">
                {r.status === "active" ? <>
                  <ApiButton url={url} body={{ action: "redeem", id: r.id }} promptField="amount" promptLabel="Redeem amount">Redeem</ApiButton>
                  <ApiButton url={url} body={{ action: "add_value", id: r.id }} promptField="amount" promptLabel="Add amount">Add Value</ApiButton>
                  <ApiButton url={url} body={{ action: "transfer", id: r.id }} promptField="to_code" promptLabel="Target card code">Transfer</ApiButton>
                  {r.kind === "gift_card" ? <ApiButton url={url} body={{ action: "convert", id: r.id }} confirm="Convert this gift card balance to store credit?">Convert to Credit</ApiButton> : null}
                  <ApiButton url={url} body={{ action: "replace", id: r.id }} confirm="Replace this card? The old code is voided and a new code carries the balance.">Replace</ApiButton>
                  <ApiButton url={url} body={{ action: "deactivate", id: r.id }}>Deactivate</ApiButton>
                  <ApiButton url={url} body={{ action: "expire", id: r.id }} confirm="Expire this card and recognize the remaining balance as breakage income?">Expire</ApiButton>
                </> : null}
                {r.status === "deactivated" ? <ApiButton url={url} body={{ action: "reactivate", id: r.id }}>Reactivate</ApiButton> : null}
                {["active", "deactivated"].includes(r.status) ? <ApiButton url={url} body={{ action: "void", id: r.id }} confirm="Void this card?">Void</ApiButton> : null}
              </span>
            ),
          },
        ]} rows={rows} />
      </Card>
      {selected ? (
        <Card title={`History — ${selected.code}`}>
          <DataTable empty="No transactions yet." cols={[
            { key: "created_at", label: "When", render: (r) => fmtDate(r.created_at) },
            { key: "txn_type", label: "Type" },
            { key: "amount", label: "Amount", align: "right", render: (r) => money(r.amount) },
            { key: "balance_after", label: "Balance After", align: "right", render: (r) => money(r.balance_after) },
            { key: "notes", label: "Notes", render: (r) => r.notes || r.reference || "—" },
          ]} rows={txns || []} />
        </Card>
      ) : null}
    </div>
  );
}

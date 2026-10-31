import { guard, ctx, ok, fail, body } from "../_shared";
import { round2, postJournal, bookContext } from "@/lib/accounting";

export const dynamic = "force-dynamic";

const LIABILITY = (kind: string) => (kind === "store_credit" ? "2310" : "2300");

function newCode() {
  const seg = () => Math.random().toString(36).slice(2, 6).toUpperCase();
  return `UNS-${seg()}-${seg()}-${seg()}`;
}

async function logTxn(db: any, tenant: string, card: any, type: string, amount: number, balanceAfter: number, journalId?: string, notes?: string, reference?: string) {
  await db.from("acct_gift_card_transactions").insert({
    tenant_id: tenant, gift_card_id: card.id, txn_type: type,
    amount, balance_after: balanceAfter, posted_journal_id: journalId || null,
    notes: notes || null, reference: reference || null,
  });
}

export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    const { entityId } = await bookContext(db, tenant);

    if (b.action === "issue") {
      const amount = round2(Number(b.amount));
      if (!amount) throw new Error("Amount required");
      const kind = b.kind || "gift_card";
      const code = b.code || newCode();
      const journalId = await postJournal(db, {
        source: kind === "store_credit" ? "credit_memo" : "customer_receipt",
        memo: kind === "store_credit" ? "Store credit issued" : `Gift card ${code} sold`,
        lines: kind === "store_credit"
          ? [{ accountCode: "6110", debit: amount, credit: 0 }, { accountCode: "2310", debit: 0, credit: amount }]
          : [{ accountCode: b.bank_code || "1000", debit: amount, credit: 0 }, { accountCode: "2300", debit: 0, credit: amount }],
      });
      const { data: card, error } = await db.from("acct_gift_cards").insert({
        tenant_id: tenant, entity_id: entityId, code, kind, status: "active",
        initial_amount: amount, balance: amount, currency: "USD",
        customer_id: b.customer_id || null, issued_to_email: b.email || null,
        issued_reason: b.reason || null, expires_at: b.expires_at || null,
        posted_journal_id: journalId,
      }).select("*").single();
      if (error) throw new Error(error.message);
      await logTxn(db, tenant, card, "issue", amount, amount, journalId, b.reason);
      return ok({ id: card.id, code, journal_id: journalId });
    }

    if (b.action === "check_balance") {
      const { data } = await db.from("acct_gift_cards").select("*").eq("tenant_id", tenant).eq("code", b.code).single();
      if (!data) throw new Error("No card with that code");
      return ok({ card: data });
    }

    const { data: card } = await db.from("acct_gift_cards").select("*").eq("id", b.id).eq("tenant_id", tenant).single();
    if (!card) throw new Error("Card not found");
    const amount = round2(Number(b.amount));
    const liab = LIABILITY(card.kind);

    switch (b.action) {
      case "add_value": {
        const journalId = await postJournal(db, {
          source: "customer_receipt", memo: `Value added to ${card.code}`,
          lines: [{ accountCode: b.bank_code || "1000", debit: amount, credit: 0 }, { accountCode: liab, debit: 0, credit: amount }],
        });
        const bal = round2(Number(card.balance) + amount);
        await db.from("acct_gift_cards").update({ balance: bal, status: "active" }).eq("id", card.id);
        await logTxn(db, tenant, card, "add_value", amount, bal, journalId);
        return ok({ journal_id: journalId, balance: bal });
      }
      case "redeem": {
        if (amount > Number(card.balance)) throw new Error("Amount exceeds card balance");
        if (card.status !== "active") throw new Error("Card is not active");
        const journalId = await postJournal(db, {
          source: "invoice", memo: `${card.kind === "store_credit" ? "Store credit" : "Gift card"} ${card.code} redeemed`,
          lines: [{ accountCode: liab, debit: amount, credit: 0 }, { accountCode: "4000", debit: 0, credit: amount }],
        });
        const bal = round2(Number(card.balance) - amount);
        await db.from("acct_gift_cards").update({ balance: bal, status: bal === 0 ? "redeemed" : "active" }).eq("id", card.id);
        await logTxn(db, tenant, card, "redeem", amount, bal, journalId, undefined, b.reference);
        return ok({ journal_id: journalId, balance: bal });
      }
      case "transfer": {
        const { data: target } = await db.from("acct_gift_cards").select("*").eq("tenant_id", tenant).eq("code", b.to_code).single();
        if (!target) throw new Error("Target card not found");
        const move = Math.min(amount || Number(card.balance), Number(card.balance));
        const fromBal = round2(Number(card.balance) - move);
        const toBal = round2(Number(target.balance) + move);
        await db.from("acct_gift_cards").update({ balance: fromBal, status: fromBal === 0 ? "redeemed" : card.status }).eq("id", card.id);
        await db.from("acct_gift_cards").update({ balance: toBal, status: "active" }).eq("id", target.id);
        await logTxn(db, tenant, card, "transfer_out", move, fromBal, undefined, `To ${target.code}`);
        await logTxn(db, tenant, target, "transfer_in", move, toBal, undefined, `From ${card.code}`);
        return ok({ balance: fromBal });
      }
      case "convert": {
        if (card.kind !== "gift_card") throw new Error("Only gift cards convert to store credit");
        const journalId = await postJournal(db, {
          source: "credit_memo", memo: `Gift card ${card.code} converted to store credit`,
          lines: [{ accountCode: "2300", debit: Number(card.balance), credit: 0 }, { accountCode: "2310", debit: 0, credit: Number(card.balance) }],
        });
        await db.from("acct_gift_cards").update({ kind: "store_credit" }).eq("id", card.id);
        await logTxn(db, tenant, card, "convert", Number(card.balance), Number(card.balance), journalId);
        return ok({ journal_id: journalId });
      }
      case "deactivate":
        await db.from("acct_gift_cards").update({ status: "deactivated" }).eq("id", card.id);
        return ok();
      case "reactivate":
        await db.from("acct_gift_cards").update({ status: "active" }).eq("id", card.id);
        await logTxn(db, tenant, card, "reactivate", 0, Number(card.balance));
        return ok();
      case "expire": {
        const bal = Number(card.balance);
        let journalId: string | undefined;
        if (bal > 0) {
          journalId = await postJournal(db, {
            source: "revenue_recognition", memo: `Expired card ${card.code} breakage recognized`,
            lines: [{ accountCode: liab, debit: bal, credit: 0 }, { accountCode: "4900", debit: 0, credit: bal }],
          });
        }
        await db.from("acct_gift_cards").update({ status: "expired", balance: 0 }).eq("id", card.id);
        await logTxn(db, tenant, card, "expire", bal, 0, journalId);
        return ok({ journal_id: journalId });
      }
      case "void":
        await db.from("acct_gift_cards").update({ status: "voided" }).eq("id", card.id);
        await logTxn(db, tenant, card, "void", Number(card.balance), Number(card.balance));
        return ok();
      case "replace": {
        const code = newCode();
        await db.from("acct_gift_cards").update({ status: "voided" }).eq("id", card.id);
        const { data: fresh, error } = await db.from("acct_gift_cards").insert({
          tenant_id: tenant, entity_id: entityId, code, kind: card.kind, status: "active",
          initial_amount: card.initial_amount, balance: card.balance, currency: "USD",
          customer_id: card.customer_id, issued_to_email: card.issued_to_email,
          issued_reason: `Replacement for ${card.code}`, expires_at: card.expires_at,
        }).select("*").single();
        if (error) throw new Error(error.message);
        await logTxn(db, tenant, fresh, "issue", Number(card.balance), Number(card.balance), undefined, `Replacement for ${card.code}`);
        return ok({ id: fresh.id, code });
      }
      default:
        throw new Error("Unknown action");
    }
  } catch (e) { return fail(e); }
}

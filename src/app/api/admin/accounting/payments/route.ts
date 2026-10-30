import { guard, ctx, ok, fail, body } from "../_shared";
import { round2, postJournal, todayISO, nextNumber, bookContext } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function GET() {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const { data } = await db.from("acct_ar_receipts").select("*, crm_customers(first_name, last_name, company_name)")
      .eq("tenant_id", tenant).order("receipt_date", { ascending: false }).limit(300);
    return ok({ receipts: data || [] });
  } catch (e) { return fail(e, 500); }
}

/** Record a customer payment (receipt). Optionally applies it to an invoice. */
export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    const amount = round2(Number(b.amount));
    if (!amount || amount <= 0) throw new Error("Amount is required");
    const bankCode = b.bank_code || "1000";
    const journalId = await postJournal(db, {
      source: "invoice_paid", memo: b.memo || "Customer payment received",
      lines: [
        { accountCode: bankCode, debit: amount, credit: 0 },
        { accountCode: "1200", debit: 0, credit: amount },
      ],
    });
    const { entityId } = await bookContext(db, tenant);
    const { data: bankAcct } = await db.from("acct_bank_accounts").select("id").eq("tenant_id", tenant).limit(1).single();
    const receiptNumber = await nextNumber(db, "acct_ar_receipts", "receipt_number", "RCT", tenant);
    const { data: receipt, error } = await db.from("acct_ar_receipts").insert({
      tenant_id: tenant, entity_id: entityId, customer_id: b.customer_id || null,
      receipt_number: receiptNumber, receipt_date: b.receipt_date || todayISO(), currency: "USD",
      amount, payment_method: b.payment_method || "card", status: "posted",
      deposit_account_id: bankAcct?.id || null, reference: b.reference || null,
      processor: b.payment_method === "card" ? "stripe" : null, posted_journal_id: journalId,
    }).select("id").single();
    if (error) throw new Error(error.message);
    if (b.invoice_id) {
      const { data: inv } = await db.from("acct_ar_invoices").select("*").eq("id", b.invoice_id).single();
      if (inv) {
        const newPaid = round2(Number(inv.amount_paid) + amount);
        await db.from("acct_ar_invoices").update({
          amount_paid: newPaid,
          status: newPaid >= round2(Number(inv.total) - Number(inv.amount_credited)) ? "paid" : "partially_paid",
        }).eq("id", inv.id);
      }
    }
    return ok({ id: receipt.id, receipt_number: receiptNumber, journal_id: journalId });
  } catch (e) { return fail(e); }
}

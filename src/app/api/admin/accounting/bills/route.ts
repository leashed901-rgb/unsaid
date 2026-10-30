import { guard, ctx, ok, fail, body } from "../_shared";
import { round2, postJournal, nextNumber, bookContext } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function GET() {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const { data } = await db.from("acct_ap_bills").select("*, acct_vendors(legal_name)")
      .eq("tenant_id", tenant).order("bill_date", { ascending: false }).limit(300);
    return ok({ bills: data || [] });
  } catch (e) { return fail(e, 500); }
}

/** Enter a vendor bill: DR expense accounts / CR Accounts Payable (2050). */
export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    const { entityId } = await bookContext(db, tenant);
    const lines = (b.lines || []).map((l: any, i: number) => {
      const qty = Number(l.quantity) || 1, cost = Number(l.unit_cost ?? l.unit_price) || 0;
      return {
        line_no: i + 1, description: l.description, quantity: qty, unit_cost: cost,
        line_subtotal: round2(qty * cost), tax_amount: 0, tenant_id: tenant,
        expense_account_id: l.expense_account_id || null, dimensions: {},
        _code: l.account_code || b.account_code || "5000",
      };
    });
    if (!lines.length) throw new Error("Bill needs at least one line");
    const total = round2(lines.reduce((s: number, l: any) => s + l.line_subtotal, 0));
    const journalId = await postJournal(db, {
      source: "vendor_bill", memo: `Vendor bill from ${b.vendor_name || "vendor"}`,
      entryDate: b.bill_date,
      lines: [
        ...lines.map((l: any) => ({ accountCode: l._code, debit: l.line_subtotal, credit: 0, memo: l.description })),
        { accountCode: "2050", debit: 0, credit: total, memo: "Accounts payable" },
      ],
    });
    const number = await nextNumber(db, "acct_ap_bills", "bill_number", "BILL", tenant);
    const { data: bill, error } = await db.from("acct_ap_bills").insert({
      tenant_id: tenant, entity_id: entityId, vendor_id: b.vendor_id, bill_number: number,
      bill_date: b.bill_date, due_date: b.due_date, currency: "USD",
      subtotal: total, tax_total: 0, discount_total: 0, total, amount_paid: 0, amount_credited: 0,
      status: "open", posted_journal_id: journalId,
    }).select("id").single();
    if (error) throw new Error(error.message);
    await db.from("acct_ap_bill_lines").insert(lines.map(({ _code, ...l }: any) => ({ ...l, bill_id: bill.id })));
    return ok({ id: bill.id, bill_number: number, journal_id: journalId });
  } catch (e) { return fail(e); }
}

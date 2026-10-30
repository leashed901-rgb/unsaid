import { guard, ctx, ok, fail, body } from "../_shared";
import { round2, nextNumber, bookContext, accountByCode } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const status = new URL(req.url).searchParams.get("status");
    let q = db.from("acct_ar_invoices").select("*, crm_customers(first_name, last_name, company_name, email)")
      .eq("tenant_id", tenant).order("invoice_date", { ascending: false }).limit(300);
    if (status) q = q.eq("status", status);
    const { data, error } = await q;
    if (error) throw new Error(error.message);
    return ok({ invoices: data || [] });
  } catch (e) { return fail(e, 500); }
}

export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    const { entityId } = await bookContext(db, tenant);
    const lines = (b.lines || []).map((l: any, i: number) => {
      const qty = Number(l.quantity) || 1, price = Number(l.unit_price) || 0;
      return {
        line_no: i + 1, description: l.description, quantity: qty, unit_price: price,
        discount_amount: 0, line_subtotal: round2(qty * price), tax_amount: round2(qty * price * 0.0825),
        tenant_id: tenant, dimensions: {},
      };
    });
    if (!lines.length) throw new Error("Invoice needs at least one line");
    const subtotal = round2(lines.reduce((s: number, l: any) => s + l.line_subtotal, 0));
    const tax = round2(lines.reduce((s: number, l: any) => s + l.tax_amount, 0));
    const revenue = await accountByCode(db, tenant, "4000");
    const number = await nextNumber(db, "acct_ar_invoices", "invoice_number", "INV", tenant);
    const { data: inv, error } = await db.from("acct_ar_invoices").insert({
      tenant_id: tenant, entity_id: entityId, customer_id: b.customer_id,
      invoice_number: number, invoice_date: b.invoice_date, due_date: b.due_date,
      currency: "USD", subtotal, tax_total: tax, discount_total: 0,
      total: round2(subtotal + tax), amount_paid: 0, amount_credited: 0,
      status: "draft", terms: b.terms || "Net 30", notes: b.notes || null,
    }).select("id").single();
    if (error) throw new Error(error.message);
    const { error: lErr } = await db.from("acct_ar_invoice_lines").insert(
      lines.map((l: any) => ({ ...l, invoice_id: inv.id, revenue_account_id: revenue?.id || null }))
    );
    if (lErr) { await db.from("acct_ar_invoices").delete().eq("id", inv.id); throw new Error(lErr.message); }
    return ok({ id: inv.id, invoice_number: number });
  } catch (e) { return fail(e); }
}

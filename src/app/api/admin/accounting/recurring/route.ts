import { guard, ctx, ok, fail, body } from "../_shared";
import { round2, nextNumber, bookContext } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    const { entityId } = await bookContext(db, tenant);
    const lines = (b.lines || []).map((l: any) => ({
      description: l.description, quantity: Number(l.quantity) || 1, unit_price: Number(l.unit_price) || 0,
      line_subtotal: round2((Number(l.quantity) || 1) * (Number(l.unit_price) || 0)),
    }));
    if (!lines.length) throw new Error("Template needs at least one line");
    const subtotal = round2(lines.reduce((s: number, l: any) => s + l.line_subtotal, 0));
    const tax = round2(subtotal * 0.0825);
    const number = await nextNumber(db, "acct_recurring_invoices", "template_number", "REC", tenant);
    const { data, error } = await db.from("acct_recurring_invoices").insert({
      tenant_id: tenant, entity_id: entityId, customer_id: b.customer_id,
      template_number: number, name: b.name, frequency: b.frequency || "monthly",
      next_run_date: b.next_run_date, end_date: b.end_date || null, currency: "USD",
      subtotal, tax_total: tax, total: round2(subtotal + tax), status: "active", lines,
    }).select("id").single();
    if (error) throw new Error(error.message);
    return ok({ id: data.id, template_number: number });
  } catch (e) { return fail(e); }
}

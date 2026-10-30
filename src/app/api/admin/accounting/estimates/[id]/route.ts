import { guard, ctx, ok, fail, body } from "../../_shared";
import { nextNumber, todayISO } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function POST(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const { id } = await params;
    const b = await body(req);
    const { data: est } = await db.from("acct_estimates").select("*").eq("id", id).eq("tenant_id", tenant).single();
    if (!est) throw new Error("Estimate not found");
    switch (b.action) {
      case "send":
        await db.from("acct_estimates").update({ status: "sent" }).eq("id", id);
        return ok();
      case "accept":
        await db.from("acct_estimates").update({ status: "accepted" }).eq("id", id);
        return ok();
      case "decline":
        await db.from("acct_estimates").update({ status: "declined" }).eq("id", id);
        return ok();
      case "convert": {
        if (est.converted_invoice_id) throw new Error("Already converted");
        const number = await nextNumber(db, "acct_ar_invoices", "invoice_number", "INV", tenant);
        const { data: inv, error } = await db.from("acct_ar_invoices").insert({
          tenant_id: tenant, entity_id: est.entity_id, customer_id: est.customer_id,
          invoice_number: number, invoice_date: todayISO(), due_date: todayISO(),
          currency: "USD", subtotal: est.subtotal, tax_total: est.tax_total,
          discount_total: est.discount_total, total: est.total, amount_paid: 0, amount_credited: 0,
          status: "draft", terms: est.terms, notes: `From estimate ${est.estimate_number}`,
        }).select("id").single();
        if (error) throw new Error(error.message);
        const lines = Array.isArray(est.lines) ? est.lines : [];
        if (lines.length) {
          await db.from("acct_ar_invoice_lines").insert(lines.map((l: any, i: number) => ({
            invoice_id: inv.id, line_no: i + 1, description: l.description, quantity: l.quantity,
            unit_price: l.unit_price, discount_amount: 0, line_subtotal: l.line_subtotal,
            tax_amount: 0, tenant_id: tenant, dimensions: {},
          })));
        }
        await db.from("acct_estimates").update({ status: "converted", converted_invoice_id: inv.id }).eq("id", id);
        return ok({ invoice_id: inv.id, invoice_number: number });
      }
      default:
        throw new Error("Unknown action");
    }
  } catch (e) { return fail(e); }
}

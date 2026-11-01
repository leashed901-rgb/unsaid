import { guard, ctx, ok, fail, body } from "../_shared";
import { nextNumber, accountByCode } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    if (b.action === "toggle_active") {
      const { error } = await db.from("acct_vendors").update({ is_active: !!b.is_active }).eq("id", b.id).eq("tenant_id", tenant);
      if (error) throw new Error(error.message);
      return ok();
    }
    const ap = await accountByCode(db, tenant, "2050");
    const number = await nextNumber(db, "acct_vendors", "vendor_number", "VND", tenant);
    const { data, error } = await db.from("acct_vendors").insert({
      tenant_id: tenant, vendor_number: number, legal_name: b.legal_name,
      email: b.email || null, phone: b.phone || null, currency: "USD",
      payment_terms_days: Number(b.payment_terms_days) || 30,
      ap_account_id: ap?.id || null, tax_number: b.tax_number || null,
      tax_form_type: b.tax_form_type || null, is_1099_vendor: !!b.is_1099,
      is_active: true, metadata: {},
    }).select("id").single();
    if (error) throw new Error(error.message);
    return ok({ id: data.id, vendor_number: number });
  } catch (e) { return fail(e); }
}

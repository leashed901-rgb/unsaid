import { guard, ctx, ok, fail, body } from "../_shared";

export const dynamic = "force-dynamic";

/**
 * Customer accounts for accounting live in crm_customers — acct_ar_invoices,
 * receipts, refunds and disputes all FK to it. acct_customers is not the
 * customer of record in this schema.
 */
export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    if (b.action === "toggle_active") {
      const { error } = await db.from("crm_customers").update({ is_active: !!b.is_active }).eq("id", b.id).eq("tenant_id", tenant);
      if (error) throw new Error(error.message);
      return ok();
    }
    const name = String(b.legal_name || "").trim();
    if (!name) throw new Error("Customer name is required");
    const isCompany = /\b(LLC|Inc|Co|Company|Collective|Events|Farms|Gifts|Studio|Group)\b/i.test(name);
    const { data, error } = await db.from("crm_customers").insert({
      tenant_id: tenant,
      customer_type: isCompany ? "Business" : "Retail",
      lifecycle_stage: "new", lifecycle_status: "active",
      first_name: isCompany ? null : name.split(" ")[0],
      last_name: isCompany ? null : name.split(" ").slice(1).join(" ") || null,
      company_name: isCompany ? name : null,
      email: b.email || null, phone: b.phone || null, country: "US",
      customer_since: new Date().toISOString().slice(0, 10),
      total_visits: 0, lifetime_value: 0, average_ticket: 0, no_show_rate: 0,
      cancellation_rate: 0, rebook_rate: 0, outstanding_balance: 0,
      total_spend_30d: 0, total_spend_365d: 0,
      marketing_email_opt_in: true, marketing_sms_opt_in: false,
      transactional_email_opt_in: true, transactional_sms_opt_in: false,
      do_not_call: false, do_not_contact: false, is_active: true,
    }).select("id").single();
    if (error) throw new Error(error.message);
    return ok({ id: data.id });
  } catch (e) { return fail(e); }
}

import { guard, ctx, ok, fail, body } from "../_shared";
import { round2 } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    switch (b.action) {
      case "upsert_rate": {
        const payload: Record<string, unknown> = {
          tenant_id: tenant, name: b.name, jurisdiction: b.jurisdiction || null,
          rate_percent: Number(b.rate_percent) || 0, is_active: true,
          updated_at: new Date().toISOString(),
        };
        if (b.gl_account_id) payload.gl_account_id = b.gl_account_id;
        const { error } = b.id
          ? await db.from("acct_tax_rates").update(payload).eq("id", b.id).eq("tenant_id", tenant)
          : await db.from("acct_tax_rates").insert(payload);
        if (error) throw new Error(error.message);
        return ok();
      }
      case "toggle_rate": {
        const { error } = await db.from("acct_tax_rates").update({ is_active: !!b.is_active }).eq("id", b.id).eq("tenant_id", tenant);
        if (error) throw new Error(error.message);
        return ok();
      }
      case "create_filing": {
        const { data, error } = await db.from("acct_tax_filings").insert({
          tenant_id: tenant, tax_rate_id: b.tax_rate_id || null,
          period_label: b.period_label, period_start: b.period_start, period_end: b.period_end,
          taxable_sales: round2(Number(b.taxable_sales)), tax_collected: round2(Number(b.tax_collected)),
          tax_remitted: 0, status: "draft",
        }).select("id").single();
        if (error) throw new Error(error.message);
        return ok({ id: data.id });
      }
      case "file_filing": {
        const { data: filing } = await db.from("acct_tax_filings").select("*").eq("id", b.id).eq("tenant_id", tenant).single();
        if (!filing) throw new Error("Filing not found");
        const { error } = await db.from("acct_tax_filings").update({
          status: "filed", filed_at: new Date().toISOString(),
          confirmation_ref: b.confirmation_ref || null, tax_remitted: filing.tax_collected,
        }).eq("id", b.id);
        if (error) throw new Error(error.message);
        return ok();
      }
      default:
        throw new Error("Unknown action");
    }
  } catch (e) { return fail(e); }
}

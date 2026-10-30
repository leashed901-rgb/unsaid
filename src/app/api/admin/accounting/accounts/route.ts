import { guard, ctx, ok, fail, body } from "../_shared";
import { accountMap } from "@/lib/accounting";

export const dynamic = "force-dynamic";

export async function GET() {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const { rows } = await accountMap(db, tenant);
    return ok({ accounts: rows });
  } catch (e) { return fail(e, 500); }
}

export async function POST(req: Request) {
  const blocked = await guard(); if (blocked) return blocked;
  try {
    const { db, tenant } = await ctx();
    const b = await body(req);
    const { bookContext } = await import("@/lib/accounting");
    const { entityId } = await bookContext(db, tenant);
    if (b.action === "create") {
      const { data, error } = await db.from("acct_chart_of_accounts").insert({
        tenant_id: tenant, entity_id: entityId, code: b.code, name: b.name,
        account_type: b.account_type, normal_balance: b.normal_balance,
        subtype: b.subtype || null, description: b.description || null,
        is_posting_allowed: true, is_active: true, metadata: {},
      }).select("id").single();
      if (error) throw new Error(error.message);
      return ok({ id: data.id });
    }
    if (b.action === "update") {
      const { error } = await db.from("acct_chart_of_accounts").update({
        name: b.name, account_type: b.account_type, normal_balance: b.normal_balance,
        subtype: b.subtype || null, description: b.description || null,
      }).eq("id", b.id).eq("tenant_id", tenant);
      if (error) throw new Error(error.message);
      return ok();
    }
    if (b.action === "toggle_active") {
      const { error } = await db.from("acct_chart_of_accounts").update({ is_active: !!b.is_active }).eq("id", b.id).eq("tenant_id", tenant);
      if (error) throw new Error(error.message);
      return ok();
    }
    throw new Error("Unknown action");
  } catch (e) { return fail(e); }
}

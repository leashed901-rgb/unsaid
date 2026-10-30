import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { tenantId } from "@/lib/trust/constants";

export const dynamic = "force-dynamic";

// Configuration: the §10 tables the engines read — teams, SLA policies,
// escalation/routing rules, categories, macros, canned replies, channels.
const RESOURCES: Record<string, { table: string; scoped: boolean }> = {
  teams: { table: "support_teams", scoped: true },
  sla_policies: { table: "support_sla_policies", scoped: true },
  escalation_rules: { table: "support_escalation_rules", scoped: true },
  categories: { table: "support_categories", scoped: true },
  macros: { table: "support_macros", scoped: true },
  canned_replies: { table: "support_canned_replies", scoped: true },
  channels: { table: "support_channels", scoped: true },
  team_members: { table: "support_team_members", scoped: false },
};

export async function GET(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const sb = createServerClient();
  const out: Record<string, unknown> = {};
  for (const [name, r] of Object.entries(RESOURCES)) {
    const { data } = await sb.from(r.table).select("*").order("created_at", { ascending: true }).limit(200);
    out[name] = data ?? [];
  }
  return NextResponse.json(out);
}

export async function POST(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const body = await req.json().catch(() => ({}));
  const r = RESOURCES[body.resource as string];
  if (!r) return NextResponse.json({ error: "unknown resource" }, { status: 400 });
  const values = { ...(body.values ?? {}) };
  if (r.scoped) { values.scope = "tenant"; values.locked_by_master = false; }
  if (body.resource !== "categories") values.tenant_id = tenantId();
  else if (!values.scope) values.scope = "tenant";
  if (body.resource === "categories") values.tenant_id = tenantId();
  const { data, error } = await createServerClient().from(r.table).insert(values).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ row: data }, { status: 201 });
}

export async function PATCH(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const body = await req.json().catch(() => ({}));
  const r = RESOURCES[body.resource as string];
  if (!r || !body.id) return NextResponse.json({ error: "resource and id are required" }, { status: 400 });
  const patch = { ...(body.patch ?? {}) };
  if (body.resource === "team_members" && "is_active" in patch) {
    patch.is_available = patch.is_active;
    delete patch.is_active;
  }
  const { data, error } = await createServerClient().from(r.table)
    .update({ ...patch, updated_at: new Date().toISOString() }).eq("id", body.id).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ row: data });
}

export async function DELETE(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const body = await req.json().catch(() => ({}));
  const r = RESOURCES[body.resource as string];
  if (!r || !body.id) return NextResponse.json({ error: "resource and id are required" }, { status: 400 });
  const { error } = await createServerClient().from(r.table).delete().eq("id", body.id);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}

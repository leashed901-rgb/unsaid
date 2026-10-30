import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { tenantId } from "@/lib/trust/constants";

export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { data, error } = await createServerClient().from("support_queues")
    .select("*").or(`tenant_id.eq.${tenantId()},scope.eq.master`).order("sort_order");
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ queues: data ?? [] });
}

export async function POST(req: Request) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const body = await req.json().catch(() => ({}));
  if (!body.name?.trim()) return NextResponse.json({ error: "name is required" }, { status: 400 });
  const { data, error } = await createServerClient().from("support_queues").insert({
    tenant_id: tenantId(), scope: "tenant", locked_by_master: false,
    name: body.name, owner_type: "staff", owner_staff_id: gate.portalUserId,
    filter: body.filter ?? {}, is_shared: body.is_shared !== false, sort_order: 100,
  }).select("*").single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ queue: data }, { status: 201 });
}

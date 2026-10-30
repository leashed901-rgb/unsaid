import { NextResponse } from "next/server";
import { requireAdmin, isError } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { tenantId } from "@/lib/trust/constants";

export const dynamic = "force-dynamic";

export async function DELETE(req: Request, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdmin(req);
  if (isError(gate)) return gate;
  const { id } = await params;
  const { error } = await createServerClient().from("support_queues").delete().eq("id", id).eq("tenant_id", tenantId());
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}

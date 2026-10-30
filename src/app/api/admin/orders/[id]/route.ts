import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

// Valid status transitions (petstore transition-route guard pattern).
const TRANSITIONS: Record<string, string[]> = {
  pending_payment: ["paid", "cancelled"],
  paid: ["fulfilled", "cancelled", "refunded"],
  fulfilled: ["refunded"],
  cancelled: [],
  refunded: [],
};

// PATCH /api/admin/orders/[id] — update order status.
// Body: { status }
// Guarded: only allowed transitions, 409 on invalid.
export async function PATCH(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const { id } = await params;
  let body: any;
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }
  const next = String(body.status || "").toLowerCase();
  if (!next) return NextResponse.json({ error: "status required" }, { status: 400 });

  const sb = createServerClient();
  const { data: order } = await sb.from("orders").select("id, status").eq("id", id).eq("tenant_id", PLATFORM_TENANT_ID).maybeSingle();
  if (!order) return NextResponse.json({ error: "order not found" }, { status: 404 });

  const allowed = TRANSITIONS[order.status] ?? [];
  if (!allowed.includes(next)) {
    return NextResponse.json(
      { error: `cannot transition from ${order.status} to ${next}`, allowed },
      { status: 409 }
    );
  }

  const { data: updated, error } = await sb.from("orders").update({ status: next }).eq("id", id).select().single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ order: updated });
}

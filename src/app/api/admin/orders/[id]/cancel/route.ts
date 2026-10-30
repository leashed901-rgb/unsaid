import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

// POST /api/admin/orders/[id]/cancel — guarded cancel.
// Adapted from petstore POST /api/admin/orders/[id]/cancel:
//   already cancelled → 409 · fulfilled/delivered → 409 · paid → 409 unless { force: true }.
// Cancelling NEVER touches payment: a paid order stays paid on the record.
// Refunding is the separate /refund act. No money moves here.
export async function POST(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  const reason = String(body?.reason || "").trim() || null;
  const force = body?.force === true;

  const sb = createServerClient();
  const { data: order } = await sb.from("orders").select("id, status").eq("id", id).eq("tenant_id", PLATFORM_TENANT_ID).maybeSingle();
  if (!order) return NextResponse.json({ error: "order not found" }, { status: 404 });

  if (order.status === "cancelled") {
    return NextResponse.json({ error: "order already cancelled" }, { status: 409 });
  }
  if (order.status === "fulfilled") {
    return NextResponse.json({ error: "fulfilled order cannot be cancelled — refund instead" }, { status: 409 });
  }
  if (order.status === "paid" && !force) {
    return NextResponse.json({ error: "paid order requires { force: true } to cancel — payment is NOT refunded" }, { status: 409 });
  }
  if (order.status === "refunded") {
    return NextResponse.json({ error: "refunded order cannot be cancelled" }, { status: 409 });
  }

  const { data: updated, error } = await sb.from("orders").update({ status: "cancelled" }).eq("id", id).select().single();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });

  // Cancel any draft fulfillment rows.
  await sb.from("fulfillment_orders").update({ status: "cancelled" }).eq("order_id", id).eq("status", "draft");

  return NextResponse.json({
    order: updated,
    reason,
    note: "payment untouched — use /refund to return money",
  });
}

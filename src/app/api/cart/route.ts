import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

// GET /api/cart?session_id=xxx — get active cart with items.
// Adapted from petstore order-detail pattern: single fetch with joined items.
export async function GET(req: NextRequest) {
  const sessionId = req.nextUrl.searchParams.get("session_id");
  const customerId = req.nextUrl.searchParams.get("customer_id");
  if (!sessionId && !customerId) {
    return NextResponse.json({ error: "session_id or customer_id required" }, { status: 400 });
  }

  const sb = createServerClient();
  let q = sb.from("carts").select("*").eq("tenant_id", PLATFORM_TENANT_ID).eq("status", "active").order("created_at", { ascending: false }).limit(1);
  if (customerId) q = q.eq("customer_id", customerId);
  else q = q.eq("session_id", sessionId);

  const { data: cart, error } = await q.maybeSingle();
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  if (!cart) return NextResponse.json({ cart: null, items: [] });

  const { data: items } = await sb.from("cart_items").select("*").eq("cart_id", cart.id).order("created_at");
  return NextResponse.json({ cart, items: items ?? [] });
}

// DELETE /api/cart?session_id=xxx — clear cart (abandon).
// Petstore cancel pattern: guarded state change, never deletes rows.
export async function DELETE(req: NextRequest) {
  const sessionId = req.nextUrl.searchParams.get("session_id");
  const customerId = req.nextUrl.searchParams.get("customer_id");
  if (!sessionId && !customerId) {
    return NextResponse.json({ error: "session_id or customer_id required" }, { status: 400 });
  }

  const sb = createServerClient();
  let q = sb.from("carts").select("id").eq("tenant_id", PLATFORM_TENANT_ID).eq("status", "active").order("created_at", { ascending: false }).limit(1);
  if (customerId) q = q.eq("customer_id", customerId);
  else q = q.eq("session_id", sessionId);

  const { data: cart } = await q.maybeSingle();
  if (!cart) return NextResponse.json({ cleared: false, message: "no active cart" });

  const { error } = await sb.from("carts").update({ status: "abandoned", updated_at: new Date().toISOString() }).eq("id", cart.id);
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ cleared: true, cart_id: cart.id });
}

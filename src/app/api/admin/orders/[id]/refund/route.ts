import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import Stripe from "stripe";
import { getTenantId } from "@/lib/tenant";
import { requireAdminApi } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

// POST /api/admin/orders/[id]/refund — refund via Stripe.
// Body: { amount? } (partial refund in dollars; omit for full refund)
// Petstore finance-spine pattern: money moves ONLY here, never in cancel.
// Guards: must have a Stripe payment intent, not already refunded.
export async function POST(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const gate = await requireAdminApi();
  if (gate) return gate;
  const { id } = await params;
  const body = await req.json().catch(() => ({}));
  const amount = body.amount != null ? Number(body.amount) : null;
  if (amount != null && (!Number.isFinite(amount) || amount <= 0)) {
    return NextResponse.json({ error: "amount must be a positive number" }, { status: 400 });
  }

  const stripeKey = process.env.STRIPE_SECRET_KEY;
  if (!stripeKey) return NextResponse.json({ error: "Stripe not configured" }, { status: 500 });

  const sb = createServerClient();
  const { data: order } = await sb.from("orders")
    .select("id, status, total, stripe_payment_intent_id")
    .eq("id", id).eq("tenant_id", PLATFORM_TENANT_ID).maybeSingle();
  if (!order) return NextResponse.json({ error: "order not found" }, { status: 404 });
  if (order.status === "refunded") return NextResponse.json({ error: "order already refunded" }, { status: 409 });
  if (!order.stripe_payment_intent_id) return NextResponse.json({ error: "no Stripe payment on this order" }, { status: 409 });

  const stripe = new Stripe(stripeKey);
  let refund;
  try {
    refund = await stripe.refunds.create({
      payment_intent: order.stripe_payment_intent_id,
      amount: amount != null ? Math.round(amount * 100) : undefined,
      metadata: { order_id: id, tenant_id: PLATFORM_TENANT_ID },
    });
  } catch (e: any) {
    return NextResponse.json({ error: `Stripe refund failed: ${e.message}` }, { status: 502 });
  }

  const isFull = amount == null || amount >= Number(order.total);
  const { data: updated } = await sb.from("orders")
    .update({ status: isFull ? "refunded" : order.status })
    .eq("id", id).select().single();

  return NextResponse.json({
    order: updated,
    refund: { id: refund.id, amount: refund.amount / 100, status: refund.status },
  });
}

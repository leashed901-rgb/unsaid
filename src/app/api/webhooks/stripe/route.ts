import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import Stripe from "stripe";
import { getTenantId } from "@/lib/tenant";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

// POST /api/webhooks/stripe — Stripe payment confirmation.
// PAYMENT FIRST, FULFILLMENT SECOND. On payment_intent.succeeded:
//   1. Mark order paid (idempotent — skip if already paid).
//   2. Create fulfillment_orders as DRAFT per supplier (never submit to supplier here).
// Supplier adapters are called separately via admin — no supplier order ever precedes payment.
export async function POST(req: NextRequest) {
  const sig = req.headers.get("stripe-signature");
  const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;
  const stripeKey = process.env.STRIPE_SECRET_KEY;
  if (!stripeKey) return NextResponse.json({ error: "Stripe not configured" }, { status: 500 });

  const stripe = new Stripe(stripeKey);
  const rawBody = await req.text();

  let event: Stripe.Event;
  try {
    event = webhookSecret && sig
      ? stripe.webhooks.constructEvent(rawBody, sig, webhookSecret)
      : JSON.parse(rawBody);
  } catch (e: any) {
    return NextResponse.json({ error: `webhook verification failed: ${e.message}` }, { status: 400 });
  }

  if (event.type !== "payment_intent.succeeded") {
    return NextResponse.json({ received: true, handled: false });
  }

  const intent = event.data.object as Stripe.PaymentIntent;
  const orderId = intent.metadata?.order_id;
  if (!orderId) return NextResponse.json({ error: "no order_id in metadata" }, { status: 400 });

  const sb = createServerClient();

  // Idempotency: skip if already paid.
  const { data: order } = await sb.from("orders").select("id, status").eq("id", orderId).eq("tenant_id", PLATFORM_TENANT_ID).maybeSingle();
  if (!order) return NextResponse.json({ error: "order not found" }, { status: 404 });
  if (order.status === "paid" || order.status === "fulfilled") {
    return NextResponse.json({ received: true, already_handled: true });
  }

  // Check fulfillment rows don't already exist (double-delivery guard).
  const { data: existing } = await sb.from("fulfillment_orders").select("id").eq("order_id", orderId).limit(1);
  if (existing?.length) {
    await sb.from("orders").update({ status: "paid" }).eq("id", orderId);
    return NextResponse.json({ received: true, already_handled: true });
  }

  // Mark paid.
  await sb.from("orders").update({ status: "paid" }).eq("id", orderId);

  // Route items to suppliers → DRAFT fulfillment rows.
  const { data: items } = await sb.from("order_items")
    .select("id, product_variant_id, supplier_catalog_variant_id, quantity")
    .eq("order_id", orderId);

  let draftsCreated = 0;
  const bySupplier = new Map<string, typeof items>();
  for (const item of items ?? []) {
    let supplierId: string | null = null;
    if (item.supplier_catalog_variant_id) {
      const { data: v } = await sb.from("supplier_catalog_variants").select("supplier_id").eq("id", item.supplier_catalog_variant_id).maybeSingle();
      supplierId = v?.supplier_id ?? null;
    } else if (item.product_variant_id) {
      // Curated variant: winning route from variant_fulfillment_routes.
      const { data: route } = await sb.from("variant_fulfillment_routes").select("supplier_id").eq("product_variant_id", item.product_variant_id).order("priority", { ascending: true }).limit(1).maybeSingle();
      supplierId = route?.supplier_id ?? null;
    }
    if (!supplierId) continue;
    if (!bySupplier.has(supplierId)) bySupplier.set(supplierId, []);
    bySupplier.get(supplierId)!.push(item);
  }

  for (const [supplierId] of bySupplier) {
    const { error } = await sb.from("fulfillment_orders").insert({
      tenant_id: PLATFORM_TENANT_ID,
      order_id: orderId,
      supplier_id: supplierId,
      status: "draft",
    });
    if (!error) draftsCreated++;
  }

  return NextResponse.json({ received: true, order_id: orderId, status: "paid", fulfillment_drafts: draftsCreated });
}

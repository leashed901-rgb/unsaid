import { NextRequest, NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase";
import { createAuthClient } from "@/lib/supabase/server";
import Stripe from "stripe";
import { getTenantId } from "@/lib/tenant";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PLATFORM_TENANT_ID = getTenantId();

// POST /api/checkout — create order from cart + Stripe PaymentIntent.
// Body: { cart_id, shipping_address: { name, line1, line2, city, state, postal_code, country, email, phone }, shipping_method? }
// Flow (payment-first, petstore guarded-act pattern):
//   1. Load cart + items, re-price every line from DB (never trust client).
//   2. Create orders row (status=pending) + order_items rows.
//   3. Create Stripe PaymentIntent with metadata[order_id].
//   4. Mark cart converted. Fulfillment happens ONLY via webhook after payment.
export async function POST(req: NextRequest) {
  // Kim: checkout requires authentication.
  const authClient = await createAuthClient();
  const { data: { user } } = await authClient.auth.getUser();
  if (!user) {
    return NextResponse.json({ error: "Authentication required. Please log in to checkout." }, { status: 401 });
  }

  let body: any;
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }

  const { cart_id, shipping_address, shipping_method } = body;
  if (!cart_id) return NextResponse.json({ error: "cart_id required" }, { status: 400 });
  if (!shipping_address?.line1 || !shipping_address?.city || !shipping_address?.postal_code) {
    return NextResponse.json({ error: "shipping_address with line1, city, postal_code required" }, { status: 400 });
  }

  const stripeKey = process.env.STRIPE_SECRET_KEY;
  if (!stripeKey) return NextResponse.json({ error: "Stripe not configured" }, { status: 500 });

  const sb = createServerClient();

  // 1. Load cart.
  const { data: cart } = await sb.from("carts").select("*").eq("id", cart_id).eq("tenant_id", PLATFORM_TENANT_ID).eq("status", "active").maybeSingle();
  if (!cart) return NextResponse.json({ error: "active cart not found" }, { status: 404 });

  const { data: cartItems } = await sb.from("cart_items").select("*").eq("cart_id", cart.id);
  if (!cartItems?.length) return NextResponse.json({ error: "cart is empty" }, { status: 400 });

  // 2. Re-price from DB.
  let subtotal = 0;
  const pricedItems: any[] = [];
  for (const ci of cartItems) {
    let price: number | null = null;
    if (ci.supplier_catalog_variant_id) {
      const { data: v } = await sb.from("supplier_catalog_variants").select("price_snapshot").eq("id", ci.supplier_catalog_variant_id).maybeSingle();
      price = v?.price_snapshot != null ? Number(v.price_snapshot) : null;
    } else if (ci.product_variant_id) {
      const { data: v } = await sb.from("product_variants").select("price").eq("id", ci.product_variant_id).maybeSingle();
      price = v?.price != null ? Number(v.price) : null;
    } else {
      price = ci.unit_price != null ? Number(ci.unit_price) : null;
    }
    if (price == null) return NextResponse.json({ error: `item ${ci.id} has no price` }, { status: 400 });
    subtotal += price * ci.quantity;
    pricedItems.push({ ...ci, unit_price: price });
  }
  const total = Math.round(subtotal * 100) / 100;

  // 3. Create order (pending_payment — the DB default).
  const { data: order, error: oe } = await sb.from("orders").insert({
    tenant_id: PLATFORM_TENANT_ID,
    customer_id: cart.customer_id,
    status: "pending_payment",
    total,
    shipping_address,
    shipping_method: shipping_method ?? null,
  }).select().single();
  if (oe) return NextResponse.json({ error: oe.message }, { status: 500 });

  // 4. Order items.
  const { error: ie } = await sb.from("order_items").insert(
    pricedItems.map((pi) => ({
      order_id: order.id,
      tenant_id: PLATFORM_TENANT_ID,
      product_variant_id: pi.product_variant_id,
      supplier_catalog_variant_id: pi.supplier_catalog_variant_id,
      design_publication_id: pi.design_publication_id,
      quantity: pi.quantity,
      unit_price: pi.unit_price,
    }))
  );
  if (ie) return NextResponse.json({ error: ie.message }, { status: 500 });

  // 5. Stripe PaymentIntent.
  const stripe = new Stripe(stripeKey);
  let intent;
  try {
    intent = await stripe.paymentIntents.create({
      amount: Math.round(total * 100),
      currency: "usd",
      metadata: { order_id: order.id, tenant_id: PLATFORM_TENANT_ID },
      receipt_email: shipping_address.email ?? undefined,
    });
  } catch (e: any) {
    return NextResponse.json({ error: `Stripe error: ${e.message}` }, { status: 502 });
  }

  await sb.from("orders").update({ stripe_payment_intent_id: intent.id }).eq("id", order.id);

  // 6. Convert cart.
  await sb.from("carts").update({ status: "converted", updated_at: new Date().toISOString() }).eq("id", cart.id);

  return NextResponse.json({
    order_id: order.id,
    client_secret: intent.client_secret,
    total,
    status: "pending_payment",
  }, { status: 201 });
}

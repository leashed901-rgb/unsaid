import { NextRequest, NextResponse } from "next/server";
import { requireCustomer } from "@/lib/customer-auth";
import { createServerClient } from "@/lib/supabase";
import { PLATFORM_TENANT_ID } from "@/lib/admin/gate";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// /api/customers/me/posts — the customer's reviews & shared posts
// (ugc_posts, customer_id = auth user id). Posts wait for moderation:
// a submission lands as status "pending" and only appears publicly
// once an admin approves it ("published"); a rejection carries the
// moderator's reason back to the customer (moderation_reason).
//
// The account mockup's rule is enforced server-side: only DELIVERED
// items the customer actually bought can be reviewed — the order item
// must belong to one of their orders and that order must have a
// delivered fulfillment (or a delivered ERP shipment on its twin).

async function productNames(supabase: any, ids: string[]) {
  const names = new Map<string, string>();
  const wanted = [...new Set(ids.filter(Boolean))];
  if (!wanted.length) return names;
  const { data: native } = await supabase
    .from("products")
    .select("id, name")
    .in("id", wanted);
  for (const p of native || []) names.set(p.id, p.name);
  const missing = wanted.filter((id) => !names.has(id));
  if (missing.length) {
    const { data: catalog } = await supabase
      .from("supplier_catalog_products")
      .select("id, name")
      .in("id", missing);
    for (const p of catalog || []) names.set(p.id, p.name);
  }
  return names;
}

// GET — my posts, newest first.
export async function GET() {
  try {
    const auth = await requireCustomer();
    if (auth.error) return auth.error;
    const { user } = auth;
    const supabase = createServerClient();

    const { data, error } = await supabase
      .from("ugc_posts")
      .select(
        "id, product_id, order_item_id, rating, title, body, status, moderation_reason, published_at, created_at"
      )
      .eq("customer_id", user.id)
      .order("created_at", { ascending: false })
      .limit(100);
    if (error) {
      return NextResponse.json({ error: error.message }, { status: 500 });
    }
    const posts = (data || []) as any[];
    const names = await productNames(
      supabase,
      posts.map((p) => p.product_id)
    );
    return NextResponse.json({
      posts: posts.map((p) => ({
        id: p.id,
        product_id: p.product_id ?? null,
        product_name: p.product_id ? names.get(p.product_id) ?? null : null,
        order_item_id: p.order_item_id ?? null,
        rating: p.rating ?? null,
        title: p.title ?? null,
        body: p.body ?? null,
        status: p.status,
        moderation_reason: p.moderation_reason ?? null,
        published_at: p.published_at ?? null,
        created_at: p.created_at,
      })),
      total: posts.length,
    });
  } catch (err: any) {
    console.error("[GET /api/customers/me/posts]", err);
    return NextResponse.json(
      { error: err?.message || "Failed to load posts." },
      { status: 500 }
    );
  }
}

// POST { order_item_id, rating?, body? } — submit a review/post for
// moderation. Rating (1–5) or text is required (the mockup's rule:
// "Add a rating, text, or a photo first" — photo attach is a separate
// ugc_media step, so here: rating or text).
export async function POST(req: NextRequest) {
  try {
    const auth = await requireCustomer();
    if (auth.error) return auth.error;
    const { user } = auth;
    const supabase = createServerClient();
    const payload = await req.json().catch(() => null);

    const orderItemId = String(payload?.order_item_id || "");
    const rating =
      payload?.rating != null ? Math.round(Number(payload.rating)) : null;
    const body = payload?.body != null ? String(payload.body).trim() : "";
    if (!orderItemId) {
      return NextResponse.json(
        { error: "order_item_id is required." },
        { status: 400 }
      );
    }
    if (rating != null && (rating < 1 || rating > 5)) {
      return NextResponse.json(
        { error: "Rating must be between 1 and 5." },
        { status: 400 }
      );
    }
    if (rating == null && !body) {
      return NextResponse.json(
        { error: "Add a rating or a few words first." },
        { status: 400 }
      );
    }

    // The item must be the customer's own…
    const { data: item } = await supabase
      .from("order_items")
      .select(
        "id, order_id, product_variant_id, supplier_catalog_variant_id"
      )
      .eq("id", orderItemId)
      .maybeSingle();
    if (!item) {
      return NextResponse.json({ error: "Order item not found." }, { status: 404 });
    }
    const { data: order } = await supabase
      .from("orders")
      .select("id, customer_id")
      .eq("id", item.order_id)
      .maybeSingle();
    if (!order || String(order.customer_id) !== String(user.id)) {
      return NextResponse.json({ error: "Order item not found." }, { status: 404 });
    }

    // …and delivered (fulfillment state, or a delivered ERP shipment).
    let delivered = false;
    const { data: fuls } = await supabase
      .from("fulfillment_orders")
      .select("status")
      .eq("order_id", order.id);
    if ((fuls || []).some((f: any) => f.status === "delivered")) {
      delivered = true;
    }
    if (!delivered) {
      const { data: twin } = await supabase
        .from("erp_orders")
        .select("id")
        .eq("source_order_id", order.id)
        .maybeSingle();
      if (twin) {
        const { data: twinFuls } = await supabase
          .from("erp_fulfillment_orders")
          .select("id")
          .eq("order_id", twin.id);
        const fulIds = (twinFuls || []).map((f: any) => f.id);
        if (fulIds.length) {
          const { data: ships } = await supabase
            .from("erp_shipments")
            .select("delivered_at")
            .in("fulfillment_id", fulIds);
          if ((ships || []).some((s: any) => s.delivered_at)) delivered = true;
        }
      }
    }
    if (!delivered) {
      return NextResponse.json(
        { error: "Only delivered items can be reviewed." },
        { status: 422 }
      );
    }

    // Derive the product the post hangs on.
    let productId: string | null = null;
    if (item.product_variant_id) {
      const { data: variant } = await supabase
        .from("product_variants")
        .select("product_id")
        .eq("id", item.product_variant_id)
        .maybeSingle();
      productId = (variant as any)?.product_id ?? null;
    }
    if (!productId && item.supplier_catalog_variant_id) {
      const { data: variant } = await supabase
        .from("supplier_catalog_variants")
        .select("supplier_catalog_product_id")
        .eq("id", item.supplier_catalog_variant_id)
        .maybeSingle();
      productId = (variant as any)?.supplier_catalog_product_id ?? null;
    }

    const { data: profile } = await supabase
      .from("profiles")
      .select("display_name")
      .eq("id", user.id)
      .maybeSingle();

    const { data: post, error } = await supabase
      .from("ugc_posts")
      .insert({
        tenant_id: PLATFORM_TENANT_ID,
        customer_id: user.id,
        product_id: productId,
        order_item_id: item.id,
        author_display_name: (profile as any)?.display_name ?? null,
        rating,
        title: body ? body.slice(0, 80) : null,
        body: body || null,
        is_verified_purchase: true,
        status: "pending",
      })
      .select("id, status, created_at")
      .single();
    if (error) {
      return NextResponse.json({ error: error.message }, { status: 500 });
    }
    return NextResponse.json({ post }, { status: 201 });
  } catch (err: any) {
    console.error("[POST /api/customers/me/posts]", err);
    return NextResponse.json(
      { error: err?.message || "Failed to submit post." },
      { status: 500 }
    );
  }
}

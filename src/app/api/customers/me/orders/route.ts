import { NextRequest, NextResponse } from "next/server";
import { requireCustomer } from "@/lib/customer-auth";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// GET /api/customers/me/orders — order history for the signed-in customer.
// Orders are matched by customer_id = auth user id. Line items join
// product_variants -> products for names, SKUs, and variant details.
export async function GET(req: NextRequest) {
  try {
    const auth = await requireCustomer();
    if (auth.error) return auth.error;
    const { supabase, user } = auth;

    const { data: orders, error } = await supabase
      .from("orders")
      .select(
        "id, status, total, shipping_method, shipping_cost, shipping_address, created_at"
      )
      .eq("customer_id", user.id)
      .order("created_at", { ascending: false })
      .limit(50);

    if (error) {
      return NextResponse.json({ error: error.message }, { status: 500 });
    }

    const orderIds = (orders || []).map((o: any) => o.id);
    let itemsByOrder: Record<string, any[]> = {};
    if (orderIds.length) {
      const { data: items } = await supabase
        .from("order_items")
        .select(
          `id, order_id, quantity, unit_price,
           product_variants (sku, size, color, products (name, slug))`
        )
        .in("order_id", orderIds)
        .order("created_at", { ascending: true });

      for (const it of (items || []) as any[]) {
        const v = it.product_variants as any;
        const p = v?.products as any;
        const key = String(it.order_id);
        (itemsByOrder[key] = itemsByOrder[key] || []).push({
          id: it.id,
          product_name: p?.name ?? null,
          product_slug: p?.slug ?? null,
          sku: v?.sku ?? null,
          size: v?.size ?? null,
          color: v?.color ?? null,
          quantity: Number(it.quantity) || 0,
          unit_price: Number(it.unit_price) || 0,
        });
      }
    }

    return NextResponse.json({
      orders: (orders || []).map((o: any) => ({
        id: o.id,
        status: o.status,
        total: Number(o.total) || 0,
        shipping_method: o.shipping_method ?? null,
        shipping_cost: Number(o.shipping_cost) || 0,
        shipping_address: o.shipping_address ?? null,
        created_at: o.created_at,
        items: itemsByOrder[String(o.id)] || [],
      })),
      total: (orders || []).length,
    });
  } catch (err: any) {
    console.error("[GET /api/customers/me/orders]", err);
    return NextResponse.json(
      { error: err?.message || "Failed to load orders." },
      { status: 500 }
    );
  }
}

import { NextRequest, NextResponse } from "next/server";
import { requireCustomer } from "@/lib/customer-auth";
import { createServerClient } from "@/lib/supabase";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// GET /api/customers/me/orders — order history for the signed-in customer.
// Orders are matched by customer_id = auth user id. Line items join
// product_variants -> products for names, SKUs, and variant details;
// supplier-catalog lines fall back to the catalog variant's name.
//
// Reads use the service-role client AFTER requireCustomer() has verified
// the session: the orders/order_items tables expose no customer read policy
// to the auth-scoped client (verified — the owner got zero rows for their
// own paid order), while checkout and the order-status endpoint already
// read them with the service role. Identity is enforced by the session
// check plus the explicit customer_id filter on every query.
export async function GET(req: NextRequest) {
  try {
    const auth = await requireCustomer();
    if (auth.error) return auth.error;
    const { user } = auth;
    const supabase = createServerClient();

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
          `id, order_id, quantity, unit_price, supplier_catalog_variant_id, design_publication_id,
           product_variants (sku, size, color, products (name, slug))`
        )
        .in("order_id", orderIds);
      // NOTE: order_items has no created_at column — ordering by it makes
      // PostgREST fail the whole query (42703), which used to surface here
      // as silently empty item lists.

      const catalogIds = [
        ...new Set(
          ((items || []) as any[])
            .map((it) => it.supplier_catalog_variant_id)
            .filter(Boolean)
        ),
      ] as string[];
      const catalogNames = new Map<string, string>();
      if (catalogIds.length) {
        const { data: variants } = await supabase
          .from("supplier_catalog_variants")
          .select("id, name")
          .in("id", catalogIds);
        for (const v of variants ?? []) catalogNames.set(v.id, v.name);
      }

      for (const it of (items || []) as any[]) {
        const v = it.product_variants as any;
        const p = v?.products as any;
        const key = String(it.order_id);
        (itemsByOrder[key] = itemsByOrder[key] || []).push({
          id: it.id,
          product_name:
            p?.name ??
            (it.supplier_catalog_variant_id
              ? catalogNames.get(it.supplier_catalog_variant_id) ?? null
              : null),
          product_slug: p?.slug ?? null,
          sku: v?.sku ?? null,
          size: v?.size ?? null,
          color: v?.color ?? null,
          design_publication_id: it.design_publication_id ?? null,
          quantity: Number(it.quantity) || 0,
          unit_price: Number(it.unit_price) || 0,
        });
      }
    }

    // Shipments: fulfillment rows per order, with tracking once the
    // supplier has shipped (tracking_number is written back by the
    // fulfillment push when the carrier label exists).
    const shipmentsByOrder: Record<string, any[]> = {};
    if (orderIds.length) {
      const { data: shipments } = await supabase
        .from("fulfillment_orders")
        .select("id, order_id, status, tracking_number, tracking_url, supplier_id")
        .in("order_id", orderIds);
      const supplierIds = [...new Set(((shipments || []) as any[]).map((sh) => sh.supplier_id).filter(Boolean))];
      const supplierNames = new Map<string, string>();
      if (supplierIds.length) {
        const { data: suppliers } = await supabase.from("suppliers").select("id, name").in("id", supplierIds);
        for (const sup of suppliers ?? []) supplierNames.set(sup.id, sup.name);
      }
      for (const sh of (shipments || []) as any[]) {
        const key = String(sh.order_id);
        (shipmentsByOrder[key] = shipmentsByOrder[key] || []).push({
          id: sh.id,
          status: sh.status,
          supplier: sh.supplier_id ? supplierNames.get(sh.supplier_id) ?? null : null,
          tracking_number: sh.tracking_number ?? null,
          tracking_url: sh.tracking_url ?? null,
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
        shipments: shipmentsByOrder[String(o.id)] || [],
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

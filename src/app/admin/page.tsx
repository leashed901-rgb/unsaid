import type { Metadata } from "next";
import { createServerClient } from "@/lib/supabase";
import Link from "next/link";

export const metadata: Metadata = {
  title: "Admin Dashboard — UnSaid Memories",
};

export const dynamic = "force-dynamic";

async function getKPIs() {
  const db = createServerClient();
  const [orders, products, customers, designs] = await Promise.all([
    db.from("orders").select("id, total, created_at, status", { count: "exact" }),
    // Products card reads the joined catalog the store serves
    // (supplier_catalog_products, visible rows) — not the legacy
    // 36-row products table. Same source as /api/store/v1/products.
    db.from("supplier_catalog_products").select("id", { count: "exact", head: true }).eq("is_hidden", false),
    db.from("crm_customers").select("id", { count: "exact", head: true }),
    db.from("designs").select("id", { count: "exact", head: true }),
  ]);
  const revenue = (orders.data || []).reduce(
    (sum, o: any) => sum + Number(o.total || 0),
    0
  );
  const recentOrders = (orders.data || [])
    .sort((a: any, b: any) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime())
    .slice(0, 8);
  return {
    orderCount: orders.count || 0,
    revenue,
    productCount: products.count || 0,
    customerCount: customers.count || 0,
    designCount: designs.count || 0,
    recentOrders,
  };
}

export default async function AdminDashboard() {
  const kpis = await getKPIs();

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Dashboard</h1>
        <p>Live from Supabase — {new Date().toLocaleDateString()}</p>
      </div>

      <div className="fabric-kpi-grid">
        <div className="fabric-kpi" data-tip="Every order your shop has ever received, from the very first one to today.">
          <div className="fabric-kpi-label">Orders</div>
          <div className="fabric-kpi-value">{kpis.orderCount.toLocaleString()}</div>
          <div className="fabric-kpi-foot">Total orders</div>
        </div>
        <div className="fabric-kpi" data-tip="The total value of all orders, before refunds and costs come off. It's the size of the pie, not the profit.">
          <div className="fabric-kpi-label">Revenue</div>
          <div className="fabric-kpi-value">
            ${kpis.revenue.toLocaleString(undefined, { maximumFractionDigits: 0 })}
          </div>
          <div className="fabric-kpi-foot">Gross order volume</div>
        </div>
        <div className="fabric-kpi" data-tip="How many products are live in your shop's catalog.">
          <div className="fabric-kpi-label">Products</div>
          <div className="fabric-kpi-value">{kpis.productCount.toLocaleString()}</div>
          <div className="fabric-kpi-foot">In catalog</div>
        </div>
        <div className="fabric-kpi" data-tip="How many customer records you keep — everyone who has bought from you or asked about a product.">
          <div className="fabric-kpi-label">Customers</div>
          <div className="fabric-kpi-value">{kpis.customerCount.toLocaleString()}</div>
          <div className="fabric-kpi-foot">CRM records</div>
        </div>
      </div>

      <div className="fabric-card">
        <h2>Recent Orders</h2>
        {kpis.recentOrders.length === 0 ? (
          <div className="fabric-empty">No orders yet.</div>
        ) : (
          <table className="fabric-table">
            <thead>
              <tr>
                <th>Order</th>
                <th>Total</th>
                <th>Status</th>
                <th>Date</th>
              </tr>
            </thead>
            <tbody>
              {kpis.recentOrders.map((o: any) => (
                <tr key={o.id}>
                  <td className="font-mono text-xs">#{String(o.id).slice(0, 8)}</td>
                  <td>${Number(o.total || 0).toFixed(2)}</td>
                  <td>
                    <span className="fabric-pill purple" data-tip="Where this order is in its journey — waiting, being made, shipped, or delivered. Open Orders for the full story.">{o.status || "pending"}</span>
                  </td>
                  <td>{new Date(o.created_at).toLocaleDateString()}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
        <div style={{ marginTop: 16 }}>
          <Link href="/admin/orders" className="fabric-btn fabric-btn-sm" data-tip="Open the full Orders list — every order, with search and filters.">
            View all orders →
          </Link>
        </div>
      </div>

      <div className="fabric-card">
        <h2>Quick Actions</h2>
        <div style={{ display: "flex", gap: 10, flexWrap: "wrap" }}>
          <Link href="/admin/studio" className="fabric-btn fabric-btn-primary" data-tip="Open the Design Studio — place artwork on products and publish them to the shop.">
            Open Design Studio
          </Link>
          <Link href="/admin/products" className="fabric-btn" data-tip="Your product list — publish, hide, and edit products.">
            Manage Products
          </Link>
          <Link href="/admin/studio/collection-builder" className="fabric-btn" data-tip="Group designs into a collection — a set of products shown and sold together.">
            Build Collection
          </Link>
        </div>
      </div>
    </div>
  );
}

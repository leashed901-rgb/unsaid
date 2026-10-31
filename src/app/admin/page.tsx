import type { Metadata } from "next";
import { createServerClient } from "@/lib/supabase";
import Link from "next/link";

export const metadata: Metadata = {
  title: "Admin Dashboard — UnSaid Memories",
};

export const dynamic = "force-dynamic";

type KPIs = {
  orderCount: number;
  revenue: number;
  productCount: number;
  customerCount: number;
  designCount: number;
  recentOrders: Array<{
    id: string;
    total: number | string;
    status: string | null;
    created_at: string;
  }>;
};

type KpiResult =
  | { ok: true; kpis: KPIs }
  | { ok: false; reason: "no-config" | "fetch-failed"; detail?: string };

/**
 * Fetch the dashboard KPIs from Supabase. Degrades gracefully:
 *   • no-config  → SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY not set
 *                  (renders a "connect your database" card, NOT a 500)
 *   • fetch-failed → env present but a query threw (renders an error
 *                    card with the detail, NOT a 500)
 *   • ok         → real KPIs render
 *
 * The admin shell (hamburger + flyout + tabs) always renders around
 * whatever this returns — the layout never 500s because of data.
 */
async function getKPIs(): Promise<KpiResult> {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) {
    return { ok: false, reason: "no-config" };
  }
  try {
    const db = createServerClient();
    const [orders, products, customers, designs] = await Promise.all([
      db.from("orders").select("id, total, created_at, status", { count: "exact" }),
      db.from("products").select("id", { count: "exact", head: true }),
      db.from("crm_customers").select("id", { count: "exact", head: true }),
      db.from("designs").select("id", { count: "exact", head: true }),
    ]);
    const revenue = (orders.data || []).reduce(
      (sum, o: any) => sum + Number(o.total || 0),
      0,
    );
    const recentOrders = (orders.data || [])
      .sort(
        (a: any, b: any) =>
          new Date(b.created_at).getTime() - new Date(a.created_at).getTime(),
      )
      .slice(0, 8) as KPIs["recentOrders"];
    return {
      ok: true,
      kpis: {
        orderCount: orders.count || 0,
        revenue,
        productCount: products.count || 0,
        customerCount: customers.count || 0,
        designCount: designs.count || 0,
        recentOrders,
      },
    };
  } catch (err) {
    return {
      ok: false,
      reason: "fetch-failed",
      detail: err instanceof Error ? err.message : String(err),
    };
  }
}

export default async function AdminDashboard() {
  const result = await getKPIs();

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Dashboard</h1>
        <p>
          {result.ok
            ? `Live from Supabase — ${new Date().toLocaleDateString()}`
            : "Admin OS — configure your database to see live data"}
        </p>
      </div>

      {!result.ok && (
        <div className="fabric-card" style={{ borderColor: "#f0b429" }}>
          <h2>
            {result.reason === "no-config"
              ? "Database not connected"
              : "Couldn't load dashboard data"}
          </h2>
          <p style={{ color: "var(--muted)", fontSize: 13, margin: "0 0 12px" }}>
            {result.reason === "no-config" ? (
              <>
                Set <code>SUPABASE_URL</code> and{" "}
                <code>SUPABASE_SERVICE_ROLE_KEY</code> in{" "}
                <code>.env</code> to load live KPIs. The admin shell
                (menu, flyout, tabs) works without a database — this card
                is the only thing that needs one.
              </>
            ) : (
              <>
                The Supabase query failed:{" "}
                <code>{result.detail || "unknown error"}</code>. Fix the
                connection and refresh.
              </>
            )}
          </p>
          <div className="fabric-actions">
            <Link href="/admin/studio" className="fabric-btn fabric-btn-sm">
              Open Design Studio
            </Link>
            <Link href="/admin/products" className="fabric-btn fabric-btn-sm">
              Manage Products
            </Link>
          </div>
        </div>
      )}

      {result.ok && (
        <>
          <div className="fabric-kpi-grid">
            <div className="fabric-kpi">
              <div className="fabric-kpi-label">Orders</div>
              <div className="fabric-kpi-value">
                {result.kpis.orderCount.toLocaleString()}
              </div>
              <div className="fabric-kpi-foot">Total orders</div>
            </div>
            <div className="fabric-kpi">
              <div className="fabric-kpi-label">Revenue</div>
              <div className="fabric-kpi-value">
                $
                {result.kpis.revenue.toLocaleString(undefined, {
                  maximumFractionDigits: 0,
                })}
              </div>
              <div className="fabric-kpi-foot">Gross order volume</div>
            </div>
            <div className="fabric-kpi">
              <div className="fabric-kpi-label">Products</div>
              <div className="fabric-kpi-value">
                {result.kpis.productCount.toLocaleString()}
              </div>
              <div className="fabric-kpi-foot">In catalog</div>
            </div>
            <div className="fabric-kpi">
              <div className="fabric-kpi-label">Customers</div>
              <div className="fabric-kpi-value">
                {result.kpis.customerCount.toLocaleString()}
              </div>
              <div className="fabric-kpi-foot">CRM records</div>
            </div>
          </div>

          <div className="fabric-card">
            <h2>Recent Orders</h2>
            {result.kpis.recentOrders.length === 0 ? (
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
                  {result.kpis.recentOrders.map((o) => (
                    <tr key={o.id}>
                      <td style={{ fontFamily: "monospace", fontSize: 12 }}>
                        #{String(o.id).slice(0, 8)}
                      </td>
                      <td>${Number(o.total || 0).toFixed(2)}</td>
                      <td>
                        <span className="fabric-pill purple">
                          {o.status || "pending"}
                        </span>
                      </td>
                      <td>{new Date(o.created_at).toLocaleDateString()}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
            <div style={{ marginTop: 16 }}>
              <Link href="/admin/orders" className="fabric-btn fabric-btn-sm">
                View all orders →
              </Link>
            </div>
          </div>
        </>
      )}

      <div className="fabric-card">
        <h2>Quick Actions</h2>
        <div style={{ display: "flex", gap: 10, flexWrap: "wrap" }}>
          <Link href="/admin/studio" className="fabric-btn fabric-btn-primary">
            Open Design Studio
          </Link>
          <Link href="/admin/products" className="fabric-btn">
            Manage Products
          </Link>
          <Link href="/admin/studio/collection-builder" className="fabric-btn">
            Build Collection
          </Link>
          <Link href="/admin/orders" className="fabric-btn">
            View Orders
          </Link>
          <Link href="/admin/collections" className="fabric-btn">
            Collections
          </Link>
        </div>
      </div>
    </div>
  );
}

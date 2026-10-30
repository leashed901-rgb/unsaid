import type { Metadata } from "next";
import Link from "next/link";
import { listOrders, ORDER_VIEWS } from "@/lib/orders/erp";

export const metadata: Metadata = { title: "Orders — Admin" };
export const dynamic = "force-dynamic";

const PILL: Record<string, string> = {
  pending: "amber", confirmed: "blue", in_production: "purple", ready_to_ship: "blue",
  shipped: "green", delivered: "green", cancelled: "red", refunded: "red", on_hold: "gray",
};

export default async function AdminOrdersPage({
  searchParams,
}: {
  searchParams: Promise<{ view?: string; q?: string; page?: string }>;
}) {
  const params = await searchParams;
  const view = params.view || "all";
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const { orders, total, perPage } = await listOrders({ view, search: params.q, page });
  const totalPages = Math.ceil(total / perPage);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Orders</h1>
        <p>{total.toLocaleString()} orders · operational view (ERP)</p>
      </div>

      <div className="fabric-toolbar" style={{ flexWrap: "wrap" }}>
        {Object.entries(ORDER_VIEWS).map(([key, v]) => (
          <Link key={key} href={`/admin/orders?view=${key}`}
            className={`fabric-btn fabric-btn-sm ${view === key ? "fabric-btn-primary" : ""}`}>
            {v.label}
          </Link>
        ))}
        <span style={{ flex: 1 }} />
        <Link href="/admin/orders/new" className="fabric-btn fabric-btn-sm fabric-btn-primary">+ Create Order</Link>
        <a href={`/api/admin/erp/orders/export?view=${view}`} className="fabric-btn fabric-btn-sm">Export CSV</a>
        <Link href="/admin/orders/reports" className="fabric-btn fabric-btn-sm">Ops Report</Link>
      </div>

      <form method="get" className="fabric-toolbar">
        <input type="hidden" name="view" value={view} />
        <input className="fabric-input fabric-search" name="q" defaultValue={params.q || ""} placeholder="Search order # or customer email…" />
        <button className="fabric-btn fabric-btn-sm" type="submit">Search</button>
      </form>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr>
              <th>Order</th><th>Customer</th><th>Items / Method</th><th>Total</th>
              <th>Paid</th><th>Balance</th><th>Status</th><th>SLA</th><th>Date</th><th></th>
            </tr>
          </thead>
          <tbody>
            {orders.map((o: any) => (
              <tr key={o.id}>
                <td className="font-mono text-xs">
                  <Link href={`/admin/orders/${o.id}`}>{o.order_number}</Link>
                  {o.is_rush ? <span className="fabric-pill red" style={{ marginLeft: 6 }}>RUSH</span> : null}
                </td>
                <td>{o.customer_email || "—"}</td>
                <td>{(o.fulfillment_method || "ship").replace(/_/g, " ")}</td>
                <td style={{ fontWeight: 600 }}>${Number(o.total || 0).toFixed(2)}</td>
                <td>${Number(o.amount_paid || 0).toFixed(2)}</td>
                <td>${Number(o.balance_due || 0).toFixed(2)}</td>
                <td><span className={`fabric-pill ${PILL[o.status] || "gray"}`}>{o.status}</span></td>
                <td>{o.sla_due_at ? new Date(o.sla_due_at).toLocaleDateString() : "—"}</td>
                <td>{o.order_date ? new Date(o.order_date).toLocaleDateString() : "—"}</td>
                <td><Link href={`/admin/orders/${o.id}`} className="fabric-btn fabric-btn-sm">View</Link></td>
              </tr>
            ))}
          </tbody>
        </table>
        {orders.length === 0 && <div className="fabric-empty">No orders in this view.</div>}
      </div>

      {totalPages > 1 && (
        <div style={{ display: "flex", gap: 8, justifyContent: "center", marginTop: 16 }}>
          {page > 1 && <Link href={`/admin/orders?view=${view}&page=${page - 1}`} className="fabric-btn fabric-btn-sm">← Prev</Link>}
          <span style={{ padding: "7px 12px", fontSize: 13, color: "#7c7e89" }}>Page {page} of {totalPages}</span>
          {page < totalPages && <Link href={`/admin/orders?view=${view}&page=${page + 1}`} className="fabric-btn fabric-btn-sm">Next →</Link>}
        </div>
      )}
    </div>
  );
}

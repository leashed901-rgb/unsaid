import type { Metadata } from "next";
import { tryCreateServerClient } from "@/lib/supabase";
import Link from "next/link";

export const metadata: Metadata = { title: "Orders — Admin" };
export const dynamic = "force-dynamic";

export default async function AdminOrdersPage({
  searchParams,
}: {
  searchParams: Promise<{ status?: string; page?: string }>;
}) {
  const params = await searchParams;
  const status = params.status || "";
  const page = Math.max(1, parseInt(params.page || "1", 10));
  const perPage = 48;

  const db = tryCreateServerClient();
  let orders: any[] = [];
  let count = 0;
  let dbError: string | null = null;
  if (db) {
    try {
      let query = db
        .from("orders")
        .select("id, customer_email, total, status, payment_status, created_at", { count: "exact" })
        .order("created_at", { ascending: false })
        .range((page - 1) * perPage, page * perPage - 1);
      if (status) query = query.eq("status", status);
      const res = await query;
      orders = res.data || [];
      count = res.count || 0;
    } catch (err) {
      dbError = err instanceof Error ? err.message : String(err);
    }
  }
  const totalPages = Math.ceil(count / perPage);

  const FILTERS = ["", "pending", "paid", "fulfilled", "cancelled", "refunded"];

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Orders</h1>
        <p>{db ? `${count.toLocaleString()} orders` : "Admin OS — connect your database to load orders"}</p>
      </div>

      {!db && (
        <div className="fabric-card" style={{ borderColor: "#f0b429" }}>
          <h2>Database not connected</h2>
          <p style={{ color: "var(--muted)", fontSize: 13, margin: "0 0 12px" }}>
            Set <code>SUPABASE_URL</code> and <code>SUPABASE_SERVICE_ROLE_KEY</code> in <code>.env</code> to load orders.
          </p>
          <Link href="/admin" className="fabric-btn fabric-btn-sm">← Dashboard</Link>
        </div>
      )}

      {db && dbError && (
        <div className="fabric-card" style={{ borderColor: "#f0b429" }}>
          <h2>Couldn’t load orders</h2>
          <p style={{ color: "var(--muted)", fontSize: 13 }}><code>{dbError}</code></p>
        </div>
      )}

      {db && !dbError && (
        <>
      <div className="fabric-toolbar">
        {FILTERS.map((f) => (
          <Link
            key={f || "all"}
            href={`/admin/orders${f ? `?status=${f}` : ""}`}
            className={`fabric-btn fabric-btn-sm ${status === f ? "fabric-btn-primary" : ""}`}
          >
            {f || "All"}
          </Link>
        ))}
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr>
              <th>Order</th>
              <th>Customer</th>
              <th>Total</th>
              <th>Payment</th>
              <th>Status</th>
              <th>Date</th>
            </tr>
          </thead>
          <tbody>
            {(orders || []).map((o: any) => (
              <tr key={o.id}>
                <td className="font-mono text-xs">#{String(o.id).slice(0, 8)}</td>
                <td>{o.customer_email || "—"}</td>
                <td style={{ fontWeight: 600 }}>${Number(o.total || 0).toFixed(2)}</td>
                <td>
                  <span className={`fabric-pill ${o.payment_status === "paid" ? "green" : "amber"}`}>
                    {o.payment_status || "unpaid"}
                  </span>
                </td>
                <td>
                  <span className="fabric-pill purple">{o.status || "pending"}</span>
                </td>
                <td>{new Date(o.created_at).toLocaleDateString()}</td>
              </tr>
            ))}
          </tbody>
        </table>
        {(!orders || orders.length === 0) && (
          <div className="fabric-empty">No orders in this view.</div>
        )}
      </div>

      {totalPages > 1 && (
        <div style={{ display: "flex", gap: 8, justifyContent: "center", marginTop: 16 }}>
          {page > 1 && (
            <Link href={`/admin/orders?status=${status}&page=${page - 1}`} className="fabric-btn fabric-btn-sm">
              ← Prev
            </Link>
          )}
          <span style={{ padding: "7px 12px", fontSize: 13, color: "#7c7e89" }}>
            Page {page} of {totalPages}
          </span>
          {page < totalPages && (
            <Link href={`/admin/orders?status=${status}&page=${page + 1}`} className="fabric-btn fabric-btn-sm">
              Next →
            </Link>
          )}
        </div>
      )}
        </>
      )}
    </div>
  );
}

import Link from "next/link";
import { getAdminContext } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { getTenantId } from "@/lib/tenant";
import { listAuthUsers } from "@/lib/admin/data";
import { PageHead, Kpi, StaffDenied, fmtMoney, fmtDate } from "@/components/admin/ui";

export const dynamic = "force-dynamic";

/** Analytics & Reports — Dashboard (tree 4.3 adapted: no appointments or
 *  grooming in a print-on-demand store; the funnel is accounts → carts →
 *  orders). Website visits are not tracked in this database, so the
 *  funnel shown is the measurable one and is labeled as such. */
export default async function AnalyticsDashboardPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;

  const db = createServerClient();
  const tenantId = getTenantId();
  const todayStart = new Date();
  todayStart.setHours(0, 0, 0, 0);
  const since30 = new Date(Date.now() - 30 * 86400000);

  const [ordersRes, customersRes, cartsRes, invRes, ticketsRes, authUsers] = await Promise.all([
    db.from("orders").select("id, total, status, created_at").eq("tenant_id", tenantId).order("created_at", { ascending: false }).limit(500),
    db.from("crm_customers").select("id, created_at").eq("tenant_id", tenantId).limit(2000),
    db.from("carts").select("id, created_at").eq("tenant_id", tenantId).limit(2000),
    db.from("erp_inventory_balances").select("id, on_hand").eq("tenant_id", tenantId).limit(2000),
    db.from("support_tickets").select("id, status").eq("tenant_id", tenantId).limit(500),
    listAuthUsers().catch(() => []),
  ]);

  const orders = ordersRes.data ?? [];
  const revenueToday = orders.filter((o) => new Date(o.created_at as string) >= todayStart).reduce((s, o) => s + Number(o.total ?? 0), 0);
  const ordersToday = orders.filter((o) => new Date(o.created_at as string) >= todayStart).length;
  const newCustomers30 = (customersRes.data ?? []).filter((c) => new Date(c.created_at as string) >= since30).length;
  const accounts30 = authUsers.filter((u) => new Date(u.created_at) >= since30).length;
  const carts30 = (cartsRes.data ?? []).filter((c) => new Date(c.created_at as string) >= since30).length;
  const orders30 = orders.filter((o) => new Date(o.created_at as string) >= since30).length;
  const conversion = carts30 > 0 ? `${Math.round((orders30 / carts30) * 1000) / 10}%` : "—";
  const lowStock = (invRes.data ?? []).filter((i) => Number(i.on_hand ?? 0) <= 5).length;
  const openTickets = (ticketsRes.data ?? []).filter((t) => !["resolved", "closed"].includes(String(t.status ?? "").toLowerCase())).length;

  return (
    <div>
      <PageHead title="Analytics & Reports" sub="The store's numbers from live records — orders, customers, accounts, carts, inventory and support.">
        <Link className="adm-btn" href="/admin/analytics/explorer" data-tip="Open the Reports Explorer — pick a measure and a number of days, and see it day by day, with a spreadsheet download.">Reports Explorer</Link>
      </PageHead>
      <div className="adm-grid adm-grid-4" style={{ marginBottom: 16 }}>
        <Kpi label="Today's Revenue" value={fmtMoney(revenueToday)} foot={`${ordersToday} orders today`} tip="Money from orders placed since midnight, before costs and refunds." />
        <Kpi label="New Customers (30d)" value={newCustomers30} foot={`${(customersRes.data ?? []).length} total in CRM`} tip="People added to your customer list in the last 30 days." />
        <Kpi label="Accounts Created (30d)" value={accounts30} foot={`${authUsers.length} total accounts`} tip="New shopper accounts created on the storefront in the last 30 days." />
        <Kpi label="Ecommerce Conversion (30d)" value={conversion} foot={`${orders30} orders from ${carts30} carts`} tip="Out of every 100 carts started, how many became orders — higher is better." />
      </div>
      <div className="adm-grid adm-grid-4" style={{ marginBottom: 16 }}>
        <Kpi label="Low Inventory" value={lowStock} foot="SKUs at 5 or fewer on hand" tip="Items down to five or fewer in stock — worth a look before they sell out." />
        <Kpi label="Open Support Tickets" value={openTickets} foot="Across every user type" tip="Help requests still waiting for an answer or a resolution." />
        <Kpi label="Orders (loaded)" value={orders.length} foot="Most recent 500 storefront orders" tip="The orders this page counted — up to the most recent 500." />
        <Kpi label="Carts (30d)" value={carts30} foot="Checkout funnel start" tip="Shopping carts started in the last 30 days — the top of your sales funnel." />
      </div>
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start" }}>
        <div className="adm-card">
          <h2>Recent orders</h2>
          {orders.length === 0 ? (
            <div className="adm-empty">No storefront orders yet — the funnel above fills in as orders land.</div>
          ) : (
            <table className="adm-table">
              <thead><tr><th>Date</th><th>Status</th><th style={{ textAlign: "right" }}>Total</th></tr></thead>
              <tbody>
                {orders.slice(0, 8).map((o) => (
                  <tr key={o.id as string}>
                    <td>{fmtDate(o.created_at as string)}</td>
                    <td>{String(o.status ?? "—")}</td>
                    <td style={{ textAlign: "right" }}>{fmtMoney(Number(o.total ?? 0))}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
        <div className="adm-card">
          <h2>How this dashboard counts</h2>
          <dl className="adm-dl">
            <dt>Website visits</dt>
            <dd>Not tracked in this database — no visit numbers are shown rather than invented ones. The funnel above (accounts → carts → orders) is measured from real rows.</dd>
            <dt>Intake completed</dt>
            <dd>Carts started (a completed product intake into checkout).</dd>
            <dt>Booking conversion</dt>
            <dd>Shown as ecommerce conversion — this store takes orders, not bookings.</dd>
            <dt>Reports</dt>
            <dd>Daily revenue / orders / customers / accounts series with CSV export live in the Reports Explorer.</dd>
          </dl>
        </div>
      </div>
    </div>
  );
}

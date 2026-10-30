import type { Metadata } from "next";
import Link from "next/link";
import { listReturns } from "@/lib/orders/erp";
import { ReturnActions } from "@/components/admin/erp-actions";

export const metadata: Metadata = { title: "Returns & Issues — Admin" };
export const dynamic = "force-dynamic";

const VIEWS = [
  { key: "all", label: "All Returns" },
  { key: "action_required", label: "RMA Action Required" },
  { key: "awaiting_package", label: "Awaiting Package" },
  { key: "completed", label: "Completed" },
];

export default async function ReturnsPage({
  searchParams,
}: {
  searchParams: Promise<{ view?: string }>;
}) {
  const { view } = await searchParams;
  const active = view || "all";
  const rows = await listReturns(active);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Returns & Issues</h1>
        <p>{rows.length} return authorizations · receiving a return restocks its lines with a movement record</p>
      </div>

      <div className="fabric-toolbar" style={{ flexWrap: "wrap" }}>
        {VIEWS.map((v) => (
          <Link key={v.key} href={`/admin/returns?view=${v.key}`}
            data-tip={`Show the “${v.label}” returns — return authorizations at this stage.`}
            className={`fabric-btn fabric-btn-sm ${active === v.key ? "fabric-btn-primary" : ""}`}>
            {v.label}
          </Link>
        ))}
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr><th>RMA</th><th>Order</th><th>Customer</th><th>Reason</th><th>Lines</th><th>Refund</th><th>Status</th><th>Requested</th><th>Actions</th></tr>
          </thead>
          <tbody>
            {rows.map((r: any) => (
              <tr key={r.id}>
                <td className="font-mono text-xs">{r.rma_number}</td>
                <td>{r.erp_orders ? <Link href={`/admin/orders/${r.order_id}`} data-tip="Open this order’s full record — items, customer, and history.">{r.erp_orders.order_number}</Link> : "—"}</td>
                <td>{r.erp_orders?.customer_email || "—"}</td>
                <td>{r.reason_code || "—"}</td>
                <td>{(r.lines || []).map((l: any) => `${Number(l.quantity_requested)}× (recv ${Number(l.quantity_received || 0)})`).join(", ") || "—"}</td>
                <td>${(r.lines || []).reduce((s: number, l: any) => s + Number(l.refund_amount || 0), 0).toFixed(2)}</td>
                <td><span className="fabric-pill amber">{r.status}</span></td>
                <td>{r.requested_at ? new Date(r.requested_at).toLocaleDateString() : "—"}</td>
                <td><ReturnActions rmaId={r.id} status={r.status} /></td>
              </tr>
            ))}
          </tbody>
        </table>
        {rows.length === 0 && <div className="fabric-empty">No returns in this view.</div>}
      </div>
    </div>
  );
}

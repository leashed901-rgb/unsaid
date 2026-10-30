import type { Metadata } from "next";
import Link from "next/link";
import { listFulfillment, FULFILLMENT_QUEUES } from "@/lib/orders/erp";
import { FulfillmentAdvance } from "@/components/admin/erp-actions";

export const metadata: Metadata = { title: "Fulfillment — Admin" };
export const dynamic = "force-dynamic";

export default async function FulfillmentPage({
  searchParams,
}: {
  searchParams: Promise<{ queue?: string }>;
}) {
  const { queue } = await searchParams;
  const active = queue || "unfulfilled";
  const rows = await listFulfillment(active);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Fulfillment</h1>
        <p>{rows.length} in queue · advance each fulfillment through release → pick → pack → stage → dispatch</p>
      </div>

      <div className="fabric-toolbar" style={{ flexWrap: "wrap" }}>
        {Object.entries(FULFILLMENT_QUEUES).map(([key, q]) => (
          <Link key={key} href={`/admin/fulfillment?queue=${key}`}
            data-tip={`Show the “${q.label}” queue — packing jobs at this stage of their journey.`}
            className={`fabric-btn fabric-btn-sm ${active === key ? "fabric-btn-primary" : ""}`}>
            {q.label}
          </Link>
        ))}
        <span style={{ flex: 1 }} />
        <Link href="/admin/shipping" className="fabric-btn fabric-btn-sm" data-tip="Open the Label Station — where shipping labels are made and tracking numbers recorded.">Label Station</Link>
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr><th>Fulfillment</th><th>Order</th><th>Customer</th><th>Method</th><th>Status</th><th>Rush</th><th>Created</th><th>Action</th></tr>
          </thead>
          <tbody>
            {rows.map((f: any) => (
              <tr key={f.id}>
                <td className="font-mono text-xs">{f.fulfillment_number}</td>
                <td>{f.erp_orders ? <Link href={`/admin/orders/${f.order_id}`} data-tip="Open this order’s full record — items, customer, and history.">{f.erp_orders.order_number}</Link> : "—"}</td>
                <td>{f.erp_orders?.customer_email || "—"}</td>
                <td>{(f.method || "ship").replace(/_/g, " ")}</td>
                <td><span className="fabric-pill blue">{f.status}</span></td>
                <td>{f.rush ? <span className="fabric-pill red">RUSH</span> : "—"}</td>
                <td>{f.created_at ? new Date(f.created_at).toLocaleDateString() : "—"}</td>
                <td>
                  <span style={{ display: "inline-flex", gap: 6 }}>
                    <FulfillmentAdvance fulfillmentId={f.id} status={f.status} />
                    <Link href={`/admin/orders/${f.order_id}/packing-slip`} className="fabric-btn fabric-btn-sm" data-tip="Open the packing slip for this parcel — the paper that goes inside the box.">Packing slip</Link>
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {rows.length === 0 && <div className="fabric-empty">Queue is empty.</div>}
      </div>
    </div>
  );
}

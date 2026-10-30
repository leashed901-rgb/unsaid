import type { Metadata } from "next";
import Link from "next/link";
import { createServerClient } from "@/lib/supabase";
import { PLATFORM_TENANT_ID } from "@/lib/admin/gate";
import { listShipments } from "@/lib/orders/erp";
import { LabelForm } from "@/components/admin/erp-actions";

export const metadata: Metadata = { title: "Shipping & Labels — Admin" };
export const dynamic = "force-dynamic";

export default async function ShippingPage() {
  const shipments = await listShipments();
  const sb = createServerClient();
  const { data: fulfillments } = await sb.from("erp_fulfillment_orders")
    .select("id, fulfillment_number, order_id, status, erp_orders(order_number)")
    .eq("tenant_id", PLATFORM_TENANT_ID)
    .in("status", ["packed", "staged", "released", "picked"])
    .order("created_at", { ascending: false }).limit(100);
  const labeledIds = new Set(shipments.map((s: any) => s.fulfillment_id));
  const labelOptions = (fulfillments || [])
    .filter((f: any) => !labeledIds.has(f.id))
    .map((f: any) => ({ id: f.id, label: `${f.fulfillment_number} — ${(f.erp_orders as any)?.order_number || ""} (${f.status})` }));

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Shipping & Labels</h1>
        <p>Label station · one label per fulfillment — a second buy would overwrite paid tracking</p>
      </div>

      <div className="fabric-card" style={{ marginBottom: 16 }}>
        <h2 className="fabric-section-title">Print postage label</h2>
        {labelOptions.length > 0
          ? <LabelForm fulfillments={labelOptions} />
          : <div className="fabric-empty">No packed/staged fulfillments waiting for a label.</div>}
      </div>

      <div className="fabric-card" style={{ marginBottom: 16 }}>
        <h2 className="fabric-section-title">Batch packing slips</h2>
        {(fulfillments || []).length === 0 && <div className="fabric-empty">No open fulfillments.</div>}
        {(fulfillments || []).map((f: any) => (
          <div key={f.id} style={{ display: "flex", gap: 10, alignItems: "center", padding: "5px 0", fontSize: 13 }}>
            <span className="font-mono text-xs">{f.fulfillment_number}</span>
            <span>{(f.erp_orders as any)?.order_number || ""}</span>
            <span className="fabric-pill blue">{f.status}</span>
            <span style={{ flex: 1 }} />
            <Link href={`/admin/orders/${f.order_id}/packing-slip`} className="fabric-btn fabric-btn-sm">Print slip</Link>
          </div>
        ))}
      </div>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead><tr><th>Shipment</th><th>Fulfillment</th><th>Status</th><th>Tracking</th><th>Shipped</th><th>Delivered</th></tr></thead>
          <tbody>
            {shipments.map((s: any) => (
              <tr key={s.id}>
                <td className="font-mono text-xs">{s.shipment_number}</td>
                <td className="font-mono text-xs">{s.erp_fulfillment_orders?.fulfillment_number || "—"}</td>
                <td><span className="fabric-pill blue">{s.status}</span></td>
                <td>{s.tracking_number
                  ? (s.tracking_url ? <a href={s.tracking_url} target="_blank" rel="noreferrer">{s.tracking_number}</a> : s.tracking_number)
                  : "—"}</td>
                <td>{s.shipped_at ? new Date(s.shipped_at).toLocaleDateString() : "—"}</td>
                <td>{s.delivered_at ? new Date(s.delivered_at).toLocaleDateString() : "—"}</td>
              </tr>
            ))}
          </tbody>
        </table>
        {shipments.length === 0 && <div className="fabric-empty">No shipments yet.</div>}
      </div>
    </div>
  );
}

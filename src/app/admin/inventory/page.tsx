import type { Metadata } from "next";
import { createServerClient } from "@/lib/supabase";
import { PLATFORM_TENANT_ID } from "@/lib/admin/gate";
import { listInventory, listWarehouses, listWarehouseLocations } from "@/lib/orders/erp";
import { InventoryRowActions, ReceiveStockForm, TransferForm } from "@/components/admin/erp-actions";

export const metadata: Metadata = { title: "Inventory — Admin" };
export const dynamic = "force-dynamic";

export default async function InventoryPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string }>;
}) {
  const { q } = await searchParams;
  const [rows, warehouses, locations] = await Promise.all([
    listInventory(q), listWarehouses(), listWarehouseLocations(),
  ]);
  const sb = createServerClient();
  const [{ data: variants }, { data: movements }] = await Promise.all([
    sb.from("product_variants").select("id, sku, size, color, products(name)")
      .eq("tenant_id", PLATFORM_TENANT_ID).eq("is_active", true).order("sku").limit(200),
    sb.from("erp_inventory_movements").select("*").eq("tenant_id", PLATFORM_TENANT_ID)
      .order("created_at", { ascending: false }).limit(20),
  ]);
  const variantOptions = (variants || []).map((v: any) => ({
    id: v.id, label: `${v.products?.name || "Product"} — ${v.sku}${v.size ? ` / ${v.size}` : ""}${v.color ? ` / ${v.color}` : ""}`,
  }));
  const warehouseOptions = warehouses.map((w: any) => ({ id: w.id, label: `${w.name} (${w.code})` }));
  const recommendations = rows.filter((r: any) => r.rule && Number(r.on_hand) <= Number(r.rule.reorder_point));

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Inventory</h1>
        <p>{rows.length} stock balances · every change writes a movement record</p>
      </div>

      <form method="get" className="fabric-toolbar">
        <input className="fabric-input fabric-search" name="q" defaultValue={q || ""} placeholder="Search SKU, product, or bin…" />
        <button className="fabric-btn fabric-btn-sm" type="submit">Search</button>
      </form>

      <div className="fabric-card" style={{ padding: 0, overflow: "hidden" }}>
        <table className="fabric-table">
          <thead>
            <tr><th>Item</th><th>SKU</th><th>Category</th><th>Warehouse</th><th>Bin</th><th>On hand</th><th>Reserved</th><th>Available</th><th>Reorder level</th><th>Unit cost</th><th>Status</th><th>Actions</th></tr>
          </thead>
          <tbody>
            {rows.map((r: any) => {
              const low = r.rule && Number(r.on_hand) <= Number(r.rule.reorder_point);
              return (
                <tr key={r.id}>
                  <td>{r.variant?.products?.name || "—"}</td>
                  <td className="font-mono text-xs">{r.variant?.sku || String(r.sku_id).slice(0, 8)}</td>
                  <td>{r.variant?.size || ""}{r.variant?.color ? ` / ${r.variant.color}` : ""}</td>
                  <td>{r.warehouse?.name || "—"}</td>
                  <td>{r.bin_location || "—"}</td>
                  <td style={{ fontWeight: 600 }}>{Number(r.on_hand)}</td>
                  <td>{Number(r.reserved || 0)}</td>
                  <td>{r.available}</td>
                  <td>{r.rule ? Number(r.rule.reorder_point) : "—"}</td>
                  <td>{r.unit_cost != null ? `$${Number(r.unit_cost).toFixed(2)}` : "—"}</td>
                  <td><span className={`fabric-pill ${low ? "red" : r.inventory_status === "available" ? "green" : "gray"}`}>{low ? "reorder" : r.inventory_status}</span></td>
                  <td><InventoryRowActions skuId={r.sku_id} warehouseId={r.warehouse_id} skuLabel={r.variant?.sku || ""} /></td>
                </tr>
              );
            })}
          </tbody>
        </table>
        {rows.length === 0 && <div className="fabric-empty">No stock balances yet — receive stock below to create the first one.</div>}
      </div>

      {recommendations.length > 0 && (
        <div className="fabric-card" style={{ marginTop: 16 }}>
          <h2 className="fabric-section-title">Reorder recommendations</h2>
          {recommendations.map((r: any) => (
            <div key={r.id} style={{ fontSize: 13, padding: "4px 0" }}>
              <strong>{r.variant?.sku || String(r.sku_id).slice(0, 8)}</strong> — {Number(r.on_hand)} on hand vs reorder point {Number(r.rule.reorder_point)}.
              Suggested order: {Math.max(0, Number(r.rule.maximum_stock || r.rule.economic_order_quantity || 0) - Number(r.on_hand))} units
              {r.rule.lead_time_days ? ` · lead time ${r.rule.lead_time_days}d` : ""}. Create it from Purchasing.
            </div>
          ))}
        </div>
      )}

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16, marginTop: 16 }}>
        <div className="fabric-card">
          <h2 className="fabric-section-title">Restock / add inventory</h2>
          <ReceiveStockForm variants={variantOptions} warehouses={warehouseOptions} />
        </div>
        <div className="fabric-card">
          <h2 className="fabric-section-title">Transfer between warehouses</h2>
          <TransferForm variants={variantOptions} warehouses={warehouseOptions} />
        </div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16, marginTop: 16 }}>
        <div className="fabric-card">
          <h2 className="fabric-section-title">Bin locations</h2>
          {locations.length === 0 && <div className="fabric-empty">No locations defined.</div>}
          {locations.map((l: any) => (
            <div key={l.id} style={{ fontSize: 13, padding: "3px 0" }}>
              <strong>{l.code}</strong> — {l.name} ({l.location_type}){l.bin ? ` · bin ${l.bin}` : ""}{l.is_pickable ? " · pickable" : ""}
            </div>
          ))}
        </div>
        <div className="fabric-card">
          <h2 className="fabric-section-title">Recent stock movements</h2>
          {(movements || []).length === 0 && <div className="fabric-empty">No movements recorded yet.</div>}
          {(movements || []).map((m: any) => (
            <div key={m.id} style={{ fontSize: 13, padding: "3px 0" }}>
              {m.movement_type} · {Number(m.quantity) > 0 ? "+" : ""}{Number(m.quantity)} · {m.reason || m.source_type || ""}
              {" "}<span style={{ color: "#7c7e89" }}>{new Date(m.created_at).toLocaleString()}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

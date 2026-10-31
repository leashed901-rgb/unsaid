import type { Metadata } from "next";
import Link from "next/link";
import { createServerClient } from "@/lib/supabase";
import { PLATFORM_TENANT_ID } from "@/lib/admin/gate";
import { listInventory, listWarehouses, listWarehouseLocations, listSupplierCatalog } from "@/lib/orders/erp";
import { InventoryRowActions, ReceiveStockForm, TransferForm } from "@/components/admin/erp-actions";

export const metadata: Metadata = { title: "Inventory — Stock — Admin" };
export const dynamic = "force-dynamic";

// W6 restore — the native ERP inventory page, recovered byte-identical
// from the pre-import page (commit 9b34aa5, deleted by the Lane-1 import
// a2ec3f2) and extended additively here:
//
// WHY THIS PATH: the pre-import URL /admin/inventory is now served by
// the imported (portals) tabbed Products & Inventory page, and Next
// refuses two pages resolving to one path (proven with a minimal Next
// build: "You cannot have two parallel pages that resolve to the same
// path"). Restoring the native page at src/app/admin/inventory/page.tsx
// while that page exists would break the production build, and deleting
// the (portals) page would break the no-delete rule — so the native
// surface lives here, at /admin/inventory/stock, inside the same
// OrdersShell frame (src/app/admin/inventory/layout.tsx wraps this
// branch), linked from /admin/inventory. Putting the native page back
// at exactly /admin/inventory needs a coordinator decision to relocate
// the (portals) tabbed page (a move, not a delete); until then this is
// the live native surface and /admin/inventory itself is NOT a 404 —
// it serves the (portals) page.
//
// WHAT IT MAPS (W6 items 3–5):
//   • Stock balances: erp_inventory_balances via listInventory (the
//     recovered page's own table, unchanged) + its receive/transfer
//     forms, bin locations, and recent movements.
//   • Full catalog: EVERY supplier_catalog_products row (20,084 live),
//     paged 48 at a time with search — not the 200-row variant subset
//     the old page's receive form offered. Stock joins where the
//     tables carry it: supplier variants carry NO stock column, so the
//     "Warehouse stock" column sums erp_inventory_balances for
//     storefront variants reached through products.source_product_id
//     (best effort — a row with no linked storefront product honestly
//     shows "—" instead of a guessed zero).
//   • Design quick action on EVERY row: catalog rows deep-link into
//     the Design Studio with the product pre-picked
//     (/admin/studio?catalogProduct=<supplier_catalog_products id> —
//     the same handoff /admin/catalog rows use); balance rows link
//     through their storefront product's source_product_id when one
//     resolves, otherwise to /admin/studio's own product picker.

export default async function InventoryStockPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; cq?: string; cpage?: string }>;
}) {
  const { q, cq, cpage } = await searchParams;
  const catalogPage = Math.max(1, Number(cpage || 1) || 1);
  const [rows, warehouses, locations, catalog] = await Promise.all([
    listInventory(q), listWarehouses(), listWarehouseLocations(),
    listSupplierCatalog({ search: cq || undefined, page: catalogPage }),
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

  // ── Stock joins for the catalog section (best effort, never fatal) ──
  // catalog product id -> storefront product -> variants -> balances.
  const stockByCatalog = new Map<string, string>();
  const designByCatalog = new Map<string, string>();
  try {
    const catalogIds = (catalog.products || []).map((p: any) => String(p.id));
    if (catalogIds.length) {
      const { data: linked } = await sb.from("products").select("id, source_product_id").in("source_product_id", catalogIds);
      const bySource = new Map<string, string>();
      for (const p of linked || []) {
        if (p.source_product_id != null) bySource.set(String(p.source_product_id), String(p.id));
      }
      if (bySource.size) {
        const storefrontIds = [...bySource.values()];
        const { data: vars } = await sb.from("product_variants").select("id, product_id, stock_quantity").in("product_id", storefrontIds);
        const variantIds = (vars || []).map((v: any) => String(v.id));
        const qtyByProduct = new Map<string, number>();
        for (const v of vars || []) {
          if (v.stock_quantity != null) qtyByProduct.set(String(v.product_id), (qtyByProduct.get(String(v.product_id)) || 0) + Number(v.stock_quantity));
        }
        const balByVariant = new Map<string, number>();
        if (variantIds.length) {
          const { data: bals } = await sb.from("erp_inventory_balances").select("sku_id, on_hand, reserved").in("sku_id", variantIds);
          for (const b of bals || []) {
            balByVariant.set(String(b.sku_id), Number(b.on_hand || 0) - Number(b.reserved || 0));
          }
        }
        const varProduct = new Map<string, string>();
        for (const v of vars || []) varProduct.set(String(v.id), String(v.product_id));
        const balByProduct = new Map<string, number>();
        for (const [vid, avail] of balByVariant) {
          const pid = varProduct.get(vid);
          if (pid) balByProduct.set(pid, (balByProduct.get(pid) || 0) + avail);
        }
        for (const [sourceId, pid] of bySource) {
          if (balByProduct.has(pid)) stockByCatalog.set(sourceId, `${balByProduct.get(pid)} on hand`);
          else if (qtyByProduct.has(pid)) stockByCatalog.set(sourceId, `${qtyByProduct.get(pid)} in variant stock`);
          designByCatalog.set(sourceId, pid);
        }
      }
    }
  } catch { /* no linked storefront stock — columns render "—" honestly */ }

  // ── Design handoff for balance rows (best effort) ──
  // Balance variants belong to storefront products; when that product
  // links back to a supplier catalog product, deep-link it pre-picked.
  const designByVariantProduct = new Map<string, string>();
  try {
    const productIds = [...new Set(rows.map((r: any) => r.variant?.product_id).filter(Boolean))].map(String);
    if (productIds.length) {
      const { data: prods } = await sb.from("products").select("id, source_product_id").in("id", productIds);
      for (const p of prods || []) {
        if (p.source_product_id != null) designByVariantProduct.set(String(p.id), String(p.source_product_id));
      }
    }
  } catch { /* balance rows fall back to the studio picker link */ }

  const catalogTotalPages = Math.max(1, Math.ceil((catalog.total || 0) / (catalog.perPage || 48)));
  const catalogHref = (over: { cq?: string; cpage?: number }) => {
    const merged: Record<string, string> = {};
    if (q) merged.q = q;
    const nextCq = over.cq !== undefined ? over.cq : cq;
    if (nextCq) merged.cq = nextCq;
    if (over.cpage !== undefined && over.cpage > 1) merged.cpage = String(over.cpage);
    const qs = new URLSearchParams(merged).toString();
    return qs ? `/admin/inventory/stock?${qs}` : "/admin/inventory/stock";
  };

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Inventory — Stock</h1>
        <p>{rows.length} stock balances · {catalog.total} catalog products · every change writes a movement record</p>
        <p style={{ fontSize: 13 }}>
          <Link href="/admin/inventory">← Back to Products &amp; Inventory</Link>
          {" · "}The native ERP stock surface. The tabbed catalog view lives at /admin/inventory; this page is the warehouse balances + full-catalog view.
        </p>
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
              const catalogId = r.variant?.product_id ? designByVariantProduct.get(String(r.variant.product_id)) : undefined;
              const designHref = catalogId
                ? `/admin/studio?catalogProduct=${encodeURIComponent(catalogId)}&name=${encodeURIComponent(r.variant?.products?.name || r.variant?.sku || "")}`
                : "/admin/studio";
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
                  <td style={{ whiteSpace: "nowrap" }}>
                    <InventoryRowActions skuId={r.sku_id} warehouseId={r.warehouse_id} skuLabel={r.variant?.sku || ""} />
                    {" "}
                    <a className="fabric-btn fabric-btn-sm" href={designHref} data-tip="Open this product in the Design Studio, pre-picked when its catalog product resolves.">Design</a>
                  </td>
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

      {/* ── Full catalog inventory: every supplier_catalog_products row ── */}
      <div className="fabric-card" style={{ marginTop: 16, padding: 0, overflow: "hidden" }}>
        <div style={{ padding: "16px 16px 0" }}>
          <h2 className="fabric-section-title">Full catalog inventory — all {catalog.total} supplier products</h2>
          <p style={{ fontSize: 13, color: "#7c7e89" }}>
            Supplier variants carry no stock column of their own: “Warehouse stock” sums erp_inventory_balances
            (and falls back to variant stock_quantity) only where a storefront product links back to the catalog
            product — otherwise it honestly shows “—”, never a guessed zero.
          </p>
          <form method="get" className="fabric-toolbar" style={{ padding: 0 }}>
            {q ? <input type="hidden" name="q" value={q} /> : null}
            <input className="fabric-input fabric-search" name="cq" defaultValue={cq || ""} placeholder="Search the full catalog…" />
            <button className="fabric-btn fabric-btn-sm" type="submit">Search catalog</button>
          </form>
        </div>
        <table className="fabric-table">
          <thead>
            <tr><th>Product</th><th>Brand</th><th>Variants</th><th>Warehouse stock</th><th>Actions</th></tr>
          </thead>
          <tbody>
            {(catalog.products || []).map((p: any) => (
              <tr key={p.id}>
                <td>{p.name || "—"}</td>
                <td>{p.brand_name || "—"}</td>
                <td>{p.variant_count ?? "—"}</td>
                <td>{stockByCatalog.get(String(p.id)) || "—"}</td>
                <td style={{ whiteSpace: "nowrap" }}>
                  <a className="fabric-btn fabric-btn-sm fabric-btn-primary" href={`/admin/studio?catalogProduct=${encodeURIComponent(String(p.id))}&name=${encodeURIComponent(p.name || "")}`} data-tip="Open this product in the Design Studio with it already picked, ready to design on.">Design</a>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {(catalog.products || []).length === 0 && <div className="fabric-empty">No catalog products match this search.</div>}
        <div style={{ display: "flex", gap: 12, alignItems: "center", padding: 16, fontSize: 13 }}>
          <span>Page {catalogPage} of {catalogTotalPages}</span>
          {catalogPage > 1 && <Link className="fabric-btn fabric-btn-sm" href={catalogHref({ cpage: catalogPage - 1 })}>← Previous</Link>}
          {catalogPage < catalogTotalPages && <Link className="fabric-btn fabric-btn-sm" href={catalogHref({ cpage: catalogPage + 1 })}>Next →</Link>}
        </div>
      </div>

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

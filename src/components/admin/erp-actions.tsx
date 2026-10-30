"use client";

// Client-side action controls for the ERP Orders module. Every control posts
// to a gated /api/admin/erp/* route and reloads on success so the server
// component re-reads the truth from the database. Errors render inline —
// nothing fails silently.

import { useState } from "react";
import { useRouter } from "next/navigation";

async function post(url: string, body: unknown): Promise<any> {
  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(json.error || `Request failed (${res.status})`);
  return json;
}

function useAction() {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [ok, setOk] = useState<string | null>(null);
  const run = async (fn: () => Promise<any>, okMsg = "Saved.") => {
    setBusy(true); setError(null); setOk(null);
    try {
      await fn();
      setOk(okMsg);
      router.refresh();
    } catch (e: any) {
      setError(e.message || String(e));
    } finally {
      setBusy(false);
    }
  };
  return { busy, error, ok, run };
}

function Feedback({ error, ok }: { error: string | null; ok: string | null }) {
  return (
    <>
      {error && <div className="fabric-form-error">{error}</div>}
      {ok && <div className="fabric-form-ok">{ok}</div>}
    </>
  );
}

// ── Order detail controls ────────────────────────────────────────────────────

export function OrderTransition({ orderId, current, allowed }: { orderId: string; current: string; allowed: string[] }) {
  const { busy, error, ok, run } = useAction();
  const [to, setTo] = useState(allowed[0] || "");
  if (!allowed.length) return null;
  return (
    <div>
      <label className="fabric-label">Move order from {current}</label>
      <div style={{ display: "flex", gap: 8 }}>
        <select className="fabric-select" value={to} onChange={(e) => setTo(e.target.value)}>
          {allowed.map((s) => <option key={s} value={s}>{s.replace(/_/g, " ")}</option>)}
        </select>
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !to}
          onClick={() => run(() => post(`/api/admin/erp/orders/${orderId}`, { action: "transition", to }), `Order moved to ${to}.`)}>
          Apply
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function OrderNoteForm({ orderId }: { orderId: string }) {
  const { busy, error, ok, run } = useAction();
  const [body, setBody] = useState("");
  return (
    <div>
      <label className="fabric-label">Add note</label>
      <textarea className="fabric-textarea" value={body} onChange={(e) => setBody(e.target.value)} placeholder="Internal note…" />
      <div style={{ marginTop: 8 }}>
        <button className="fabric-btn" disabled={busy || !body.trim()}
          onClick={() => run(async () => { await post(`/api/admin/erp/orders/${orderId}`, { action: "note", body }); setBody(""); }, "Note added.")}>
          Add note
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function SupplierPush({ orderId, fulfillments }: { orderId: string; fulfillments: { id: string; status: string; supplier_order_external_id: string | null }[] }) {
  const { busy, error, ok, run } = useAction();
  const [detail, setDetail] = useState<string | null>(null);
  return (
    <div>
      <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
        <button className="fabric-btn fabric-btn-primary" disabled={busy}
          onClick={() => run(async () => {
            const r = await post(`/api/admin/erp/orders/${orderId}/push`, { action: "push" });
            setDetail(JSON.stringify(r, null, 2));
          }, "Push completed — see detail below.")}>
          Push to suppliers
        </button>
        <button className="fabric-btn" disabled={busy}
          onClick={() => run(async () => {
            const r = await post(`/api/admin/erp/orders/${orderId}/push`, { action: "sync" });
            setDetail(JSON.stringify(r, null, 2));
          }, "Tracking synced.")}>
          Sync tracking
        </button>
        {fulfillments.filter((f) => f.status === "submitted" && f.supplier_order_external_id).map((f) => (
          <button key={f.id} className="fabric-btn" disabled={busy}
            onClick={() => run(() => post(`/api/admin/erp/orders/${orderId}/push`, { action: "confirm", fulfillmentOrderId: f.id }), "Sent to production.")}>
            Confirm #{f.supplier_order_external_id} to production
          </button>
        ))}
      </div>
      <Feedback error={error} ok={ok} />
      {detail && <pre style={{ whiteSpace: "pre-wrap", fontSize: 12, background: "#f7f7fa", padding: 10, borderRadius: 10, marginTop: 10 }}>{detail}</pre>}
    </div>
  );
}

// ── Fulfillment ──────────────────────────────────────────────────────────────

const FLOW = ["pending", "released", "picked", "packed", "staged", "dispatched", "completed"];
export function FulfillmentAdvance({ fulfillmentId, status }: { fulfillmentId: string; status: string }) {
  const { busy, error, ok, run } = useAction();
  const idx = FLOW.indexOf(status);
  const next = idx >= 0 && idx < FLOW.length - 1 ? FLOW[idx + 1] : null;
  return (
    <span>
      {next ? (
        <button className="fabric-btn fabric-btn-sm" disabled={busy}
          onClick={() => run(() => post(`/api/admin/erp/fulfillment`, { fulfillmentId, to: next }), `Moved to ${next}.`)}>
          → {next}
        </button>
      ) : <span style={{ color: "#7c7e89", fontSize: 12 }}>{status}</span>}
      <Feedback error={error} ok={ok} />
    </span>
  );
}

// ── Returns ──────────────────────────────────────────────────────────────────

export function ReturnActions({ rmaId, status }: { rmaId: string; status: string }) {
  const { busy, error, ok, run } = useAction();
  const actions: { key: "approve" | "receive" | "complete"; label: string }[] = [];
  if (["requested", "action_required"].includes(status)) actions.push({ key: "approve", label: "Approve" });
  if (["approved", "awaiting_package"].includes(status)) actions.push({ key: "receive", label: "Mark received" });
  if (status === "received") actions.push({ key: "complete", label: "Complete" });
  return (
    <span style={{ display: "inline-flex", gap: 6 }}>
      {actions.map((a) => (
        <button key={a.key} className="fabric-btn fabric-btn-sm" disabled={busy}
          onClick={() => run(() => post(`/api/admin/erp/returns`, { rmaId, action: a.key }), `${a.label} done.`)}>
          {a.label}
        </button>
      ))}
      <Feedback error={error} ok={ok} />
    </span>
  );
}

// ── Inventory ────────────────────────────────────────────────────────────────

export function InventoryRowActions({ skuId, warehouseId, skuLabel }: { skuId: string; warehouseId: string; skuLabel: string }) {
  const { busy, error, ok, run } = useAction();
  const [qty, setQty] = useState("");
  const [mode, setMode] = useState<"adjust" | "count" | "damage">("adjust");
  return (
    <div style={{ minWidth: 220 }}>
      <div style={{ display: "flex", gap: 6 }}>
        <select className="fabric-select" value={mode} onChange={(e) => setMode(e.target.value as any)} style={{ maxWidth: 105 }}>
          <option value="adjust">Adjust ±</option>
          <option value="count">Count =</option>
          <option value="damage">Damaged</option>
        </select>
        <input className="fabric-input" type="number" value={qty} onChange={(e) => setQty(e.target.value)} placeholder="Qty" style={{ maxWidth: 80 }} />
        <button className="fabric-btn fabric-btn-sm" disabled={busy || qty === ""}
          onClick={() => run(() => post(`/api/admin/erp/inventory`, {
            action: mode === "damage" ? "damage" : mode, skuId, warehouseId, quantity: Number(qty),
            reason: `${mode} via inventory list (${skuLabel})`,
          }), "Stock updated.")}>
          Apply
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function ReceiveStockForm({ variants, warehouses }: {
  variants: { id: string; label: string }[]; warehouses: { id: string; label: string }[];
}) {
  const { busy, error, ok, run } = useAction();
  const [skuId, setSkuId] = useState(variants[0]?.id || "");
  const [warehouseId, setWarehouseId] = useState(warehouses[0]?.id || "");
  const [quantity, setQuantity] = useState("");
  const [unitCost, setUnitCost] = useState("");
  const [bin, setBin] = useState("");
  return (
    <div>
      <div className="fabric-form-grid">
        <div>
          <label className="fabric-label">Variant (SKU)</label>
          <select className="fabric-select" value={skuId} onChange={(e) => setSkuId(e.target.value)}>
            {variants.map((v) => <option key={v.id} value={v.id}>{v.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Warehouse</label>
          <select className="fabric-select" value={warehouseId} onChange={(e) => setWarehouseId(e.target.value)}>
            {warehouses.map((w) => <option key={w.id} value={w.id}>{w.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Quantity</label>
          <input className="fabric-input" type="number" value={quantity} onChange={(e) => setQuantity(e.target.value)} />
        </div>
        <div>
          <label className="fabric-label">Unit cost ($)</label>
          <input className="fabric-input" type="number" step="0.01" value={unitCost} onChange={(e) => setUnitCost(e.target.value)} />
        </div>
        <div>
          <label className="fabric-label">Bin location</label>
          <input className="fabric-input" value={bin} onChange={(e) => setBin(e.target.value)} placeholder="A1-B03" />
        </div>
      </div>
      <div style={{ marginTop: 10 }}>
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !skuId || !warehouseId || !quantity}
          onClick={() => run(() => post(`/api/admin/erp/inventory`, {
            action: "receive", skuId, warehouseId, quantity: Number(quantity),
            unitCost: unitCost ? Number(unitCost) : undefined, binLocation: bin || undefined,
            reason: "Restock / add inventory",
          }), "Stock received.")}>
          Receive stock
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function TransferForm({ variants, warehouses }: {
  variants: { id: string; label: string }[]; warehouses: { id: string; label: string }[];
}) {
  const { busy, error, ok, run } = useAction();
  const [skuId, setSkuId] = useState(variants[0]?.id || "");
  const [from, setFrom] = useState(warehouses[0]?.id || "");
  const [to, setTo] = useState(warehouses[1]?.id || warehouses[0]?.id || "");
  const [quantity, setQuantity] = useState("");
  return (
    <div>
      <div className="fabric-form-grid">
        <div>
          <label className="fabric-label">Variant (SKU)</label>
          <select className="fabric-select" value={skuId} onChange={(e) => setSkuId(e.target.value)}>
            {variants.map((v) => <option key={v.id} value={v.id}>{v.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">From warehouse</label>
          <select className="fabric-select" value={from} onChange={(e) => setFrom(e.target.value)}>
            {warehouses.map((w) => <option key={w.id} value={w.id}>{w.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">To warehouse</label>
          <select className="fabric-select" value={to} onChange={(e) => setTo(e.target.value)}>
            {warehouses.map((w) => <option key={w.id} value={w.id}>{w.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Quantity</label>
          <input className="fabric-input" type="number" value={quantity} onChange={(e) => setQuantity(e.target.value)} />
        </div>
      </div>
      <div style={{ marginTop: 10 }}>
        <button className="fabric-btn" disabled={busy || !quantity || from === to}
          onClick={() => run(() => post(`/api/admin/erp/inventory`, {
            action: "transfer", skuId, warehouseId: from, toWarehouseId: to, quantity: Number(quantity),
            reason: "Warehouse transfer",
          }), "Transfer complete.")}>
          Transfer stock
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

// ── Catalog ──────────────────────────────────────────────────────────────────

export function CatalogStatusToggle({ productId, status }: { productId: string; status: string }) {
  const { busy, error, ok, run } = useAction();
  const next = status === "published" ? "draft" : "published";
  return (
    <span>
      <button className="fabric-btn fabric-btn-sm" disabled={busy}
        onClick={() => run(() => post(`/api/admin/erp/catalog`, { productId, status: next }), `Product ${next === "published" ? "published" : "hidden (draft)"}.`)}>
        {status === "published" ? "Hide" : "Publish"}
      </button>
      <Feedback error={error} ok={ok} />
    </span>
  );
}

export function CreateCategoryForm({ parents }: { parents: { id: string; label: string }[] }) {
  const { busy, error, ok, run } = useAction();
  const [name, setName] = useState("");
  const [parentId, setParentId] = useState("");
  return (
    <div>
      <div style={{ display: "flex", gap: 8 }}>
        <input className="fabric-input" value={name} onChange={(e) => setName(e.target.value)} placeholder="New category name" />
        <select className="fabric-select" value={parentId} onChange={(e) => setParentId(e.target.value)}>
          <option value="">Top level</option>
          {parents.map((p) => <option key={p.id} value={p.id}>{p.label}</option>)}
        </select>
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !name.trim()}
          onClick={() => run(async () => {
            const res = await fetch(`/api/admin/categories`, {
              method: "POST", headers: { "Content-Type": "application/json" },
              body: JSON.stringify({ name, ...(parentId ? { parentId } : {}) }),
            });
            const j = await res.json().catch(() => ({}));
            if (!res.ok) throw new Error(j.error || "Category create failed");
            setName("");
          }, "Category created.")}>
          Create
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

// ── Shipping ─────────────────────────────────────────────────────────────────

export function LabelForm({ fulfillments }: { fulfillments: { id: string; label: string }[] }) {
  const { busy, error, ok, run } = useAction();
  const [fulfillmentId, setFulfillmentId] = useState(fulfillments[0]?.id || "");
  const [carrier, setCarrier] = useState("USPS");
  const [tracking, setTracking] = useState("");
  return (
    <div>
      <div className="fabric-form-grid">
        <div>
          <label className="fabric-label">Fulfillment</label>
          <select className="fabric-select" value={fulfillmentId} onChange={(e) => setFulfillmentId(e.target.value)}>
            {fulfillments.map((f) => <option key={f.id} value={f.id}>{f.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Carrier</label>
          <select className="fabric-select" value={carrier} onChange={(e) => setCarrier(e.target.value)}>
            <option>USPS</option><option>UPS</option><option>FedEx</option><option>DHL</option>
          </select>
        </div>
        <div>
          <label className="fabric-label">Tracking number</label>
          <input className="fabric-input" value={tracking} onChange={(e) => setTracking(e.target.value)} />
        </div>
      </div>
      <div style={{ marginTop: 10 }}>
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !fulfillmentId || !tracking}
          onClick={() => run(() => post(`/api/admin/erp/shipping`, { fulfillmentId, carrier, trackingNumber: tracking }), "Label recorded.")}>
          Print postage label (record)
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

// ── Purchasing ───────────────────────────────────────────────────────────────

export function VendorForm() {
  const { busy, error, ok, run } = useAction();
  const [legalName, setLegalName] = useState("");
  const [email, setEmail] = useState("");
  return (
    <div>
      <div style={{ display: "flex", gap: 8 }}>
        <input className="fabric-input" value={legalName} onChange={(e) => setLegalName(e.target.value)} placeholder="Vendor legal name" />
        <input className="fabric-input" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="Email" />
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !legalName.trim()}
          onClick={() => run(() => post(`/api/admin/erp/purchasing`, { action: "create_vendor", legalName, email: email || undefined }), "Vendor created.")}>
          Add vendor
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function PurchaseOrderForm({ vendors, variants }: {
  vendors: { id: string; label: string }[]; variants: { id: string; label: string }[];
}) {
  const { busy, error, ok, run } = useAction();
  const [vendorId, setVendorId] = useState(vendors[0]?.id || "");
  const [description, setDescription] = useState("");
  const [skuId, setSkuId] = useState("");
  const [quantity, setQuantity] = useState("");
  const [unitCost, setUnitCost] = useState("");
  return (
    <div>
      <div className="fabric-form-grid">
        <div>
          <label className="fabric-label">Vendor</label>
          <select className="fabric-select" value={vendorId} onChange={(e) => setVendorId(e.target.value)}>
            {vendors.map((v) => <option key={v.id} value={v.id}>{v.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Description</label>
          <input className="fabric-input" value={description} onChange={(e) => setDescription(e.target.value)} placeholder="e.g. Blank tees restock" />
        </div>
        <div>
          <label className="fabric-label">Linked SKU (for receiving)</label>
          <select className="fabric-select" value={skuId} onChange={(e) => setSkuId(e.target.value)}>
            <option value="">— none —</option>
            {variants.map((v) => <option key={v.id} value={v.id}>{v.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Quantity</label>
          <input className="fabric-input" type="number" value={quantity} onChange={(e) => setQuantity(e.target.value)} />
        </div>
        <div>
          <label className="fabric-label">Unit cost ($)</label>
          <input className="fabric-input" type="number" step="0.01" value={unitCost} onChange={(e) => setUnitCost(e.target.value)} />
        </div>
      </div>
      <div style={{ marginTop: 10 }}>
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !vendorId || !description || !quantity || !unitCost}
          onClick={() => run(() => post(`/api/admin/erp/purchasing`, {
            action: "create_po", vendorId,
            lines: [{ description, quantity: Number(quantity), unitCost: Number(unitCost), skuId: skuId || undefined }],
          }), "Purchase order created.")}>
          Create purchase order
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function ReceivePoButton({ billId, warehouses }: { billId: string; warehouses: { id: string; label: string }[] }) {
  const { busy, error, ok, run } = useAction();
  const [warehouseId, setWarehouseId] = useState(warehouses[0]?.id || "");
  return (
    <span style={{ display: "inline-flex", gap: 6 }}>
      <select className="fabric-select" value={warehouseId} onChange={(e) => setWarehouseId(e.target.value)} style={{ maxWidth: 160 }}>
        {warehouses.map((w) => <option key={w.id} value={w.id}>{w.label}</option>)}
      </select>
      <button className="fabric-btn fabric-btn-sm" disabled={busy || !warehouseId}
        onClick={() => run(() => post(`/api/admin/erp/purchasing`, { action: "receive_po", billId, warehouseId }), "Received into stock.")}>
        Receive
      </button>
      <Feedback error={error} ok={ok} />
    </span>
  );
}

// ── Create order ─────────────────────────────────────────────────────────────

export function CreateOrderForm({ variants }: { variants: { id: string; label: string; price: number }[] }) {
  const router = useRouter();
  const { busy, error, ok, run } = useAction();
  const [email, setEmail] = useState("");
  const [method, setMethod] = useState("ship");
  const [skuId, setSkuId] = useState(variants[0]?.id || "");
  const [quantity, setQuantity] = useState("1");
  return (
    <div>
      <div className="fabric-form-grid">
        <div>
          <label className="fabric-label">Customer email</label>
          <input className="fabric-input" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="customer@example.com" />
        </div>
        <div>
          <label className="fabric-label">Fulfillment method</label>
          <select className="fabric-select" value={method} onChange={(e) => setMethod(e.target.value)}>
            <option value="ship">Ship</option>
            <option value="local_pickup">Local pickup</option>
          </select>
        </div>
        <div>
          <label className="fabric-label">Variant (SKU)</label>
          <select className="fabric-select" value={skuId} onChange={(e) => setSkuId(e.target.value)}>
            {variants.map((v) => <option key={v.id} value={v.id}>{v.label}</option>)}
          </select>
        </div>
        <div>
          <label className="fabric-label">Quantity</label>
          <input className="fabric-input" type="number" min="1" value={quantity} onChange={(e) => setQuantity(e.target.value)} />
        </div>
      </div>
      <div style={{ marginTop: 12 }}>
        <button className="fabric-btn fabric-btn-primary" disabled={busy || !email || !skuId}
          onClick={() => run(async () => {
            const variant = variants.find((v) => v.id === skuId);
            const r = await post(`/api/admin/erp/orders`, {
              customerEmail: email, fulfillmentMethod: method,
              lines: [{ skuId, description: variant?.label || "Manual line", quantity: Number(quantity), unitPrice: variant?.price || 0 }],
            });
            router.push(`/admin/orders/${r.order.id}`);
          }, "Order created.")}>
          Create order
        </button>
      </div>
      <Feedback error={error} ok={ok} />
    </div>
  );
}

export function PrintButton() {
  return (
    <button className="fabric-btn fabric-btn-primary fabric-no-print" onClick={() => window.print()}>
      Print packing slip
    </button>
  );
}

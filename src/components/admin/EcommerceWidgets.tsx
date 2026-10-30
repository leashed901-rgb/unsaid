"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

/** Create a storefront collection. */
export function CollectionCreateForm() {
  const router = useRouter();
  const [values, setValues] = useState({ name: "", type: "evergreen", framing_copy: "" });
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError("");
    try {
      const res = await fetch("/api/admin/ecommerce/collections", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(values),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) throw new Error(data.error || "Create failed");
      setValues({ name: "", type: "evergreen", framing_copy: "" });
      router.refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Create failed");
    } finally {
      setBusy(false);
    }
  }
  return (
    <form onSubmit={submit}>
      {error && <div className="adm-alert adm-alert-error">{error}</div>}
      <div className="adm-field"><label className="adm-label">Name</label><input className="adm-input" required value={values.name} onChange={(e) => setValues((v) => ({ ...v, name: e.target.value }))} placeholder="All UnSaid Holidays" /></div>
      <div className="adm-field"><label className="adm-label">Type</label>
        <select className="adm-select" value={values.type} onChange={(e) => setValues((v) => ({ ...v, type: e.target.value }))}>
          {["evergreen", "seasonal", "occasion", "relationship", "curated"].map((t) => <option key={t} value={t}>{t}</option>)}
        </select>
      </div>
      <div className="adm-field"><label className="adm-label">Framing copy</label><textarea className="adm-textarea" rows={3} value={values.framing_copy} onChange={(e) => setValues((v) => ({ ...v, framing_copy: e.target.value }))} placeholder="The line shoppers read at the top of the collection…" /></div>
      <button className="adm-btn" type="submit" disabled={busy}>{busy ? "Creating…" : "Create collection"}</button>
    </form>
  );
}

export function CollectionActiveToggle({ id, isActive }: { id: string; isActive: boolean }) {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  async function toggle() {
    setBusy(true);
    await fetch("/api/admin/ecommerce/collections", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id, is_active: !isActive }),
    }).catch(() => null);
    setBusy(false);
    router.refresh();
  }
  return (
    <button type="button" className="adm-btn adm-btn-ghost adm-btn-sm" disabled={busy} onClick={toggle}>
      {isActive ? "Deactivate" : "Activate"}
    </button>
  );
}

/** Publish / unpublish a product via the existing gated product routes. */
export function PublishToggle({ id, status }: { id: string; status: string }) {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const published = status === "published";
  async function toggle() {
    setBusy(true);
    await fetch(`/api/admin/products/${id}/${published ? "unpublish" : "publish"}`, { method: "POST" }).catch(() => null);
    setBusy(false);
    router.refresh();
  }
  return (
    <button type="button" className={`adm-btn adm-btn-sm ${published ? "adm-btn-ghost" : ""}`} disabled={busy} onClick={toggle}>
      {published ? "Unpublish" : "Publish"}
    </button>
  );
}

/** Edit a shipping profile's rates inline. */
export function ShippingProfileEditor({
  id, first, additional, minDays, maxDays, isDefault,
}: {
  id: string; first: number; additional: number; minDays: number | null; maxDays: number | null; isDefault: boolean;
}) {
  const router = useRouter();
  const [v, setV] = useState({ first: String(first), additional: String(additional), min: String(minDays ?? ""), max: String(maxDays ?? "") });
  const [busy, setBusy] = useState(false);
  async function save(makeDefault = false) {
    setBusy(true);
    await fetch("/api/admin/ecommerce/shipping", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        id,
        first_item_cost: v.first, additional_item_cost: v.additional,
        min_days: v.min, max_days: v.max,
        ...(makeDefault ? { is_default: true } : {}),
      }),
    }).catch(() => null);
    setBusy(false);
    router.refresh();
  }
  const num = (k: keyof typeof v) => (e: React.ChangeEvent<HTMLInputElement>) => setV((s) => ({ ...s, [k]: e.target.value }));
  return (
    <span style={{ display: "inline-flex", gap: 6, alignItems: "center", flexWrap: "wrap" }}>
      <input className="adm-input" style={{ width: 76 }} value={v.first} onChange={num("first")} aria-label="First item cost" />
      <input className="adm-input" style={{ width: 76 }} value={v.additional} onChange={num("additional")} aria-label="Additional item cost" />
      <input className="adm-input" style={{ width: 56 }} value={v.min} onChange={num("min")} aria-label="Min days" />
      <input className="adm-input" style={{ width: 56 }} value={v.max} onChange={num("max")} aria-label="Max days" />
      <button type="button" className="adm-btn adm-btn-sm" disabled={busy} onClick={() => save(false)}>Save</button>
      {!isDefault && (
        <button type="button" className="adm-btn adm-btn-ghost adm-btn-sm" disabled={busy} onClick={() => save(true)}>Make default</button>
      )}
    </span>
  );
}

/** Reports Explorer — fetch a daily series from /api/admin/analytics. */
export function ReportExplorer() {
  const [report, setReport] = useState("revenue");
  const [days, setDays] = useState(30);
  const [rows, setRows] = useState<Array<{ day: string; value: number }> | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function run() {
    setBusy(true);
    setError("");
    try {
      const res = await fetch(`/api/admin/analytics?report=${report}&days=${days}`);
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Report failed");
      setRows(data.rows);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Report failed");
    } finally {
      setBusy(false);
    }
  }
  const max = rows ? Math.max(...rows.map((r) => r.value), 0) : 0;
  const total = rows ? rows.reduce((s, r) => s + r.value, 0) : 0;
  return (
    <div>
      <div style={{ display: "flex", gap: 8, flexWrap: "wrap", marginBottom: 14 }}>
        <select className="adm-select" style={{ width: 200 }} value={report} onChange={(e) => setReport(e.target.value)}>
          <option value="revenue">Revenue</option>
          <option value="orders">Orders</option>
          <option value="customers">New customers (CRM)</option>
          <option value="accounts">Accounts created</option>
        </select>
        <select className="adm-select" style={{ width: 130 }} value={days} onChange={(e) => setDays(Number(e.target.value))}>
          {[7, 14, 30, 60, 90].map((d) => <option key={d} value={d}>{d} days</option>)}
        </select>
        <button type="button" className="adm-btn" disabled={busy} onClick={run}>{busy ? "Running…" : "Run report"}</button>
        {rows && (
          <a className="adm-btn adm-btn-ghost" href={`/api/admin/analytics?report=${report}&days=${days}&format=csv`}>Export CSV</a>
        )}
      </div>
      {error && <div className="adm-alert adm-alert-error">{error}</div>}
      {rows && (
        <>
          <p style={{ fontSize: 13, color: "var(--muted-foreground)" }}>
            Total over {days} days: <strong style={{ color: "var(--foreground)" }}>{report === "revenue" ? `$${total.toLocaleString(undefined, { maximumFractionDigits: 2 })}` : total.toLocaleString()}</strong>
          </p>
          <div className="adm-table-wrap">
            <table className="adm-table">
              <thead><tr><th>Day</th><th style={{ width: "45%" }}>Volume</th><th>{report === "revenue" ? "Revenue" : "Count"}</th></tr></thead>
              <tbody>
                {rows.map((r) => (
                  <tr key={r.day}>
                    <td style={{ whiteSpace: "nowrap" }}>{r.day}</td>
                    <td>
                      <div style={{ height: 10, borderRadius: 5, background: "var(--muted)", overflow: "hidden" }}>
                        <div style={{ height: "100%", width: max > 0 ? `${Math.round((r.value / max) * 100)}%` : "0%", background: "var(--primary)" }} />
                      </div>
                    </td>
                    <td>{report === "revenue" ? `$${r.value.toLocaleString(undefined, { maximumFractionDigits: 2 })}` : r.value}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </>
      )}
      {!rows && !error && <div className="adm-empty">Choose a report and run it — series are computed from live order, customer and account records.</div>}
    </div>
  );
}

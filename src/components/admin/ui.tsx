import type { ReactNode } from "react";

/** Shared admin page furniture — the .adm-* kit from admin.css. */

export function PageHead({
  title,
  sub,
  children,
}: {
  title: string;
  sub?: string;
  children?: ReactNode;
}) {
  return (
    <div className="adm-page-head">
      <div>
        <h1>{title}</h1>
        {sub && <p>{sub}</p>}
      </div>
      {children && <div className="adm-page-actions">{children}</div>}
    </div>
  );
}

export function Kpi({ label, value, foot }: { label: string; value: ReactNode; foot?: string }) {
  return (
    <div className="adm-card">
      <div className="adm-kpi-label">{label}</div>
      <div className="adm-kpi-value">{value}</div>
      {foot && <div className="adm-kpi-foot">{foot}</div>}
    </div>
  );
}

export function StaffDenied() {
  return (
    <div className="adm-empty">
      <strong>Staff access required.</strong>
      <br />
      You are signed in, but this account has no admin role. Ask a platform
      administrator to add you under Admin Users.
    </div>
  );
}

export function fmtDate(v: string | null | undefined): string {
  if (!v) return "—";
  const d = new Date(v);
  return Number.isNaN(d.getTime()) ? "—" : d.toLocaleString();
}

export function fmtMoney(v: number | null | undefined): string {
  const n = Number(v ?? 0);
  return n.toLocaleString(undefined, { style: "currency", currency: "USD" });
}

export function StatusBadge({ value }: { value: string | null | undefined }) {
  const v = (value ?? "").toLowerCase();
  const cls =
    v === "active" || v === "published" || v === "paid" || v === "completed" || v === "approved"
      ? "adm-badge-green"
      : v === "draft" || v === "pending" || v === "pending_review" || v === "invited"
        ? "adm-badge-amber"
        : v === "failed" || v === "cancelled" || v === "rejected" || v === "inactive"
          ? "adm-badge-red"
          : "adm-badge-teal";
  return <span className={`adm-badge ${cls}`}>{value ?? "—"}</span>;
}

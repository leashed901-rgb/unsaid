'use client';

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";

/**
 * AnalyticsDashboard — ADDED 2026-10-30, NOT WIRED INTO ANY ROUTE.
 * The no-delete rule (2026-10-30) leaves /admin/analytics served by
 * its existing portals page until the user authorizes the swap; this
 * component is the rebuilt dashboard, ready to wire in as that page's
 * content. It reads ONE
 * source: /api/admin/analytics/platform (I1 Platform Metrics —
 * GMV, orders, revenue, refunds, returns computed at read from
 * the commerce spine). It deliberately renders neither of the
 * old faces that used to stack here: not the bookings-era
 * report runner (bookings funnel, no-show, rebook, groomer
 * commissions — appointment vocabulary the shop no longer
 * uses), and not the seller-KPI sections (no seller layer).
 * If the figures can't be read, the page says so plainly and
 * shows the report doors anyway — never a banner claiming the
 * database is unavailable, and never invented numbers.
 */

type PlatformData = {
  gmv: { allTime: number; last30d: number };
  orders: { allTime: number; last30d: number; byStatus: { status: string; count: number }[] };
  revenue: { allTime: number; last30d: number; paymentCount: number };
  refunds: { recordsCompletedAmount: number; recordsCompletedCount: number };
  returns: { total: number; customerRequests: number; rmaAuthorizations: number };
};

const money = (v: number) =>
  new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(Number.isFinite(v) ? v : 0);

const DOORS = [
  { href: "/admin/orders/reports", label: "Operations Reporting", desc: "How orders are moving — revenue, delays, and stuck orders.", tip: "Orders by status, open returns, and low-stock items, from the same order records." },
  { href: "/admin/accounting/reports/profit-loss", label: "Profit & Loss", desc: "Income against expenses, from the books.", tip: "The shop's profit and loss, from the accounting books." },
  { href: "/admin/accounting/reports/balance-sheet", label: "Balance Sheet", desc: "What the shop owns and owes, from the books.", tip: "Assets, liabilities, and equity, from the accounting books." },
  { href: "/admin/accounting/reports/trial-balance", label: "Financial Reports", desc: "Trial balance and the rest of the financial reports.", tip: "Financial reports — profit & loss, balance sheet, and more." },
  { href: "/admin/analytics/explorer", label: "Reports Explorer", desc: "Ask a question of the shop's records, day by day, with a download.", tip: "Pick a measure and a number of days, and see it day by day, with a spreadsheet download." },
];

export default function AnalyticsDashboard() {
  const [data, setData] = useState<PlatformData | null>(null);
  const [failed, setFailed] = useState(false);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async () => {
    setLoading(true);
    setFailed(false);
    try {
      const res = await fetch("/api/admin/analytics/platform", { cache: "no-store" });
      const d = await res.json().catch(() => ({}));
      if (!res.ok || d.error || !d.gmv || !d.orders) throw new Error("platform figures unavailable");
      setData(d as PlatformData);
    } catch {
      setFailed(true);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  return (
    <div>
      <div className="fabric-page-head">
        <h1>Analytics &amp; Reports</h1>
        <p>How the shop is doing — orders, money collected, returns, and refunds, straight from the shop&apos;s own records.</p>
      </div>

      {loading && <p style={{ fontSize: 13.5, color: "var(--muted)" }}>Loading figures…</p>}

      {failed && (
        <div className="fabric-card" style={{ marginBottom: 16 }}>
          <h2 className="fabric-section-title">No figures to show right now</h2>
          <p style={{ fontSize: 13.5, color: "var(--muted)", margin: "0 0 12px" }}>
            The shop&apos;s figures aren&apos;t reaching this page at the moment. Nothing here is
            guessed — the report doors below read the same records and are still worth a look.
          </p>
          <button type="button" className="fabric-btn fabric-btn-primary" onClick={load}
            data-tip="Try loading the figures again.">
            Try again
          </button>
        </div>
      )}

      {data && (
        <>
          <div className="fabric-kpi-grid">
            <div className="fabric-kpi" data-tip="The value of orders placed, not yet counting what was cancelled. This is order value, not cash collected — see Cash collected next to it.">
              <div className="fabric-kpi-label">Order value, all time</div>
              <div className="fabric-kpi-value">{money(data.gmv.allTime)}</div>
              <div className="fabric-kpi-foot">{money(data.gmv.last30d)} in the last 30 days</div>
            </div>
            <div className="fabric-kpi" data-tip="Every order on record, newest or oldest. The table below breaks them down by status.">
              <div className="fabric-kpi-label">Orders, all time</div>
              <div className="fabric-kpi-value">{data.orders.allTime.toLocaleString()}</div>
              <div className="fabric-kpi-foot">{data.orders.last30d.toLocaleString()} in the last 30 days</div>
            </div>
            <div className="fabric-kpi" data-tip="Money actually collected — payments that succeeded. This is the cash figure; order value above it counts orders even before payment.">
              <div className="fabric-kpi-label">Cash collected, all time</div>
              <div className="fabric-kpi-value">{money(data.revenue.allTime)}</div>
              <div className="fabric-kpi-foot">{money(data.revenue.last30d)} in the last 30 days · {data.revenue.paymentCount.toLocaleString()} payments</div>
            </div>
            <div className="fabric-kpi" data-tip="Money given back to customers, from the refund register.">
              <div className="fabric-kpi-label">Refunds issued</div>
              <div className="fabric-kpi-value">{money(data.refunds.recordsCompletedAmount)}</div>
              <div className="fabric-kpi-foot">{data.refunds.recordsCompletedCount.toLocaleString()} completed refunds</div>
            </div>
            <div className="fabric-kpi" data-tip="Return records on file — customer return requests and return authorizations combined.">
              <div className="fabric-kpi-label">Returns on record</div>
              <div className="fabric-kpi-value">{data.returns.total.toLocaleString()}</div>
              <div className="fabric-kpi-foot">{data.returns.customerRequests.toLocaleString()} customer requests · {data.returns.rmaAuthorizations.toLocaleString()} authorizations</div>
            </div>
          </div>

          <div className="fabric-card" style={{ marginTop: 16 }}>
            <h2 className="fabric-section-title">Orders by status</h2>
            {data.orders.byStatus.length === 0 ? (
              <div className="fabric-empty">No orders on record yet.</div>
            ) : (
              <table className="fabric-table">
                <tbody>
                  {data.orders.byStatus.map((row) => (
                    <tr key={row.status}>
                      <td>{row.status.replace(/_/g, " ")}</td>
                      <td style={{ textAlign: "right", fontWeight: 600 }}>{row.count.toLocaleString()}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </>
      )}

      <div className="fabric-card" style={{ marginTop: 16 }}>
        <h2 className="fabric-section-title">Reports</h2>
        <p style={{ fontSize: 13.5, color: "var(--muted)", margin: "0 0 12px" }}>
          Deeper cuts of the same records — operations, the books, and the explorer.
        </p>
        <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
          {DOORS.map((d) => (
            <Link key={d.href} href={d.href} className="fabric-btn" style={{ justifyContent: "flex-start" }} data-tip={d.tip}>
              <span><b>{d.label}</b> <span style={{ color: "var(--muted)", fontWeight: 400 }}>— {d.desc}</span></span>
            </Link>
          ))}
        </div>
      </div>
    </div>
  );
}

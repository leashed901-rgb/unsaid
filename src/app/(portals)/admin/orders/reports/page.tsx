import type { Metadata } from "next";
import { opsReport } from "@/lib/orders/erp";

export const metadata: Metadata = { title: "Operations Report — Admin" };
export const dynamic = "force-dynamic";

export default async function OpsReportPage() {
  const report = await opsReport();
  return (
    <div>
      <div className="fabric-page-head">
        <h1>Operations Reporting</h1>
        <p>Generated {new Date(report.generatedAt).toLocaleString()}</p>
      </div>

      <div className="fabric-kpi-grid">
        <div className="fabric-kpi">
          <div className="fabric-kpi-label">MTD Revenue</div>
          <div className="fabric-kpi-value">${report.mtdRevenue.toLocaleString()}</div>
          <div className="fabric-kpi-foot">{report.mtdOrders} orders this month</div>
        </div>
        <div className="fabric-kpi">
          <div className="fabric-kpi-label">Open Returns</div>
          <div className="fabric-kpi-value">{report.openReturns}</div>
          <div className="fabric-kpi-foot">RMAs needing action</div>
        </div>
        <div className="fabric-kpi">
          <div className="fabric-kpi-label">Low-stock SKUs</div>
          <div className="fabric-kpi-value">{report.lowStockSkus}</div>
          <div className="fabric-kpi-foot">≤ 5 on hand</div>
        </div>
      </div>

      <div className="fabric-card" style={{ marginTop: 16 }}>
        <h2 className="fabric-section-title">Orders by status</h2>
        <table className="fabric-table">
          <tbody>
            {Object.entries(report.byStatus).map(([status, count]) => (
              <tr key={status}><td>{status.replace(/_/g, " ")}</td><td style={{ textAlign: "right", fontWeight: 600 }}>{count}</td></tr>
            ))}
          </tbody>
        </table>
        <div style={{ marginTop: 12 }}>
          <a href="/api/admin/erp/reports?format=csv" className="fabric-btn fabric-btn-primary">Export Ledger (CSV)</a>
        </div>
      </div>
    </div>
  );
}

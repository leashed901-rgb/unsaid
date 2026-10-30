"use client";

import { useState } from "react";
import { drinkwareDims, sizeCharts, type SizeChart } from "@/lib/size-guides";

/**
 * SizeCharts — the real per-supplier charts for /size-guide, with an
 * inches / centimetres toggle. Every chart is transcribed from the
 * supplier's own published size information (source under each chart).
 */
export function SizeCharts() {
  const [unit, setUnit] = useState<"in" | "cm">("in");
  const suppliers = [...new Set(sizeCharts.map((c) => c.supplier))];

  return (
    <div>
      <div className="brand-section-head">
        <div>
          <div className="eyebrow">THE CHARTS, BY MAKER</div>
          <h2>Real sizes, from the people who make them.</h2>
        </div>
        <p>
          Our makers publish their own charts, and the same size letter can measure differently
          from one maker to the next. Find the maker on the product page, then check their chart
          here. Where a product has its own chart, that chart takes precedence.
        </p>
      </div>

      <div className="brand-unit-toggle" role="group" aria-label="Measurement units">
        <button type="button" className={unit === "in" ? "active" : ""} onClick={() => setUnit("in")}>
          Inches
        </button>
        <button type="button" className={unit === "cm" ? "active" : ""} onClick={() => setUnit("cm")}>
          Centimetres
        </button>
      </div>

      {suppliers.map((supplier) => (
        <section key={supplier} className="brand-chart-block">
          <h3>{supplier}</h3>
          {sizeCharts
            .filter((c) => c.supplier === supplier)
            .map((chart) => (
              <ChartTable key={chart.product} chart={chart} unit={unit} />
            ))}
        </section>
      ))}

      <section className="brand-chart-block">
        <h3>Drinkware dimensions</h3>
        <h4>{drinkwareDims.title}</h4>
        <p className="brand-chart-basis">{drinkwareDims.basis}</p>
        <div className="brand-table-wrap">
          <table className="brand-table">
            <thead>
              <tr>
                <th>Size</th>
                <th>Height</th>
                <th>Diameter</th>
              </tr>
            </thead>
            <tbody>
              {drinkwareDims.rows.map((r) => (
                <tr key={r.size}>
                  <th>{r.size}</th>
                  <td>{r.height}</td>
                  <td>{r.diameter}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <p className="brand-source">
          Source:{" "}
          <a href={drinkwareDims.source} target="_blank" rel="noreferrer">
            {drinkwareDims.sourceLabel}
          </a>
        </p>
      </section>
    </div>
  );
}

function ChartTable({ chart, unit }: { chart: SizeChart; unit: "in" | "cm" }) {
  return (
    <div style={{ marginBottom: 30 }}>
      <h4>{chart.product}</h4>
      <p className="brand-chart-basis">{chart.basis}</p>
      <div className="brand-table-wrap">
        <table className="brand-table">
          <thead>
            <tr>
              <th>{unit === "in" ? "Inches" : "Centimetres"}</th>
              {chart.sizes.map((s) => (
                <th key={s}>{s}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {chart.rows.map((r) => (
              <tr key={r.label}>
                <th>{r.label}</th>
                {(unit === "in" ? r.inches : r.cm).map((v, i) => (
                  <td key={i}>{v}</td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <p className="brand-source">
        Source:{" "}
        <a href={chart.source} target="_blank" rel="noreferrer">
          {chart.sourceLabel}
        </a>
      </p>
    </div>
  );
}

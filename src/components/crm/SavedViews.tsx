"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";

type SavedView = { name: string; query: string };
const KEY = "unsaid.crm.savedViews";

/** Saved list views (per staff browser) — Sunny tree 1.2 Filters > Saved Views. */
export default function SavedViews({ currentQuery }: { currentQuery: string }) {
  const router = useRouter();
  const [views, setViews] = useState<SavedView[]>([]);
  const [name, setName] = useState("");

  useEffect(() => {
    try {
      setViews(JSON.parse(localStorage.getItem(KEY) || "[]") as SavedView[]);
    } catch {
      setViews([]);
    }
  }, []);

  const persist = (next: SavedView[]) => {
    setViews(next);
    localStorage.setItem(KEY, JSON.stringify(next));
  };

  return (
    <span style={{ display: "inline-flex", gap: 6, alignItems: "center", flexWrap: "wrap" }}>
      {views.map((v) => (
        <span key={v.name} className="crm-chip" style={{ display: "inline-flex", gap: 6, alignItems: "center" }}>
          <button type="button" style={{ background: "none", border: "none", font: "inherit", cursor: "pointer", color: "inherit" }} onClick={() => router.push(`/admin/customers?${v.query}`)} data-tip="Jump back to this saved list — the same filters you saved.">
            {v.name}
          </button>
          <button
            type="button"
            aria-label={`Delete saved view ${v.name}`}
            data-tip="Delete this saved view. No customers are affected."
            style={{ background: "none", border: "none", font: "inherit", cursor: "pointer", color: "inherit" }}
            onClick={() => persist(views.filter((x) => x.name !== v.name))}
          >
            ×
          </button>
        </span>
      ))}
      <input className="crm-input" style={{ minHeight: 30, width: 150 }} placeholder="Name this view" value={name} onChange={(e) => setName(e.target.value)} data-tip="Type a name for the filters you've set — like “VIPs who owe money” — then press Save view." />
      <button
        className="crm-btn crm-ghost crm-sm"
        type="button"
        data-tip="Save the current filters under that name, so you can jump back to this exact list in one click."
        disabled={!name.trim()}
        onClick={() => {
          persist([...views.filter((v) => v.name !== name.trim()), { name: name.trim(), query: currentQuery }]);
          setName("");
        }}
      >
        Save view
      </button>
    </span>
  );
}

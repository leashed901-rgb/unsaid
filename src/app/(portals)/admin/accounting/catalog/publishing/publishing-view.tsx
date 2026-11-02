'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import Link from 'next/link';

// /admin/accounting/catalog/publishing — Product Design & Publishing
// (owner's product_design_publishing.html), the accounting view: what
// the studio has published, what each design sells for, what the
// supplier charges for it, and the margin between the two.
//
// CP2 adds the pre-publish pipeline above the publications table:
// design projects with a stage derived server-side by
// GET /api/admin/accounting/catalog-publishing. The stage tabs are
// REAL ROUTES (this index = All Projects; /publishing/[stage] for
// each stage) — never query-param view switching.

const fmt = (n: number) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(Number.isFinite(n) ? n : 0);
const pct = (n: number) => `${(n * 100).toFixed(1)}%`;

type Pub = {
  id: string; status: string; publishedAt: string | null; designName: string;
  productName: string | null; variantSku: string | null; collectionName: string | null;
  supplierName: string | null; catalogName: string | null;
  retail: number | null; supplierCost: number | null; margin: number | null;
};

type Project = {
  id: string; name: string; status: string; stage: StageKey | 'published' | null;
  supplierName: string | null; catalogName: string | null; collectionName: string | null;
  retail: number | null; supplierCost: number | null; margin: number | null;
  hasPrintFile: boolean; printDpi: number | null; updatedAt: string | null;
};

export type StageKey = 'concept' | 'sourcing' | 'prototype' | 'ready';
export type StageFilter = 'all' | StageKey;
export const STAGE_KEYS: StageKey[] = ['concept', 'sourcing', 'prototype', 'ready'];

const STAGE_TABS: { key: StageFilter; label: string; href: string }[] = [
  { key: 'all', label: 'All Projects', href: '/admin/accounting/catalog/publishing' },
  { key: 'concept', label: 'Concept & CAD', href: '/admin/accounting/catalog/publishing/concept' },
  { key: 'sourcing', label: 'Material Sourcing', href: '/admin/accounting/catalog/publishing/sourcing' },
  { key: 'prototype', label: 'Prototype Testing', href: '/admin/accounting/catalog/publishing/prototype' },
  { key: 'ready', label: 'Ready to Publish', href: '/admin/accounting/catalog/publishing/ready' },
];

const STAGE_LABELS: Record<string, string> = {
  concept: 'Concept & CAD',
  sourcing: 'Material Sourcing',
  prototype: 'Prototype Testing',
  ready: 'Ready to Publish',
  published: 'Published',
};

type StageCounts = { all: number; concept: number; sourcing: number; prototype: number; ready: number };
const EMPTY_COUNTS: StageCounts = { all: 0, concept: 0, sourcing: 0, prototype: 0, ready: 0 };

const TABS = [
  { key: 'all', label: 'All Publications' },
  { key: 'published', label: 'Published' },
  { key: 'draft', label: 'Drafts' },
] as const;
type TabKey = (typeof TABS)[number]['key'];

export default function PublishingView({ stage }: { stage: StageFilter }) {
  const [pubs, setPubs] = useState<Pub[]>([]);
  const [projects, setProjects] = useState<Project[]>([]);
  const [stageCounts, setStageCounts] = useState<StageCounts>(EMPTY_COUNTS);
  const [totals, setTotals] = useState({ designs: 0, withPrintFile: 0 });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [tab, setTab] = useState<TabKey>('all');

  const load = useCallback(() => {
    setLoading(true);
    fetch('/api/admin/accounting/catalog-publishing', { cache: 'no-store' })
      .then((r) => (r.ok ? r.json() : Promise.reject(new Error('load failed'))))
      .then((d) => {
        setPubs(d.publications || []);
        setProjects(d.projects || []);
        setStageCounts(d.stageCounts || EMPTY_COUNTS);
        setTotals(d.totals || { designs: 0, withPrintFile: 0 });
      })
      .catch(() => setError('Publishing records could not be loaded.'))
      .finally(() => setLoading(false));
  }, []);

  useEffect(() => { load(); }, [load]);

  const shown = useMemo(() => {
    let rows = pubs;
    if (tab !== 'all') rows = rows.filter((p) => p.status === tab);
    if (search.trim()) {
      const q = search.toLowerCase();
      rows = rows.filter((p) => [p.designName, p.productName || '', p.variantSku || '', p.supplierName || '', p.collectionName || ''].join(' ').toLowerCase().includes(q));
    }
    return rows;
  }, [pubs, tab, search]);

  const shownProjects = useMemo(
    () => (stage === 'all' ? projects : projects.filter((p) => p.stage === stage)),
    [projects, stage],
  );

  const published = pubs.filter((p) => p.status === 'published').length;
  const thCls = 'p-3 border-r border-border';
  const headRow = 'bg-muted/40 border-b border-border font-semibold uppercase text-[11px] tracking-wider text-muted-foreground';

  return (
    <div className="flex flex-col w-full bg-background text-foreground">
      <div className="border-b border-border flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-semibold tracking-tight">Product Design &amp; Publishing</h1>
          <p className="text-[13px] text-muted-foreground mt-1">
            The money side of the studio: {published} published design(s) of {pubs.length} publication record(s) · {totals.designs} design(s) in the studio, {totals.withPrintFile} with a print file.
          </p>
        </div>
        <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search design, product, supplier…"
          className="bg-background border border-input rounded-lg px-3 h-9 text-[13px] w-full md:w-64" type="text" />
      </div>

      <div className="mt-6">
        <h2 className="font-display text-lg font-semibold tracking-tight">Design Pipeline</h2>
        <div className="flex flex-wrap gap-2 mt-3">
          {STAGE_TABS.map((t) => (
            <Link key={t.key} href={t.href}
              className={`h-8 px-3 rounded-full border text-[12.5px] font-medium inline-flex items-center ${stage === t.key ? 'bg-[#7258e8] text-white border-[#7258e8]' : 'border-border bg-card text-foreground'}`}>
              {t.label} ({stageCounts[t.key]})
            </Link>
          ))}
        </div>
        <div className="border border-border rounded-xl overflow-x-auto bg-card mt-4">
          <div className="adm-table-wrap"><table className="adm-table">
            <thead><tr className={headRow}>
              <th className={thCls}>Design</th>
              <th className={thCls}>Stage</th>
              <th className={thCls}>Status</th>
              <th className={thCls}>Supplier</th>
              <th className={thCls}>Collection</th>
              <th className={`${thCls} text-right`}>Retail</th>
              <th className={`${thCls} text-right`}>Supplier Cost</th>
              <th className={`${thCls} text-right`}>Margin</th>
              <th className={thCls}>Print File</th>
              <th className="p-3">Updated</th>
            </tr></thead>
            <tbody className="divide-y divide-border">
              {loading ? (
                <tr><td colSpan={10} className="text-center text-muted-foreground">Loading projects…</td></tr>
              ) : shownProjects.length === 0 ? (
                <tr><td colSpan={10} className="text-center text-muted-foreground">
                  {projects.length === 0
                    ? 'No design projects yet. Designs created in the Design Studio appear here as they move toward publishing.'
                    : 'No designs are in this stage yet.'}
                </td></tr>
              ) : shownProjects.map((p) => (
                <tr key={p.id} className="hover:bg-accent/50">
                  <td className="p-3 border-r border-border"><div className="font-medium">{p.name}</div></td>
                  <td className="p-3 border-r border-border">{p.stage ? STAGE_LABELS[p.stage] : '—'}</td>
                  <td className="p-3 border-r border-border capitalize">{p.status}</td>
                  <td className="p-3 border-r border-border">
                    <div>{p.supplierName || '—'}</div>
                    <div className="text-[11px] text-muted-foreground">{p.catalogName || ''}</div>
                  </td>
                  <td className="p-3 border-r border-border text-muted-foreground">{p.collectionName || '—'}</td>
                  <td className="p-3 border-r border-border text-right tabular-nums">{p.retail != null ? fmt(p.retail) : '—'}</td>
                  <td className="p-3 border-r border-border text-right tabular-nums">{p.supplierCost != null ? fmt(p.supplierCost) : <span className="text-muted-foreground">not snapshotted</span>}</td>
                  <td className="p-3 border-r border-border text-right tabular-nums">{p.margin != null ? pct(p.margin) : '—'}</td>
                  <td className="p-3 border-r border-border">
                    {p.hasPrintFile
                      ? <>Print file{p.printDpi != null ? <span className="text-muted-foreground"> · {p.printDpi} DPI</span> : null}</>
                      : <span className="text-muted-foreground">No print file</span>}
                  </td>
                  <td className="p-3">{p.updatedAt ? new Date(p.updatedAt).toLocaleDateString() : '—'}</td>
                </tr>
              ))}
            </tbody>
          </table></div>
        </div>
      </div>

      <div className="flex flex-wrap gap-2 mt-8">
        {TABS.map((t) => (
          <button key={t.key} type="button" onClick={() => setTab(t.key)}
            className={`h-8 px-3 rounded-full border text-[12.5px] font-medium ${tab === t.key ? 'bg-[#7258e8] text-white border-[#7258e8]' : 'border-border bg-card text-foreground'}`}>
            {t.label}
          </button>
        ))}
      </div>

      <div className="mt-4">
        {error && <div className="rounded-lg border border-destructive/40 bg-destructive/5 px-4 py-2 text-sm text-destructive mb-4">{error}</div>}
        <div className="border border-border rounded-xl overflow-x-auto bg-card">
          <div className="adm-table-wrap"><table className="adm-table">
            <thead><tr className={headRow}>
              <th className={thCls}>Design</th>
              <th className={thCls}>Sells As</th>
              <th className={thCls}>Collection</th>
              <th className={thCls}>Supplier</th>
              <th className={`${thCls} text-right`}>Retail</th>
              <th className={`${thCls} text-right`}>Supplier Cost</th>
              <th className={`${thCls} text-right`}>Margin</th>
              <th className={thCls}>Status</th>
              <th className="p-3">Published</th>
            </tr></thead>
            <tbody className="divide-y divide-border">
              {loading ? (
                <tr><td colSpan={9} className="text-center text-muted-foreground">Loading publications…</td></tr>
              ) : shown.length === 0 ? (
                <tr><td colSpan={9} className="text-center text-muted-foreground">
                  {pubs.length === 0
                    ? 'Nothing has been published yet. Designs published from the Design Studio appear here with their prices and supplier costs.'
                    : 'No publications match this view.'}
                </td></tr>
              ) : shown.map((p) => (
                <tr key={p.id} className="hover:bg-accent/50">
                  <td className="p-3 border-r border-border"><div className="font-medium">{p.designName}</div></td>
                  <td className="p-3 border-r border-border">
                    <div>{p.productName || '—'}</div>
                    <div className="text-[11px] text-muted-foreground">{p.variantSku || ''}</div>
                  </td>
                  <td className="p-3 border-r border-border text-muted-foreground">{p.collectionName || '—'}</td>
                  <td className="p-3 border-r border-border">
                    <div>{p.supplierName || '—'}</div>
                    <div className="text-[11px] text-muted-foreground">{p.catalogName || ''}</div>
                  </td>
                  <td className="p-3 border-r border-border text-right tabular-nums">{p.retail != null ? fmt(p.retail) : '—'}</td>
                  <td className="p-3 border-r border-border text-right tabular-nums">{p.supplierCost != null ? fmt(p.supplierCost) : <span className="text-muted-foreground">not snapshotted</span>}</td>
                  <td className="p-3 border-r border-border text-right tabular-nums">{p.margin != null ? pct(p.margin) : '—'}</td>
                  <td className="p-3 border-r border-border capitalize">{p.status}</td>
                  <td className="p-3">{p.publishedAt ? new Date(p.publishedAt).toLocaleDateString() : '—'}</td>
                </tr>
              ))}
            </tbody>
          </table></div>
        </div>
        <p className="text-[12.5px] text-muted-foreground mt-3">
          Supplier cost is the average catalog price snapshot recorded for the supplier product the design was built on; where a supplier has not snapshotted prices, the margin is honestly left blank rather than estimated.
        </p>
      </div>
    </div>
  );
}

'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import {
  ShoppingCart, CircleDollarSign, TrendingUp, UserPlus, Package,
  Ticket, Boxes, Receipt, Truck, BarChart3, Palette, TriangleAlert,
} from 'lucide-react';

// /admin/dashboard — the Unsaid dashboard (owner's order, 2026-11-01:
// the imported salon dashboard — today's appointments, booking
// funnel, service records, pet quick actions — does not belong in
// this business). This page is the shop's real numbers only:
//   KPI tiles      /api/admin/dashboard/kpis (orders, revenue,
//                  customers, inventory, tickets — live aggregates)
//   Year-to-date   /api/admin/dashboard/ytd (orders, products sold,
//                  invoices generated, invoices paid)
//   Recent orders  /api/admin/erp/orders
// DashboardView.tsx stays on disk untouched; this route no longer
// composes it.

type Kpis = {
  ordersToday?: number; todayRevenue?: number; mtdRevenue?: number;
  newCustomers30d?: number; lowInventoryCount?: number;
  publishedProducts?: number; openTickets?: number; ordersTotal?: number;
};
type Ytd = { year: number; ordersYtd: number; productsSoldYtd: number; invoicesGeneratedYtd: number; invoicesPaidYtd: number };
type RecentOrder = { id: string; order_number?: string; status?: string; total?: number | string; order_date?: string; customer_email?: string };

const money = (v: unknown) => `$${Number(v ?? 0).toFixed(2)}`;

function Tile({ icon: Icon, label, value, sub, tip }: { icon: any; label: string; value: string; sub: string; tip: string }) {
  return (
    <div className="border border-border rounded-xl bg-card p-4" data-tip={tip}>
      <div className="flex items-center gap-2 text-muted-foreground">
        <Icon size={15} strokeWidth={1.9} aria-hidden="true" />
        <span className="text-[11px] font-semibold uppercase tracking-wider">{label}</span>
      </div>
      <div className="font-display text-2xl font-semibold tracking-tight mt-2">{value}</div>
      <div className="text-[12px] text-muted-foreground mt-0.5">{sub}</div>
    </div>
  );
}

export default function DashboardPage() {
  const [kpis, setKpis] = useState<Kpis | null>(null);
  const [ytd, setYtd] = useState<Ytd | null>(null);
  const [recent, setRecent] = useState<RecentOrder[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    (async () => {
      try {
        const [kRes, yRes, oRes] = await Promise.all([
          fetch('/api/admin/dashboard/kpis', { cache: 'no-store' }),
          fetch('/api/admin/dashboard/ytd', { cache: 'no-store' }),
          fetch('/api/admin/erp/orders?limit=8', { cache: 'no-store' }),
        ]);
        if (kRes.ok) setKpis((await kRes.json()).data ?? {});
        else setError('Some dashboard numbers could not be loaded.');
        if (yRes.ok) setYtd((await yRes.json()).data ?? null);
        if (oRes.ok) {
          const j = await oRes.json();
          const rows = j.orders ?? j.data?.orders ?? j.data ?? [];
          if (Array.isArray(rows)) setRecent(rows.slice(0, 8));
        }
      } catch {
        setError('Some dashboard numbers could not be loaded.');
      }
    })();
  }, []);

  const today = new Date().toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric', year: 'numeric' });

  return (
    <div className="flex flex-col w-full bg-background text-foreground">
      <div className="border-b border-border">
        <h1 className="font-display text-2xl font-semibold tracking-tight">Dashboard</h1>
        <p className="text-[13px] text-muted-foreground mt-1">{today} — the shop at a glance. Every number here is live from your orders, invoices, and books.</p>
      </div>

      {error ? (
        <p className="text-[13px] mt-4 flex items-center gap-2" style={{ color: '#b3261e' }}>
          <TriangleAlert size={14} aria-hidden="true" /> {error}
        </p>
      ) : null}

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 mt-5">
        <Tile icon={ShoppingCart} label="Orders today" value={String(kpis?.ordersToday ?? 0)} sub={`${kpis?.ordersTotal ?? 0} all time`} tip="Orders placed today, and the all-time total underneath" />
        <Tile icon={CircleDollarSign} label="Revenue today" value={money(kpis?.todayRevenue)} sub={`${money(kpis?.mtdRevenue)} this month`} tip="Money from orders placed today; the month-to-date figure is underneath" />
        <Tile icon={UserPlus} label="New customers" value={String(kpis?.newCustomers30d ?? 0)} sub="last 30 days" tip="Customers who joined in the last 30 days" />
        <Tile icon={Package} label="Published products" value={String(kpis?.publishedProducts ?? 0)} sub="live in the store" tip="Products published and on sale in the store right now" />
      </div>

      <div className="border border-border rounded-xl bg-card mt-4">
        <div className="p-4 border-b border-border flex items-center justify-between gap-3">
          <div>
            <h2 className="font-display text-base font-semibold">Year to date{ytd ? ` — ${ytd.year}` : ''}</h2>
            <p className="text-[13px] text-muted-foreground mt-0.5">The running totals since January 1. Run the full breakdown any time in Reports.</p>
          </div>
          <Link href="/admin/accounting/reports/revenue" className="rounded-lg px-3 h-9 inline-flex items-center text-[13px] font-medium text-white shrink-0" style={{ backgroundColor: '#7258e8' }} data-tip="Open the revenue report for the full breakdown">
            <BarChart3 size={14} className="mr-1.5" aria-hidden="true" /> Reports
          </Link>
        </div>
        <div className="grid grid-cols-2 lg:grid-cols-4">
          <div className="p-4 border-b lg:border-b-0 border-r border-border" data-tip="Every order placed since January 1">
            <div className="text-[11px] font-semibold uppercase tracking-wider text-muted-foreground">Orders</div>
            <div className="font-display text-xl font-semibold mt-1">{ytd?.ordersYtd ?? '—'}</div>
          </div>
          <div className="p-4 border-b lg:border-b-0 lg:border-r border-border" data-tip="Individual products sold (units) on paid orders since January 1">
            <div className="text-[11px] font-semibold uppercase tracking-wider text-muted-foreground">Products sold</div>
            <div className="font-display text-xl font-semibold mt-1">{ytd?.productsSoldYtd ?? '—'}</div>
          </div>
          <div className="p-4 border-r border-border" data-tip="Invoices created since January 1">
            <div className="text-[11px] font-semibold uppercase tracking-wider text-muted-foreground">Invoices generated</div>
            <div className="font-display text-xl font-semibold mt-1">{ytd?.invoicesGeneratedYtd ?? '—'}</div>
          </div>
          <div className="p-4" data-tip="Invoices fully paid since January 1">
            <div className="text-[11px] font-semibold uppercase tracking-wider text-muted-foreground">Invoices paid</div>
            <div className="font-display text-xl font-semibold mt-1">{ytd?.invoicesPaidYtd ?? '—'}</div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 mt-4">
        <div className="border border-border rounded-xl bg-card lg:col-span-2">
          <div className="p-4 border-b border-border flex items-center justify-between">
            <h2 className="font-display text-base font-semibold">Recent orders</h2>
            <Link href="/admin/orders" className="text-[13px] font-medium" style={{ color: '#7258e8' }} data-tip="Open the full orders list">All orders</Link>
          </div>
          {recent.length === 0 ? (
            <p className="p-4 text-[13px] text-muted-foreground">No orders yet. When a customer buys from the store, their order appears here.</p>
          ) : (
            <ul>
              {recent.map((o) => (
                <li key={o.id} className="px-4 py-2.5 border-b border-border last:border-b-0 flex items-center gap-3 text-[13px]">
                  <span className="font-medium">{o.order_number ?? o.id.slice(0, 8)}</span>
                  <span className="text-muted-foreground truncate">{o.customer_email ?? ''}</span>
                  <span className="ml-auto text-muted-foreground">{o.status ?? ''}</span>
                  <span className="font-medium w-20 text-right">{o.total != null ? money(o.total) : ''}</span>
                </li>
              ))}
            </ul>
          )}
        </div>

        <div className="border border-border rounded-xl bg-card">
          <div className="p-4 border-b border-border">
            <h2 className="font-display text-base font-semibold">Needs attention</h2>
          </div>
          <ul className="p-2">
            <li>
              <Link href="/admin/accounting/inventory/fulfillment" className="flex items-center gap-3 rounded-lg px-2 py-2 hover:bg-muted/50" data-tip="Paid orders waiting to be sent to their supplier">
                <Truck size={15} aria-hidden="true" /> <span className="text-[13px]">Fulfillment queue</span>
                <span className="ml-auto text-[12px] text-muted-foreground">review &amp; send</span>
              </Link>
            </li>
            <li>
              <Link href="/admin/accounting/inventory/stock" className="flex items-center gap-3 rounded-lg px-2 py-2 hover:bg-muted/50" data-tip="Products whose stock is running low">
                <Boxes size={15} aria-hidden="true" /> <span className="text-[13px]">Low inventory</span>
                <span className="ml-auto text-[12px] font-medium">{kpis?.lowInventoryCount ?? 0} items</span>
              </Link>
            </li>
            <li>
              <Link href="/admin/support" className="flex items-center gap-3 rounded-lg px-2 py-2 hover:bg-muted/50" data-tip="Customer support tickets waiting for a reply">
                <Ticket size={15} aria-hidden="true" /> <span className="text-[13px]">Open tickets</span>
                <span className="ml-auto text-[12px] font-medium">{kpis?.openTickets ?? 0}</span>
              </Link>
            </li>
            <li>
              <Link href="/admin/accounting/invoices" className="flex items-center gap-3 rounded-lg px-2 py-2 hover:bg-muted/50" data-tip="Invoices sent and not yet paid">
                <Receipt size={15} aria-hidden="true" /> <span className="text-[13px]">Invoices</span>
                <span className="ml-auto text-[12px] text-muted-foreground">track payments</span>
              </Link>
            </li>
            <li>
              <Link href="/admin/studio" className="flex items-center gap-3 rounded-lg px-2 py-2 hover:bg-muted/50" data-tip="Open the design studio to create a new product design">
                <Palette size={15} aria-hidden="true" /> <span className="text-[13px]">New design</span>
                <span className="ml-auto text-[12px] text-muted-foreground">open studio</span>
              </Link>
            </li>
          </ul>
        </div>
      </div>

      <p className="text-[12px] text-muted-foreground mt-4 flex items-center gap-1.5">
        <TrendingUp size={13} aria-hidden="true" />
        Revenue counts orders when they are placed; your books record the sale when payment lands — the two can differ on any given day, and Accounting is the one to trust for the official numbers.
      </p>
    </div>
  );
}

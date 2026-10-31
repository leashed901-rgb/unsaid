'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Skeleton } from '@/components/ui/skeleton';
import {
  ShoppingCart,
  DollarSign,
  Users,
  PackageCheck,
  AlertTriangle,
  Ticket,
  TrendingUp,
  ArrowRight,
} from 'lucide-react';

// Unsaid Memories e-commerce dashboard (rebuilt 2026-10-31).
// The previous DashboardView shipped pet-salon appointments / staff /
// grooming / booking-funnel sections that this store does not run. This
// page renders only the store's real numbers — every figure is computed
// server-side by /api/admin/dashboard/kpis from the live ledgers
// (erp_orders, crm_customers, products, support_tickets) — plus a short
// tail of recent orders and recent customers fetched from the directory
// routes. No invented data, no pet/groom/booking fetches.
//
// Blocker note (FIX-A): DashboardView.tsx was deleted alongside this
// rewrite. /admin/staff and /admin/inventory still import pawz/StaffView
// and pawz/PartnerQuickActions respectively — those are pet-salon shaped
// but still routed, so they are NOT in the deletion set this task.

interface KpiData {
  todayRevenue?: number | string;
  mtdRevenue?: number | string;
  newCustomers30d?: number;
  lowInventoryCount?: number;
  ordersTotal?: number;
  ordersToday?: number;
  revenueTotal?: number | string;
  publishedProducts?: number;
  openTickets?: number;
}

interface RecentOrder {
  id: string;
  email?: string;
  status?: string;
  fulfillmentStatus?: string;
  displayStatus?: string;
  totalAmount?: number | string;
  createdAt?: string;
}

interface RecentCustomer {
  id: string;
  first_name?: string;
  last_name?: string;
  email?: string;
  created_at?: string;
}

const money = (v: unknown) =>
  `$${Number(v || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

const formatDate = (s?: string) => {
  if (!s) return '—';
  const d = new Date(s);
  if (Number.isNaN(d.getTime())) return '—';
  return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
};

const statusLabel = (o: RecentOrder) => {
  const raw = (o.displayStatus || o.fulfillmentStatus || o.status || '').toString();
  if (!raw) return '—';
  return raw
    .toLowerCase()
    .replace(/_/g, ' ')
    .replace(/\b\w/g, (c) => c.toUpperCase());
};

const badgeTone = (status: string): 'default' | 'secondary' | 'destructive' | 'outline' => {
  const s = status.toLowerCase();
  if (s.includes('deliver')) return 'default';
  if (s.includes('ship')) return 'secondary';
  if (s.includes('cancel') || s.includes('refund')) return 'destructive';
  return 'outline';
};

export default function DashboardPage() {
  const [kpis, setKpis] = useState<KpiData | null>(null);
  const [recentOrders, setRecentOrders] = useState<RecentOrder[]>([]);
  const [recentCustomers, setRecentCustomers] = useState<RecentCustomer[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const [kpiRes, ordersRes, custRes] = await Promise.all([
          fetch('/api/admin/dashboard/kpis'),
          fetch('/api/admin/orders?limit=5'),
          fetch('/api/admin/crm/customers?limit=5'),
        ]);

        if (!kpiRes.ok) throw new Error(`KPIs responded ${kpiRes.status}`);
        const k = (await kpiRes.json()).data || {};
        if (!cancelled) setKpis(k);

        if (ordersRes.ok) {
          const od = await ordersRes.json();
          const list: RecentOrder[] = od.orders || od.data?.orders || [];
          if (!cancelled) setRecentOrders(list);
        }

        if (custRes.ok) {
          const cd = await custRes.json();
          const list: RecentCustomer[] = cd.customers || cd.data?.customers || cd.data || [];
          if (!cancelled) setRecentCustomers(list);
        }
      } catch (e) {
        console.error('Dashboard load failed:', e);
        if (!cancelled) setError(e instanceof Error ? e.message : 'Unable to load dashboard.');
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  if (loading) {
    return (
      <div className="p-4 sm:p-6 space-y-6">
        <Skeleton className="h-9 w-56" />
        <Skeleton className="h-5 w-80" />
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {Array.from({ length: 8 }).map((_, i) => (
            <Skeleton key={i} className="h-28 w-full rounded-xl" />
          ))}
        </div>
        <div className="grid gap-6 lg:grid-cols-2">
          <Skeleton className="h-72 w-full rounded-xl" />
          <Skeleton className="h-72 w-full rounded-xl" />
        </div>
      </div>
    );
  }

  if (error || !kpis) {
    return (
      <div className="p-6">
        <div className="rounded-lg border border-rose-200 bg-rose-50 p-4 text-rose-900">
          <p className="text-sm font-semibold">Couldn&apos;t load the dashboard.</p>
          <p className="text-sm mt-1 text-rose-700">{error || 'No data returned.'}</p>
        </div>
      </div>
    );
  }

  const lowInventory = Number(kpis.lowInventoryCount || 0);

  const kpiCards: {
    label: string;
    value: string;
    icon: React.ComponentType<{ className?: string }>;
    swatch: string;
    href: string;
  }[] = [
    {
      label: "Today's Orders",
      value: String(kpis.ordersToday ?? 0),
      icon: ShoppingCart,
      swatch: 'bg-violet-100 text-violet-700',
      href: '/admin/orders',
    },
    {
      label: "Today's Revenue",
      value: money(kpis.todayRevenue),
      icon: DollarSign,
      swatch: 'bg-emerald-100 text-emerald-700',
      href: '/admin/orders',
    },
    {
      label: 'Revenue (MTD)',
      value: money(kpis.mtdRevenue),
      icon: TrendingUp,
      swatch: 'bg-emerald-100 text-emerald-700',
      href: '/admin/analytics',
    },
    {
      label: 'Orders (All Time)',
      value: String(kpis.ordersTotal ?? 0),
      icon: ShoppingCart,
      swatch: 'bg-violet-100 text-violet-700',
      href: '/admin/orders',
    },
    {
      label: 'Revenue (All Time)',
      value: money(kpis.revenueTotal),
      icon: DollarSign,
      swatch: 'bg-emerald-100 text-emerald-700',
      href: '/admin/analytics',
    },
    {
      label: 'New Customers (30d)',
      value: String(kpis.newCustomers30d ?? 0),
      icon: Users,
      swatch: 'bg-sky-100 text-sky-700',
      href: '/admin/crm',
    },
    {
      label: 'Published Products',
      value: String(kpis.publishedProducts ?? 0),
      icon: PackageCheck,
      swatch: 'bg-violet-100 text-violet-700',
      href: '/admin/inventory',
    },
    {
      label: 'Open Support Tickets',
      value: String(kpis.openTickets ?? 0),
      icon: Ticket,
      swatch: 'bg-rose-100 text-rose-700',
      href: '/admin/support',
    },
  ];

  return (
    <div className="p-4 sm:p-6 space-y-6 w-full bg-background text-foreground">
      <header className="flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight">Dashboard</h1>
          <p className="text-sm text-muted-foreground mt-1 max-w-2xl">
            Store performance at a glance — orders, revenue, and customers pulled live from the ledgers.
          </p>
        </div>
        <Link
          href="/admin/analytics"
          className="inline-flex items-center gap-1.5 text-sm font-medium text-muted-foreground hover:text-foreground"
        >
          Open analytics <ArrowRight className="size-4" />
        </Link>
      </header>

      {lowInventory > 0 ? (
        <Link
          href="/admin/inventory"
          className="block rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 hover:bg-amber-100 transition-colors"
        >
          <div className="flex items-center gap-3">
            <AlertTriangle className="size-5 text-amber-700 shrink-0" />
            <span className="text-sm font-medium text-amber-900">
              {lowInventory} SKU{lowInventory === 1 ? '' : 's'} at low stock (5 or fewer on hand) — review inventory
            </span>
          </div>
        </Link>
      ) : null}

      <section
        aria-label="Key performance indicators"
        className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4"
      >
        {kpiCards.map((card) => {
          const Icon = card.icon;
          return (
            <Link key={card.label} href={card.href} className="group block">
              <Card className="hover:shadow-md transition-shadow h-full">
                <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-medium text-muted-foreground">
                    {card.label}
                  </CardTitle>
                  <span
                    className={`inline-flex size-8 items-center justify-center rounded-md ${card.swatch}`}
                    aria-hidden
                  >
                    <Icon className="size-4" />
                  </span>
                </CardHeader>
                <CardContent>
                  <div className="text-2xl font-bold tabular-nums">{card.value}</div>
                </CardContent>
              </Card>
            </Link>
          );
        })}
      </section>

      <section className="grid gap-6 lg:grid-cols-2">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0">
            <CardTitle className="text-base font-semibold">Recent Orders</CardTitle>
            <Link
              href="/admin/orders"
              className="text-xs text-muted-foreground hover:text-foreground inline-flex items-center gap-1"
            >
              View all <ArrowRight className="size-3" />
            </Link>
          </CardHeader>
          <CardContent>
            {recentOrders.length === 0 ? (
              <p className="text-sm text-muted-foreground py-8 text-center">No orders yet.</p>
            ) : (
              <ul className="divide-y divide-border">
                {recentOrders.map((o) => {
                  const label = statusLabel(o);
                  return (
                    <li key={o.id} className="py-3 flex items-center justify-between gap-3">
                      <div className="min-w-0">
                        <Link
                          href={`/admin/orders/${o.id}`}
                          className="block text-sm font-medium text-foreground truncate hover:underline"
                        >
                          {o.email || `Order ${o.id}`}
                        </Link>
                        <p className="text-xs text-muted-foreground mt-0.5">
                          {formatDate(o.createdAt)}
                        </p>
                      </div>
                      <div className="flex items-center gap-2 shrink-0">
                        <Badge variant={badgeTone(label)} className="capitalize">
                          {label}
                        </Badge>
                        <span className="text-sm font-semibold tabular-nums">
                          {money(o.totalAmount)}
                        </span>
                      </div>
                    </li>
                  );
                })}
              </ul>
            )}
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0">
            <CardTitle className="text-base font-semibold">Recent Customers</CardTitle>
            <Link
              href="/admin/crm"
              className="text-xs text-muted-foreground hover:text-foreground inline-flex items-center gap-1"
            >
              View all <ArrowRight className="size-3" />
            </Link>
          </CardHeader>
          <CardContent>
            {recentCustomers.length === 0 ? (
              <p className="text-sm text-muted-foreground py-8 text-center">No customers yet.</p>
            ) : (
              <ul className="divide-y divide-border">
                {recentCustomers.map((c) => {
                  const name =
                    [c.first_name, c.last_name].filter(Boolean).join(' ').trim() || 'Unnamed';
                  return (
                    <li key={c.id} className="py-3 flex items-center justify-between gap-3">
                      <div className="min-w-0">
                        <Link
                          href={`/admin/crm/customers/${c.id}`}
                          className="block text-sm font-medium text-foreground truncate hover:underline"
                        >
                          {name}
                        </Link>
                        <p className="text-xs text-muted-foreground mt-0.5 truncate">
                          {c.email || '—'}
                        </p>
                      </div>
                      <span className="text-xs text-muted-foreground shrink-0">
                        {formatDate(c.created_at)}
                      </span>
                    </li>
                  );
                })}
              </ul>
            )}
          </CardContent>
        </Card>
      </section>
    </div>
  );
}

'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { DashboardView } from '@/components/pawz/DashboardView';
import type { DawgNavSection, KPIMetric } from '@/lib/types';

// Unsaid dashboard (de-petted 2026-10-31). Unsaid has no appointments,
// grooming, or booking-funnel business: the tiles below are the store's
// real numbers, all computed by /api/admin/dashboard/kpis from the live
// ledgers (erp_orders, crm_customers, products, support_tickets). The
// view's appointment / staff / grooming / funnel sections receive empty
// arrays and render their honest empty states — no invented data, and
// no fetches against modules this business does not run.
export default function DashboardPage() {
  const router = useRouter();
  const [metrics, setMetrics] = useState<KPIMetric[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    (async () => {
      try {
        const kpiRes = await fetch('/api/admin/dashboard/kpis');
        const kpiData = kpiRes.ok ? await kpiRes.json() : {};
        const k = kpiData.data || {};
        const money = (v: unknown) => `$${Number(v || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
        setMetrics([
          { id: 'orders-today', label: "Today's Orders", value: String(k.ordersToday || 0), change: '', period: 'today', isPositive: true, iconName: 'arrows-clockwise', colorTheme: 'purple' },
          { id: 'rev-today', label: "Today's Revenue", value: money(k.todayRevenue), change: '', period: 'today', isPositive: true, iconName: 'currency-dollar', colorTheme: 'emerald' },
          { id: 'orders-total', label: 'Orders (All Time)', value: String(k.ordersTotal || 0), change: '', period: 'all time', isPositive: true, iconName: 'arrows-clockwise', colorTheme: 'blue' },
          { id: 'rev-total', label: 'Revenue (All Time)', value: money(k.revenueTotal), change: '', period: 'all time', isPositive: true, iconName: 'currency-dollar', colorTheme: 'emerald' },
          { id: 'cust', label: 'New Customers (30d)', value: String(k.newCustomers30d || 0), change: '', period: '30 days', isPositive: true, iconName: 'user-plus', colorTheme: 'blue' },
          { id: 'products', label: 'Published Products', value: String(k.publishedProducts || 0), change: '', period: 'in the store', isPositive: true, iconName: 'arrows-clockwise', colorTheme: 'purple' },
          { id: 'tickets', label: 'Open Support Tickets', value: String(k.openTickets || 0), change: '', period: 'awaiting the team', isPositive: false, iconName: 'arrows-clockwise', colorTheme: 'rose' },
          { id: 'inv', label: 'Low Inventory', value: String(k.lowInventoryCount || 0), change: '', period: 'stocked items at 5 or fewer', isPositive: false, iconName: 'arrows-clockwise', colorTheme: 'amber' },
        ]);
      } catch {}
      setLoading(false);
    })();
  }, []);

  const navigate = (section: DawgNavSection) => {
    router.push(`/admin/${section === 'dashboard' ? 'dashboard' : section}`);
  };

  if (loading) return <div className="p-8">Loading dashboard...</div>;

  return (
    <DashboardView
      metrics={metrics}
      appointments={[]}
      staffSchedules={[]}
      bookingFunnel={[]}
      groomingRecords={[]}
      alerts={[]}
      onNavigateSection={navigate}
      onOpenQuickAction={() => {}}
    />
  );
}

'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { DashboardView } from '@/components/portal/DashboardView';
import type { DawgNavSection, KPIMetric } from '@/lib/types';

// Matches UnSaid: renders <DashboardView> with KPI tiles.
// E-commerce KPIs replace the pet-salon ones (appointments, grooming,
// booking funnel) — those sections render empty (no data to show).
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
        setMetrics([
          { id: 'orders_today', label: "Today's Orders", value: String(k.ordersToday ?? 0), change: '', period: 'today', isPositive: true, iconName: 'shopping-cart', colorTheme: 'purple' },
          { id: 'rev_today', label: "Today's Revenue", value: `$${Number(k.todayRevenue ?? 0).toFixed(2)}`, change: '', period: 'today', isPositive: true, iconName: 'currency-dollar', colorTheme: 'emerald' },
          { id: 'rev_mtd', label: 'Revenue (MTD)', value: `$${Number(k.mtdRevenue ?? 0).toFixed(2)}`, change: '', period: 'this month', isPositive: true, iconName: 'trending-up', colorTheme: 'emerald' },
          { id: 'new_cust', label: 'New Customers (30d)', value: String(k.newCustomers30d ?? 0), change: '', period: '30 days', isPositive: true, iconName: 'user-plus', colorTheme: 'blue' },
          { id: 'low_inv', label: 'Low Inventory', value: String(k.lowInventoryCount ?? 0), change: '', period: '', isPositive: false, iconName: 'arrows-clockwise', colorTheme: 'amber' },
          { id: 'pub_prod', label: 'Published Products', value: String(k.publishedProducts ?? 0), change: '', period: '', isPositive: true, iconName: 'package', colorTheme: 'purple' },
          { id: 'open_tix', label: 'Open Tickets', value: String(k.openTickets ?? 0), change: '', period: '', isPositive: false, iconName: 'ticket', colorTheme: 'rose' },
          { id: 'orders_total', label: 'Total Orders', value: String(k.ordersTotal ?? 0), change: '', period: 'all time', isPositive: true, iconName: 'shopping-cart', colorTheme: 'purple' },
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

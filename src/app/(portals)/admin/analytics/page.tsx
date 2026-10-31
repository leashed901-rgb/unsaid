'use client';
import AnalyticsDashboard from '@/components/admin/AnalyticsDashboard';

// /admin/analytics — Analytics & Reports §4.3, Dashboard (the module's
// first tree child). Rebuilt 2026-10-31 (design unification CP1): the page
// previously stacked the commerce-spine PlatformAnalyticsView (I1–I3 —
// wrong ledger, "DB unavailable" 503 path) above the UnSaid Memories salon report
// runner AnalyticsView (bookings/groomers/no-shows). It now renders the
// unified AnalyticsDashboard, whose numbers come from GET
// /api/admin/analytics over the real Unsaid tables (erp_orders first).
// Both old component files remain on disk untouched (component
// preservation); they are no longer mounted here. Census:
// ANALYTICS-CENSUS.md at the repo root. The module's second child, the
// governed Reports Explorer, stays at /admin/analytics/explorer.
export default function AnalyticsPage() {
  return <AnalyticsDashboard />;
}

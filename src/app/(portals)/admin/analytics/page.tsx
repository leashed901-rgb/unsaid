'use client';
import { AnalyticsView } from '@/components/portal/AnalyticsView';
import { PlatformAnalyticsView } from '@/components/portal/PlatformAnalyticsView';

// Matches UnSaid: PlatformAnalyticsView (platform metrics) above
// AnalyticsView (the report runner). Both components self-fetch
// their data from /api/admin/analytics.
export default function AnalyticsPage() {
  return (
    <>
      <div className="flex flex-col w-full bg-background text-foreground p-4 pb-0">
        <PlatformAnalyticsView />
      </div>
      <AnalyticsView />
    </>
  );
}

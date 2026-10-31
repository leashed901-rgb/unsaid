import AnalyticsShell from "@/components/admin/AnalyticsShell";

/**
 * Analytics & Reports module frame: the fixed Analytics sidebar
 * (Accounting pattern, via AnalyticsShell — the same treatment the
 * Orders, CRM, Support Desk, Ecommerce and Website modules shipped
 * with) wraps every page under /admin/analytics: Dashboard and
 * Reports Explorer.
 */
export default function AnalyticsLayout({ children }: { children: React.ReactNode }) {
  return <AnalyticsShell>{children}</AnalyticsShell>;
}

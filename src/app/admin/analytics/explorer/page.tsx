import { getAdminContext } from "@/lib/admin/gate";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import { ReportExplorer } from "@/components/admin/EcommerceWidgets";

export const dynamic = "force-dynamic";

/** Analytics & Reports — Reports Explorer: run a daily series over
 *  revenue, orders, CRM customers or accounts, and export it as CSV. */
export default async function ReportsExplorerPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  return (
    <div>
      <PageHead title="Reports Explorer" sub="Daily series computed from live records — run, read, export." />
      <div className="adm-card">
        <ReportExplorer />
      </div>
    </div>
  );
}

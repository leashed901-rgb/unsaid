import { getAdminContext } from "@/lib/admin/gate";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import { CmsDashboard } from "@/components/admin/cms-dashboard";

export const dynamic = "force-dynamic";

/** Website → CMS & Content: the Experience Studio dashboard.
 *  Replaces the old settings-form CMS with the full content
 *  management system — 25 database tables, 14 management areas. */
export default async function WebsiteCmsPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;

  return (
    <div>
      <PageHead
        title="CMS & Content"
        sub="The Experience Studio — manage every piece of content on your storefront."
      />
      <CmsDashboard />
    </div>
  );
}

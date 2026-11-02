import { getAdminContext } from "@/lib/admin/gate";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import { WebsiteSettingsView } from "@/components/admin/cms-sections";

export const dynamic = "force-dynamic";

/** CMS — Website Settings. Real route (Sunny's spec: the CMS sidebar routes to every page; this replaces the ?view= section on the CMS dashboard). */
export default async function CmsSettingsPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  return (
    <div>
      <PageHead title="Website Settings" sub="Brand, SEO defaults, GTM, CSP, maintenance mode" />
      <WebsiteSettingsView />
    </div>
  );
}

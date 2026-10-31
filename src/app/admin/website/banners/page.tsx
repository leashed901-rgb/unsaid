import { getAdminContext } from "@/lib/admin/gate";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import WebsiteItemManager from "@/components/admin/website/WebsiteItemManager";
import { createPayloadClient, listPlacements, type BannerRow } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** Website → Banners: one published banner per page, placed by
 *  selecting the page — every generated page, category pages
 *  included. The list below is real rows; the form saves through
 *  /api/admin/website/banners. */
export default async function WebsiteBannersPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  const db = createPayloadClient();
  const { data } = await db.from("banners").select("*").order("updated_at", { ascending: false }).limit(500);
  const placements = await listPlacements();
  return (
    <div>
      <PageHead title="Banners" sub="A banner lives on exactly one page, in the page's own top strip — never boxed, never stacked on the global strip." />
      <WebsiteItemManager kind="banner" items={(data ?? []) as BannerRow[]} placements={placements} />
    </div>
  );
}

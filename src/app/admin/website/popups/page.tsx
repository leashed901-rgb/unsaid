import { getAdminContext } from "@/lib/admin/gate";
import { createServerClient } from "@/lib/supabase";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import WebsiteItemManager from "@/components/admin/website/WebsiteItemManager";
import { listPlacements, type PopupRow } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** Website → Pop-ups: one published pop-up per page, placed by
 *  selecting the page. The list below is real rows; the form saves
 *  through /api/admin/website/popups. */
export default async function WebsitePopupsPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  const db = createServerClient();
  const { data } = await db.from("website_popups").select("*").order("updated_at", { ascending: false }).limit(500);
  const placements = await listPlacements();
  return (
    <div>
      <PageHead title="Pop-ups" sub="A pop-up appears on its page only, on the trigger you choose — once per visit, once a day, or every view." />
      <WebsiteItemManager kind="popup" items={(data ?? []) as PopupRow[]} placements={placements} />
    </div>
  );
}

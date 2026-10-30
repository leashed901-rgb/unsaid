import { getAdminContext } from "@/lib/admin/gate";
import { getTenantRow } from "@/lib/admin/data";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import SettingsForm from "@/components/admin/SettingsForm";

export const dynamic = "force-dynamic";

/** Website → CMS & Content: the storefront's editable content —
 *  navigation, banners, hero copy, content blocks and discount
 *  messaging — stored centrally on the tenant settings record (cms
 *  section), the same record the storefront shell reads. */
export default async function WebsiteCmsPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  const tenant = await getTenantRow();
  const cms = (tenant?.settings.cms as Record<string, unknown>) ?? {};

  return (
    <div>
      <PageHead title="CMS & Content" sub="Manage the storefront's navigation, banners, blocks and discount messaging — changes save to the tenant's central content record." />
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start" }}>
        <div style={{ display: "grid", gap: 16 }}>
          <div className="adm-card">
            <h2>Navigation</h2>
            <SettingsForm
              section="cms"
              initial={cms}
              submitLabel="Save navigation"
              fields={[
                { key: "nav_links", label: "Header navigation (one per line: Label | /path)", type: "textarea", placeholder: "Shop | /shop&#10;Collections | /collections&#10;Create | /design" },
                { key: "footer_note", label: "Footer note", type: "textarea", placeholder: "The line under the footer columns…" },
              ]}
            />
          </div>
          <div className="adm-card">
            <h2>Discounts &amp; offers messaging</h2>
            <SettingsForm
              section="cms"
              initial={cms}
              submitLabel="Save offers"
              fields={[
                { key: "discounts", label: "Active offers (one per line: CODE | % off | description)", type: "textarea", placeholder: "WELCOME10 | 10 | 10% off a first designed piece" },
              ]}
            />
          </div>
        </div>
        <div style={{ display: "grid", gap: 16 }}>
          <div className="adm-card">
            <h2>Banners</h2>
            <SettingsForm
              section="cms"
              initial={cms}
              submitLabel="Save banners"
              fields={[
                { key: "promo_banner_text", label: "Promo banner text", type: "text", placeholder: "Free shipping over $75" },
                { key: "promo_banner_link", label: "Promo banner link", type: "text", placeholder: "/collections" },
              ]}
            />
          </div>
          <div className="adm-card">
            <h2>Content blocks</h2>
            <SettingsForm
              section="cms"
              initial={cms}
              submitLabel="Save blocks"
              fields={[
                { key: "hero_title", label: "Home hero title", type: "text" },
                { key: "hero_subtitle", label: "Home hero subtitle", type: "textarea" },
                { key: "hero_image_url", label: "Home hero image URL", type: "text", placeholder: "https://…" },
                { key: "global_blocks", label: "Global content blocks", type: "textarea", placeholder: "Reusable copy blocks the storefront renders (guarantees, shipping promise, how-it-works)…", help: "Kept as one managed text record so every surface shows the same words." },
              ]}
            />
          </div>
        </div>
      </div>
    </div>
  );
}

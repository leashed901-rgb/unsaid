import Link from "next/link";
import { getAdminContext } from "@/lib/admin/gate";
import { getTenantRow } from "@/lib/admin/data";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import SettingsForm from "@/components/admin/SettingsForm";
import SettingsImageUpload from "@/components/admin/SettingsImageUpload";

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
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start", marginBottom: 16 }}>
        <div className="adm-card">
          <h2>Banners &amp; pop-ups</h2>
          <p className="adm-help">Banners and pop-ups live on exactly one page each — pick the page, write the words, publish. A banner replaces the top strip on its page, never stacks on it.</p>
          <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
            <Link className="adm-btn" href="/admin/website/banners">Banners</Link>
            <Link className="adm-btn" href="/admin/website/popups">Pop-ups</Link>
            <Link className="adm-btn adm-btn-ghost" href="/admin/website/content">Pages, menus, redirects, forms &amp; media</Link>
          </div>
        </div>
        <div className="adm-card">
          <h2>Where things live</h2>
          <p className="adm-help">Pages, menus, redirects, forms and media are Payload content (the unsaid-cms project) and are shown live under Content. Banners and pop-ups have no Payload collection, so they live in this shop&apos;s own banner and pop-up records — edited on the Banners and Pop-ups pages above.</p>
        </div>
      </div>
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start" }}>
        <div style={{ display: "grid", gap: 16 }}>
          <div className="adm-card">
            <h2>Navigation</h2>
            <SettingsForm
              section="cms"
              initial={cms}
              submitLabel="Save navigation"
              fields={[
                { key: "nav_links", label: "Header navigation (one per line: Label | /path)", type: "textarea", tip: "The menu across the top of your shop. One link per line: the words, a bar, then the page address — like Shop | /shop.", placeholder: "Shop | /shop&#10;Collections | /collections&#10;Create | /design" },
                { key: "footer_note", label: "Footer note", type: "textarea", tip: "A short line printed at the very bottom of every page, under the footer columns.", placeholder: "The line under the footer columns…" },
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
                { key: "discounts", label: "Active offers (one per line: CODE | % off | description)", type: "textarea", tip: "Your live discount codes, one per line: the code, the percent off, and a few words about it. These are the offers the shop advertises.", placeholder: "WELCOME10 | 10 | 10% off a first designed piece" },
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
                { key: "promo_banner_text", label: "Promo banner text", type: "text", placeholder: "Free shipping over $75", tip: "The strip of words across the very top of the shop — your headline offer. Leave it empty to hide the banner." },
                { key: "promo_banner_link", label: "Promo banner link", type: "text", placeholder: "/collections", tip: "Where shoppers land when they click the top banner — usually the page the offer is about." },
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
                { key: "hero_title", label: "Home hero title", type: "text", tip: "The big headline at the top of your home page — the first words a visitor reads." },
                { key: "hero_subtitle", label: "Home hero subtitle", type: "textarea", tip: "The smaller sentence under the home page headline, in your own voice." },
                { key: "global_blocks", label: "Global content blocks", type: "textarea", tip: "Reusable paragraphs the shop shows in several places — your guarantees, shipping promise, and how-it-works words — kept in one place so they always match.", placeholder: "Reusable copy blocks the storefront renders (guarantees, shipping promise, how-it-works)…", help: "Kept as one managed text record so every surface shows the same words." },
              ]}
            />
            <SettingsImageUpload
              section="cms"
              settingKey="hero_image_url"
              slot="hero-image"
              label="Home hero image"
              initialUrl={cms.hero_image_url == null ? "" : String(cms.hero_image_url)}
              tip="Upload the main picture for your home page — it is saved for you; no web address to paste."
              help="The main picture at the top of your home page, beside the headline — the first image a visitor sees."
            />
          </div>
        </div>
      </div>
    </div>
  );
}

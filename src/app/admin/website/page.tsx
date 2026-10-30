import { getAdminContext } from "@/lib/admin/gate";
import { getTenantRow } from "@/lib/admin/data";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import SettingsForm from "@/components/admin/SettingsForm";

export const dynamic = "force-dynamic";

/** Website — settings for the public storefront: domain posture, SEO
 *  defaults, cookie/privacy copy and the payments gateway status. */
export default async function WebsiteSettingsPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  const tenant = await getTenantRow();
  const web = (tenant?.settings.website as Record<string, unknown>) ?? {};
  const org = (tenant?.settings.organization as Record<string, unknown>) ?? {};

  return (
    <div>
      <PageHead title="Website Settings" sub="The public storefront's identity: domain, SEO defaults, privacy copy and payments." />
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start" }}>
        <div className="adm-card">
          <h2>Site &amp; SEO</h2>
          <SettingsForm
            section="website"
            initial={web}
            fields={[
              { key: "seo_title", label: "Default page title", type: "text", tip: "The words shown in the browser tab and as the headline in Google results, for pages that don’t set their own title.", placeholder: "UnSaid — Say what photos can't" },
              { key: "seo_description", label: "Default meta description", type: "textarea", tip: "The short sentence Google shows under your link in search results — write the one you’d want a stranger to read first.", placeholder: "The sentence search results show for the home page…" },
              { key: "og_image_url", label: "Social share image URL", type: "text", placeholder: "https://…", tip: "The picture shown when someone shares your shop on Facebook or in a text message. Paste the web address of an image." },
              { key: "cookie_consent_text", label: "Cookie consent text", type: "textarea", tip: "The words in the cookie notice bar shoppers see on their first visit." },
              { key: "privacy_policy_url", label: "Privacy policy URL", type: "text", placeholder: "/privacy", tip: "Where your privacy policy lives — usually just /privacy on your own shop." },
              { key: "terms_url", label: "Terms URL", type: "text", placeholder: "/terms", tip: "Where your terms of service live — usually just /terms on your own shop." },
            ]}
          />
        </div>
        <div style={{ display: "grid", gap: 16 }}>
          <div className="adm-card">
            <h2>Domain &amp; identity</h2>
            <dl className="adm-dl">
              <dt>Store</dt>
              <dd>{tenant?.name ?? "—"}</dd>
              <dt>Domain</dt>
              <dd>{String(org.domain ?? tenant?.domain ?? "Set under System → Organization")}</dd>
              <dt>Slug</dt>
              <dd>{tenant?.slug ?? "—"}</dd>
              <dt>Status</dt>
              <dd>{tenant?.is_active ? "Active" : "Inactive"}</dd>
            </dl>
          </div>
          <div className="adm-card">
            <h2>Payments gateway</h2>
            <dl className="adm-dl">
              <dt>Stripe</dt>
              <dd>{process.env.STRIPE_SECRET_KEY ? (process.env.STRIPE_SECRET_KEY.startsWith("sk_test") ? "Connected — sandbox" : "Connected") : "Not connected"}</dd>
              <dt>Publishable key</dt>
              <dd>{process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY || process.env.STRIPE_PUBLISHABLE_KEY ? "Set" : "Missing"}</dd>
              <dt>Webhook secret</dt>
              <dd>{process.env.STRIPE_WEBHOOK_SECRET ? "Set" : "Missing — payments cannot be verified until set (see System → Integrations)"}</dd>
            </dl>
          </div>
        </div>
      </div>
    </div>
  );
}

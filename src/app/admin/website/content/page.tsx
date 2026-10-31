import { getAdminContext } from "@/lib/admin/gate";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import { ContentAddForms } from "@/components/admin/website/ContentForms";
import { getPayloadPool } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** Website → Content: the Payload-owned website content, read live
 *  from the `payload` schema — pages, header/footer nav, redirects,
 *  forms and media. Redirects and nav items can be added here (real
 *  endpoints); page and form editing stays in the Payload
 *  admin, which owns their block and version tables. */
export default async function WebsiteContentPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  const pool = getPayloadPool();
  const [pages, headerNav, footerNav, redirects, forms, media] = await Promise.all([
    pool.query(`SELECT id, title, slug, _status, updated_at FROM payload.pages ORDER BY updated_at DESC LIMIT 200`),
    pool.query(`SELECT id, link_label, link_url FROM payload.header_nav_items ORDER BY _order LIMIT 200`),
    pool.query(`SELECT id, link_label, link_url FROM payload.footer_nav_items ORDER BY _order LIMIT 200`),
    pool.query(`SELECT id, "from", to_url, updated_at FROM payload.redirects ORDER BY updated_at DESC LIMIT 200`),
    pool.query(`SELECT id, title, submit_button_label, updated_at FROM payload.forms ORDER BY updated_at DESC LIMIT 200`),
    pool.query(`SELECT id, filename, url, alt, created_at FROM payload.media ORDER BY created_at DESC LIMIT 100`),
  ]);
  const pagesData = pages.rows as Record<string, unknown>[];
  const headerNavData = headerNav.rows as Record<string, unknown>[];
  const footerNavData = footerNav.rows as Record<string, unknown>[];
  const redirectsData = redirects.rows as Record<string, unknown>[];
  const formsData = forms.rows as Record<string, unknown>[];
  const mediaData = media.rows as Record<string, unknown>[];
  const table = (rows: Record<string, unknown>[], cols: [string, string][]) => (
    <table className="adm-table">
      <thead><tr>{cols.map(([h]) => <th key={h}>{h}</th>)}</tr></thead>
      <tbody>
        {rows.map((r, i) => (
          <tr key={String(r.id ?? i)}>
            {cols.map(([, k]) => <td key={k}>{String(r[k] ?? "—")}</td>)}
          </tr>
        ))}
      </tbody>
    </table>
  );
  const section = (title: string, node: React.ReactNode, empty: string) => (
    <div className="adm-card">
      <h2>{title}</h2>
      {node}
      {empty === "empty" && <div className="adm-empty">Nothing here yet.</div>}
    </div>
  );
  return (
    <div>
      <PageHead title="Content" sub="Pages, menus, redirects, forms and media from Payload — read live. Redirects and menu items are editable here." />
      <div style={{ display: "grid", gap: 16, marginBottom: 16 }}>
        <ContentAddForms />
      </div>
      <div className="adm-grid adm-grid-2" style={{ alignItems: "start" }}>
        <div style={{ display: "grid", gap: 16 }}>
          {section("Pages (Payload)", pagesData.length ? table(pagesData as Record<string, unknown>[], [["Title", "title"], ["Slug", "slug"], ["Status", "_status"]]) : <></>, pagesData.length ? "" : "empty")}
          {section("Redirects", redirectsData.length ? table(redirectsData as Record<string, unknown>[], [["From", "from"], ["To", "to_url"]]) : <></>, redirectsData.length ? "" : "empty")}
          {section("Forms (Payload)", formsData.length ? table(formsData as Record<string, unknown>[], [["Title", "title"], ["Button", "submit_button_label"]]) : <></>, formsData.length ? "" : "empty")}
        </div>
        <div style={{ display: "grid", gap: 16 }}>
          {section("Header menu", headerNavData.length ? table(headerNavData as Record<string, unknown>[], [["Words", "link_label"], ["Goes to", "link_url"]]) : <></>, headerNavData.length ? "" : "empty")}
          {section("Footer menu", footerNavData.length ? table(footerNavData as Record<string, unknown>[], [["Words", "link_label"], ["Goes to", "link_url"]]) : <></>, footerNavData.length ? "" : "empty")}
          {section("Media (Payload)", mediaData.length ? table(mediaData as Record<string, unknown>[], [["File", "filename"], ["Alt", "alt"]]) : <></>, mediaData.length ? "" : "empty")}
        </div>
      </div>
      <p className="adm-help">Pages and forms are edited in the Payload admin (unsaid-cms), which owns their block and version tables — this page shows them live so you can see what shoppers get.</p>
    </div>
  );
}

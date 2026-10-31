import { getAdminContext } from "@/lib/admin/gate";
import { PageHead, StaffDenied } from "@/components/admin/ui";
import { ContentAddForms, DeleteButton } from "@/components/admin/website/ContentForms";
import { createPayloadClient } from "@/lib/website-cms";

export const dynamic = "force-dynamic";

/** Website → Content: the Payload-owned website content, read live
 *  from the `payload` schema — pages, header/footer nav, redirects,
 *  forms and media. Redirects and nav items can be added and removed
 *  here (real endpoints); page and form editing stays in the Payload
 *  admin, which owns their block and version tables. */
export default async function WebsiteContentPage() {
  const ctx = await getAdminContext();
  if (!ctx) return <StaffDenied />;
  const db = createPayloadClient();
  const [pages, headerNav, footerNav, redirects, forms, media] = await Promise.all([
    db.from("pages").select("id, title, slug, _status, updated_at").order("updated_at", { ascending: false }).limit(200),
    db.from("header_nav_items").select("id, link_label, link_url").order("_order").limit(200),
    db.from("footer_nav_items").select("id, link_label, link_url").order("_order").limit(200),
    db.from("redirects").select("id, from, to_url, updated_at").order("updated_at", { ascending: false }).limit(200),
    db.from("forms").select("id, title, submit_button_label, updated_at").order("updated_at", { ascending: false }).limit(200),
    db.from("media").select("id, filename, url, alt, created_at").order("created_at", { ascending: false }).limit(100),
  ]);
  const table = (rows: Record<string, unknown>[], cols: [string, string][], del?: (r: Record<string, unknown>) => string) => (
    <table className="adm-table">
      <thead><tr>{cols.map(([h]) => <th key={h}>{h}</th>)}{del && <th></th>}</tr></thead>
      <tbody>
        {rows.map((r, i) => (
          <tr key={String(r.id ?? i)}>
            {cols.map(([, k]) => <td key={k}>{String(r[k] ?? "—")}</td>)}
            {del && <td><DeleteButton url={del(r)} confirm="Remove this? Shoppers will stop being sent here." /></td>}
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
          {section("Pages (Payload)", (pages.data ?? []).length ? table((pages.data ?? []) as Record<string, unknown>[], [["Title", "title"], ["Slug", "slug"], ["Status", "_status"]]) : <></>, (pages.data ?? []).length ? "" : "empty")}
          {section("Redirects", (redirects.data ?? []).length ? table((redirects.data ?? []) as Record<string, unknown>[], [["From", "from"], ["To", "to_url"]], (r) => `/api/admin/website/redirects?id=${r.id}`) : <></>, (redirects.data ?? []).length ? "" : "empty")}
          {section("Forms (Payload)", (forms.data ?? []).length ? table((forms.data ?? []) as Record<string, unknown>[], [["Title", "title"], ["Button", "submit_button_label"]]) : <></>, (forms.data ?? []).length ? "" : "empty")}
        </div>
        <div style={{ display: "grid", gap: 16 }}>
          {section("Header menu", (headerNav.data ?? []).length ? table((headerNav.data ?? []) as Record<string, unknown>[], [["Words", "link_label"], ["Goes to", "link_url"]], (r) => `/api/admin/website/nav?section=header&id=${encodeURIComponent(String(r.id))}`) : <></>, (headerNav.data ?? []).length ? "" : "empty")}
          {section("Footer menu", (footerNav.data ?? []).length ? table((footerNav.data ?? []) as Record<string, unknown>[], [["Words", "link_label"], ["Goes to", "link_url"]], (r) => `/api/admin/website/nav?section=footer&id=${encodeURIComponent(String(r.id))}`) : <></>, (footerNav.data ?? []).length ? "" : "empty")}
          {section("Media (Payload)", (media.data ?? []).length ? table((media.data ?? []) as Record<string, unknown>[], [["File", "filename"], ["Alt", "alt"]]) : <></>, (media.data ?? []).length ? "" : "empty")}
        </div>
      </div>
      <p className="adm-help">Pages and forms are edited in the Payload admin (unsaid-cms), which owns their block and version tables — this page shows them live so you can see what shoppers get.</p>
    </div>
  );
}

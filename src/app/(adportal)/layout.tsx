import "./globals.css";
import "../(portals)/admin/admin.css";
import AdminShell from "@/components/admin/AdminShell";

// Prerender scope (owner doctrine, 2026-10-22): authenticated interiors
// are never statically prerendered — the build generates the public
// site only. Every Ad Center page is session-gated; this changes
// build/render mode only, never what a signed-in user sees.
export const dynamic = "force-dynamic";

/**
 * Ad portal route group layout — the entire Unsaid Ad Center
 * (the imported ad engine shell, serving /ads/*).
 *
 * WRAPPED IN AdminShell (owner request, 2026-11-01): every /ads/* page
 * now carries the admin site chrome — the hamburger flyout (NavFlyout
 * with all 14 panels), workspace tabs, breadcrumb, and search — the same
 * chrome every /admin/* page has. The ads section is already in
 * ADMIN_NAV_TREE, so ModuleFrame will show the Ad Center's children
 * (Dashboard, Campaigns, Ad Groups, etc.) as the on-page sidebar.
 *
 * The scoped globals.css (theme variables under `.adp-root`) still
 * provides the dark dashboard surface for the ad pages' own content,
 * layered INSIDE the admin chrome's `.portal-theme` wrapper.
 *
 * FONT (owner ruling 2026-10-22, build-critical): the next/font/google
 * DM_Sans loader that lived here is REMOVED — build-time font fetches
 * fail cold builds. DM Sans is not the approved typeface (owner law:
 * Inter only). FLAGGED: if the Ad Center should render in Inter, change
 * the --font-sans stack in (adportal)/globals.css.
 */
export default function AdsLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <AdminShell allowedModules={null} email={null} role={null}>
      <div className="adp-root antialiased bg-background text-foreground">
        {children}
      </div>
    </AdminShell>
  );
}

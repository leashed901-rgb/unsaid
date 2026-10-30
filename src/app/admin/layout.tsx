import type { Metadata } from "next";
import AdminSidebar from "@/components/admin/AdminSidebar";
import AdminTopbar from "@/components/admin/AdminTopbar";
import { getAdminContext, allowedModulesForShell } from "@/lib/admin/gate";
import "./admin.css";

export const metadata: Metadata = {
  title: "Admin — UnSaid Memories",
};

export const dynamic = "force-dynamic";

/**
 * Admin OS shell — the AAPAWZ portal design system (.pawz-theme):
 * white w-60 sidebar + white topbar, DM Sans canvas, Questrial display.
 * The sidebar renders the STATIC tree from lib/admin/nav-tree.ts,
 * filtered by the signed-in user's real module grants (fail-open on
 * error per the AAPAWZ portal-nav doctrine). Authentication itself is
 * enforced by middleware (session) and the API gate (staff identity).
 */
export default async function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const [ctx, allowed] = await Promise.all([
    getAdminContext().catch(() => null),
    allowedModulesForShell(),
  ]);

  return (
    <div className="pawz-theme adm-shell">
      <AdminSidebar allowedModules={allowed === null ? null : [...allowed]} />
      <div className="adm-main">
        <AdminTopbar
          email={ctx?.email ?? null}
          role={ctx?.isPlatformAdmin ? "Platform Admin" : ctx?.role ?? null}
        />
        <main className="adm-content">{children}</main>
      </div>
    </div>
  );
}

import type { Metadata } from "next";
import { headers } from "next/headers";
import { redirect } from "next/navigation";
import FabricShell from "@/components/admin/FabricShell";
import { ModuleFrame } from "@/components/admin/ModuleFrame";
import { getAdminContext, allowedModulesForShell } from "@/lib/admin/gate";
import "./admin.css";
import "./fabric-shell.css";

export const metadata: Metadata = {
  title: "Admin — UnSaid Memories",
};

export const dynamic = "force-dynamic";

/**
 * Admin shell — the single unified admin layout. FabricShell provides
 * the topbar (menu button + breadcrumb + user), the workspace tabs
 * (browser-style state-managed tabs), and the flyout mega menu. Inside
 * it, ModuleFrame selects the per-module sidebar shell based on the
 * path — so the sidebar shows ONLY the active module's children.
 *
 * Auth is server-side: getAdminContext() returns null for no-session
 * and no-staff alike, and null means redirect to /login. Owner rule:
 * nobody routes to /admin without a staff identity.
 */
export default async function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const [ctx, allowed, hdrs] = await Promise.all([
    getAdminContext().catch(() => null),
    allowedModulesForShell(),
    headers(),
  ]);
  if (!ctx) redirect("/login");
  const embed = hdrs.get("x-workspace-embed") === "1";

  return (
    <div className="pawz-theme">
      <FabricShell
        embed={embed}
        allowedModules={allowed === null ? null : [...allowed]}
        email={ctx?.email ?? null}
        role={ctx?.isPlatformAdmin ? "Platform Admin" : ctx?.role ?? null}
      >
        <ModuleFrame>{children}</ModuleFrame>
      </FabricShell>
    </div>
  );
}

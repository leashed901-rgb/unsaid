import type { Metadata } from "next";
import { headers } from "next/headers";
import { redirect } from "next/navigation";
import FabricShell from "@/components/admin/FabricShell";
import { getAdminContext, allowedModulesForShell } from "@/lib/admin/gate";
import "./admin.css";
import "./fabric-shell.css";

export const metadata: Metadata = {
  title: "Admin — UnSaid Memories",
};

export const dynamic = "force-dynamic";

/**
 * Admin shell — Sunny's fabric workspace design: NO sidebar (the
 * canvas needs the space). 68px fabric topbar + 48px horizontal
 * global nav + a slim per-module page strip, from the STATIC tree in
 * lib/admin/nav-tree.ts, filtered by the signed-in user's real module
 * grants. OWNER RULE (Sunny, 2026-10-30): nobody routes to /admin
 * without a staff identity — a signed-in account with no staff record
 * (and any signed-out visitor) is redirected to /login by this layout
 * and never sees the shell, not even an empty one. The layout fails
 * CLOSED on purpose: getAdminContext() returns null for no-session and
 * no-staff alike, and null means redirect.
 * AdminSidebar/AdminTopbar remain in the tree, unrendered.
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
  // No staff identity → no /admin at all (see the owner rule above).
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
        {children}
      </FabricShell>
    </div>
  );
}

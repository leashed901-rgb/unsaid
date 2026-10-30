"use client";

/**
 * FabricShell — the admin shell from Sunny's fabric workspace design
 * (fabric_business_workspace.html): NO sidebar. A 68px fabric topbar
 * (brand, breadcrumb, save status, user, sign out) over a 48px
 * horizontal global nav, with the active module's pages on a slim
 * sub-strip. The studio route gets the full viewport — the canvas is
 * the reason there is no sidebar.
 *
 * Navigation data is the same STATIC tree the old sidebar rendered
 * (lib/admin/nav-tree.ts), filtered by the same module grants.
 * AdminSidebar/AdminTopbar remain in the tree, unrendered — nothing
 * is deleted.
 */

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { LogOut, ArrowLeft } from "lucide-react";
import { ADMIN_NAV_TREE, type AdminNavSection } from "@/lib/admin/nav-tree";
import type { ModuleCode } from "@/lib/admin/modules";

/** His global-nav order: business row, divider, studio + settings group. */
const GNAV_ORDER = [
  "dashboard",
  "crm",
  "orders",
  "ecommerce",
  "accounting",
  "marketplace",
  "support",
  "analytics",
  "|",
  "studio",
  "trust-safety",
  "integrations",
  "website",
  "admin-users",
  "system",
];

export default function FabricShell({
  allowedModules,
  email,
  role,
  children,
}: {
  allowedModules: ModuleCode[] | null;
  email: string | null;
  role: string | null;
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const router = useRouter();
  const allowed = allowedModules === null ? null : new Set(allowedModules);

  const sections = ADMIN_NAV_TREE.filter(
    (s) => !s.module || allowed === null || allowed.has(s.module),
  );
  const byId = new Map(sections.map((s) => [s.id, s]));
  const ordered: (AdminNavSection | "|")[] = [];
  for (const id of GNAV_ORDER) {
    if (id === "|") {
      ordered.push("|");
    } else {
      const s = byId.get(id);
      if (s) {
        ordered.push(s);
        byId.delete(id);
      }
    }
  }
  for (const s of byId.values()) ordered.push(s);

  const isActiveHref = (href: string) =>
    href === "/admin"
      ? pathname === "/admin"
      : pathname === href || pathname.startsWith(href + "/");

  const sectionActive = (s: AdminNavSection) =>
    (s.href ? isActiveHref(s.href) : false) ||
    (s.children ?? []).some((c) => isActiveHref(c.href));

  const activeSection = sections.find((s) => sectionActive(s)) ?? null;

  // Breadcrumb: longest matching leaf in the static tree.
  let crumbLeaf: string | null = null;
  let bestLen = -1;
  for (const s of sections) {
    for (const c of s.children ?? []) {
      if (isActiveHref(c.href) && c.href.length > bestLen) {
        bestLen = c.href.length;
        crumbLeaf = c.label;
      }
    }
  }

  const sectionHref = (s: AdminNavSection) => s.href ?? s.children?.[0]?.href ?? "/admin";

  // The Design Studio is a self-contained fabric workspace: it renders
  // Sunny's own topbar + global nav (with the studio's Save product /
  // Open project actions wired to canvas state) and its 3-column
  // layout is sized calc(100vh - 116px) against the full viewport.
  // The shell steps aside entirely so the canvas gets every pixel.
  if (pathname === "/admin/studio") {
    return <div className="f-studio-bare">{children}</div>;
  }

  async function signOut() {
    try {
      await fetch("/api/auth/logout", { method: "POST" });
    } catch {
      // session cookie may already be gone — leave anyway
    }
    router.push("/login");
    router.refresh();
  }

  return (
    <div className="fabric-admin">
      <header className="f-topbar">
        <div className="f-brand">
          <span className="f-brandmark">✳</span>
          fabric
        </div>
        <div className="f-crumb">
          {activeSection ? (
            <>
              {activeSection.label}
              {crumbLeaf && activeSection.label !== crumbLeaf ? (
                <>
                  {"  /  "}
                  <b>{crumbLeaf}</b>
                </>
              ) : null}
            </>
          ) : (
            <b>Admin</b>
          )}
        </div>
        <div className="f-topspacer" />
        <span className="f-status">
          <span className="f-dot" /> All changes saved
        </span>
        <Link href="/" className="f-btn f-btn-ghost f-btn-sm">
          <ArrowLeft size={13} /> Storefront
        </Link>
        {role && <span className="f-rolepill">{role}</span>}
        {email && <span className="f-email">{email}</span>}
        <button type="button" className="f-btn f-btn-ghost f-btn-sm" onClick={signOut}>
          <LogOut size={13} /> Sign out
        </button>
      </header>

      <nav className="f-gnav" aria-label="Admin modules">
        {ordered.map((item, i) =>
          item === "|" ? (
            <span className="f-gnav-divider" key={`div-${i}`} />
          ) : (
            <Link
              key={item.id}
              href={sectionHref(item)}
              className={sectionActive(item) ? "active" : undefined}
            >
              {item.id === "support"
                ? "Support Desk"
                : item.id === "analytics"
                  ? "Analytics"
                  : item.id === "studio"
                    ? "Design Studio"
                    : item.id === "system"
                      ? "Settings"
                      : item.label}
            </Link>
          ),
        )}
      </nav>

      {activeSection?.children && activeSection.children.length > 1 && (
        <nav className="f-strip" aria-label={`${activeSection.label} pages`}>
          {activeSection.children.map((c) => (
            <Link
              key={c.href + c.label}
              href={c.href}
              className={isActiveHref(c.href) ? "active" : undefined}
            >
              {c.label}
            </Link>
          ))}
        </nav>
      )}

      <main className="f-view">
        <div className="f-wrap">{children}</div>
      </main>
    </div>
  );
}

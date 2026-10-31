"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./admin-users-shell.css";

/**
 * Admin Users module frame — the fixed-sidebar layout for the
 * Admin Users section (owner layout law, 2026-10-30), built on the
 * Accounting module's finished pattern exactly as the Orders, CRM,
 * Support Desk, Ecommerce, Website, Analytics and System module
 * frames (components/admin/OrdersShell, CrmShell, SupportShell,
 * EcommerceShell, WebsiteShell, AnalyticsShell, SystemShell)
 * applied it: a sticky sidebar + a scrolling content column. The
 * sidebar carries the nav-tree Admin Users section verbatim —
 * labels, hrefs and tree order from src/lib/admin/nav-tree.ts; the
 * pages themselves are unchanged (their own shared PageHead title
 * bar, .adm-page-head, is made sticky by admin-users-shell.css,
 * never duplicated). Rendered by src/app/admin/users/layout.tsx,
 * so every route under /admin/users renders inside it: Users,
 * Roles & Permissions, Customer Portal Accounts and Pending
 * Invitations. The per-person detail route (/admin/users/[id]) is
 * not a tree child of its own; it nests under Users by the
 * longest-prefix rule below, exactly as it nests under Users in
 * the tree's paths.
 *
 * Section resolution: the System section also links /admin/users
 * (its outward "Users & Access" child), but Admin Users precedes
 * System in tree order and the shell resolves the first matching
 * section, so on every /admin/users path the active section is
 * Admin Users itself — no path guard is needed for the strip
 * suppression in FabricShell, and the System sidebar's item simply
 * links across to this module, as the tree designs it.
 *
 * Item tips: the shell strip's HREF_TIPS wording carries over for
 * the hrefs that have one (Users, Roles & Permissions, Pending
 * Invitations); Customer Portal Accounts has no strip tip, so its
 * tip uses the page's own plain language, as the Support Desk,
 * Website and Analytics frames did for their untipped items (the
 * strip is suppressed for this module — see FabricShell).
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/users", label: "Users", tip: "People who can sign in to this admin." },
  { href: "/admin/users/roles", label: "Roles & Permissions", tip: "Roles decide what each person can see and change." },
  { href: "/admin/users/portal-accounts", label: "Customer Portal Accounts", tip: "Storefront sign-in accounts only — customer records live in CRM." },
  { href: "/admin/users/invitations", label: "Pending Invitations", tip: "Invitations sent to people who haven't joined yet." },
];

export default function AdminUsersShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/users/roles lights up Roles
  // & Permissions (not Users), even though Users' href prefixes
  // every Admin Users route; a staff detail page (/admin/users/<id>)
  // matches only Users and lights it.
  let activeHref = "";
  for (const item of NAV) {
    if (
      (path === item.href || path.startsWith(item.href + "/")) &&
      item.href.length > activeHref.length
    ) {
      activeHref = item.href;
    }
  }
  return (
    <div className="aush-shell">
      <aside className="aush-side">
        <div className="aush-side-title">Admin Users</div>
        {NAV.map((item) => (
          <Link
            key={item.href + item.label}
            href={item.href}
            data-tip={item.tip}
            className={`aush-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="aush-body">{children}</div>
    </div>
  );
}

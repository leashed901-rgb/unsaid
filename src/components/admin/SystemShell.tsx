"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./system-shell.css";

/**
 * System module frame — the fixed-sidebar layout for the System
 * section (owner layout law, 2026-10-30), built on the Accounting
 * module's finished pattern exactly as the Orders, CRM, Support Desk,
 * Ecommerce, Website and Analytics module frames (components/admin/
 * OrdersShell, CrmShell, SupportShell, EcommerceShell, WebsiteShell,
 * AnalyticsShell) applied it: a sticky sidebar + a scrolling content
 * column. The sidebar carries the nav-tree System section verbatim —
 * labels, hrefs and tree order from src/lib/admin/nav-tree.ts; the
 * pages themselves are unchanged (their own shared PageHead title
 * bar, .adm-page-head, is made sticky by system-shell.css, never
 * duplicated). Rendered by src/app/admin/system/layout.tsx, so every
 * route under /admin/system renders inside it: System Overview,
 * Organization, Locations & Branches, Brand & Identity, Operations
 * Settings, Document Center, Financial Settings, Integrations,
 * System Health, Audit & Data Governance and Security & 2FA.
 *
 * Two tree quirks are rendered faithfully, not "fixed" here:
 * - "Locations & Branches" and "Location Management" are two labels
 *   for the same href (/admin/system/locations); both items render
 *   (keys carry the label, as the shell strip's keys do) and both
 *   light on the Locations page — no matching rule can separate
 *   identical hrefs (the Support Desk frame met the same shape with
 *   Ticket Queue / Action Approvals).
 * - "Users & Access" points at /admin/users — the Admin Users
 *   section's home route. That directory belongs to the Admin Users
 *   section (which precedes System in tree order and claims those
 *   paths in the shell), so it is NOT framed by this shell: the item
 *   renders verbatim and links across, exactly as the Ecommerce
 *   frame left other sections' routes with their own modules.
 *
 * Item tips: the shell strip's HREF_TIPS wording carries over for
 * the hrefs that have one (System Overview, Organization, Brand &
 * Identity, Users & Access, Security & 2FA); the rest use each
 * page's own plain-language subtitle, as the Support Desk, Website
 * and Analytics frames did for their untipped items (the strip is
 * suppressed for this module — see FabricShell).
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/system", label: "System Overview", tip: "An overview of the whole system's settings and health." },
  { href: "/admin/system/organization", label: "Organization", tip: "Your business's legal name, address, and contact details." },
  { href: "/admin/system/locations", label: "Locations & Branches", tip: "Warehouses and branches — services, staff, inventory, taxes and terminals are managed per location in their modules." },
  { href: "/admin/system/brand", label: "Brand & Identity", tip: "Your logo, colors, and the name customers see." },
  { href: "/admin/users", label: "Users & Access", tip: "People who can sign in to this admin." },
  { href: "/admin/system/operations", label: "Operations Settings", tip: "How orders are fulfilled by default — warehouse, SLA, rush handling and shipping profiles." },
  { href: "/admin/system/documents", label: "Document Center", tip: "Guides, policies and disclaimers for the store — one place, always the current text." },
  { href: "/admin/system/locations", label: "Location Management", tip: "Warehouses and branches — services, staff, inventory, taxes and terminals are managed per location in their modules." },
  { href: "/admin/system/financial-settings", label: "Financial Settings", tip: "Currencies, payment setup and the deposit/refund policies the accounting module enforces." },
  { href: "/admin/system/integrations", label: "Integrations", tip: "Connected services for this store — this page shows presence and health, never key values." },
  { href: "/admin/system/health", label: "System Health", tip: "Live status of the API, database, payments, email, background jobs and backups — probed live, never cached." },
  { href: "/admin/system/audit", label: "Audit & Data Governance", tip: "Every permission and account change is written to the audit log; retention and deletion handling are set here." },
  { href: "/admin/system/security", label: "Security & 2FA", tip: "Passwords and two-step sign-in (2FA) for the admin." },
];

export default function SystemShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/system/organization lights up
  // Organization (not System Overview), even though System Overview's
  // href prefixes every System route. The two Locations items share
  // one href, so both light on the Locations page — identical hrefs
  // cannot be separated (see the header comment).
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
    <div className="syssh-shell">
      <aside className="syssh-side">
        <div className="syssh-side-title">System</div>
        {NAV.map((item) => (
          <Link
            key={item.href + item.label}
            href={item.href}
            data-tip={item.tip}
            className={`syssh-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="syssh-body">{children}</div>
    </div>
  );
}

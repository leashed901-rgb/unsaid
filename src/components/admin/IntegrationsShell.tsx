"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./integrations-shell.css";

/**
 * Integrations module frame — the fixed-sidebar layout for the
 * Integrations section (owner layout law, 2026-10-30), built on
 * the Accounting module's finished pattern exactly as the Orders,
 * CRM, Support Desk, Ecommerce, Website, Analytics, System,
 * Admin Users and Trust & Safety module frames applied it: a
 * sticky sidebar + a scrolling content column. It replaces the
 * horizontal Subnav the integrations pages used to render above
 * their content, so Integrations navigates the same way every
 * other module does. The sidebar carries the nav-tree
 * Integrations section verbatim — labels, hrefs and tree order
 * from src/lib/admin/nav-tree.ts; the pages themselves are
 * unchanged apart from dropping their Subnav strip (their own
 * .fabric-page-head title bar is made sticky by
 * integrations-shell.css, never duplicated). Rendered by
 * src/app/admin/integrations/layout.tsx, so every Integrations
 * route renders inside it. Item tips reuse the Subnav strip's
 * wording for the same hrefs (the shell strip is suppressed for
 * this module — see FabricShell), so no explanation is lost
 * with the strip. The Connect a Service wizard keeps its own
 * Subnav under the portals tree (W3's surface) and is not
 * framed here.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/integrations", label: "Overview", tip: "Connection health at a glance — is everything plugged in and working?" },
  { href: "/admin/integrations/connections", label: "Connections & Keys", tip: "Where your secret keys live — Stripe, your suppliers, and your trackers. Paste a key, press Save, done." },
  { href: "/admin/integrations/social", label: "Social Accounts", tip: "Connect your Facebook, Instagram, TikTok and other accounts so posts can go out for you." },
  { href: "/admin/integrations/calendar", label: "Scheduling Calendar", tip: "Social posts you've scheduled, shown on a calendar, with what's still waiting to go out." },
  { href: "/admin/integrations/share", label: "Share a Product", tip: "Pick a product and turn it into a social post in a few clicks." },
  { href: "/admin/integrations/partners", label: "Partner Portals", tip: "Other websites that can receive your product shares and feeds." },
];

export default function IntegrationsShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/integrations/share/[id]
  // lights up Share a Product (not Overview), while the Overview
  // itself lights only on its own href.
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
    <div className="intg-shell">
      <aside className="intg-side">
        <div className="intg-side-title">Integrations</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`intg-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="intg-body">{children}</div>
    </div>
  );
}

"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./analytics-shell.css";

/**
 * Analytics & Reports module frame — the fixed-sidebar layout for
 * the Analytics section (owner layout law, 2026-10-30), built on the
 * Accounting module's finished pattern exactly as the Orders, CRM,
 * Support Desk, Ecommerce and Website module frames
 * (components/admin/OrdersShell, CrmShell, SupportShell,
 * EcommerceShell, WebsiteShell) applied it: a sticky sidebar + a
 * scrolling content column. The sidebar carries the nav-tree
 * Analytics & Reports section verbatim — labels, hrefs and tree
 * order from src/lib/admin/nav-tree.ts; the pages themselves are
 * unchanged (their own shared PageHead title bar, .adm-page-head, is
 * made sticky by analytics-shell.css, never duplicated). Rendered by
 * src/app/admin/analytics/layout.tsx, so every Analytics route
 * renders inside it: Dashboard and Reports Explorer. Item tips: the
 * shell strip carries no HREF_TIPS wording for either href, so the
 * tips use each page's own plain language — the Dashboard page's own
 * subtitle, and the wording of the Dashboard's own Reports Explorer
 * button — as the Support Desk and Website frames did for their
 * untipped items (the strip is suppressed for this module — see
 * FabricShell).
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/analytics", label: "Dashboard", tip: "The store's numbers from live records — orders, customers, accounts, carts, inventory and support." },
  { href: "/admin/analytics/explorer", label: "Reports Explorer", tip: "Pick a measure and a number of days, and see it day by day, with a spreadsheet download." },
];

export default function AnalyticsShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/analytics/explorer lights up
  // Reports Explorer (not Dashboard), even though Dashboard's href
  // prefixes every Analytics route.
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
    <div className="anash-shell">
      <aside className="anash-side">
        <div className="anash-side-title">Analytics & Reports</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`anash-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="anash-body">{children}</div>
    </div>
  );
}

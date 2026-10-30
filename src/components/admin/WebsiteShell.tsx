"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./website-shell.css";

/**
 * Website module frame — the fixed-sidebar layout for the Website
 * section (owner layout law, 2026-10-30), built on the Accounting
 * module's finished pattern exactly as the Orders, CRM, Support Desk
 * and Ecommerce module frames (components/admin/OrdersShell,
 * CrmShell, SupportShell, EcommerceShell) applied it: a sticky
 * sidebar + a scrolling content column. The sidebar carries the
 * nav-tree Website section verbatim — labels, hrefs and tree order
 * from src/lib/admin/nav-tree.ts; the pages themselves are unchanged
 * (their own shared PageHead title bar, .adm-page-head, is made
 * sticky by website-shell.css, never duplicated). Rendered by
 * src/app/admin/website/layout.tsx, so every Website route renders
 * inside it: Website Settings, Website Analytics, and CMS
 * Management. Item tips: CMS Management matches the shell strip's
 * wording for the same href (the strip is suppressed for this
 * module — see FabricShell), so no explanation is lost with the
 * strip; the other two hrefs carry no strip tip of their own, so
 * theirs describe the page itself, as the Support Desk frame did
 * for its untipped items.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/website", label: "Website Settings", tip: "Your shop's identity on the web — domain, search-result wording, privacy copy, and payments." },
  { href: "/admin/website/analytics", label: "Website Analytics", tip: "How the shop is doing — accounts, newsletter signups, carts, and orders, counted from real records." },
  { href: "/admin/website/cms", label: "CMS Management", tip: "Edit the words and pictures on your shop's pages." },
];

export default function WebsiteShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/website/cms lights up CMS
  // Management (not Website Settings), even though Website
  // Settings' href prefixes every Website route.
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
    <div className="websh-shell">
      <aside className="websh-side">
        <div className="websh-side-title">Website</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`websh-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="websh-body">{children}</div>
    </div>
  );
}

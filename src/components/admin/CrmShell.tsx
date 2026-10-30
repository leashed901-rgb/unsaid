"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./crm-shell.css";

/**
 * CRM module frame — the fixed-sidebar layout for the CRM section
 * (owner layout law, 2026-10-30), built on the Accounting module's
 * finished pattern (.acct-shell / .acct-side) exactly as the Orders
 * module frame (components/admin/OrdersShell) applied it: a sticky
 * sidebar + a scrolling content column. The sidebar carries the
 * nav-tree CRM section verbatim — labels, hrefs and tree order from
 * src/lib/admin/nav-tree.ts; the pages themselves are unchanged
 * (their own .crm-head title bar is made sticky by crm-shell.css,
 * never duplicated). Rendered by src/app/admin/crm/layout.tsx, so
 * every CRM route renders inside it: customers list + profile,
 * segments + detail, leads, automations, dedupe, search, templates.
 * Item tips match the shell strip's wording for the same hrefs (the
 * strip is suppressed for this module — see FabricShell), so no
 * explanation is lost with the strip. (Global Search has no strip
 * tip of its own; its tip is CrmNav's wording for the same page.)
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/crm", label: "Customers", tip: "Your full customer list, with the totals on top." },
  { href: "/admin/crm/segments", label: "Customer Segments", tip: "Groups of customers, like “VIPs” or “hasn't ordered in a while”." },
  { href: "/admin/crm/leads", label: "Leads", tip: "People who showed interest but haven't bought yet." },
  { href: "/admin/crm/automations", label: "Automations", tip: "Messages and tasks that run by themselves — like a thank-you email after an order." },
  { href: "/admin/crm/dedupe", label: "Customer Data Management", tip: "Tidy-up tools — find and merge customers who appear twice." },
  { href: "/admin/crm/search", label: "Global Search", tip: "One search box for everything — customers, orders, payments, invoices, documents, and messages." },
];

export default function CrmShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/crm/segments lights up
  // Customer Segments (not Customers), while a customer profile
  // (/admin/crm/customers/[id]) or Message templates lights up
  // Customers — the only nav item whose href prefixes them.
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
    <div className="crmsh-shell">
      <aside className="crmsh-side">
        <div className="crmsh-side-title">CRM</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`crmsh-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="crmsh-body">{children}</div>
    </div>
  );
}

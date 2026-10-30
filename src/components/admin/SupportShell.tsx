"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./support-shell.css";

/**
 * Support Desk module frame — the fixed-sidebar layout for the
 * Support Desk section (owner layout law, 2026-10-30), built on the
 * Accounting module's finished pattern exactly as the Orders and CRM
 * module frames (components/admin/OrdersShell, CrmShell) applied it:
 * a sticky sidebar + a scrolling content column. The sidebar carries
 * the nav-tree Support Desk section verbatim — labels, hrefs and
 * tree order from src/lib/admin/nav-tree.ts; the pages themselves
 * are unchanged (their own .fabric-page-head title bar is made
 * sticky by support-shell.css, never duplicated). Rendered by
 * src/app/admin/support/layout.tsx, so every Support Desk route
 * renders inside it: the ticket queue, ticket detail, reporting,
 * operations, configuration, and notifications. Item tips match the
 * shell strip's wording for the same hrefs (the strip is suppressed
 * for this module — see FabricShell), so no explanation is lost
 * with the strip; Operations and My Notifications had no strip tip,
 * so theirs describe the page itself. The tree carries two labels
 * on /admin/support (Ticket Queue and Action Approvals — approvals
 * are worked from the queue and each ticket), so both render and
 * both light on the queue, exactly as the tree says.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/support", label: "Ticket Queue", tip: "Customer help requests waiting for an answer." },
  { href: "/admin/support/reporting", label: "Reporting", tip: "How the support desk is doing — answer times and solved tickets." },
  { href: "/admin/support/ops", label: "Operations", tip: "Queue health — open, unassigned, and urgent tickets at a glance." },
  { href: "/admin/support/config", label: "Configuration", tip: "How the support desk is set up — departments, teams, and rules." },
  { href: "/admin/support", label: "Action Approvals", tip: "Money actions on tickets that are waiting for an approver." },
  { href: "/admin/support/notifications", label: "My Notifications", tip: "Ticket updates addressed to you." },
];

export default function SupportShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/support/reporting lights up
  // Reporting (not Ticket Queue), while a ticket detail page
  // (/admin/support/[id]) lights up Ticket Queue — the nav item
  // whose href prefixes it (and Action Approvals, which shares
  // that href in the tree).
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
    <div className="sup-shell">
      <aside className="sup-side">
        <div className="sup-side-title">Support Desk</div>
        {NAV.map((item) => (
          <Link
            key={item.href + item.label}
            href={item.href}
            data-tip={item.tip}
            className={`sup-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="sup-body">{children}</div>
    </div>
  );
}

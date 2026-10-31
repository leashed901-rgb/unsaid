"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./trust-shell.css";

/**
 * Trust & Safety module frame — the fixed-sidebar layout for the
 * Trust & Safety section (owner layout law, 2026-10-30), built on
 * the Accounting module's finished pattern exactly as the Orders,
 * CRM, Support Desk, Ecommerce, Website, Analytics, System and
 * Admin Users module frames applied it: a sticky sidebar + a
 * scrolling content column. It replaces the horizontal SubNav the
 * trust layout used to render above every page, so Trust & Safety
 * navigates the same way every other module does. The sidebar
 * carries the nav-tree Trust & Safety section verbatim — labels,
 * hrefs and tree order from src/lib/admin/nav-tree.ts; the pages
 * themselves are unchanged (their own .fabric-page-head title bar
 * is made sticky by trust-shell.css, never duplicated). Rendered
 * by src/app/admin/trust/layout.tsx, so every Trust & Safety
 * route renders inside it. Item tips use each page's own plain
 * language (the shell strip carries no HREF_TIPS wording for
 * these hrefs), and the strip is suppressed for this module —
 * see FabricShell — so no explanation is lost with the strip.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/trust", label: "Overview", tip: "Verification, risk, disputes, fraud, policy, compliance, and moderation — one desk, full audit trail." },
  { href: "/admin/sellers", label: "Sellers", tip: "Your marketplace sellers — manage accounts, review applications, and monitor performance." },
  { href: "/admin/sellers/review-queue", label: "Seller Review Queue", tip: "New seller applications waiting for approval." },
  { href: "/admin/sellers/verification", label: "Seller Verification", tip: "Identity and business verification for active sellers." },
  { href: "/admin/listings", label: "Listings", tip: "Products listed on your marketplace by sellers — review and manage." },
  { href: "/admin/trust/verification", label: "Identity & Business Verification", tip: "Identity and business checks waiting for a reviewer's decision." },
  { href: "/admin/trust/risk", label: "Customer & Seller Risk", tip: "Open violations and risk signals, by customer and by listing." },
  { href: "/admin/trust/disputes", label: "Disputes & Chargebacks", tip: "Open chargeback tickets and what to do with each one." },
  { href: "/admin/trust/fraud", label: "Fraud Review", tip: "Open investigations — fraud review, one case at a time." },
  { href: "/admin/trust/policies", label: "Policy Management", tip: "The store's safety policies, kept in one place." },
  { href: "/admin/trust/compliance", label: "Compliance Documents", tip: "DMCA notices and compliance documents in flight." },
  { href: "/admin/trust/moderation", label: "Moderation", tip: "The moderation queue — supplier products held for review." },
  { href: "/admin/trust/appeals", label: "Appeals", tip: "Appeals waiting on a decision." },
  { href: "/admin/trust/audit", label: "Audit Log", tip: "Every trust decision, on the record." },
];

export default function TrustShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/trust/fraud lights up Fraud
  // Review (not the Overview), while a trust detail page nests
  // under the Overview — the only nav item whose href prefixes it.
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
    <div className="tst-shell">
      <aside className="tst-side">
        <div className="tst-side-title">Trust & Safety</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`tst-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="tst-body">{children}</div>
    </div>
  );
}

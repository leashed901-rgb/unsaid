"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./ecommerce-shell.css";

/**
 * Ecommerce module frame — the fixed-sidebar layout for the
 * Ecommerce section (owner layout law, 2026-10-30), built on the
 * Accounting module's finished pattern exactly as the Orders, CRM
 * and Support Desk module frames (components/admin/OrdersShell,
 * CrmShell, SupportShell) applied it: a sticky sidebar + a scrolling
 * content column. The sidebar carries the nav-tree Ecommerce section
 * verbatim — labels, hrefs and tree order from
 * src/lib/admin/nav-tree.ts; the pages themselves are unchanged
 * (their own shared PageHead title bar, .adm-page-head, is made
 * sticky by ecommerce-shell.css, never duplicated). Rendered by
 * src/app/admin/ecommerce/layout.tsx, so every Ecommerce route
 * renders inside it: the overview, collections, publishing, orders,
 * shipping, taxes, and returns. The Ecommerce hrefs carry no
 * HREF_TIPS entries in the shell, so the item tips are the module
 * overview page's own plain-language wording for the same pages,
 * so no explanation is lost with the strip.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/ecommerce", label: "Overview", tip: "The storefront operation at a glance — collections, publishing, orders, shipping, taxes, and returns." },
  { href: "/admin/inventory", label: "Inventory", tip: "How many of each item you have, and where it sits. Fix counts here." },
  { href: "/admin/products", label: "Product Catalog", tip: "Your product list — publish, hide, and edit products." },
  { href: "/admin/ecommerce/collections", label: "Product Collections", tip: "Your collections — the grouped shelves shoppers browse, like gifts for mothers or new babies." },
  { href: "/admin/ecommerce/publishing", label: "Product Publishing", tip: "Put products on sale or take them off, one by one." },
  { href: "/admin/ecommerce/orders", label: "Ecommerce Orders", tip: "The shop's order stream — every order the website has taken." },
  { href: "/admin/ecommerce/shipping", label: "Shipping Settings", tip: "What customers are charged for delivery, and how long it takes." },
  { href: "/admin/ecommerce/taxes", label: "Ecommerce Taxes", tip: "How the shop works out sales tax at checkout." },
  { href: "/admin/ecommerce/returns", label: "Ecommerce Returns", tip: "The returns waiting on you, and the policy shoppers read." },
];

export default function EcommerceShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/ecommerce/collections lights
  // up Product Collections (not Overview), even though Overview's
  // href prefixes every Ecommerce route.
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
    <div className="ecosh-shell">
      <aside className="ecosh-side">
        <div className="ecosh-side-title">Ecommerce</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`ecosh-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="ecosh-body">{children}</div>
    </div>
  );
}

"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./orders-shell.css";

/**
 * Orders module frame — the fixed-sidebar layout for the Orders
 * section (owner layout law, 2026-10-30), built on the Accounting
 * module's finished pattern (.acct-shell / .acct-side): a sticky
 * sidebar + a scrolling content column. The sidebar carries the
 * nav-tree Orders section verbatim — labels, hrefs and tree order
 * from src/lib/admin/nav-tree.ts; the pages themselves are
 * unchanged (their own .fabric-page-head title bar is made sticky
 * by orders-shell.css, never duplicated). Rendered by the
 * layout.tsx of every route directory the section links to:
 * orders, fulfillment, returns, inventory, products, purchasing,
 * shipping. Item tips match the shell strip's wording for the
 * same hrefs (the strip is suppressed for this module — see
 * FabricShell), so no explanation is lost with the strip.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/orders", label: "Orders", tip: "Every order, newest first. Click an order to open it." },
  { href: "/admin/fulfillment", label: "Fulfillment", tip: "The packing queue — orders waiting to be picked, packed, and shipped." },
  { href: "/admin/returns", label: "Returns & Issues", tip: "Items customers sent back, and what to do with each one." },
  { href: "/admin/inventory", label: "Inventory", tip: "How many of each item you have, and where it sits. Fix counts here." },
  { href: "/admin/products", label: "Product Catalog", tip: "Your product list — publish, hide, and edit products." },
  { href: "/admin/purchasing", label: "Purchasing", tip: "Buying stock and supplies from vendors — purchase orders live here." },
  { href: "/admin/shipping", label: "Shipping & Labels", tip: "Shipping labels and tracking numbers for parcels." },
  { href: "/admin/orders/reports", label: "Operations Reporting", tip: "How orders are moving — revenue, delays, and stuck orders." },
];

export default function OrdersShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins: /admin/orders/reports lights up
  // Operations Reporting (not Orders), while an order detail page
  // (/admin/orders/[id]) or Create Order lights up Orders.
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
    <div className="ord-shell">
      <aside className="ord-side">
        <div className="ord-side-title">Orders</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`ord-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="ord-body">{children}</div>
    </div>
  );
}

"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import "./products-shell.css";

/**
 * Products module frame — the fixed-sidebar layout for the
 * Products module, on the Accounting module's finished pattern
 * (the same pattern the Orders frame, .ord-*, was cloned from).
 *
 * Owner navigation model (2026-10-30): the mega menu is a flyout —
 * picking a module enters it, and the sidebar then reveals ONLY
 * that module's children, never a dump of the whole admin. The
 * Products module's pages are the two catalog faces in the owner's
 * tree (src/lib/admin/nav-tree.ts): "Product Catalog"
 * (/admin/products, the Orders section's catalog face) and
 * "Supplier Catalog" (/admin/catalog, the Marketplace section) —
 * so this sidebar carries exactly those two, in tree wording.
 * The pages previously rendered inside OrdersShell, whose sidebar
 * lists the whole Orders section (Orders, Fulfillment, Returns,
 * …) — another module's children on the Products surface.
 *
 * Item tips match the shell strip's wording for the same hrefs
 * (the strip is suppressed for sidebar modules — see FabricShell),
 * so no explanation is lost with the strip.
 */
const NAV: { href: string; label: string; tip: string }[] = [
  { href: "/admin/products", label: "Product Catalog", tip: "Your product list — publish, hide, and edit products." },
  { href: "/admin/catalog", label: "Supplier Catalog", tip: "Every printing supplier's products in one joined list — the same catalog your shop sells from, shelf by shelf." },
];

export default function ProductsShell({ children }: { children: React.ReactNode }) {
  const path = usePathname() ?? "";
  // Longest matching href wins, same rule as the Orders frame.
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
    <div className="prd-shell">
      <aside className="prd-side">
        <div className="prd-side-title">Products</div>
        {NAV.map((item) => (
          <Link
            key={item.href}
            href={item.href}
            data-tip={item.tip}
            className={`prd-side-item${item.href === activeHref ? " active" : ""}`}
          >
            {item.label}
          </Link>
        ))}
      </aside>
      <div className="prd-body">{children}</div>
    </div>
  );
}

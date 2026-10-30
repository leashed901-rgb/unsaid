import Link from "next/link";
import "./admin.css";

const NAV = [
  { href: "/admin", label: "Dashboard", icon: "▦" },
  { href: "/admin/products", label: "Products", icon: "◫" },
  { href: "/admin/orders", label: "Orders", icon: "▤" },
  { href: "/admin/fulfillment", label: "Fulfillment", icon: "▣" },
  { href: "/admin/returns", label: "Returns", icon: "↩" },
  { href: "/admin/inventory", label: "Inventory", icon: "▦" },
  { href: "/admin/catalog", label: "Catalog", icon: "☰" },
  { href: "/admin/purchasing", label: "Purchasing", icon: "▤" },
  { href: "/admin/shipping", label: "Shipping", icon: "✈" },
  { href: "/admin/orders/reports", label: "Ops Report", icon: "▥" },
  { href: "/admin/customers", label: "Customers", icon: "◐" },
  { href: "/admin/collections", label: "Collections", icon: "▦" },
  { href: "/admin/categories", label: "Categories", icon: "☰" },
  { href: "/admin/studio", label: "Design Studio", icon: "✎" },
];

export default function AdminLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="fabric-admin">
      <header className="fabric-topnav">
        <div className="fabric-brand">
          <div className="fabric-brandmark">U</div>
          <span>UnSaid Admin</span>
        </div>
        <nav className="fabric-nav">
          {NAV.map((item) => (
            <Link key={item.href} href={item.href} className="fabric-nav-item">
              <span className="fabric-nav-icon">{item.icon}</span>
              {item.label}
            </Link>
          ))}
        </nav>
        <div className="fabric-nav-foot">
          <Link href="/" className="fabric-nav-item">← Storefront</Link>
        </div>
      </header>
      <main className="fabric-main">{children}</main>
    </div>
  );
}

import ProductsShell from "@/components/admin/ProductsShell";

/**
 * Products module frame: /admin/products is the Products module's
 * Product Catalog face, so it renders inside the fixed Products
 * sidebar (ProductsShell — the module's own children only, per the
 * owner's navigation model: the mega menu enters a module, the
 * sidebar reveals that module alone). It previously rendered
 * inside OrdersShell, which lists the whole Orders section.
 * This page's contents are unchanged apart from their design
 * unification onto the (portals) Orders/Accounting system.
 */
export default function ProductsLayout({ children }: { children: React.ReactNode }) {
  return <ProductsShell>{children}</ProductsShell>;
}

import ProductsShell from "@/components/admin/ProductsShell";

/**
 * Products module frame: /admin/catalog is the Products module's
 * Supplier Catalog face (the owner's tree, src/lib/admin/nav-tree.ts),
 * so it renders inside the same fixed Products sidebar as
 * /admin/products — the module's own children only, per the owner's
 * navigation model. This page previously rendered with no module
 * sidebar at all, straight in the shell. Its contents are unchanged
 * apart from their design unification onto the (portals)
 * Orders/Accounting system.
 */
export default function CatalogLayout({ children }: { children: React.ReactNode }) {
  return <ProductsShell>{children}</ProductsShell>;
}

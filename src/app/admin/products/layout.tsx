import OrdersShell from "@/components/admin/OrdersShell";

/**
 * Orders module frame: /admin/products is the Orders section's
 * Product Catalog face, so it renders inside the fixed Orders
 * sidebar. (The Catalog group frame from the port map is a later
 * checkpoint; this page's contents are unchanged.)
 */
export default function ProductsLayout({ children }: { children: React.ReactNode }) {
  return <OrdersShell>{children}</OrdersShell>;
}

import OrdersShell from "@/components/admin/OrdersShell";

/** Orders module frame: /admin/inventory renders inside the fixed Orders sidebar. */
export default function InventoryLayout({ children }: { children: React.ReactNode }) {
  return <OrdersShell>{children}</OrdersShell>;
}

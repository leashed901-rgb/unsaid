import OrdersShell from "@/components/admin/OrdersShell";

/**
 * Orders module frame: the fixed Orders sidebar (Accounting
 * pattern) wraps every page under /admin/orders — the orders
 * list, order detail, Create Order, the packing slip, and
 * Operations Reporting (/admin/orders/reports).
 */
export default function OrdersLayout({ children }: { children: React.ReactNode }) {
  return <OrdersShell>{children}</OrdersShell>;
}

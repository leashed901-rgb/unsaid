import OrdersShell from "@/components/admin/OrdersShell";

/** Orders module frame: /admin/shipping renders inside the fixed Orders sidebar. */
export default function ShippingLayout({ children }: { children: React.ReactNode }) {
  return <OrdersShell>{children}</OrdersShell>;
}

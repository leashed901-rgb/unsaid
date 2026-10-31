import OrdersShell from "@/components/admin/OrdersShell";

/** Orders module frame: /admin/fulfillment renders inside the fixed Orders sidebar. */
export default function FulfillmentLayout({ children }: { children: React.ReactNode }) {
  return <OrdersShell>{children}</OrdersShell>;
}

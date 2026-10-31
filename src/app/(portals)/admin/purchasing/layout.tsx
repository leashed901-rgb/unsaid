import OrdersShell from "@/components/admin/OrdersShell";

/** Orders module frame: /admin/purchasing renders inside the fixed Orders sidebar. */
export default function PurchasingLayout({ children }: { children: React.ReactNode }) {
  return <OrdersShell>{children}</OrdersShell>;
}

import { redirect } from "next/navigation";

// /admin — the admin OS is route-based now. Send visitors to the dashboard;
// its layout handles the auth gate (unauthenticated → /admin-login).
// (Same pattern as the source admin. The native Fabric dashboard that used
// to render here read the dead `orders` ledger — 21 rows / $911.76 against
// the real erp_orders 49 / $5,294.70 — and is retired with this redirect,
// 2026-10-31.)
export default function AdminIndexPage() {
  redirect("/admin/dashboard");
}

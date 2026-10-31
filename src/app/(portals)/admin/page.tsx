import { redirect } from "next/navigation";

// /admin — redirect to the dashboard module.
// The layout handles the auth gate (unauthenticated → /admin-login).
export default function AdminIndexPage() {
  redirect("/admin/dashboard");
}

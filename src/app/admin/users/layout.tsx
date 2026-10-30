import AdminUsersShell from "@/components/admin/AdminUsersShell";

/**
 * Admin Users module frame: the fixed Admin Users sidebar
 * (Accounting pattern, via AdminUsersShell — the same treatment
 * the Orders, CRM, Support Desk, Ecommerce, Website, Analytics
 * and System modules shipped with) wraps every page under
 * /admin/users: Users, Roles & Permissions, Customer Portal
 * Accounts, Pending Invitations, and the per-person staff detail
 * route (/admin/users/[id]), which the sidebar lights as Users.
 * (The System tree section's "Users & Access" child also points
 * at /admin/users — it links across to this module's frame; see
 * AdminUsersShell.)
 */
export default function AdminUsersLayout({ children }: { children: React.ReactNode }) {
  return <AdminUsersShell>{children}</AdminUsersShell>;
}

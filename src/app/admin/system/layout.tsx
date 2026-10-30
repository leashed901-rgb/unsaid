import SystemShell from "@/components/admin/SystemShell";

/**
 * System module frame: the fixed System sidebar (Accounting
 * pattern, via SystemShell — the same treatment the Orders, CRM,
 * Support Desk, Ecommerce, Website and Analytics modules shipped
 * with) wraps every page under /admin/system: System Overview,
 * Organization, Locations & Branches, Brand & Identity, Operations
 * Settings, Document Center, Financial Settings, Integrations,
 * System Health, Audit & Data Governance and Security & 2FA.
 * (The System tree section's "Users & Access" child points at
 * /admin/users — the Admin Users section's home — so that route
 * keeps its own module's frame, or lack of one; see SystemShell.)
 */
export default function SystemLayout({ children }: { children: React.ReactNode }) {
  return <SystemShell>{children}</SystemShell>;
}

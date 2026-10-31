"use client";

import { usePathname } from "next/navigation";
import CrmShell from "@/components/admin/CrmShell";
import OrdersShell from "@/components/admin/OrdersShell";
import SupportShell from "@/components/admin/SupportShell";
import IntegrationsShell from "@/components/admin/IntegrationsShell";
import EcommerceShell from "@/components/admin/EcommerceShell";
import WebsiteShell from "@/components/admin/WebsiteShell";
import AnalyticsShell from "@/components/admin/AnalyticsShell";
import SystemShell from "@/components/admin/SystemShell";
import AdminUsersShell from "@/components/admin/AdminUsersShell";
import TrustShell from "@/components/admin/TrustShell";

// Per-module frame router — the SINGLE source of truth for which
// module sidebar wraps which path (native shell rebuild, 2026-11-01).
// Each shell shows that module's name and ONLY that module's
// children (nav-tree verbatim). Routes that don't match any prefix
// render bare — the FabricShell mega menu is their only navigation.
//
// Routing notes:
//   • /admin/listings belongs to the Marketplace & Trust module per
//     the nav tree (TrustShell), NOT Ecommerce.
//   • /admin/collections is a Design Studio child per the nav tree —
//     the Studio module has no sidebar shell, so it renders bare.
//   • /admin/accounting/* self-frames via its own directory layout
//     (accounting/layout.tsx) — no rule here, or it would double.
const FRAME_RULES: { prefixes: string[]; Shell: React.ComponentType<{ children: React.ReactNode }> }[] = [
  { prefixes: ["/admin/crm", "/admin/customers", "/admin/leads", "/admin/automation"], Shell: CrmShell },
  { prefixes: ["/admin/orders", "/admin/fulfillment", "/admin/returns", "/admin/purchasing", "/admin/shipping"], Shell: OrdersShell },
  { prefixes: ["/admin/products", "/admin/catalog", "/admin/categories", "/admin/brands", "/admin/inventory", "/admin/ecommerce"], Shell: EcommerceShell },
  { prefixes: ["/admin/messages", "/admin/support"], Shell: SupportShell },
  { prefixes: ["/admin/integrations"], Shell: IntegrationsShell },
  { prefixes: ["/admin/website"], Shell: WebsiteShell },
  { prefixes: ["/admin/analytics", "/admin/reports"], Shell: AnalyticsShell },
  { prefixes: ["/admin/trust", "/admin/trust-safety", "/admin/sellers", "/admin/listings"], Shell: TrustShell },
  { prefixes: ["/admin/users", "/admin/staff", "/admin/identity-grants", "/admin/impersonation", "/admin/onboarding", "/admin/profile"], Shell: AdminUsersShell },
  { prefixes: ["/admin/system", "/admin/settings", "/admin/feature-flags", "/admin/audit", "/admin/financial-settings", "/admin/policies"], Shell: SystemShell },
];

export function ModuleFrame({ children }: { children: React.ReactNode }) {
  const pathname = usePathname() ?? "";
  for (const rule of FRAME_RULES) {
    if (rule.prefixes.some((p) => pathname === p || pathname.startsWith(p + "/"))) {
      const Shell = rule.Shell;
      return <Shell>{children}</Shell>;
    }
  }
  return <>{children}</>;
}

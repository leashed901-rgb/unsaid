"use client";

import { usePathname } from "next/navigation";
import CrmShell from "@/components/admin/CrmShell";
import OrdersShell from "@/components/admin/OrdersShell";
import ProductsShell from "@/components/admin/ProductsShell";
import SupportShell from "@/components/admin/SupportShell";
import IntegrationsShell from "@/components/admin/IntegrationsShell";
import EcommerceShell from "@/components/admin/EcommerceShell";
import WebsiteShell from "@/components/admin/WebsiteShell";
import AnalyticsShell from "@/components/admin/AnalyticsShell";
import SystemShell from "@/components/admin/SystemShell";
import AdminUsersShell from "@/components/admin/AdminUsersShell";
import TrustShell from "@/components/admin/TrustShell";

// Per-module frame router — chooses the sidebar shell based on the
// active path prefix. Each shell shows ONLY that module's children.
// Routes that don't match any prefix render bare (no sidebar) — the
// mega menu is their only navigation.
const FRAME_RULES: { prefixes: string[]; Shell: React.ComponentType<{ children: React.ReactNode }> }[] = [
  { prefixes: ["/admin/crm", "/admin/customers", "/admin/leads", "/admin/automation"], Shell: CrmShell },
  { prefixes: ["/admin/orders", "/admin/fulfillment", "/admin/returns", "/admin/purchasing", "/admin/shipping"], Shell: OrdersShell },
  { prefixes: ["/admin/products", "/admin/catalog", "/admin/categories", "/admin/listings", "/admin/brands", "/admin/inventory", "/admin/ecommerce", "/admin/collections"], Shell: EcommerceShell },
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

/**
 * STATIC admin navigation tree for Unsaid — rendered client-side from
 * this file only. NEVER rendered from the database (Sunny's standing
 * rule: DB-rendered sidebars caused multi-day outages at AAPAWZ).
 *
 * One-to-one mapping of the AAPAWZ Admin Center tree, adapted for a
 * print-on-demand business: appointments, pets, grooming, learn, seller
 * portal, affiliate and advertising branches are removed; "Marketplace"
 * is the management tooling for Unsaid's own storefront (listings,
 * orders, fulfillment, payments, returns, analytics, settings).
 *
 * `module` ties a section to the permissions matrix (modules.ts): the
 * shell hides sections the signed-in user has no grant for. Sections
 * without a module are always visible to any admin.
 */
import type { ModuleCode } from "./modules";

export interface AdminNavItem {
  label: string;
  href: string;
}

export interface AdminNavSection {
  id: string;
  label: string;
  icon: string; // lucide icon key, resolved in the sidebar component
  module?: ModuleCode;
  href?: string; // section landing (when it has no children)
  children?: AdminNavItem[];
}

export const ADMIN_NAV_TREE: AdminNavSection[] = [
  { id: "dashboard", label: "Dashboard", icon: "LayoutGrid", href: "/admin" },
  {
    id: "studio",
    label: "Design Studio",
    icon: "Palette",
    module: "studio",
    children: [
      { label: "Studio", href: "/admin/studio" },
      { label: "Collection Builder", href: "/admin/studio/collection-builder" },
      { label: "Designs", href: "/admin/designs" },
      { label: "Collections", href: "/admin/collections" },
    ],
  },
  {
    id: "crm",
    label: "CRM",
    icon: "Users",
    module: "crm",
    children: [
      { label: "Customer Overview", href: "/admin/crm" },
      { label: "Customers", href: "/admin/crm/customers" },
      { label: "Customer Segments", href: "/admin/crm/segments" },
      { label: "Leads", href: "/admin/crm/leads" },
      { label: "Automations", href: "/admin/crm/automations" },
      { label: "Customer Data Management", href: "/admin/crm/data" },
      { label: "Global Search", href: "/admin/crm/search" },
    ],
  },
  {
    id: "orders",
    label: "Orders",
    icon: "Package",
    module: "orders",
    children: [
      { label: "Orders", href: "/admin/orders" },
      { label: "Fulfillment", href: "/admin/orders/fulfillment" },
      { label: "Returns & Issues", href: "/admin/returns" },
      { label: "Inventory", href: "/admin/inventory" },
      { label: "Product Catalog", href: "/admin/products" },
      { label: "Purchasing", href: "/admin/purchasing" },
      { label: "Shipping & Labels", href: "/admin/shipping" },
      { label: "Operations Reporting", href: "/admin/orders/reporting" },
    ],
  },
  {
    id: "accounting",
    label: "Accounting",
    icon: "Landmark",
    module: "accounting",
    children: [
      { label: "Dashboard", href: "/admin/accounting" },
      { label: "Books", href: "/admin/accounting/books" },
      { label: "Sales", href: "/admin/accounting/sales" },
      { label: "Invoices", href: "/admin/accounting/invoices" },
      { label: "Deposits", href: "/admin/accounting/deposits" },
      { label: "Payments", href: "/admin/accounting/payments" },
      { label: "Refunds & Disputes", href: "/admin/accounting/refunds" },
      { label: "Gift Cards & Store Credit", href: "/admin/accounting/gift-cards" },
      { label: "Purchases", href: "/admin/accounting/purchases" },
      { label: "Banking", href: "/admin/accounting/banking" },
      { label: "Taxes", href: "/admin/accounting/taxes" },
      { label: "Financial Reports", href: "/admin/accounting/reports" },
    ],
  },
  {
    id: "marketplace",
    label: "Marketplace",
    icon: "Store",
    module: "catalog",
    children: [
      { label: "Marketplace Orders", href: "/admin/orders" },
      { label: "Marketplace Listings", href: "/admin/products" },
      { label: "Marketplace Fulfillment", href: "/admin/orders/fulfillment" },
      { label: "Marketplace Payments", href: "/admin/accounting/payments" },
      { label: "Marketplace Returns", href: "/admin/returns" },
      { label: "Marketplace Analytics", href: "/admin/analytics" },
      { label: "Marketplace Settings", href: "/admin/ecommerce" },
    ],
  },
  {
    id: "trust-safety",
    label: "Trust & Safety",
    icon: "ShieldCheck",
    module: "trust_safety",
    children: [
      { label: "Identity & Business Verification", href: "/admin/trust-safety" },
      { label: "Customer & Seller Risk", href: "/admin/trust-safety/risk" },
      { label: "Disputes & Chargebacks", href: "/admin/trust-safety/disputes" },
      { label: "Fraud Review", href: "/admin/trust-safety/fraud" },
      { label: "Policy Management", href: "/admin/trust-safety/policies" },
      { label: "Compliance Documents", href: "/admin/trust-safety/compliance" },
      { label: "Moderation", href: "/admin/trust-safety/moderation" },
      { label: "Trust & Safety Audit Log", href: "/admin/trust-safety/audit" },
    ],
  },
  {
    id: "support",
    label: "Support Desk",
    icon: "LifeBuoy",
    module: "support",
    children: [
      { label: "Ticket Queue", href: "/admin/support" },
      { label: "Reporting", href: "/admin/support/reporting" },
      { label: "Operations", href: "/admin/support/operations" },
      { label: "Configuration", href: "/admin/support/configuration" },
      { label: "Action Approvals", href: "/admin/support/approvals" },
      { label: "My Notifications", href: "/admin/support/notifications" },
    ],
  },
  {
    id: "analytics",
    label: "Analytics & Reports",
    icon: "BarChart3",
    module: "analytics",
    children: [
      { label: "Dashboard", href: "/admin/analytics" },
      { label: "Reports Explorer", href: "/admin/analytics/explorer" },
    ],
  },
  {
    id: "ecommerce",
    label: "Ecommerce",
    icon: "ShoppingBag",
    module: "ecommerce",
    children: [
      { label: "Overview", href: "/admin/ecommerce" },
      { label: "Product Collections", href: "/admin/ecommerce/collections" },
      { label: "Product Publishing", href: "/admin/ecommerce/publishing" },
      { label: "Ecommerce Orders", href: "/admin/ecommerce/orders" },
      { label: "Shipping Settings", href: "/admin/ecommerce/shipping" },
      { label: "Ecommerce Taxes", href: "/admin/ecommerce/taxes" },
      { label: "Ecommerce Returns", href: "/admin/ecommerce/returns" },
    ],
  },
  {
    id: "website",
    label: "Website",
    icon: "Globe",
    module: "website",
    children: [
      { label: "Website Settings", href: "/admin/website" },
      { label: "Website Analytics", href: "/admin/website/analytics" },
      { label: "CMS Management", href: "/admin/website/cms" },
    ],
  },
  {
    id: "admin-users",
    label: "Admin Users",
    icon: "UserCog",
    module: "administration",
    children: [
      { label: "Users", href: "/admin/users" },
      { label: "Roles & Permissions", href: "/admin/users/roles" },
      { label: "Customer Portal Accounts", href: "/admin/users/portal-accounts" },
      { label: "Pending Invitations", href: "/admin/users/invitations" },
    ],
  },
  {
    id: "system",
    label: "System",
    icon: "Settings",
    module: "administration",
    children: [
      { label: "System Overview", href: "/admin/system" },
      { label: "Organization", href: "/admin/system/organization" },
      { label: "Locations & Branches", href: "/admin/system/locations" },
      { label: "Brand & Identity", href: "/admin/system/brand" },
      { label: "Users & Access", href: "/admin/users" },
      { label: "Operations Settings", href: "/admin/system/operations" },
      { label: "Document Center", href: "/admin/system/documents" },
      { label: "Location Management", href: "/admin/system/locations" },
      { label: "Financial Settings", href: "/admin/system/financial-settings" },
      { label: "Integrations", href: "/admin/system/integrations" },
      { label: "System Health", href: "/admin/system/health" },
      { label: "Audit & Data Governance", href: "/admin/system/audit" },
      { label: "Security & 2FA", href: "/admin/system/security" },
    ],
  },
];

/** Every href the tree points at — used by the completeness sweep. */
export function allNavHrefs(): string[] {
  const out: string[] = [];
  for (const s of ADMIN_NAV_TREE) {
    if (s.href) out.push(s.href);
    for (const c of s.children ?? []) out.push(c.href);
  }
  return [...new Set(out)];
}

/**
 * STATIC admin navigation tree for Unsaid — rendered client-side from
 * this file only. NEVER rendered from the database (Sunny's standing
 * rule: DB-rendered sidebars caused multi-day outages at AAPAWZ).
 *
 * One-to-one mapping of the AAPAWZ Admin Center tree, adapted for a
 * print-on-demand business: appointments, pets, grooming, learn, seller
 * portal and affiliate branches are removed; "Marketplace"
 * is the management tooling for Unsaid's own storefront (listings,
 * orders, fulfillment, payments, returns, analytics, settings).
 * Advertising returned under the AAPawZ replication program
 * (2026-10-30): the Ad Center transplants in its own checkpoint; the
 * "ads" section below is its door card, pointing at /advertise.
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
      { label: "Designs", href: "/admin/studio" },
      { label: "Collections", href: "/admin/collections" },
    ],
  },
  {
    id: "crm",
    label: "CRM",
    icon: "Users",
    module: "crm",
    children: [
      { label: "Customers", href: "/admin/customers" },
      { label: "Customer Segments", href: "/admin/crm/segments" },
      { label: "Leads", href: "/admin/crm/leads" },
      { label: "Automations", href: "/admin/crm/automations" },
      { label: "Customer Data Management", href: "/admin/crm/dedupe" },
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
      { label: "Fulfillment", href: "/admin/fulfillment" },
      { label: "Returns & Issues", href: "/admin/returns" },
      { label: "Inventory", href: "/admin/inventory" },
      { label: "Product Catalog", href: "/admin/products" },
      { label: "Purchasing", href: "/admin/purchasing" },
      { label: "Shipping & Labels", href: "/admin/shipping" },
      { label: "Operations Reporting", href: "/admin/orders/reports" },
    ],
  },
  { id: "inventory", label: "Inventory", icon: "Boxes", module: "inventory", href: "/admin/inventory" },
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
      { label: "Financial Reports", href: "/admin/accounting/reports/trial-balance" },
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
      { label: "Supplier Catalog", href: "/admin/catalog" },
      { label: "Marketplace Fulfillment", href: "/admin/fulfillment" },
      { label: "Marketplace Payments", href: "/admin/accounting/payments" },
      { label: "Marketplace Returns", href: "/admin/returns" },
      { label: "Marketplace Analytics", href: "/admin/analytics" },
      { label: "Marketplace Settings", href: "/admin/ecommerce" },
    ],
  },
  // Ad Center door (replication program, 2026-10-30). The card leads
  // to /advertise — the advertiser sign-in door into the Ad Center
  // portal (/ads), whose interior lands with the Ad Center transplant
  // checkpoint. No `module`: there is no ads grant code in the
  // permissions matrix yet, so like Dashboard and Help Center this
  // section is visible to any admin.
  { id: "ads", label: "Ad Center", icon: "Megaphone", href: "/advertise" },
  {
    id: "trust-safety",
    label: "Trust & Safety",
    icon: "ShieldCheck",
    module: "trust_safety",
    children: [
      { label: "Trust & Safety Overview", href: "/admin/trust" },
      { label: "Identity & Business Verification", href: "/admin/trust/verification" },
      { label: "Customer & Seller Risk", href: "/admin/trust/risk" },
      { label: "Disputes & Chargebacks", href: "/admin/trust/disputes" },
      { label: "Fraud Review", href: "/admin/trust/fraud" },
      { label: "Policy Management", href: "/admin/trust/policies" },
      { label: "Compliance Documents", href: "/admin/trust/compliance" },
      { label: "Moderation", href: "/admin/trust/moderation" },
      { label: "Appeals", href: "/admin/trust/appeals" },
      { label: "Trust & Safety Audit Log", href: "/admin/trust/audit" },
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
      { label: "Operations", href: "/admin/support/ops" },
      { label: "Configuration", href: "/admin/support/config" },
      { label: "Action Approvals", href: "/admin/support" },
      { label: "My Notifications", href: "/admin/support/notifications" },
    ],
  },
  {
    id: "integrations",
    label: "Integrations",
    icon: "Globe",
    module: "integrations",
    children: [
      { label: "Overview", href: "/admin/integrations" },
      { label: "Connections & Keys", href: "/admin/integrations/connections" },
      { label: "Social Accounts", href: "/admin/integrations/social" },
      { label: "Scheduling Calendar", href: "/admin/integrations/calendar" },
      { label: "Share a Product", href: "/admin/integrations/share" },
      { label: "Partner Portals", href: "/admin/integrations/partners" },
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
  // No module code: the Help Center is visible to every signed-in
  // admin, always. Plain-language guides for the whole admin.
  { id: "help", label: "Help Center", icon: "CircleHelp", href: "/admin/help" },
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

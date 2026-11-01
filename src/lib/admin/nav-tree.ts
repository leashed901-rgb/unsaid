/**
 * STATIC admin navigation tree for Unsaid — rendered client-side from
 * this file only. NEVER rendered from the database (Sunny's standing
 * rule: DB-rendered sidebars caused multi-day outages at UnSaid Memories).
 *
 * One-to-one mapping of the UnSaid Memories Admin Center tree, adapted for a
 * print-on-demand business: appointments, pets, grooming, learn, seller
 * portal and affiliate branches are removed; "Marketplace"
 * is the management tooling for Unsaid's own storefront (listings,
 * orders, fulfillment, payments, returns, analytics, settings).
 * Advertising returned under the UnSaid Memories replication program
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
      { label: "Leads", href: "/admin/leads" },
      { label: "Automations", href: "/admin/automation" },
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
      { label: "Purchasing", href: "/admin/purchasing" },
      { label: "Shipping & Labels", href: "/admin/shipping" },
      { label: "Operations Reporting", href: "/admin/orders/reports" },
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
      { label: "Financial Reports", href: "/admin/accounting/reports/trial-balance" },
    ],
  },
  // Ad Center — the advertiser portal (/ads). Brought into the admin
  // sidebar as a module with its key surfaces as children, so it is
  // navigable from the admin chrome like every other module (not an
  // isolated leaf that bounces out to a standalone portal).
  {
    id: "ads",
    label: "Ad Center",
    icon: "Megaphone",
    href: "/ads/dashboard",
    children: [
      { label: "Dashboard", href: "/ads/dashboard" },
      { label: "Campaigns", href: "/ads/ads-manager/campaigns" },
      { label: "Ad Groups", href: "/ads/ads-manager/ad-groups" },
      { label: "Ads", href: "/ads/ads-manager/ads" },
      { label: "Audiences", href: "/ads/audiences" },
      { label: "Creatives", href: "/ads/creatives/library" },
      { label: "Analytics", href: "/ads/analytics" },
      { label: "Catalog Manager", href: "/ads/catalog" },
      { label: "Billing", href: "/ads/billing" },
      { label: "Account", href: "/ads/account" },
    ],
  },
  {
    id: "trust-safety",
    label: "Marketplace & Trust",
    icon: "ShieldCheck",
    module: "trust_safety",
    children: [
      { label: "Overview", href: "/admin/trust" },
      { label: "Sellers", href: "/admin/sellers" },
      { label: "Seller Review Queue", href: "/admin/sellers/review-queue" },
      { label: "Seller Verification", href: "/admin/sellers/verification" },
      { label: "Listings", href: "/admin/listings" },
      { label: "Identity & Business Verification", href: "/admin/trust/verification" },
      { label: "Customer & Seller Risk", href: "/admin/trust/risk" },
      { label: "Disputes & Chargebacks", href: "/admin/trust/disputes" },
      { label: "Fraud Review", href: "/admin/trust/fraud" },
      { label: "Policy Management", href: "/admin/trust/policies" },
      { label: "Compliance Documents", href: "/admin/trust/compliance" },
      { label: "Moderation", href: "/admin/trust/moderation" },
      { label: "Appeals", href: "/admin/trust/appeals" },
      { label: "Audit Log", href: "/admin/trust/audit" },
    ],
  },
  {
    id: "social",
    label: "Social",
    icon: "Share2",
    module: "social",
    children: [
      { label: "Publishing Studio", href: "/admin/social" },
      { label: "Create Post", href: "/admin/social?view=create" },
      { label: "Content Calendar", href: "/admin/social?view=calendar" },
      { label: "Content Library", href: "/admin/social?view=library" },
      { label: "Publishing Queue", href: "/admin/social?view=queue" },
      { label: "Connected Channels", href: "/admin/social?view=channels" },
      { label: "Performance", href: "/admin/social?view=performance" },
      { label: "Oversight", href: "/admin/social/oversight" },
    ],
  },
  {
    id: "support",
    label: "Support Desk",
    icon: "LifeBuoy",
    module: "support",
    children: [
      { label: "Dashboard", href: "/admin/support" },
      { label: "Agent Workspace", href: "/admin/support/workspace" },
      { label: "Queues & Workload", href: "/admin/support/queues" },
      { label: "Customers", href: "/admin/support/customers" },
      { label: "Analytics & Reports", href: "/admin/support/analytics" },
      { label: "Knowledge Base", href: "/admin/support/knowledge" },
      { label: "Automations", href: "/admin/support/automations" },
      { label: "Teams & Routing", href: "/admin/support/teams" },
      { label: "SLA Policies", href: "/admin/support/sla" },
      { label: "Ticket Forms", href: "/admin/support/forms" },
      { label: "Channels & Voice", href: "/admin/support/channels" },
      { label: "Administration", href: "/admin/support/config" },
      { label: "My Notifications", href: "/admin/support/notifications" },
      { label: "My Profile & Status", href: "/admin/support/profile" },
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
    label: "Ecommerce & Inventory",
    icon: "ShoppingBag",
    module: "ecommerce",
    children: [
      { label: "Overview", href: "/admin/ecommerce" },
      { label: "Inventory", href: "/admin/inventory" },
      { label: "Product Catalog", href: "/admin/products" },
      { label: "Product Collections", href: "/admin/ecommerce/collections" },
      { label: "Product Publishing", href: "/admin/ecommerce/publishing" },
      { label: "Shipping Settings", href: "/admin/ecommerce/shipping" },
      { label: "Taxes", href: "/admin/ecommerce/taxes" },
      { label: "Returns", href: "/admin/ecommerce/returns" },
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
    label: "Admin Users & Settings",
    icon: "UserCog",
    module: "administration",
    children: [
      { label: "Users", href: "/admin/users" },
      { label: "Staff", href: "/admin/staff" },
      { label: "Roles & Permissions", href: "/admin/users/roles" },
      { label: "Portal Accounts", href: "/admin/users/portal-accounts" },
      { label: "Pending Invitations", href: "/admin/users/invitations" },
      { label: "Organization", href: "/admin/system/organization" },
      { label: "Locations & Branches", href: "/admin/system/locations" },
      { label: "Brand & Identity", href: "/admin/system/brand" },
      { label: "Operations Settings", href: "/admin/system/operations" },
      { label: "Financial Settings", href: "/admin/system/financial-settings" },
      { label: "System Health", href: "/admin/system/health" },
      { label: "Audit & Data Governance", href: "/admin/system/audit" },
      { label: "Security & 2FA", href: "/admin/system/security" },
      { label: "Document Center", href: "/admin/system/documents" },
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

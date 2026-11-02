/**
 * Global Shell manifest — copied EXACTLY from the owner's Global
 * Shell mockups: the MANIFEST (pillar → group → route), RAIL_ORDER,
 * CREATE_CATEGORIES, and the Navigation Hub pillar metadata. Base
 * file: Global_Shell__2.html; the revamp GLONALSHELLREVAMP2.html
 * ("Finance Refined") governs where it differs — the Finance and
 * Marketing groupings below, and the per-group icon/iconBg data,
 * are its. (The revamp's demo-only `active: true` on Invoices is
 * initial render state in the mock, not data, and is not carried.)
 * Do not invent or drop entries here; this data IS the spec for
 * the global shell chrome (src/components/admin/GlobalShell.tsx).
 */

export type DomainKey =
  | "dashboard"
  | "contacts"
  | "catalog"
  | "orders"
  | "finance"
  | "marketing"
  | "support"
  | "settings";

export type ManifestRouteState = "works" | "partial" | "shell";
export type ManifestOverviewState = "MISSING" | "OK";

export interface ManifestRoute {
  route: string;
  label: string;
  type: string;
  state: ManifestRouteState;
  comp: string;
  overview?: boolean;
  missing?: boolean;
}

export interface ManifestGroup {
  group: string;
  /** Material Symbols icon name + Tailwind bg class, as data from
      the revamp mock — only the Finance groups specify them; every
      other group renders the mock's default (folder on bg-gray-500). */
  icon?: string;
  iconBg?: string;
  routes: ManifestRoute[];
}

export interface ManifestOverview {
  route: string;
  state: ManifestOverviewState;
  note: string;
}

export interface ManifestDomain {
  label: string;
  icon: string;
  overview: ManifestOverview;
  groups: ManifestGroup[];
}

export const RAIL_ORDER: DomainKey[] = [
  "dashboard",
  "contacts",
  "catalog",
  "orders",
  "finance",
  "marketing",
  "support",
  "settings"
];

export const MANIFEST: Record<DomainKey, ManifestDomain> = {
  "dashboard": {
    "label": "Dashboard",
    "icon": "grid_view",
    "overview": {
      "route": "/admin",
      "state": "MISSING",
      "note": "redirect-only shell; DashboardView.tsx is dead"
    },
    "groups": [
      {
        "group": "Overview",
        "routes": [
          {
            "route": "/admin",
            "label": "Operations Vitals",
            "type": "Overview",
            "state": "shell",
            "comp": "— redirect()",
            "overview": true,
            "missing": true
          },
          {
            "route": "/admin/dashboard",
            "label": "Executive GMV & Margins",
            "type": "Overview",
            "state": "works",
            "comp": "portal/DashboardView.tsx (dead)",
            "overview": true,
            "missing": true
          }
        ]
      },
      {
        "group": "Analytics",
        "routes": [
          {
            "route": "/admin/analytics",
            "label": "Analytics",
            "type": "Overview",
            "state": "works",
            "comp": "AnalyticsView + PlatformAnalyticsView"
          },
          {
            "route": "/admin/analytics/explorer",
            "label": "Explorer",
            "type": "List",
            "state": "partial",
            "comp": "AnalyticsExplorerView.tsx"
          }
        ]
      },
      {
        "group": "Queues",
        "routes": [
          {
            "route": "/admin/notifications",
            "label": "Attention Queue",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          },
          {
            "route": "/admin/notifications/customers",
            "label": "Customer notifs",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          },
          {
            "route": "/admin/notifications/seller",
            "label": "Seller notifs",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          }
        ]
      }
    ]
  },
  "contacts": {
    "label": "Contacts",
    "icon": "group",
    "overview": {
      "route": "/admin/crm",
      "state": "MISSING",
      "note": "redirect-only; 10 CRM shells behind it"
    },
    "groups": [
      {
        "group": "CRM Overview",
        "routes": [
          {
            "route": "/admin/crm",
            "label": "Overview",
            "type": "Overview",
            "state": "shell",
            "comp": "— redirect()",
            "overview": true,
            "missing": true
          }
        ]
      },
      {
        "group": "Customer Directory",
        "routes": [
          {
            "route": "/admin/customers",
            "label": "Customer Directory",
            "type": "List",
            "state": "partial",
            "comp": "CustomersView.tsx +6"
          },
          {
            "route": "/admin/crm/new-customer",
            "label": "New customer",
            "type": "Create-Wizard",
            "state": "works",
            "comp": "new-customer-wizard.tsx"
          },
          {
            "route": "/admin/crm/search",
            "label": "Search",
            "type": "Unclassified",
            "state": "partial",
            "comp": "GlobalSearch.tsx"
          },
          {
            "route": "/admin/crm/dedupe",
            "label": "Dedupe",
            "type": "List",
            "state": "shell",
            "comp": "— redirect()"
          }
        ]
      },
      {
        "group": "Segments & Tools",
        "routes": [
          {
            "route": "/admin/crm/leads",
            "label": "Leads",
            "type": "List",
            "state": "shell",
            "comp": "— redirect()"
          },
          {
            "route": "/admin/crm/segments",
            "label": "Segments",
            "type": "List",
            "state": "shell",
            "comp": "— redirect()"
          },
          {
            "route": "/admin/crm/templates",
            "label": "Templates",
            "type": "List",
            "state": "shell",
            "comp": "— redirect()"
          }
        ]
      },
      {
        "group": "Seller Relationships",
        "routes": [
          {
            "route": "/admin/sellers",
            "label": "Sellers",
            "type": "List",
            "state": "partial",
            "comp": "seller-status-badge.tsx"
          }
        ]
      }
    ]
  },
  "catalog": {
    "label": "Catalog",
    "icon": "inventory_2",
    "overview": {
      "route": "/admin/catalog",
      "state": "MISSING",
      "note": "Record/List root; no Overview"
    },
    "groups": [
      {
        "group": "Catalog Overview",
        "routes": [
          {
            "route": "/admin/catalog",
            "label": "Overview",
            "type": "Overview",
            "state": "partial",
            "comp": "listing-editor + joined-catalog",
            "overview": true,
            "missing": true
          }
        ]
      },
      {
        "group": "Design Studio",
        "routes": [
          {
            "route": "/admin/studio",
            "label": "Konva Studio Launcher",
            "type": "Canvas",
            "state": "works",
            "comp": "studio-client.tsx"
          },
          {
            "route": "/admin/studio/new-design",
            "label": "New design",
            "type": "Create-Wizard",
            "state": "works",
            "comp": "new-design-wizard.tsx"
          },
          {
            "route": "/admin/studio/collection-builder",
            "label": "Collection builder",
            "type": "Canvas",
            "state": "works",
            "comp": "collection-builder-client.tsx"
          },
          {
            "route": "/admin/studio/publish",
            "label": "Publish",
            "type": "Canvas",
            "state": "works",
            "comp": "publish-client.tsx"
          }
        ]
      },
      {
        "group": "Products & Variants",
        "routes": [
          {
            "route": "/admin/products",
            "label": "Published Items & SKUs",
            "type": "List",
            "state": "partial",
            "comp": "listing-editor.tsx + joined-catalog.ts"
          },
          {
            "route": "/admin/catalog/bundles",
            "label": "Bundles",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          },
          {
            "route": "/admin/catalog-review",
            "label": "Review",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          },
          {
            "route": "/admin/categories",
            "label": "Categories",
            "type": "Record",
            "state": "partial",
            "comp": "PromotionDealForm.tsx"
          },
          {
            "route": "/admin/brands",
            "label": "Brands",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          }
        ]
      },
      {
        "group": "Channels",
        "routes": [
          {
            "route": "/admin/ecommerce",
            "label": "Ecommerce",
            "type": "Settings",
            "state": "shell",
            "comp": "StaffDenied ⚠"
          },
          {
            "route": "/admin/website",
            "label": "Website / CMS",
            "type": "Settings",
            "state": "partial",
            "comp": "SettingsForm + SettingsImageUpload"
          }
        ]
      }
    ]
  },
  "orders": {
    "label": "Orders",
    "icon": "assignment",
    "overview": {
      "route": "/admin/orders",
      "state": "MISSING",
      "note": "List root; no Overview"
    },
    "groups": [
      {
        "group": "Orders Overview",
        "routes": [
          {
            "route": "/admin/orders",
            "label": "Overview",
            "type": "Overview",
            "state": "partial",
            "comp": "ShippingLabelModal only",
            "overview": true,
            "missing": true
          }
        ]
      },
      {
        "group": "Order Management",
        "routes": [
          {
            "route": "/admin/orders/new",
            "label": "New order",
            "type": "Create-Wizard",
            "state": "works",
            "comp": "erp-actions.tsx"
          },
          {
            "route": "/admin/orders/[id]",
            "label": "Order detail",
            "type": "Record",
            "state": "partial",
            "comp": "erp-actions.tsx"
          },
          {
            "route": "/admin/orders/[id]/packing-slip",
            "label": "Packing slip",
            "type": "Record",
            "state": "works",
            "comp": "erp-actions.tsx"
          },
          {
            "route": "/admin/orders/order-problem",
            "label": "Order problem",
            "type": "Create-Wizard",
            "state": "works",
            "comp": "order-problem-wizard.tsx"
          }
        ]
      },
      {
        "group": "Purchasing",
        "routes": [
          {
            "route": "/admin/purchase-orders",
            "label": "Purchase orders",
            "type": "List",
            "state": "partial",
            "comp": "PurchaseOrdersView.tsx"
          }
        ]
      },
      {
        "group": "Fulfillment",
        "routes": [
          {
            "route": "/admin/inventory",
            "label": "Inventory",
            "type": "List",
            "state": "partial",
            "comp": "erp-actions.tsx + lib/orders/erp.ts"
          },
          {
            "route": "/admin/fulfillment",
            "label": "Fulfillment Queue",
            "type": "List",
            "state": "partial",
            "comp": "ShippingLabelModal + useActions"
          },
          {
            "route": "/admin/shipping",
            "label": "Batch Slips & Labels",
            "type": "List",
            "state": "partial",
            "comp": "ShippingStationView.tsx"
          }
        ]
      },
      {
        "group": "Returns",
        "routes": [
          {
            "route": "/admin/returns",
            "label": "Returns & Claims",
            "type": "List",
            "state": "partial",
            "comp": "ReturnsOversight + ReturnsView"
          }
        ]
      }
    ]
  },
  "finance": {
    "label": "Finance",
    "icon": "account_balance",
    "overview": {
      "route": "/admin/accounting",
      "state": "OK",
      "note": "PageHeader + KpiTiles"
    },
    "groups": [
      {
        "group": "Accounting",
        "icon": "play_arrow",
        "iconBg": "bg-blue-900",
        "routes": [
          {
            "route": "/admin/accounting",
            "label": "Chart of accounts",
            "type": "List",
            "state": "partial",
            "comp": "_shared.tsx"
          },
          {
            "route": "/admin/accounting/books/journal",
            "label": "Journal Entries",
            "type": "List",
            "state": "partial",
            "comp": "_shared.tsx"
          },
          {
            "route": "/admin/accounting/banking/reconciliation",
            "label": "Bank Reconciliation",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          }
        ]
      },
      {
        "group": "Business Tax",
        "icon": "description",
        "iconBg": "bg-qb-maroon",
        "routes": [
          {
            "route": "/admin/taxes/overview",
            "label": "Overview",
            "type": "Overview",
            "state": "partial",
            "comp": "TaxesView.tsx"
          },
          {
            "route": "/admin/taxes/summary",
            "label": "Tax summary",
            "type": "List",
            "state": "partial",
            "comp": "TaxesView.tsx"
          },
          {
            "route": "/admin/taxes/year-end",
            "label": "Year-end filing",
            "type": "List",
            "state": "partial",
            "comp": "TaxesView.tsx"
          }
        ]
      },
      {
        "group": "Expenses & Bills",
        "icon": "receipt",
        "iconBg": "bg-qb-green",
        "routes": [
          {
            "route": "/admin/bills",
            "label": "Overview",
            "type": "Overview",
            "state": "works",
            "comp": "BillsView.tsx"
          },
          {
            "route": "/admin/bills/transactions",
            "label": "Expense transactions",
            "type": "List",
            "state": "partial",
            "comp": "BillsView.tsx"
          },
          {
            "route": "/admin/bills/vendors",
            "label": "Vendors",
            "type": "List",
            "state": "partial",
            "comp": "BillsView.tsx"
          },
          {
            "route": "/admin/bills/bills",
            "label": "Bills",
            "type": "List",
            "state": "partial",
            "comp": "BillsView.tsx"
          },
          {
            "route": "/admin/bills/payments",
            "label": "Bill payments",
            "type": "List",
            "state": "partial",
            "comp": "BillsView.tsx"
          }
        ]
      },
      {
        "group": "Sales & Get Paid",
        "icon": "attach_money",
        "iconBg": "bg-qb-teal",
        "routes": [
          {
            "route": "/admin/invoices/overview",
            "label": "Overview",
            "type": "Overview",
            "state": "works",
            "comp": "InvoicesView.tsx"
          },
          {
            "route": "/admin/invoices/transactions",
            "label": "Sales transactions",
            "type": "List",
            "state": "partial",
            "comp": "InvoicesView.tsx"
          },
          {
            "route": "/admin/invoices",
            "label": "Invoices",
            "type": "List",
            "state": "partial",
            "comp": "InvoicesView.tsx"
          },
          {
            "route": "/admin/payments/links",
            "label": "Payment links",
            "type": "List",
            "state": "partial",
            "comp": "PaymentsView.tsx"
          },
          {
            "route": "/admin/products",
            "label": "Products & services",
            "type": "List",
            "state": "partial",
            "comp": "ProductsView.tsx"
          }
        ]
      },
      {
        "group": "Customer Hub",
        "icon": "groups",
        "iconBg": "bg-qb-navy",
        "routes": [
          {
            "route": "/admin/customers/overview",
            "label": "Overview",
            "type": "Overview",
            "state": "works",
            "comp": "CustomersView.tsx"
          },
          {
            "route": "/admin/customers",
            "label": "Customers",
            "type": "List",
            "state": "partial",
            "comp": "CustomersView.tsx"
          },
          {
            "route": "/admin/estimates",
            "label": "Estimates",
            "type": "List",
            "state": "partial",
            "comp": "EstimatesView.tsx"
          }
        ]
      }
    ]
  },
  "marketing": {
    "label": "Marketing",
    "icon": "campaign",
    "overview": {
      "route": "/admin/social",
      "state": "MISSING",
      "note": "canvas exception; no Overview"
    },
    "groups": [
      {
        "group": "Marketing Overview",
        "routes": [
          {
            "route": "/admin/social",
            "label": "Overview",
            "type": "Overview",
            "state": "partial",
            "comp": "PublishingStudio (canvas)",
            "overview": true,
            "missing": true
          }
        ]
      },
      {
        "group": "Banners & Popups",
        "routes": [
          {
            "route": "/admin/website/banners",
            "label": "Banners",
            "type": "List",
            "state": "partial",
            "comp": "WebsiteItemManager"
          },
          {
            "route": "/admin/website/popups",
            "label": "Popups",
            "type": "List",
            "state": "partial",
            "comp": "WebsiteItemManager"
          }
        ]
      },
      {
        "group": "Social Studio",
        "routes": [
          {
            "route": "/admin/social/calendar",
            "label": "Calendar",
            "type": "Canvas",
            "state": "works",
            "comp": "PublishingStudio.tsx"
          },
          {
            "route": "/admin/social/channels",
            "label": "Channels",
            "type": "Canvas",
            "state": "works",
            "comp": "PublishingStudio.tsx"
          },
          {
            "route": "/admin/social/create",
            "label": "Create",
            "type": "Canvas",
            "state": "works",
            "comp": "PublishingStudio.tsx"
          },
          {
            "route": "/admin/social/library",
            "label": "Library",
            "type": "Canvas",
            "state": "works",
            "comp": "PublishingStudio.tsx"
          },
          {
            "route": "/admin/social/performance",
            "label": "Performance",
            "type": "Canvas",
            "state": "works",
            "comp": "PublishingStudio.tsx"
          },
          {
            "route": "/admin/social/queue",
            "label": "Queue",
            "type": "Canvas",
            "state": "works",
            "comp": "PublishingStudio.tsx"
          }
        ]
      },
      {
        "group": "Promotions",
        "routes": [
          {
            "route": "/admin/promotions",
            "label": "Discounts & Promo Rules",
            "type": "Record",
            "state": "partial",
            "comp": "PromotionDealForm.tsx"
          },
          {
            "route": "/admin/newsletter",
            "label": "Newsletter",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          },
          {
            "route": "/admin/automation",
            "label": "Automation",
            "type": "List",
            "state": "shell",
            "comp": "AutomationView.tsx (dead)"
          }
        ]
      }
    ]
  },
  "support": {
    "label": "Support",
    "icon": "support_agent",
    "overview": {
      "route": "/admin/support",
      "state": "MISSING",
      "note": "intake queue root; no Overview"
    },
    "groups": [
      {
        "group": "Support Overview",
        "routes": [
          {
            "route": "/admin/support",
            "label": "Overview",
            "type": "Overview",
            "state": "partial",
            "comp": "SupportControls (intake)",
            "overview": true,
            "missing": true
          }
        ]
      },
      {
        "group": "Inbox & Tickets",
        "routes": [
          {
            "route": "/admin/support/[id]",
            "label": "Ticket detail",
            "type": "Record",
            "state": "partial",
            "comp": "ticket-widgets.tsx"
          },
          {
            "route": "/admin/messages",
            "label": "Omnichannel Inbox",
            "type": "List",
            "state": "partial",
            "comp": "notifications-panel.tsx"
          }
        ]
      },
      {
        "group": "SLA & Routing",
        "routes": [
          {
            "route": "/admin/support/queues",
            "label": "Queues",
            "type": "List",
            "state": "partial",
            "comp": "SupportControls.tsx"
          },
          {
            "route": "/admin/support/sla",
            "label": "SLA rules",
            "type": "List",
            "state": "partial",
            "comp": "SupportControls.tsx"
          },
          {
            "route": "/admin/support/automations",
            "label": "Automations",
            "type": "List",
            "state": "partial",
            "comp": "SupportControls.tsx"
          }
        ]
      },
      {
        "group": "Knowledge",
        "routes": [
          {
            "route": "/admin/support/knowledge",
            "label": "Knowledge base",
            "type": "List",
            "state": "partial",
            "comp": "SupportControls.tsx"
          },
          {
            "route": "/admin/help",
            "label": "Help center",
            "type": "List",
            "state": "partial",
            "comp": "help-home.tsx"
          },
          {
            "route": "/admin/docs",
            "label": "Docs",
            "type": "List",
            "state": "partial",
            "comp": "docs-admin.tsx"
          }
        ]
      },
      {
        "group": "Trust & Safety",
        "routes": [
          {
            "route": "/admin/trust-safety",
            "label": "Trust & Safety Inspector",
            "type": "List",
            "state": "partial",
            "comp": "TrustSafetyNav.tsx (13 pages)"
          }
        ]
      }
    ]
  },
  "settings": {
    "label": "Settings",
    "icon": "settings",
    "overview": {
      "route": "/admin/settings",
      "state": "OK",
      "note": "SettingsView"
    },
    "groups": [
      {
        "group": "Settings Overview",
        "routes": [
          {
            "route": "/admin/settings",
            "label": "Overview",
            "type": "Settings",
            "state": "partial",
            "comp": "SettingsView.tsx",
            "overview": true
          }
        ]
      },
      {
        "group": "Staff & Roles",
        "routes": [
          {
            "route": "/admin/users",
            "label": "Users",
            "type": "List",
            "state": "partial",
            "comp": "StaffWidgets.tsx"
          },
          {
            "route": "/admin/users/roles",
            "label": "Roles",
            "type": "List",
            "state": "partial",
            "comp": "StaffWidgets (PermissionsMatrix)"
          },
          {
            "route": "/admin/staff",
            "label": "Staff",
            "type": "List",
            "state": "partial",
            "comp": "StaffView.tsx"
          }
        ]
      },
      {
        "group": "Integrations",
        "routes": [
          {
            "route": "/admin/integrations",
            "label": "Integrations catalog",
            "type": "List",
            "state": "partial",
            "comp": "IntegrationsCatalog + subnav"
          },
          {
            "route": "/admin/ai-ops",
            "label": "AI ops",
            "type": "List",
            "state": "partial",
            "comp": "badge.tsx + ui/*"
          }
        ]
      },
      {
        "group": "System",
        "routes": [
          {
            "route": "/admin/system",
            "label": "System",
            "type": "Settings",
            "state": "partial",
            "comp": "SystemWidgets + SettingsForm"
          },
          {
            "route": "/admin/audit",
            "label": "Audit",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          },
          {
            "route": "/admin/feature-flags",
            "label": "Feature flags",
            "type": "List",
            "state": "partial",
            "comp": "inline"
          }
        ]
      }
    ]
  }
};

export interface CreateCategoryItem {
  label: string;
  desc: string;
  icon: string;
}

export interface CreateCategory {
  title: string;
  dot: string;
  items: CreateCategoryItem[];
}

export const CREATE_CATEGORIES: CreateCategory[] = [
  {
    "title": "Customers",
    "dot": "bg-primary",
    "items": [
      {
        "label": "Invoice",
        "desc": "Universal form • 4 tab styles",
        "icon": "receipt_long"
      },
      {
        "label": "Receive Payment",
        "desc": "Apply customer tender & credit",
        "icon": "price_check"
      },
      {
        "label": "Estimate",
        "desc": "B2B commercial bid pipeline",
        "icon": "request_quote"
      },
      {
        "label": "Receipt",
        "desc": "Instant OTC & kiosk settlement",
        "icon": "point_of_sale"
      },
      {
        "label": "Credit",
        "desc": "Customer balance reduction / RMA",
        "icon": "assignment_return"
      },
      {
        "label": "Statement",
        "desc": "Batch billing summary cycle",
        "icon": "summarize"
      },
      {
        "label": "Customer",
        "desc": "Master party profile & credit limit",
        "icon": "person_add"
      }
    ]
  },
  {
    "title": "Expenses",
    "dot": "bg-secondary",
    "items": [
      {
        "label": "Expense",
        "desc": "Direct paid petty cash or credit card",
        "icon": "credit_card"
      },
      {
        "label": "Bill",
        "desc": "Enter vendor invoice payable",
        "icon": "description"
      },
      {
        "label": "Payment",
        "desc": "Batch ACH / wire check disbursement",
        "icon": "outbox"
      },
      {
        "label": "Order",
        "desc": "Blank supplier procurement (PO)",
        "icon": "shopping_bag"
      },
      {
        "label": "Vendor",
        "desc": "Payables party + W-9 auto-invite",
        "icon": "domain_add"
      },
      {
        "label": "Refund",
        "desc": "Supplier refund or merchant reward",
        "icon": "savings"
      }
    ]
  },
  {
    "title": "Banking",
    "dot": "bg-tertiary",
    "items": [
      {
        "label": "Deposit",
        "desc": "Combine funds to primary clearing",
        "icon": "account_balance"
      },
      {
        "label": "Transfer",
        "desc": "Inter-account treasury movements",
        "icon": "swap_horiz"
      },
      {
        "label": "Journal",
        "desc": "Double-entry debit / credit adjustment",
        "icon": "menu_book"
      },
      {
        "label": "Reconcile",
        "desc": "Plaid feed & statement tie-out",
        "icon": "fact_check"
      },
      {
        "label": "Recurring",
        "desc": "Scheduled automated transaction",
        "icon": "event_repeat"
      },
      {
        "label": "Settlement",
        "desc": "Stripe / Shopify net payout split",
        "icon": "assured_workload"
      }
    ]
  },
  {
    "title": "Catalog",
    "dot": "bg-primary",
    "items": [
      {
        "label": "Product",
        "desc": "Launch item in Konva visual studio",
        "icon": "checkroom"
      },
      {
        "label": "Design",
        "desc": "Vector canvas & print placement",
        "icon": "palette"
      },
      {
        "label": "Banner",
        "desc": "Storefront slot placement & CTA",
        "icon": "view_carousel"
      },
      {
        "label": "Campaign",
        "desc": "Meta, TikTok & Google Ads launch",
        "icon": "campaign"
      },
      {
        "label": "Ticket",
        "desc": "Care escalation & order replacement",
        "icon": "headset_mic"
      },
      {
        "label": "Post",
        "desc": "Multi-channel scheduled content",
        "icon": "share"
      }
    ]
  }
];

export interface HubPillar {
  key: DomainKey;
  num: string;
  label: string;
  tag: string;
  tagCls: string;
  blurb: string;
  iconBg: string;
  icon: string;
}

export const HUB_PILLARS: HubPillar[] = [
  {
    "key": "dashboard",
    "num": "1",
    "label": "Dashboard",
    "tag": "Core",
    "tagCls": "bg-primary/10 text-primary",
    "blurb": "Operations control tower, vital KPI monitoring, and triage queue.",
    "iconBg": "bg-primary/10 text-primary",
    "icon": "dashboard"
  },
  {
    "key": "marketing",
    "num": "2",
    "label": "Marketing",
    "tag": "Growth",
    "tagCls": "bg-secondary/15 text-secondary",
    "blurb": "Content pipelines, storefront banners, creative popups, and ad channels.",
    "iconBg": "bg-secondary/10 text-secondary",
    "icon": "campaign"
  },
  {
    "key": "catalog",
    "num": "3",
    "label": "Catalog",
    "tag": "Studio",
    "tagCls": "bg-primary/10 text-primary",
    "blurb": "Design engines, canvas launchers, blank supplier inventory, variants.",
    "iconBg": "bg-primary-container/20 text-primary",
    "icon": "inventory_2"
  },
  {
    "key": "orders",
    "num": "4",
    "label": "Orders",
    "tag": "Routing",
    "tagCls": "bg-tertiary/15 text-tertiary",
    "blurb": "Fulfillment pipelines, routing rules, batch slips, automated shipping labels.",
    "iconBg": "bg-tertiary/10 text-tertiary",
    "icon": "local_shipping"
  },
  {
    "key": "finance",
    "num": "5",
    "label": "Finance",
    "tag": "Fiscal",
    "tagCls": "bg-primary/10 text-primary",
    "blurb": "General ledger, double-entry books, chart of accounts, automated tax feeds.",
    "iconBg": "bg-primary/10 text-primary",
    "icon": "account_balance"
  },
  {
    "key": "contacts",
    "num": "6",
    "label": "Contacts",
    "tag": "CRM",
    "tagCls": "bg-secondary-container/40 text-on-secondary-fixed-variant",
    "blurb": "Customer registry, dynamic segmentation, lifetime value, wholesale clients.",
    "iconBg": "bg-secondary-container/30 text-secondary",
    "icon": "groups"
  },
  {
    "key": "support",
    "num": "7",
    "label": "Support",
    "tag": "Help Desk",
    "tagCls": "bg-tertiary/15 text-tertiary",
    "blurb": "Unified inbox, ticket routing, macros, SLA compliance, trust & safety.",
    "iconBg": "bg-tertiary-container/20 text-tertiary",
    "icon": "support_agent"
  }
];

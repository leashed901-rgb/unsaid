# Admin leaf matrix — regenerated audit (W1, 2026-10-30)

Leaf universe definition (reconstruction, stated so it can be challenged): 230 routable admin page files
(89 under src/app/admin/ + 141 under src/app/(portals)/admin/, verified on disk at branch base 7c19deb)
+ 66 nav/quick-action leaves (56 portal-nav section ids from src/lib/admin/portal-nav.ts SECTION_MODULE
+ 10 dashboard/header quick actions from the portals layout, QuickActionModals, and the orders page hooks)
= 296 leaves. Page rows are individually verified; nav rows resolve to a page URL or are marked NOT BUILT.

Grades (page-traced, 1-level lib): A = API fetch to an existing route AND a live table traced;
S = server-direct DB (page or 1-level lib .from() to a live table, no API fetch); B = existing route, no live table traced;
C = hook/component wiring in the page file (data via hooks/components, tables not page-traced);
D = no fetch, hook, or DB table traced from the page file alone (most D pages render a child component that fetches —
D is NOT a confirmed gap; it means the wiring lives one level deeper than this trace).
Evidence: L2 = code/API/DB evidence below. L3 (user-journey screenshot) is NOT claimed by this subagent:
every in-scope leaf is marked 'code-complete, awaiting user-journey screenshot' with its URL and steps. Nothing is called done.
Scope: Seller / old-Advertising leaves are OUT OF SCOPE, not gaps. Appointments / Learn / Affiliate have no admin page
files in these trees; their nav sections are marked OUT OF SCOPE in the nav table. No deletions are recommended anywhere
(no-delete rule); items 66/67 (wipe ad config rows; purge CRM demo/audit residue rows) are HELD, not gaps and not to-dos.

| # | Leaf URL | Tree | Core | Scope | Grade | Fetches (existing/missing) | Tables traced (live/missing) | Verdict |
|---:|---|---|---|---|---|---|---|---|
| 1 | /admin | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 8 (8 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 2 | /admin/accounting | portals | accounting | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 11 (11 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 3 | /admin/accounting/banking | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 4 | /admin/accounting/banking/payouts | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 5 | /admin/accounting/books | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 6 | /admin/accounting/books/accounts | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 7 | /admin/accounting/books/journal | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 8 | /admin/accounting/books/ledger | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 9 | /admin/accounting/customers | portals | accounting | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 11 (11 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 10 | /admin/accounting/deposits | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 11 | /admin/accounting/gift-cards | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 12 | /admin/accounting/invoices | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 13 | /admin/accounting/invoices/[id] | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 14 | /admin/accounting/invoices/new | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 15 | /admin/accounting/payments | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 16 | /admin/accounting/payments/[id] | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 17 | /admin/accounting/purchases | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 18 | /admin/accounting/purchases/services | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 19 | /admin/accounting/purchases/vendors | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 20 | /admin/accounting/refunds | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 21 | /admin/accounting/refunds/disputes | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 22 | /admin/accounting/reports/balance-sheet | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 23 | /admin/accounting/reports/profit-loss | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 24 | /admin/accounting/reports/revenue | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 18 (18 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 25 | /admin/accounting/reports/trial-balance | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 26 | /admin/accounting/sales | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 27 | /admin/accounting/sales/checkouts | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 28 | /admin/accounting/sales/estimates | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 29 | /admin/accounting/sales/recurring | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 30 | /admin/accounting/sales/statements | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 31 | /admin/accounting/taxes | admin | accounting | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 32 | /admin/advertising | portals | other_admin | OUT_OF_SCOPE_OldAds | C_hook_component | 0 (server-direct or component) | 0 traced | OUT OF SCOPE — not a gap |
| 33 | /admin/ai-ops | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 28 (23 live / 5 missing: ai_evals,ai_incidents,ai_invocations,ai_models) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 34 | /admin/ai-ops/ab-tests | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 35 | /admin/ai-ops/agents | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 36 | /admin/ai-ops/cost | portals | other_admin | IN_SCOPE | A_route_tables | 5 (5 ok / 0 missing) | 25 (22 live / 3 missing: ai_invocations,ai_models,ai_prompts) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 37 | /admin/ai-ops/disclosures | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 24 (22 live / 2 missing: seller_ai_disclosures,telemed_ai_disclosure_acks) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 38 | /admin/ai-ops/evals | portals | other_admin | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 23 (19 live / 4 missing: ai_evals,ai_invocations,ai_models,ai_prompts) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 39 | /admin/ai-ops/functions | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 30 (27 live / 3 missing: ai_models,ai_prompts,seller_partner_applications) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 40 | /admin/ai-ops/incidents | portals | other_admin | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 22 (19 live / 3 missing: ai_incidents,ai_invocations,ai_models) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 41 | /admin/ai-ops/models | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 21 (19 live / 2 missing: ai_invocations,ai_models) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 42 | /admin/ai-ops/operator | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 43 | /admin/ai-ops/prompts | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 20 (19 live / 1 missing: ai_prompts) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 44 | /admin/analytics | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 45 | /admin/analytics/explorer | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 46 | /admin/audit | portals | other_admin | IN_SCOPE | B_route_only | 1 (1 ok / 0 missing) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 47 | /admin/automation | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 48 | /admin/banking | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 49 | /admin/bills | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 50 | /admin/books | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 51 | /admin/brand-registry | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 4 (4 ok / 0 missing) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 52 | /admin/brands | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 24 (22 live / 2 missing: seller_listing_media,seller_listings) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 53 | /admin/catalog | admin | marketplace_mgmt | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 10 (10 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 54 | /admin/catalog-review | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 27 (26 live / 1 missing: product_taxonomy_nodes) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 55 | /admin/catalog/bundles | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 4 (4 ok / 0 missing) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 56 | /admin/categories | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 32 (29 live / 3 missing: product_taxonomy_nodes,seller_catalog_categories,seller_listings) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 57 | /admin/collections | admin | design_fabric | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 6 (6 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 58 | /admin/crm | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 59 | /admin/crm/automations | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 60 | /admin/crm/customers/[id] | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 61 | /admin/crm/dedupe | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 62 | /admin/crm/leads | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 26 (26 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 63 | /admin/crm/search | admin | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 64 | /admin/crm/segments | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 65 | /admin/crm/segments/[id] | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 66 | /admin/crm/templates | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 67 | /admin/customers | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 68 | /admin/customers/[id] | admin | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 69 | /admin/dashboard | portals | other_admin | IN_SCOPE | A_route_tables | 4 (3 ok / 1 missing) | 34 (32 live / 2 missing: crm_appointment_pets,crm_pet_vaccinations) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 70 | /admin/deposits | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 71 | /admin/docs | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 72 | /admin/docs/[domain] | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 73 | /admin/docs/[domain]/[section] | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 74 | /admin/docs/article/[id] | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 75 | /admin/docs/article/[id]/versions | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 76 | /admin/docs/guides | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 77 | /admin/docs/guides/[article] | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 78 | /admin/docs/marketplace | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 79 | /admin/docs/sections/new | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 80 | /admin/ecommerce | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 81 | /admin/ecommerce/collections | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 11 (11 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 82 | /admin/ecommerce/orders | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 10 (10 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 83 | /admin/ecommerce/publishing | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 9 (9 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 84 | /admin/ecommerce/returns | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 85 | /admin/ecommerce/shipping | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 11 (11 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 86 | /admin/ecommerce/taxes | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 87 | /admin/estimates | portals | accounting | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 88 | /admin/feature-flags | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 89 | /admin/fees | portals | accounting | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 32 (26 live / 6 missing: seller_capabilities,seller_fee_schedules,seller_partner_applications,seller_payment_methods) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 90 | /admin/filters | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 3 (2 ok / 1 missing) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 91 | /admin/financial-settings | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 92 | /admin/franchise | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (20 live / 2 missing: franchise_agreements,franchise_locations) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 93 | /admin/franchise/[id] | portals | other_admin | IN_SCOPE | A_route_tables | 4 (3 ok / 1 missing) | 25 (22 live / 3 missing: portal_action_permissions,seller_capabilities,seller_category_permissions) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 94 | /admin/franchise/signup | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 24 (23 live / 1 missing: franchise_locations) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 95 | /admin/fulfillment | portals | orders | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 28 (26 live / 2 missing: dogs,seller_listings) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 96 | /admin/gift-cards | portals | accounting | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 97 | /admin/help | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 98 | /admin/help/[slug] | portals | other_admin | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 99 | /admin/identity-grants | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 100 | /admin/impersonation | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 101 | /admin/integrations | portals | integrations | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 17 (17 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 102 | /admin/integrations/calendar | portals | integrations | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 103 | /admin/integrations/connect | portals | integrations | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 104 | /admin/integrations/connections | portals | integrations | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 105 | /admin/integrations/partners | portals | integrations | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 16 (16 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 106 | /admin/integrations/share | portals | integrations | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 9 (9 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 107 | /admin/integrations/share/[productId] | portals | integrations | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 18 (18 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 108 | /admin/integrations/social | portals | integrations | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 17 (17 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 109 | /admin/inventory | portals | inventory | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 110 | /admin/invoices | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 111 | /admin/leads | portals | other_admin | IN_SCOPE | A_route_tables | 4 (4 ok / 0 missing) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 112 | /admin/listings | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 24 (22 live / 2 missing: seller_listing_media,seller_listings) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 113 | /admin/media | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 24 (22 live / 2 missing: seller_listing_media,seller_listings) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 114 | /admin/messages | portals | other_admin | IN_SCOPE | A_route_tables | 8 (8 ok / 0 missing) | 26 (26 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 115 | /admin/messages/approvals | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 29 (29 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 116 | /admin/messages/settings | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 117 | /admin/newsletter | portals | marketplace_mgmt | IN_SCOPE | C_hook_component | 1 (0 ok / 1 missing) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 118 | /admin/notifications | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 20 (20 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 119 | /admin/notifications/customers | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 20 (20 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 120 | /admin/notifications/seller | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 1 (1 ok / 0 missing) | 22 (21 live / 1 missing: seller_notifications) | OUT OF SCOPE — not a gap |
| 121 | /admin/onboarding | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 9 (9 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 122 | /admin/onboarding/[id] | portals | other_admin | IN_SCOPE | B_route_only | 1 (1 ok / 0 missing) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 123 | /admin/order-details | portals | orders | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 124 | /admin/orders | portals | orders | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 59 (51 live / 8 missing: acct_payroll_employees,dogs,rpc_get_balance_sheet,rpc_get_general_ledger) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 125 | /admin/orders/[id] | admin | orders | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 26 (26 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 126 | /admin/orders/[id]/packing-slip | admin | orders | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 127 | /admin/orders/new | admin | orders | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 9 (9 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 128 | /admin/orders/reports | admin | orders | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 26 (26 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 129 | /admin/overrides | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 29 (24 live / 5 missing: seller_kpi_definitions,seller_listings,seller_metric_definitions,seller_metric_facts) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 130 | /admin/payments | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 131 | /admin/payments/checkouts | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 132 | /admin/payments/reconciliation | portals | accounting | IN_SCOPE | B_route_only | 1 (1 ok / 0 missing) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 133 | /admin/payouts | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 32 (24 live / 8 missing: seller_capabilities,seller_fee_schedules,seller_payment_methods,seller_payouts) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 134 | /admin/payroll | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 135 | /admin/policies | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 20 (19 live / 1 missing: seller_policies) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 136 | /admin/policies/acceptances | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (20 live / 2 missing: seller_policies,seller_policy_acceptances) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 137 | /admin/policies/editor | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 29 (23 live / 6 missing: seller_disputes,seller_listings,seller_policies,seller_policy_acceptances) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 138 | /admin/policies/marketplace | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 29 (23 live / 6 missing: seller_disputes,seller_listings,seller_policies,seller_policy_acceptances) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 139 | /admin/policies/precedence | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 29 (23 live / 6 missing: seller_disputes,seller_listings,seller_policies,seller_policy_acceptances) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 140 | /admin/policies/versions | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 21 (19 live / 2 missing: seller_policies,seller_policy_versions) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 141 | /admin/pos | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 8 (7 ok / 1 missing) | 62 (60 live / 2 missing: acct_tax_rules,tenant_stripe_accounts) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 142 | /admin/pos/display | portals | marketplace_mgmt | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 143 | /admin/products | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 8 (8 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 144 | /admin/profile | portals | other_admin | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 145 | /admin/promotions | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 4 (4 ok / 0 missing) | 24 (24 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 146 | /admin/purchase-orders | portals | inventory | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 147 | /admin/purchasing | admin | inventory | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 26 (26 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 148 | /admin/recurring-invoices | portals | accounting | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 149 | /admin/refunds | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 150 | /admin/reports | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 151 | /admin/returns | portals | orders | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 152 | /admin/sellers | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 2 (2 ok / 0 missing) | 25 (23 live / 2 missing: seller_capabilities,seller_partner_applications) | OUT OF SCOPE — not a gap |
| 153 | /admin/sellers/[id] | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 5 (5 ok / 0 missing) | 26 (24 live / 2 missing: seller_capabilities,seller_partner_applications) | OUT OF SCOPE — not a gap |
| 154 | /admin/sellers/advertising | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 1 (1 ok / 0 missing) | 22 (21 live / 1 missing: seller_capabilities) | OUT OF SCOPE — not a gap |
| 155 | /admin/sellers/feed | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 3 (3 ok / 0 missing) | 21 (20 live / 1 missing: seller_feed_items) | OUT OF SCOPE — not a gap |
| 156 | /admin/sellers/payments | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 2 (2 ok / 0 missing) | 31 (23 live / 8 missing: seller_capabilities,seller_fee_schedules,seller_payment_methods,seller_payouts) | OUT OF SCOPE — not a gap |
| 157 | /admin/sellers/reinstatements | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 1 (1 ok / 0 missing) | 25 (24 live / 1 missing: seller_capabilities) | OUT OF SCOPE — not a gap |
| 158 | /admin/sellers/remediation | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 2 (2 ok / 0 missing) | 27 (25 live / 2 missing: seller_capabilities,seller_partner_applications) | OUT OF SCOPE — not a gap |
| 159 | /admin/sellers/review-queue | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 2 (2 ok / 0 missing) | 31 (28 live / 3 missing: seller_capabilities,seller_listings,seller_partner_applications) | OUT OF SCOPE — not a gap |
| 160 | /admin/sellers/tax | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 5 (5 ok / 0 missing) | 33 (28 live / 5 missing: acct_tax_rules,seller_capabilities,seller_orders,seller_partner_applications) | OUT OF SCOPE — not a gap |
| 161 | /admin/sellers/tax/1099k/[id] | portals | other_admin | OUT_OF_SCOPE_Seller | B_route_only | 1 (1 ok / 0 missing) | 0 traced | OUT OF SCOPE — not a gap |
| 162 | /admin/sellers/verification | portals | other_admin | OUT_OF_SCOPE_Seller | A_route_tables | 1 (1 ok / 0 missing) | 24 (24 live / 0 missing: ) | OUT OF SCOPE — not a gap |
| 163 | /admin/settings | portals | user_management | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 164 | /admin/settings/backups | portals | user_management | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 9 (9 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 165 | /admin/settings/locations | portals | user_management | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 22 (21 live / 1 missing: franchise_locations) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 166 | /admin/settings/printing | portals | user_management | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 10 (10 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 167 | /admin/settings/shipping | portals | user_management | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 24 (23 live / 1 missing: seller_orders) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 168 | /admin/settings/users | portals | user_management | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 25 (22 live / 3 missing: portal_action_permissions,seller_capabilities,seller_category_permissions) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 169 | /admin/settings/video | portals | user_management | IN_SCOPE | C_hook_component | 1 (0 ok / 1 missing) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 170 | /admin/shipping | portals | orders | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 5 (5 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 171 | /admin/social | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 25 (25 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 172 | /admin/staff | portals | user_management | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 173 | /admin/statements | portals | accounting | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 174 | /admin/studio | portals | design_fabric | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 175 | /admin/studio/collection-builder | portals | design_fabric | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 176 | /admin/studio/new-design | portals | design_fabric | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 177 | /admin/studio/publish | portals | design_fabric | IN_SCOPE | D_page_only | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 178 | /admin/subscriptions | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 51 (50 live / 1 missing: acct_tax_rules) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 179 | /admin/subscriptions/offers | portals | marketplace_mgmt | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 23 (23 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 180 | /admin/supplier-orders | portals | inventory | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 23 (23 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 181 | /admin/support | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 182 | /admin/support/[id] | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 183 | /admin/support/config | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 23 (23 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 184 | /admin/support/notifications | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 185 | /admin/support/ops | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 186 | /admin/support/reporting | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 187 | /admin/system | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 188 | /admin/system/audit | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 189 | /admin/system/brand | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 190 | /admin/system/documents | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 191 | /admin/system/financial-settings | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 192 | /admin/system/health | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 11 (11 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 193 | /admin/system/integrations | admin | integrations | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 11 (11 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 194 | /admin/system/locations | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 195 | /admin/system/operations | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 196 | /admin/system/organization | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 197 | /admin/system/security | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 198 | /admin/taxes | portals | accounting | IN_SCOPE | C_hook_component | 0 (server-direct or component) | 0 traced | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 199 | /admin/trust | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 200 | /admin/trust-safety | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 201 | /admin/trust-safety/appeals | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 202 | /admin/trust-safety/fraud-queue | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (21 live / 1 missing: seller_disputes) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 203 | /admin/trust-safety/investigations | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 27 (25 live / 2 missing: seller_capabilities,seller_partner_applications) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 204 | /admin/trust-safety/moderation | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 205 | /admin/trust-safety/moderation/ai-review | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (22 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 206 | /admin/trust-safety/moderation/flags | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 207 | /admin/trust-safety/moderation/forum | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 22 (20 live / 2 missing: seller_forum_replies,seller_forum_threads) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 208 | /admin/trust-safety/moderation/photos | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 22 (20 live / 2 missing: seller_listing_media,seller_listings) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 209 | /admin/trust-safety/payouts | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 25 (23 live / 2 missing: seller_capabilities,seller_disputes) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 210 | /admin/trust-safety/repeat-offenders | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 211 | /admin/trust-safety/violations | portals | other_admin | IN_SCOPE | A_route_tables | 1 (1 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 212 | /admin/trust-safety/zero-tolerance | portals | other_admin | IN_SCOPE | A_route_tables | 2 (2 ok / 0 missing) | 21 (21 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 213 | /admin/trust/appeals | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 214 | /admin/trust/audit | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 215 | /admin/trust/compliance | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 216 | /admin/trust/disputes | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 217 | /admin/trust/fraud | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 218 | /admin/trust/moderation | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 219 | /admin/trust/policies | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 220 | /admin/trust/risk | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 221 | /admin/trust/verification | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 19 (19 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 222 | /admin/users | admin | user_management | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 223 | /admin/users/[id] | admin | user_management | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 224 | /admin/users/invitations | admin | user_management | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 225 | /admin/users/portal-accounts | admin | user_management | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 14 (14 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 226 | /admin/users/roles | admin | user_management | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 13 (13 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 227 | /admin/vendors | portals | inventory | IN_SCOPE | A_route_tables | 3 (3 ok / 0 missing) | 9 (9 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 228 | /admin/website | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 229 | /admin/website/analytics | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 15 (15 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |
| 230 | /admin/website/cms | admin | other_admin | IN_SCOPE | S_server_direct_db | 0 (server-direct or component) | 12 (12 live / 0 missing: ) | NOT PAGE-TRACED — wiring in child component; awaiting component walk + screenshot |

## Nav / quick-action leaves (rows 231–296)

| # | Section / action | URL | Scope | Page exists? | Verdict |
|---:|---|---|---|---|---|
| 231 | portal-nav: dashboard | /admin/dashboard | IN_SCOPE | yes | Resolves to a page leaf above |
| 232 | portal-nav: customers | /admin/customers | IN_SCOPE | yes | Resolves to a page leaf above |
| 233 | portal-nav: pets | /admin/pets | IN_SCOPE | no | NOT BUILT — nav section with no page file (verify by walk; do not assume a page) |
| 234 | portal-nav: appointments | /admin/appointments | OUT_OF_SCOPE_Appointments | no | OUT OF SCOPE — not a gap |
| 235 | portal-nav: grooming-records | /admin/grooming-records | OUT_OF_SCOPE_Appointments | no | OUT OF SCOPE — not a gap |
| 236 | portal-nav: calendar | /admin/calendar | OUT_OF_SCOPE_Appointments | no | OUT OF SCOPE — not a gap |
| 237 | portal-nav: services | /admin/services | IN_SCOPE | no | NOT BUILT — nav section with no page file (verify by walk; do not assume a page) |
| 238 | portal-nav: staff | /admin/staff | IN_SCOPE | yes | Resolves to a page leaf above |
| 239 | portal-nav: schedule | /admin/schedule | IN_SCOPE | no | NOT BUILT — nav section with no page file (verify by walk; do not assume a page) |
| 240 | portal-nav: orders | /admin/orders | IN_SCOPE | yes | Resolves to a page leaf above |
| 241 | portal-nav: order-details | /admin/order-details | IN_SCOPE | yes | Resolves to a page leaf above |
| 242 | portal-nav: products | /admin/products | IN_SCOPE | yes | Resolves to a page leaf above |
| 243 | portal-nav: categories | /admin/categories | IN_SCOPE | yes | Resolves to a page leaf above |
| 244 | portal-nav: catalog | /admin/catalog | IN_SCOPE | yes | Resolves to a page leaf above |
| 245 | portal-nav: media | /admin/media | IN_SCOPE | yes | Resolves to a page leaf above |
| 246 | portal-nav: brands | /admin/brands | IN_SCOPE | yes | Resolves to a page leaf above |
| 247 | portal-nav: filters | /admin/filters | IN_SCOPE | yes | Resolves to a page leaf above |
| 248 | portal-nav: inventory | /admin/inventory | IN_SCOPE | yes | Resolves to a page leaf above |
| 249 | portal-nav: shipping | /admin/shipping | IN_SCOPE | yes | Resolves to a page leaf above |
| 250 | portal-nav: returns | /admin/returns | IN_SCOPE | yes | Resolves to a page leaf above |
| 251 | portal-nav: purchase-orders | /admin/purchase-orders | IN_SCOPE | yes | Resolves to a page leaf above |
| 252 | portal-nav: supplier-orders | /admin/supplier-orders | IN_SCOPE | yes | Resolves to a page leaf above |
| 253 | portal-nav: promotions | /admin/promotions | IN_SCOPE | yes | Resolves to a page leaf above |
| 254 | portal-nav: newsletter | /admin/newsletter | IN_SCOPE | yes | Resolves to a page leaf above |
| 255 | portal-nav: books | /admin/books | IN_SCOPE | yes | Resolves to a page leaf above |
| 256 | portal-nav: invoices | /admin/invoices | IN_SCOPE | yes | Resolves to a page leaf above |
| 257 | portal-nav: payments | /admin/payments | IN_SCOPE | yes | Resolves to a page leaf above |
| 258 | portal-nav: deposits | /admin/deposits | IN_SCOPE | yes | Resolves to a page leaf above |
| 259 | portal-nav: refunds | /admin/refunds | IN_SCOPE | yes | Resolves to a page leaf above |
| 260 | portal-nav: gift-cards | /admin/gift-cards | IN_SCOPE | yes | Resolves to a page leaf above |
| 261 | portal-nav: payroll | /admin/payroll | IN_SCOPE | yes | Resolves to a page leaf above |
| 262 | portal-nav: taxes | /admin/taxes | IN_SCOPE | yes | Resolves to a page leaf above |
| 263 | portal-nav: reports | /admin/reports | IN_SCOPE | yes | Resolves to a page leaf above |
| 264 | portal-nav: analytics | /admin/analytics | IN_SCOPE | yes | Resolves to a page leaf above |
| 265 | portal-nav: social | /admin/social | IN_SCOPE | yes | Resolves to a page leaf above |
| 266 | portal-nav: social/platform-keys | /admin/social/platform-keys | IN_SCOPE | no | NOT BUILT — nav section with no page file (verify by walk; do not assume a page) |
| 267 | portal-nav: financial-settings | /admin/financial-settings | IN_SCOPE | yes | Resolves to a page leaf above |
| 268 | portal-nav: stripe-connections | /admin/stripe-connections | IN_SCOPE | no | NOT BUILT — nav section with no page file (verify by walk; do not assume a page) |
| 269 | portal-nav: advertising | /admin/advertising | OUT_OF_SCOPE | yes | OUT OF SCOPE — not a gap |
| 270 | portal-nav: pos | /admin/pos | IN_SCOPE | yes | Resolves to a page leaf above |
| 271 | portal-nav: subscriptions | /admin/subscriptions | IN_SCOPE | yes | Resolves to a page leaf above |
| 272 | portal-nav: sellers | /admin/sellers | OUT_OF_SCOPE | yes | OUT OF SCOPE — not a gap |
| 273 | portal-nav: sellers/review-queue | /admin/sellers/review-queue | OUT_OF_SCOPE | yes | OUT OF SCOPE — not a gap |
| 274 | portal-nav: sellers/advertising | /admin/sellers/advertising | OUT_OF_SCOPE | yes | OUT OF SCOPE — not a gap |
| 275 | portal-nav: listings | /admin/listings | IN_SCOPE | yes | Resolves to a page leaf above |
| 276 | portal-nav: catalog-review | /admin/catalog-review | IN_SCOPE | yes | Resolves to a page leaf above |
| 277 | portal-nav: brand-registry | /admin/brand-registry | IN_SCOPE | yes | Resolves to a page leaf above |
| 278 | portal-nav: fees | /admin/fees | IN_SCOPE | yes | Resolves to a page leaf above |
| 279 | portal-nav: trust-safety | /admin/trust-safety | IN_SCOPE | yes | Resolves to a page leaf above |
| 280 | portal-nav: messages | /admin/messages | IN_SCOPE | yes | Resolves to a page leaf above |
| 281 | portal-nav: settings | /admin/settings | IN_SCOPE | yes | Resolves to a page leaf above |
| 282 | portal-nav: identity-grants | /admin/identity-grants | IN_SCOPE | yes | Resolves to a page leaf above |
| 283 | portal-nav: policies | /admin/policies | IN_SCOPE | yes | Resolves to a page leaf above |
| 284 | portal-nav: docs | /admin/docs | IN_SCOPE | yes | Resolves to a page leaf above |
| 285 | portal-nav: franchise | /admin/franchise | IN_SCOPE | yes | Resolves to a page leaf above |
| 286 | portal-nav: franchise/signup | /admin/franchise/signup | IN_SCOPE | yes | Resolves to a page leaf above |
| 287 | quick-action: View storefront (header footer link in portals layout) | / | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 288 | quick-action: Tenant switcher (header tenant switcher, /api/admin/tenants/switchable) | /admin/dashboard | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 289 | quick-action: Search / Cmd+K palette (GlobalCommandPalette, QUICK_ACTIONS registry (204 actions)) | /admin/dashboard | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 290 | quick-action: Register Customer (quick modal) (QuickActionModals customer, POST crm_add_customer) | /admin/customers | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 291 | quick-action: Process Payment (quick modal) (QuickActionModals payment) | /admin/payments | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 292 | quick-action: Generate Invoice (quick modal) (QuickActionModals invoice) | /admin/invoices | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 293 | quick-action: Create Order (orders action) (useCreateOrder hook, orders page) | /admin/orders | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 294 | quick-action: Create Purchase Order (orders action) (useCreatePurchaseOrder hook) | /admin/purchase-orders | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 295 | quick-action: Packing Slip (orders action) (usePrintPackingSlip hook, /admin/orders/[id]/packing-slip) | /admin/orders | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |
| 296 | quick-action: Export Orders CSV (orders action) (useExportOrdersCsv hook) | /admin/orders | IN_SCOPE | — (action, not a page) | Code-complete, awaiting user-journey screenshot |

## User-journey steps (every in-scope leaf, local dev)

1. Run the dev sandbox (bun run dev) in the repo working copy. 2. Sign in as the W1 test user (clearly labeled w1 test
account; see final-verification.md §8 for the account label — the password is never written in a report).
3. Open http://localhost:3000<leaf URL>. 4. Exercise the page as a user: list loads, search, sort, filters, buttons,
create/edit where the page offers them. 5. Screenshot the result. Until step 5 is done by the parent browser walk,
the leaf stays 'code-complete, awaiting user-journey screenshot' — never 'done'.

-- F1 from the database wiring audit: 32 tables had RLS OFF while
-- the public anon/authenticated roles held full grants (incl.
-- DELETE) — anyone with the site's public anon key could read or
-- wipe them through PostgREST. The application never reads data
-- with the anon key (every query runs through the service-role
-- server client, which bypasses RLS), so enabling RLS with no
-- policies is a pure exposure fix: anon + authenticated get
-- nothing, the app is untouched.
alter table public."cart_items" enable row level security;
alter table public."carts" enable row level security;
alter table public."design_assets" enable row level security;
alter table public."design_files" enable row level security;
alter table public."designs" enable row level security;
alter table public."erp_purchase_order_lines" enable row level security;
alter table public."erp_purchase_orders" enable row level security;
alter table public."fulfillment_items" enable row level security;
alter table public."fulfillment_orders" enable row level security;
alter table public."integration_keys" enable row level security;
alter table public."order_fulfillment_logs" enable row level security;
alter table public."order_items" enable row level security;
alter table public."partner_portals" enable row level security;
alter table public."partner_pushes" enable row level security;
alter table public."product_canvas_templates" enable row level security;
alter table public."product_collections" enable row level security;
alter table public."profiles" enable row level security;
alter table public."projects" enable row level security;
alter table public."provider_jobs" enable row level security;
alter table public."social_accounts" enable row level security;
alter table public."social_post_networks" enable row level security;
alter table public."supplier_catalog_products" enable row level security;
alter table public."supplier_catalog_variants" enable row level security;
alter table public."supplier_import_items" enable row level security;
alter table public."supplier_imports" enable row level security;
alter table public."supplier_product_mappings" enable row level security;
alter table public."suppliers" enable row level security;
alter table public."tenants" enable row level security;
alter table public."user_session_tabs" enable row level security;
alter table public."user_tenants" enable row level security;
alter table public."user_workspace_sessions" enable row level security;
alter table public."variant_fulfillment_routes" enable row level security;

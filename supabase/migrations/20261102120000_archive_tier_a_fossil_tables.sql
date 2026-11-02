-- Archive Tier A fossil tables (owner disposition grant, 2026-11-02).
-- 34 tables verified on 2026-11-02: 0 rows (exact count), no code reference, no view,
-- no database function, no trigger, no inbound FK from outside this set.
-- Children of in-set parents drop first. DDL archived at
-- notes/data-census/archive/tier-a-ddl.sql (reversal = re-run the DDL).
-- NOT YET APPLIED to the live database when committed.

DROP TABLE IF EXISTS public."recurring_invoice_items";
DROP TABLE IF EXISTS public."related_search_page_products";
DROP TABLE IF EXISTS public."vendor_invoice_lines";
DROP TABLE IF EXISTS public."app_password_credentials";
DROP TABLE IF EXISTS public."bank_transactions";
DROP TABLE IF EXISTS public."dropship_pipe_attempts";
DROP TABLE IF EXISTS public."dropship_pipe_mappings";
DROP TABLE IF EXISTS public."estimate_items";
DROP TABLE IF EXISTS public."feedback_submissions";
DROP TABLE IF EXISTS public."geo_zip_cache";
DROP TABLE IF EXISTS public."goods_receipt_lines";
DROP TABLE IF EXISTS public."location_hour_exceptions";
DROP TABLE IF EXISTS public."location_hours";
DROP TABLE IF EXISTS public."node_associations";
DROP TABLE IF EXISTS public."oauth_states";
DROP TABLE IF EXISTS public."page_components";
DROP TABLE IF EXISTS public."paypal_webhook_events";
DROP TABLE IF EXISTS public."pdp_behavior_scores";
DROP TABLE IF EXISTS public."perk_ledger";
DROP TABLE IF EXISTS public."perk_rules";
DROP TABLE IF EXISTS public."recurring_invoices";
DROP TABLE IF EXISTS public."related_search_pages";
DROP TABLE IF EXISTS public."seo_overrides";
DROP TABLE IF EXISTS public."seo_templates";
DROP TABLE IF EXISTS public."shop_category_images";
DROP TABLE IF EXISTS public."shop_image_dims";
DROP TABLE IF EXISTS public."ssp_endpoints";
DROP TABLE IF EXISTS public."stg_feed";
DROP TABLE IF EXISTS public."stripe_webhook_events";
DROP TABLE IF EXISTS public."supply_service_map";
DROP TABLE IF EXISTS public."taxonomy_category_bridge";
DROP TABLE IF EXISTS public."transaction_tags";
DROP TABLE IF EXISTS public."variant_axis_values";
DROP TABLE IF EXISTS public."vendor_invoices";

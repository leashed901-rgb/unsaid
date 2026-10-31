-- ADD COLUMN for missing columns on existing tables (non-risky only)
-- Lane 3 schema import (owner order 2026-10-30 18:48 CDT): additive only.
-- Source of record: AAPawZ supabase/schema.sql + supabase/migrations.

ALTER TABLE "public"."acct_ar_invoices" ADD COLUMN "pet_id" "uuid";

ALTER TABLE "public"."acct_estimates" ADD COLUMN "pet_id" "uuid";

ALTER TABLE "public"."acct_estimates" ADD COLUMN "appointment_id" "uuid";

ALTER TABLE "public"."acct_estimates" ADD COLUMN "issue_date" "date" DEFAULT CURRENT_DATE NOT NULL;

ALTER TABLE "public"."acct_estimates" ADD COLUMN "sent_at" timestamp with time zone;

ALTER TABLE "public"."acct_estimates" ADD COLUMN "viewed_at" timestamp with time zone;

ALTER TABLE "public"."acct_estimates" ADD COLUMN "accepted_at" timestamp with time zone;

ALTER TABLE "public"."acct_estimates" ADD COLUMN "declined_at" timestamp with time zone;

ALTER TABLE "public"."acct_estimates" ADD COLUMN "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL;

ALTER TABLE "public"."acct_estimates" ADD COLUMN "created_by" "uuid";

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "interval_count" integer DEFAULT 1 NOT NULL;

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "starts_on" "date" DEFAULT CURRENT_DATE NOT NULL;

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "ends_on" "date";

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "next_run_on" "date";

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "last_run_on" "date";

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "occurrences_limit" integer;

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "occurrences_done" integer DEFAULT 0 NOT NULL;

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "auto_send" boolean DEFAULT false NOT NULL;

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "auto_charge" boolean DEFAULT false NOT NULL;

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "payment_method_id" "uuid";

ALTER TABLE "public"."acct_recurring_invoices" ADD COLUMN "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL;

ALTER TABLE "public"."brands" ADD COLUMN "description" "text";

ALTER TABLE "public"."brands" ADD COLUMN "website" "text";

ALTER TABLE "public"."brands" ADD COLUMN "pricing_tier" "text";

ALTER TABLE "public"."brands" ADD COLUMN "owner_seller_id" "uuid";

ALTER TABLE "public"."brands" ADD COLUMN "status" "text" DEFAULT 'draft'::"text" NOT NULL;

ALTER TABLE "public"."brands" ADD COLUMN "published_at" timestamp with time zone;

ALTER TABLE "public"."brands" ADD COLUMN "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL;

ALTER TABLE "public"."brands" ADD COLUMN "product_count" integer DEFAULT 0;

ALTER TABLE "public"."brands" ADD COLUMN "wholesale_confirmed" boolean DEFAULT false;

ALTER TABLE "public"."brands" ADD COLUMN "trademark_registration" text,
  ADD COLUMN IF NOT EXISTS trademark_verification_status text DEFAULT 'not_submitted',
  ADD COLUMN IF NOT EXISTS trademark_verified_by text,
  ADD COLUMN IF NOT EXISTS trademark_verified_at timestamptz,
  ADD COLUMN IF NOT EXISTS trademark_verification_notes text;

ALTER TABLE "public"."categories" ADD COLUMN "landing" "text";

ALTER TABLE "public"."crm_customers" ADD COLUMN "preferred_groomer_id" "uuid";

ALTER TABLE "public"."erp_orders" ADD COLUMN "crm_pet_id" "uuid";

ALTER TABLE "public"."crm_conversations" ADD COLUMN "pet_id" "uuid";

ALTER TABLE "public"."crm_customer_preferences" ADD COLUMN "preferred_groomer_id" "uuid";

ALTER TABLE "public"."crm_customer_preferences" ADD COLUMN "preferred_shampoo" "text";

ALTER TABLE "public"."crm_customer_preferences" ADD COLUMN "preferred_cut_style" "text";

ALTER TABLE "public"."crm_documents" ADD COLUMN "pet_id" "uuid";

ALTER TABLE "public"."crm_notes" ADD COLUMN "pet_id" "uuid";

ALTER TABLE "public"."crm_notes" ADD COLUMN "grooming_record_id" "uuid";

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "owner_user_id" "uuid";

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "entity_type" "text" NOT NULL;

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "filters" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL;

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "columns" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL;

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "sort_definition" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL;

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "is_shared" boolean DEFAULT false NOT NULL;

ALTER TABLE "public"."crm_saved_views" ADD COLUMN "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL;

ALTER TABLE "public"."crm_segment_memberships" ADD COLUMN "pet_id" "uuid";

ALTER TABLE "public"."erp_order_lines" ADD COLUMN "crm_pet_id" "uuid";

ALTER TABLE "public"."erp_purchase_order_lines" ADD COLUMN "quantity_ordered" numeric(18,4) NOT NULL;

ALTER TABLE "public"."erp_purchase_order_lines" ADD COLUMN "tax_amount" numeric(18,4) DEFAULT 0 NOT NULL;

ALTER TABLE "public"."erp_purchase_orders" ADD COLUMN "warehouse_id" "uuid";

ALTER TABLE "public"."erp_purchase_orders" ADD COLUMN "expected_date" "date";

ALTER TABLE "public"."erp_purchase_orders" ADD COLUMN "shipping_total" numeric(18,4) DEFAULT 0 NOT NULL;

ALTER TABLE "public"."product_reviews" ADD COLUMN "productId" "text" NOT NULL;

ALTER TABLE "public"."product_reviews" ADD COLUMN "author" "text" NOT NULL;

ALTER TABLE "public"."product_reviews" ADD COLUMN "verified" boolean DEFAULT true;

ALTER TABLE "public"."product_reviews" ADD COLUMN "createdAt" timestamp with time zone DEFAULT "now"();

ALTER TABLE "public"."product_reviews" ADD COLUMN "updatedAt" timestamp with time zone DEFAULT "now"();

ALTER TABLE "public"."product_reviews" ADD COLUMN "status" "text";

ALTER TABLE "public"."product_reviews" ADD COLUMN "tenant_id" "uuid" NOT NULL;

ALTER TABLE "public"."product_variants" ADD COLUMN "gtin" "text";

ALTER TABLE "public"."product_variants" ADD COLUMN "mpn" "text";

ALTER TABLE "public"."product_variants" ADD COLUMN "name_suffix" "text";

ALTER TABLE "public"."product_variants" ADD COLUMN "weight_lb" numeric(10,3);

ALTER TABLE "public"."product_variants" ADD COLUMN "length_in" numeric(10,2);

ALTER TABLE "public"."product_variants" ADD COLUMN "width_in" numeric(10,2);

ALTER TABLE "public"."product_variants" ADD COLUMN "height_in" numeric(10,2);

ALTER TABLE "public"."product_variants" ADD COLUMN "status" "text" DEFAULT 'active'::"text" NOT NULL;

ALTER TABLE "public"."product_variants" ADD COLUMN "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL;

ALTER TABLE "public"."product_variants" ADD COLUMN "variant_title" "text";

ALTER TABLE "public"."product_variants" ADD COLUMN "in_stock" boolean;

ALTER TABLE "public"."product_variants" ADD COLUMN "stock_quantity" integer;

ALTER TABLE "public"."product_variants" ADD COLUMN "reorder_level" integer;

ALTER TABLE "public"."product_variants" ADD COLUMN "weight_grams" integer;

ALTER TABLE "public"."product_variants" ADD COLUMN "option_size" "text";

ALTER TABLE "public"."product_variants" ADD COLUMN "option_color" "text";

ALTER TABLE "public"."products" ADD COLUMN "short_description" "text";

ALTER TABLE "public"."products" ADD COLUMN "details" "text";

ALTER TABLE "public"."products" ADD COLUMN "specifications" "text";

ALTER TABLE "public"."products" ADD COLUMN "directions" "text";

ALTER TABLE "public"."products" ADD COLUMN "warnings" "text";

ALTER TABLE "public"."products" ADD COLUMN "is_featured" boolean DEFAULT false NOT NULL;

ALTER TABLE "public"."products" ADD COLUMN "created_by_seller_id" "uuid";

ALTER TABLE "public"."products" ADD COLUMN "published_at" timestamp with time zone;

ALTER TABLE "public"."products" ADD COLUMN "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL;

ALTER TABLE "public"."products" ADD COLUMN "title" "text";

ALTER TABLE "public"."products" ADD COLUMN "handle" "text";

ALTER TABLE "public"."products" ADD COLUMN "description_html" "text";

ALTER TABLE "public"."products" ADD COLUMN "brand" "text";

ALTER TABLE "public"."products" ADD COLUMN "pet" "text";

ALTER TABLE "public"."products" ADD COLUMN "fulfillment_type" "text" DEFAULT 'stocked'::"text" NOT NULL;

ALTER TABLE "public"."products" ADD COLUMN "owner_type" "text" DEFAULT 'platform'::"text" NOT NULL;

ALTER TABLE "public"."products" ADD COLUMN "owner_id" "uuid";

ALTER TABLE "public"."products" ADD COLUMN "supplier_id" "uuid";

ALTER TABLE "public"."products" ADD COLUMN "source_product_id" "text";

ALTER TABLE "public"."products" ADD COLUMN "tags" "text"[];

ALTER TABLE "public"."products" ADD COLUMN "is_new" boolean DEFAULT false;

ALTER TABLE "public"."products" ADD COLUMN "is_sale" boolean DEFAULT false;

ALTER TABLE "public"."products" ADD COLUMN "is_best_seller" boolean DEFAULT false;

ALTER TABLE "public"."products" ADD COLUMN "is_salon_favorite" boolean DEFAULT false;

ALTER TABLE "public"."tenants" ADD COLUMN "active" boolean DEFAULT true NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "stripe_connect_account_id" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "stripe_connect_status" "text" DEFAULT 'not_started'::"text" NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "stripe_customer_id" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "stripe_subscription_id" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "subscription_status" "text" DEFAULT 'trialing'::"text" NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "plan_tier" "text" DEFAULT 'starter'::"text" NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "tenant_kind" "text" DEFAULT 'organization'::"text" NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "status" "text" DEFAULT 'active'::"text" NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "legal_name" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "dba_name" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "tax_id" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "logo_url" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "logo_dark_url" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "favicon_url" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "primary_color" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "secondary_color" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "accent_color" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "brand_font" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "support_email" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "support_phone" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "website_url" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "custom_domain" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "social_links" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL;

ALTER TABLE "public"."tenants" ADD COLUMN "primary_domain" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "seo_identity" "text";

ALTER TABLE "public"."tenants" ADD COLUMN "default_currency" character(3) DEFAULT 'USD'::"bpchar";

ALTER TABLE "public"."tenants" ADD COLUMN "settings" "jsonb" DEFAULT '{}'::"jsonb";

ALTER TABLE "public"."tenants" ADD COLUMN "backup_addon_enabled" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."tenants" ADD COLUMN "template_key" text;

ALTER TABLE "public"."tenants" ADD COLUMN "website_mode" text NOT NULL DEFAULT 'template';

ALTER TABLE "public"."social_accounts" ADD COLUMN seller_id uuid not null references public.sellers(id);

ALTER TABLE "public"."social_accounts" ADD COLUMN platform public.social_platform not null;

ALTER TABLE "public"."social_accounts" ADD COLUMN platform_account_id text not null;

ALTER TABLE "public"."social_accounts" ADD COLUMN access_status text not null default 'approved';

ALTER TABLE "public"."social_accounts" ADD COLUMN review_state text not null default 'not_required' check (review_state in ('not_required','dev_mode','pending_review','approved','private_only_until_approved'));

ALTER TABLE "public"."social_accounts" ADD COLUMN auth_type text not null default 'oauth2_user' check (auth_type in ('oauth2_user','oauth2_system_user','bot_token','app_password','atproto_oauth'));

ALTER TABLE "public"."social_accounts" ADD COLUMN capability text not null default 'server_publish' check (capability in ('server_publish','messaging','user_handoff','store_content'));

ALTER TABLE "public"."social_accounts" ADD COLUMN expires_at timestamptz;

ALTER TABLE "public"."social_accounts" ADD COLUMN last_health_check_at timestamptz;

ALTER TABLE "public"."social_accounts" ADD COLUMN last_refresh_error text;

ALTER TABLE "public"."social_accounts" ADD COLUMN deleted_at timestamptz;

ALTER TABLE "public"."social_posts" ADD COLUMN author_id uuid;

ALTER TABLE "public"."social_posts" ADD COLUMN body text;

ALTER TABLE "public"."social_posts" ADD COLUMN title text;

ALTER TABLE "public"."social_posts" ADD COLUMN link_url text;

ALTER TABLE "public"."social_posts" ADD COLUMN listing_id uuid;

ALTER TABLE "public"."social_posts" ADD COLUMN queued_slot_id uuid;

ALTER TABLE "public"."social_posts" ADD COLUMN series_id uuid;

ALTER TABLE "public"."social_posts" ADD COLUMN updated_at timestamptz not null default now();

-- APPLY LEDGER (2026-10-30, Lane 3): all statements above applied, plus 69
-- further ADD COLUMNs recovered from multi-action ALTERs in the migrations
-- (applied live; regenerate this file from the plan before relying on it as
-- the sole record). HELD as conflicts (NOT NULL, no default, populated table —
-- need a backfill decision): acct_recurring_invoices.template_name,
-- social_posts.seller_id, social_posts.idempotency_key. Throttled by the
-- Management API (429) before applying — plain retries: identity_grants
-- .location_ids, identity_grants.capabilities, platform_capabilities.conditions.
-- Note: product_reviews gained AAPawZ's quoted camelCase columns
-- ("productId"/"createdAt"/"updatedAt") alongside Unsaid's snake_case ones.

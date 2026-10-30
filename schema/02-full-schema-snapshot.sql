-- Unsaid Memories — full schema snapshot
-- Generated 2026-10-30T17:22:01.804Z from the live database (schema only, no data).
-- Apply to a fresh Supabase project in one pass, then run the app migrations in supabase/migrations/ if any are newer than this snapshot.

CREATE EXTENSION IF NOT EXISTS "pg_cron";
CREATE EXTENSION IF NOT EXISTS "pg_net";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "supabase_vault";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

DO $$ BEGIN CREATE TYPE public."product_view_angle" AS ENUM ('FRONT', 'BACK', 'LEFT_SIDE', 'RIGHT_SIDE', 'WRAPAROUND', 'TOP_DOWN', 'INSIDE_LABEL'); EXCEPTION WHEN duplicate_object THEN null; END $$;

CREATE TABLE IF NOT EXISTS public."acct_ap_bill_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "bill_id" uuid NOT NULL,
  "line_no" integer NOT NULL,
  "description" text NOT NULL,
  "quantity" numeric(24,6) NOT NULL DEFAULT 1,
  "unit_cost" numeric(24,6) NOT NULL DEFAULT 0,
  "line_subtotal" numeric(24,6) NOT NULL DEFAULT 0,
  "tax_code_id" uuid,
  "tax_amount" numeric(24,6) NOT NULL DEFAULT 0,
  "expense_account_id" uuid NOT NULL,
  "purchase_order_ref" text,
  "item_ref" text,
  "dimensions" jsonb NOT NULL,
  "tenant_id" uuid NOT NULL DEFAULT '652fd2be-d19a-4778-835d-db38094d7718'::uuid
);
CREATE TABLE IF NOT EXISTS public."acct_ap_bills" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "vendor_id" uuid NOT NULL,
  "bill_number" text NOT NULL,
  "bill_date" date NOT NULL,
  "due_date" date NOT NULL,
  "currency" character(3) NOT NULL,
  "exchange_rate" numeric(24,12) NOT NULL DEFAULT 1,
  "subtotal" numeric(24,6) NOT NULL DEFAULT 0,
  "tax_total" numeric(24,6) NOT NULL DEFAULT 0,
  "discount_total" numeric(24,6) NOT NULL DEFAULT 0,
  "total" numeric(24,6) NOT NULL DEFAULT 0,
  "amount_paid" numeric(24,6) NOT NULL DEFAULT 0,
  "amount_credited" numeric(24,6) NOT NULL DEFAULT 0,
  "status" text NOT NULL,
  "external_id" text,
  "source_system" text,
  "posted_journal_id" uuid,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_ap_payments" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "vendor_id" uuid,
  "payment_number" text NOT NULL,
  "payment_date" date NOT NULL,
  "currency" character(3) NOT NULL,
  "amount" numeric(24,6) NOT NULL,
  "payment_method" text NOT NULL,
  "status" text NOT NULL,
  "cash_account_id" uuid NOT NULL,
  "reference" text,
  "processor" text,
  "processor_transaction_id" text,
  "posted_journal_id" uuid
);
CREATE TABLE IF NOT EXISTS public."acct_ar_invoice_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "invoice_id" uuid NOT NULL,
  "line_no" integer NOT NULL,
  "description" text NOT NULL,
  "quantity" numeric(24,6) NOT NULL DEFAULT 1,
  "unit_price" numeric(24,6) NOT NULL DEFAULT 0,
  "discount_amount" numeric(24,6) NOT NULL DEFAULT 0,
  "line_subtotal" numeric(24,6) NOT NULL DEFAULT 0,
  "tax_code_id" uuid,
  "tax_amount" numeric(24,6) NOT NULL DEFAULT 0,
  "revenue_account_id" uuid NOT NULL,
  "item_ref" text,
  "service_date" date,
  "dimensions" jsonb NOT NULL,
  "tenant_id" uuid NOT NULL DEFAULT '652fd2be-d19a-4778-835d-db38094d7718'::uuid
);
CREATE TABLE IF NOT EXISTS public."acct_ar_invoices" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "customer_id" uuid NOT NULL,
  "invoice_number" text NOT NULL,
  "invoice_date" date NOT NULL,
  "due_date" date NOT NULL,
  "currency" character(3) NOT NULL,
  "exchange_rate" numeric(24,12) NOT NULL DEFAULT 1,
  "subtotal" numeric(24,6) NOT NULL DEFAULT 0,
  "tax_total" numeric(24,6) NOT NULL DEFAULT 0,
  "discount_total" numeric(24,6) NOT NULL DEFAULT 0,
  "total" numeric(24,6) NOT NULL DEFAULT 0,
  "amount_paid" numeric(24,6) NOT NULL DEFAULT 0,
  "amount_credited" numeric(24,6) NOT NULL DEFAULT 0,
  "status" text NOT NULL,
  "terms" text,
  "notes" text,
  "external_id" text,
  "source_system" text,
  "posted_journal_id" uuid,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "appointment_id" uuid,
  "sent_at" timestamp with time zone,
  "resent_count" integer NOT NULL DEFAULT 0,
  "last_reminder_at" timestamp with time zone,
  "reminder_count" integer NOT NULL DEFAULT 0,
  "viewed_at" timestamp with time zone,
  "voided_at" timestamp with time zone,
  "voided_by" uuid,
  "void_reason" text,
  "paid_at" timestamp with time zone,
  "deposit_paid" numeric NOT NULL DEFAULT 0,
  "source_customer_id" text,
  "booking_id" text
);
CREATE TABLE IF NOT EXISTS public."acct_ar_receipts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "customer_id" uuid,
  "receipt_number" text NOT NULL,
  "receipt_date" date NOT NULL,
  "currency" character(3) NOT NULL,
  "amount" numeric(24,6) NOT NULL,
  "payment_method" text NOT NULL,
  "status" text NOT NULL,
  "deposit_account_id" uuid NOT NULL,
  "reference" text,
  "processor" text,
  "processor_transaction_id" text,
  "posted_journal_id" uuid
);
CREATE TABLE IF NOT EXISTS public."acct_bank_accounts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "name" text NOT NULL,
  "institution_name" text,
  "account_type" text NOT NULL,
  "masked_account_number" text,
  "currency" character(3) NOT NULL,
  "gl_account_id" uuid NOT NULL,
  "provider" text,
  "provider_connection_id" text,
  "provider_account_id" text,
  "last_sync_at" timestamp with time zone,
  "is_active" boolean NOT NULL DEFAULT true,
  "metadata" jsonb NOT NULL,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_bank_transactions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "bank_account_id" uuid NOT NULL,
  "statement_id" uuid,
  "transaction_date" date NOT NULL,
  "posted_date" date,
  "amount" numeric(24,6) NOT NULL,
  "currency" character(3) NOT NULL,
  "description" text,
  "payee" text,
  "reference" text,
  "provider_transaction_id" text,
  "transaction_hash" text,
  "match_status" text NOT NULL,
  "matched_journal_line_id" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_chart_of_accounts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "parent_account_id" uuid,
  "code" text NOT NULL,
  "name" text NOT NULL,
  "account_type" text NOT NULL,
  "normal_balance" text NOT NULL,
  "subtype" text,
  "description" text,
  "currency" character(3),
  "is_control_account" boolean NOT NULL DEFAULT false,
  "is_reconcilable" boolean NOT NULL DEFAULT false,
  "is_posting_allowed" boolean NOT NULL DEFAULT true,
  "is_system" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "metadata" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_currencies" (
  "code" character(3) NOT NULL,
  "name" text NOT NULL,
  "symbol" text,
  "minor_units" smallint NOT NULL DEFAULT 2,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "tenant_id" uuid NOT NULL DEFAULT '652fd2be-d19a-4778-835d-db38094d7718'::uuid
);
CREATE TABLE IF NOT EXISTS public."acct_customers" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "external_customer_id" text,
  "customer_number" text NOT NULL,
  "legal_name" text NOT NULL,
  "email" text,
  "phone" text,
  "currency" character(3) NOT NULL,
  "payment_terms_days" integer NOT NULL DEFAULT 30,
  "credit_limit" numeric(24,6),
  "ar_account_id" uuid NOT NULL,
  "default_revenue_account_id" uuid,
  "tax_number" text,
  "tax_exempt" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "metadata" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_disputes" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid,
  "dispute_number" text NOT NULL,
  "customer_id" uuid,
  "invoice_id" uuid,
  "order_ref" text,
  "processor" text NOT NULL DEFAULT 'stripe'::text,
  "processor_dispute_id" text,
  "kind" text NOT NULL DEFAULT 'chargeback'::text,
  "reason" text,
  "amount" numeric NOT NULL DEFAULT 0,
  "currency" character(3) NOT NULL DEFAULT 'USD'::bpchar,
  "status" text NOT NULL DEFAULT 'open'::text,
  "evidence_due_at" date,
  "evidence_notes" text,
  "posted_journal_id" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_estimates" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid,
  "customer_id" uuid,
  "estimate_number" text NOT NULL,
  "estimate_date" date NOT NULL DEFAULT CURRENT_DATE,
  "expiry_date" date,
  "currency" character(3) NOT NULL DEFAULT 'USD'::bpchar,
  "subtotal" numeric NOT NULL DEFAULT 0,
  "tax_total" numeric NOT NULL DEFAULT 0,
  "discount_total" numeric NOT NULL DEFAULT 0,
  "total" numeric NOT NULL DEFAULT 0,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "terms" text,
  "notes" text,
  "converted_invoice_id" uuid,
  "lines" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_fiscal_years" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "fiscal_year" integer NOT NULL,
  "start_date" date NOT NULL,
  "end_date" date NOT NULL,
  "is_adjustment_year" boolean NOT NULL DEFAULT false
);
CREATE TABLE IF NOT EXISTS public."acct_gift_card_transactions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "gift_card_id" uuid NOT NULL,
  "txn_type" text NOT NULL,
  "amount" numeric NOT NULL DEFAULT 0,
  "balance_after" numeric NOT NULL DEFAULT 0,
  "reference" text,
  "notes" text,
  "posted_journal_id" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_gift_cards" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid,
  "code" text NOT NULL,
  "kind" text NOT NULL DEFAULT 'gift_card'::text,
  "status" text NOT NULL DEFAULT 'active'::text,
  "initial_amount" numeric NOT NULL DEFAULT 0,
  "balance" numeric NOT NULL DEFAULT 0,
  "currency" character(3) NOT NULL DEFAULT 'USD'::bpchar,
  "customer_id" uuid,
  "issued_to_email" text,
  "issued_reason" text,
  "expires_at" date,
  "posted_journal_id" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_journal_batches" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "book_id" uuid NOT NULL,
  "batch_no" text NOT NULL,
  "source" text NOT NULL,
  "status" text NOT NULL,
  "description" text,
  "source_system" text,
  "external_id" text,
  "idempotency_key" text,
  "created_by" uuid,
  "approved_by" uuid,
  "posted_by" uuid,
  "approved_at" timestamp with time zone,
  "posted_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_journal_entries" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "book_id" uuid NOT NULL,
  "batch_id" uuid NOT NULL,
  "period_id" uuid NOT NULL,
  "entry_no" bigint NOT NULL,
  "entry_date" date NOT NULL,
  "document_date" date,
  "posting_date" date NOT NULL,
  "source" text NOT NULL,
  "source_id" text,
  "reference" text,
  "memo" text,
  "currency" character(3) NOT NULL,
  "exchange_rate" numeric(24,12) NOT NULL DEFAULT 1,
  "total_debit" numeric(24,6) NOT NULL DEFAULT 0,
  "total_credit" numeric(24,6) NOT NULL DEFAULT 0,
  "status" text NOT NULL,
  "reversal_of_id" uuid,
  "created_by" uuid,
  "posted_by" uuid,
  "posted_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_journal_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid NOT NULL,
  "journal_entry_id" uuid NOT NULL,
  "line_no" integer NOT NULL,
  "account_id" uuid NOT NULL,
  "description" text,
  "debit" numeric(24,6) NOT NULL DEFAULT 0,
  "credit" numeric(24,6) NOT NULL DEFAULT 0,
  "transaction_currency" character(3),
  "transaction_debit" numeric(24,6) NOT NULL DEFAULT 0,
  "transaction_credit" numeric(24,6) NOT NULL DEFAULT 0,
  "exchange_rate" numeric(24,12) NOT NULL DEFAULT 1,
  "customer_id" text,
  "vendor_id" text,
  "employee_id" text,
  "project_id" text,
  "department_id" text,
  "location_id" text,
  "tax_code_id" uuid,
  "source_line_id" text,
  "dimensions" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_periods" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "book_id" uuid NOT NULL,
  "fiscal_year_id" uuid NOT NULL,
  "period_no" smallint NOT NULL,
  "name" text NOT NULL,
  "start_date" date NOT NULL,
  "end_date" date NOT NULL,
  "status" text NOT NULL,
  "closed_at" timestamp with time zone,
  "closed_by" uuid
);
CREATE TABLE IF NOT EXISTS public."acct_recurring_invoices" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid,
  "customer_id" uuid,
  "template_number" text NOT NULL,
  "name" text NOT NULL,
  "frequency" text NOT NULL DEFAULT 'monthly'::text,
  "next_run_date" date NOT NULL,
  "end_date" date,
  "currency" character(3) NOT NULL DEFAULT 'USD'::bpchar,
  "subtotal" numeric NOT NULL DEFAULT 0,
  "tax_total" numeric NOT NULL DEFAULT 0,
  "total" numeric NOT NULL DEFAULT 0,
  "status" text NOT NULL DEFAULT 'active'::text,
  "last_invoice_id" uuid,
  "last_run_at" timestamp with time zone,
  "run_count" integer NOT NULL DEFAULT 0,
  "lines" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_refund_policies" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "window_days" integer NOT NULL DEFAULT 30,
  "restocking_fee_percent" numeric NOT NULL DEFAULT 0,
  "require_approval_above" numeric NOT NULL DEFAULT 100,
  "auto_approve_below" numeric NOT NULL DEFAULT 25,
  "notes" text,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_refunds" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_id" uuid,
  "refund_number" text NOT NULL,
  "customer_id" uuid,
  "invoice_id" uuid,
  "receipt_id" uuid,
  "order_ref" text,
  "refund_type" text NOT NULL DEFAULT 'refund'::text,
  "reason" text,
  "amount" numeric NOT NULL DEFAULT 0,
  "currency" character(3) NOT NULL DEFAULT 'USD'::bpchar,
  "status" text NOT NULL DEFAULT 'requested'::text,
  "payment_method" text,
  "processor" text,
  "processor_refund_id" text,
  "requested_by" uuid,
  "approved_by" uuid,
  "approved_at" timestamp with time zone,
  "issued_at" timestamp with time zone,
  "posted_journal_id" uuid,
  "notes" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_tax_filings" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "tax_rate_id" uuid,
  "period_label" text NOT NULL,
  "period_start" date NOT NULL,
  "period_end" date NOT NULL,
  "taxable_sales" numeric NOT NULL DEFAULT 0,
  "tax_collected" numeric NOT NULL DEFAULT 0,
  "tax_remitted" numeric NOT NULL DEFAULT 0,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "filed_at" timestamp with time zone,
  "confirmation_ref" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_tax_rates" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "jurisdiction" text,
  "rate_percent" numeric NOT NULL DEFAULT 0,
  "gl_account_id" uuid,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."acct_vendors" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "external_vendor_id" text,
  "vendor_number" text NOT NULL,
  "legal_name" text NOT NULL,
  "email" text,
  "phone" text,
  "currency" character(3) NOT NULL,
  "payment_terms_days" integer NOT NULL DEFAULT 30,
  "ap_account_id" uuid NOT NULL,
  "default_expense_account_id" uuid,
  "tax_number" text,
  "tax_form_type" text,
  "is_1099_vendor" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "metadata" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."admin_impersonation_sessions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "admin_actor_id" uuid,
  "admin_email" text NOT NULL,
  "admin_staff_id" uuid,
  "target_type" text NOT NULL,
  "target_id" text NOT NULL,
  "target_label" text,
  "target_auth_user_id" text,
  "reason" text NOT NULL,
  "status" text NOT NULL,
  "started_at" timestamp with time zone NOT NULL DEFAULT now(),
  "ended_at" timestamp with time zone,
  "ended_by" text,
  "ip_address" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."brands" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "logo_url" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."cart_items" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "cart_id" uuid NOT NULL,
  "tenant_id" uuid,
  "product_variant_id" uuid,
  "supplier_catalog_variant_id" uuid,
  "design_publication_id" uuid,
  "quantity" integer NOT NULL DEFAULT 1,
  "unit_price" numeric(10,2),
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."carts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "customer_id" uuid,
  "session_id" text,
  "status" text NOT NULL DEFAULT 'active'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."categories" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "parent_id" uuid,
  "level" smallint NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "description" text,
  "sort_order" integer NOT NULL DEFAULT 0,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."collections" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "type" text NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "framing_copy" text,
  "starts_on" date,
  "ends_on" date,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "parent_id" uuid,
  "owner_id" uuid
);
CREATE TABLE IF NOT EXISTS public."contact_message" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "kind" text NOT NULL DEFAULT 'contact'::text,
  "name" text NOT NULL,
  "email" text NOT NULL,
  "topic" text,
  "message" text,
  "payload" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."crm_campaign_members" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "campaign_id" uuid NOT NULL,
  "customer_id" uuid NOT NULL,
  "status" text NOT NULL,
  "enrolled_at" timestamp with time zone NOT NULL DEFAULT now(),
  "sent_at" timestamp with time zone,
  "converted_at" timestamp with time zone,
  "failure_reason" text
);
CREATE TABLE IF NOT EXISTS public."crm_campaigns" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "campaign_type" text NOT NULL,
  "status" text NOT NULL,
  "channel" text NOT NULL,
  "template_id" uuid,
  "segment_definition" jsonb NOT NULL,
  "scheduled_at" timestamp with time zone,
  "started_at" timestamp with time zone,
  "completed_at" timestamp with time zone,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."crm_conversations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "channel" text NOT NULL,
  "status" text NOT NULL,
  "assigned_staff_id" uuid,
  "subject" text,
  "started_at" timestamp with time zone NOT NULL DEFAULT now(),
  "last_message_at" timestamp with time zone,
  "resolved_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."crm_customer_preferences" (
  "customer_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "preferred_days" text[] NOT NULL,
  "preferred_time_start" time without time zone,
  "preferred_time_end" time without time zone,
  "preferred_services" text[] NOT NULL,
  "preferred_payment_method" text,
  "communication_notes" text,
  "accessibility_notes" text,
  "parking_notes" text,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "notification_frequency" text,
  "special_handling_notes" text,
  "preferred_style_notes" text
);
CREATE TABLE IF NOT EXISTS public."crm_customer_tag_assignments" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid NOT NULL,
  "tag_id" uuid NOT NULL,
  "assigned_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."crm_customer_tags" (
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid NOT NULL,
  "tag_id" uuid NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."crm_customers" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "household_id" uuid,
  "source_customer_id" text,
  "external_customer_number" text,
  "customer_type" text NOT NULL,
  "lifecycle_stage" text NOT NULL,
  "lifecycle_status" text NOT NULL,
  "first_name" text,
  "middle_name" text,
  "last_name" text,
  "preferred_name" text,
  "company_name" text,
  "email" text,
  "phone" text,
  "mobile_phone" text,
  "date_of_birth" date,
  "pronouns" text,
  "preferred_contact_method" text,
  "preferred_language" text,
  "address_line1" text,
  "address_line2" text,
  "city" text,
  "state" text,
  "postal_code" text,
  "country" text NOT NULL,
  "lead_source_id" uuid,
  "lead_owner_id" uuid,
  "assigned_staff_id" uuid,
  "preferred_location_id" uuid,
  "customer_since" date,
  "first_contact_at" timestamp with time zone,
  "last_activity_at" timestamp with time zone,
  "next_follow_up_at" timestamp with time zone,
  "last_visit_at" timestamp with time zone,
  "next_appointment_at" timestamp with time zone,
  "total_visits" integer NOT NULL DEFAULT 0,
  "lifetime_value" numeric(18,4) NOT NULL DEFAULT 0,
  "average_ticket" numeric(18,4) NOT NULL DEFAULT 0,
  "average_visit_frequency_days" numeric(12,2),
  "no_show_rate" numeric(8,5) NOT NULL DEFAULT 0,
  "cancellation_rate" numeric(8,5) NOT NULL DEFAULT 0,
  "rebook_rate" numeric(8,5) NOT NULL DEFAULT 0,
  "outstanding_balance" numeric(18,4) NOT NULL DEFAULT 0,
  "total_spend_30d" numeric(18,4) NOT NULL DEFAULT 0,
  "total_spend_365d" numeric(18,4) NOT NULL DEFAULT 0,
  "marketing_email_opt_in" boolean NOT NULL DEFAULT false,
  "marketing_sms_opt_in" boolean NOT NULL DEFAULT false,
  "transactional_email_opt_in" boolean NOT NULL DEFAULT true,
  "transactional_sms_opt_in" boolean NOT NULL DEFAULT true,
  "do_not_call" boolean NOT NULL DEFAULT false,
  "do_not_contact" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "archived_at" timestamp with time zone,
  "merged_into_customer_id" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "lead_status" text,
  "conversion_date" date
);
CREATE TABLE IF NOT EXISTS public."crm_documents" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid NOT NULL,
  "document_type_id" uuid,
  "name" text NOT NULL,
  "status" text NOT NULL,
  "storage_path" text,
  "mime_type" text,
  "file_size_bytes" bigint,
  "uploaded_by" uuid,
  "uploaded_at" timestamp with time zone,
  "issued_at" date,
  "expires_at" date,
  "signed_at" timestamp with time zone,
  "signed_by_name" text,
  "signature_provider" text,
  "external_signature_id" text,
  "rejection_reason" text,
  "metadata" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "order_id" uuid
);
CREATE TABLE IF NOT EXISTS public."crm_leads" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "lead_owner_id" uuid,
  "lead_source_id" uuid,
  "status" text NOT NULL,
  "booking_outcome" text,
  "lost_reason" text,
  "first_contact_at" timestamp with time zone,
  "last_activity_at" timestamp with time zone,
  "next_follow_up_at" timestamp with time zone,
  "conversion_date" timestamp with time zone,
  "notes" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "contact_name" text,
  "email" text,
  "phone" text,
  "lead_source" text,
  "lead_type" text
);
CREATE TABLE IF NOT EXISTS public."crm_messages" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "conversation_id" uuid,
  "customer_id" uuid,
  "channel" text NOT NULL,
  "direction" text NOT NULL,
  "status" text NOT NULL,
  "from_address" text,
  "to_address" text,
  "subject" text,
  "body" text,
  "template_id" uuid,
  "provider" text,
  "provider_message_id" text,
  "sent_at" timestamp with time zone,
  "delivered_at" timestamp with time zone,
  "read_at" timestamp with time zone,
  "failed_at" timestamp with time zone,
  "failure_reason" text,
  "metadata" jsonb NOT NULL,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "external_message_id" text,
  "rfc822_message_id" text,
  "in_reply_to" text,
  "email_references" text[] NOT NULL,
  "raw_source_ref" text,
  "cc_addresses" text[] NOT NULL,
  "bcc_addresses" text[] NOT NULL,
  "body_text" text,
  "body_html" text,
  "quoted_content_stripped" boolean NOT NULL DEFAULT false,
  "authored_by_staff_id" uuid,
  "is_auto_reply" boolean NOT NULL DEFAULT false,
  "is_system_generated" boolean NOT NULL DEFAULT false,
  "delivery_status" text,
  "bounce_reason" text
);
CREATE TABLE IF NOT EXISTS public."crm_notes" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "appointment_id" uuid,
  "created_by" uuid,
  "note_type" text NOT NULL,
  "body" text NOT NULL,
  "is_pinned" boolean NOT NULL DEFAULT false,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "order_id" uuid
);
CREATE TABLE IF NOT EXISTS public."crm_segment_memberships" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "segment_id" uuid NOT NULL,
  "customer_id" uuid,
  "entered_at" timestamp with time zone NOT NULL DEFAULT now(),
  "exited_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS public."crm_segments" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "description" text,
  "entity_type" text NOT NULL,
  "definition" jsonb NOT NULL,
  "segment_type" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."crm_tags" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "entity_type" text NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "description" text,
  "is_system" boolean NOT NULL DEFAULT false,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "color" text
);
CREATE TABLE IF NOT EXISTS public."crm_tasks" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "lead_id" uuid,
  "appointment_id" uuid,
  "assigned_to" uuid,
  "created_by" uuid,
  "task_type" text NOT NULL,
  "priority" text NOT NULL,
  "title" text NOT NULL,
  "description" text,
  "due_at" timestamp with time zone,
  "status" text NOT NULL,
  "completed_at" timestamp with time zone,
  "snoozed_until" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."customer_addresses" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL,
  "label" text,
  "first_name" text,
  "last_name" text,
  "company" text,
  "line1" text NOT NULL,
  "line2" text,
  "city" text NOT NULL,
  "state" text,
  "postal_code" text NOT NULL,
  "country_code" text NOT NULL DEFAULT 'US'::text,
  "phone" text,
  "is_default" boolean NOT NULL DEFAULT false,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."design_assets" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "project_id" uuid,
  "design_id" uuid,
  "kind" text NOT NULL,
  "surface" text,
  "storage_path" text NOT NULL,
  "bucket" text NOT NULL DEFAULT 'design-assets'::text,
  "mime_type" text,
  "width" integer,
  "height" integer,
  "print_dpi" integer,
  "provider" text,
  "prompt" text,
  "metadata" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."design_files" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "design_id" uuid NOT NULL,
  "placement" text NOT NULL DEFAULT 'front'::text,
  "file_url" text NOT NULL,
  "width_px" integer NOT NULL,
  "height_px" integer NOT NULL,
  "dpi" integer NOT NULL DEFAULT 300,
  "version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."design_publications" (
  "id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "design_id" uuid NOT NULL,
  "product_variant_id" uuid NOT NULL,
  "collection_id" uuid,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "mockup_url" text,
  "published_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."designs" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "owner_id" uuid,
  "name" text NOT NULL,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "source" text NOT NULL DEFAULT 'konva'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "canvas_state" jsonb,
  "supplier_catalog_product_id" uuid,
  "print_area" jsonb,
  "updated_at" timestamp with time zone DEFAULT now(),
  "project_id" uuid,
  "product_title" text,
  "description" text,
  "retail_price" numeric,
  "category_id" uuid,
  "collection_id" uuid,
  "garment_color" text,
  "product_type" text,
  "print_file_path" text,
  "mockup_path" text,
  "published_product_id" uuid
);
CREATE TABLE IF NOT EXISTS public."dmca_counter_notices" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "dmca_details_id" uuid NOT NULL,
  "received_at" timestamp with time zone NOT NULL DEFAULT now(),
  "submitter_name" text,
  "submitter_email" text,
  "submitter_address" text,
  "submitter_phone" text,
  "submitter_signature_text" text,
  "signed_at" timestamp with time zone,
  "prior_location" text,
  "jurisdiction_consent" boolean NOT NULL DEFAULT false,
  "perjury_attested" boolean NOT NULL DEFAULT false,
  "elements_complete" boolean NOT NULL DEFAULT false,
  "missing_elements" jsonb NOT NULL,
  "forwarded_to_complainant_at" timestamp with time zone,
  "complainant_suit_notice_at" timestamp with time zone,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."dmca_details" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "notice_kind" text NOT NULL,
  "received_via" text NOT NULL,
  "complainant_name" text,
  "complainant_email" text,
  "complainant_address" text,
  "complainant_phone" text,
  "complainant_is_agent" boolean NOT NULL DEFAULT false,
  "represented_owner" text,
  "signature_text" text,
  "signed_at" timestamp with time zone,
  "copyrighted_work_description" text,
  "copyrighted_work_url" text,
  "infringing_urls" jsonb NOT NULL,
  "good_faith_attested" boolean NOT NULL DEFAULT false,
  "perjury_attested" boolean NOT NULL DEFAULT false,
  "elements_complete" boolean NOT NULL DEFAULT false,
  "missing_elements" jsonb NOT NULL,
  "target_seller_id" uuid,
  "target_listing_ref" text,
  "workflow_status" text NOT NULL,
  "acknowledged_at" timestamp with time zone,
  "reviewed_at" timestamp with time zone,
  "actioned_at" timestamp with time zone,
  "uploader_notified_at" timestamp with time zone,
  "counter_notice_due_at" timestamp with time zone,
  "restored_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "row_version" integer NOT NULL DEFAULT 1,
  "authorized_agent_for_owner" boolean NOT NULL DEFAULT false,
  "rights_owner_name" text,
  "work_type" text,
  "registration_number" text,
  "signature_kind" text,
  "signature_attachment_id" uuid,
  "notice_received_at" timestamp with time zone,
  "target_listing_snapshot" jsonb NOT NULL,
  "takedown_at" timestamp with time zone,
  "takedown_by" uuid,
  "restore_not_before_at" timestamp with time zone,
  "restore_not_after_at" timestamp with time zone,
  "restored_by" uuid
);
CREATE TABLE IF NOT EXISTS public."dmca_strikes" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "seller_id" uuid,
  "strike_at" timestamp with time zone NOT NULL DEFAULT now(),
  "status" text NOT NULL,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."dmca_takedown_log" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "dmca_details_id" uuid,
  "action" text NOT NULL,
  "listing_ref" text,
  "seller_id" uuid,
  "actor_staff_id" uuid,
  "detail" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_fulfillment_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "fulfillment_id" uuid NOT NULL,
  "order_line_id" uuid NOT NULL,
  "sku_id" uuid NOT NULL,
  "quantity" numeric(18,4) NOT NULL,
  "quantity_picked" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_packed" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_shipped" numeric(18,4) NOT NULL DEFAULT 0,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_fulfillment_orders" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "fulfillment_number" text NOT NULL,
  "order_id" uuid NOT NULL,
  "warehouse_id" uuid,
  "method" text NOT NULL,
  "status" text NOT NULL,
  "priority" integer NOT NULL DEFAULT 0,
  "rush" boolean NOT NULL DEFAULT false,
  "released_at" timestamp with time zone,
  "packed_at" timestamp with time zone,
  "staged_at" timestamp with time zone,
  "dispatched_at" timestamp with time zone,
  "completed_at" timestamp with time zone,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_inventory_balances" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "sku_id" uuid NOT NULL,
  "warehouse_id" uuid NOT NULL,
  "location_id" uuid NOT NULL,
  "inventory_status" text NOT NULL,
  "on_hand" numeric(18,4) NOT NULL DEFAULT 0,
  "reserved" numeric(18,4) NOT NULL DEFAULT 0,
  "allocated" numeric(18,4) NOT NULL DEFAULT 0,
  "picked" numeric(18,4) NOT NULL DEFAULT 0,
  "packed" numeric(18,4) NOT NULL DEFAULT 0,
  "in_transit" numeric(18,4) NOT NULL DEFAULT 0,
  "unit_cost" numeric(18,6) NOT NULL DEFAULT 0,
  "last_counted_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "bin_location" text
);
CREATE TABLE IF NOT EXISTS public."erp_inventory_lots" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "sku_id" uuid NOT NULL,
  "lot_number" text NOT NULL,
  "manufacture_date" date,
  "expiration_date" date,
  "received_at" timestamp with time zone,
  "status" text NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_inventory_movements" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "movement_type" text NOT NULL,
  "sku_id" uuid NOT NULL,
  "warehouse_id" uuid,
  "from_location_id" uuid,
  "to_location_id" uuid,
  "lot_id" uuid,
  "serial_number_id" uuid,
  "quantity" numeric(18,4) NOT NULL,
  "unit_cost" numeric(18,6) NOT NULL DEFAULT 0,
  "total_cost" numeric(20,6),
  "source_type" text,
  "source_id" text,
  "reference" text,
  "reason" text,
  "metadata" jsonb NOT NULL,
  "performed_by" uuid,
  "occurred_at" timestamp with time zone NOT NULL DEFAULT now(),
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_inventory_transactions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "product_id" uuid,
  "variant_id" uuid,
  "warehouse_id" uuid,
  "transaction_type" text NOT NULL,
  "quantity" integer NOT NULL DEFAULT 0,
  "balance_after" integer,
  "reference_type" text,
  "reference_id" uuid,
  "notes" text,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_order_addresses" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "order_id" uuid NOT NULL,
  "address_type" text NOT NULL,
  "first_name" text,
  "last_name" text,
  "company" text,
  "line1" text NOT NULL,
  "line2" text,
  "city" text NOT NULL,
  "state" text,
  "postal_code" text,
  "country_code" text NOT NULL,
  "phone" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_order_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "order_id" uuid NOT NULL,
  "sku_id" uuid NOT NULL,
  "description" text,
  "quantity" numeric(18,4) NOT NULL,
  "unit_price" numeric(18,4) NOT NULL DEFAULT 0,
  "discount_amount" numeric(18,4) NOT NULL DEFAULT 0,
  "tax_amount" numeric(18,4) NOT NULL DEFAULT 0,
  "line_total" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_reserved" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_allocated" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_picked" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_packed" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_shipped" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_returned" numeric(18,4) NOT NULL DEFAULT 0,
  "status" text NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_order_notes" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "order_id" uuid NOT NULL,
  "note_type" text NOT NULL,
  "body" text NOT NULL,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_order_status_history" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "order_id" uuid NOT NULL,
  "from_status" text,
  "to_status" text NOT NULL,
  "reason" text,
  "changed_by" uuid,
  "changed_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_orders" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "order_number" text NOT NULL,
  "source_order_id" text,
  "crm_customer_id" uuid,
  "status" text NOT NULL,
  "fulfillment_method" text NOT NULL,
  "order_date" timestamp with time zone NOT NULL DEFAULT now(),
  "promised_at" timestamp with time zone,
  "sla_due_at" timestamp with time zone,
  "currency" text NOT NULL,
  "subtotal" numeric(18,4) NOT NULL DEFAULT 0,
  "discount_total" numeric(18,4) NOT NULL DEFAULT 0,
  "tax_total" numeric(18,4) NOT NULL DEFAULT 0,
  "shipping_total" numeric(18,4) NOT NULL DEFAULT 0,
  "total" numeric(18,4) NOT NULL DEFAULT 0,
  "amount_paid" numeric(18,4) NOT NULL DEFAULT 0,
  "amount_refunded" numeric(18,4) NOT NULL DEFAULT 0,
  "balance_due" numeric(18,4),
  "priority" integer NOT NULL DEFAULT 0,
  "is_rush" boolean NOT NULL DEFAULT false,
  "customer_email" text,
  "customer_phone" text,
  "notes" text,
  "metadata" jsonb NOT NULL,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_purchase_order_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "purchase_order_id" uuid NOT NULL,
  "sku_id" uuid,
  "description" text NOT NULL,
  "quantity" numeric NOT NULL DEFAULT 0,
  "quantity_received" numeric NOT NULL DEFAULT 0,
  "unit_cost" numeric NOT NULL DEFAULT 0,
  "line_total" numeric NOT NULL DEFAULT 0,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_purchase_orders" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "po_number" text NOT NULL,
  "vendor_id" uuid,
  "status" text NOT NULL DEFAULT 'ordered'::text,
  "order_date" timestamp with time zone NOT NULL DEFAULT now(),
  "expected_at" timestamp with time zone,
  "received_at" timestamp with time zone,
  "currency" text NOT NULL DEFAULT 'USD'::text,
  "subtotal" numeric NOT NULL DEFAULT 0,
  "tax_total" numeric NOT NULL DEFAULT 0,
  "total" numeric NOT NULL DEFAULT 0,
  "ap_bill_id" uuid,
  "notes" text,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_replenishment_rules" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "sku_id" uuid NOT NULL,
  "warehouse_id" uuid NOT NULL,
  "method" text NOT NULL,
  "reorder_point" numeric(18,4) NOT NULL DEFAULT 0,
  "safety_stock" numeric(18,4) NOT NULL DEFAULT 0,
  "maximum_stock" numeric(18,4),
  "economic_order_quantity" numeric(18,4),
  "lead_time_days" integer NOT NULL DEFAULT 0,
  "review_period_days" integer NOT NULL DEFAULT 7,
  "preferred_vendor_id" uuid,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_return_authorizations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "rma_number" text NOT NULL,
  "order_id" uuid NOT NULL,
  "crm_customer_id" uuid,
  "status" text NOT NULL,
  "reason_code" text,
  "requested_at" timestamp with time zone NOT NULL DEFAULT now(),
  "approved_at" timestamp with time zone,
  "received_at" timestamp with time zone,
  "completed_at" timestamp with time zone,
  "notes" text,
  "created_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_return_lines" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "rma_id" uuid NOT NULL,
  "order_line_id" uuid NOT NULL,
  "sku_id" uuid NOT NULL,
  "quantity_requested" numeric(18,4) NOT NULL,
  "quantity_received" numeric(18,4) NOT NULL DEFAULT 0,
  "quantity_approved" numeric(18,4) NOT NULL DEFAULT 0,
  "disposition" text,
  "refund_amount" numeric(18,4) NOT NULL DEFAULT 0,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_shipment_packages" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "shipment_id" uuid NOT NULL,
  "package_id" uuid NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_shipments" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "shipment_number" text NOT NULL,
  "fulfillment_id" uuid NOT NULL,
  "carrier_id" uuid,
  "shipping_method_id" uuid,
  "status" text NOT NULL,
  "tracking_number" text,
  "tracking_url" text,
  "label_url" text,
  "shipped_at" timestamp with time zone,
  "delivered_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_stock_levels" (
  "tenant_id" uuid,
  "sku_id" uuid,
  "warehouse_id" uuid,
  "location_id" uuid,
  "on_hand" numeric,
  "reserved" numeric,
  "allocated" numeric
);
CREATE TABLE IF NOT EXISTS public."erp_warehouse_locations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "warehouse_id" uuid NOT NULL,
  "zone_id" uuid,
  "parent_location_id" uuid,
  "code" text NOT NULL,
  "name" text,
  "location_type" text NOT NULL,
  "aisle" text,
  "rack" text,
  "shelf" text,
  "bin" text,
  "pick_sequence" integer,
  "capacity_quantity" numeric(18,4),
  "is_pickable" boolean NOT NULL DEFAULT true,
  "is_receiving" boolean NOT NULL DEFAULT false,
  "is_shipping" boolean NOT NULL DEFAULT false,
  "is_returns" boolean NOT NULL DEFAULT false,
  "is_quarantine" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_warehouse_zones" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "warehouse_id" uuid NOT NULL,
  "code" text NOT NULL,
  "name" text NOT NULL,
  "zone_type" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."erp_warehouses" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "code" text NOT NULL,
  "name" text NOT NULL,
  "warehouse_type" text NOT NULL,
  "address_line1" text,
  "address_line2" text,
  "city" text,
  "state" text,
  "postal_code" text,
  "country_code" text,
  "timezone" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "commerce_branch_id" uuid,
  "crm_location_id" uuid
);
CREATE TABLE IF NOT EXISTS public."fulfillment_items" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "fulfillment_order_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "order_item_id" uuid NOT NULL,
  "supplier_catalog_variant_external_id" text NOT NULL,
  "placement_file_urls" jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE TABLE IF NOT EXISTS public."fulfillment_orders" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "order_id" uuid NOT NULL,
  "supplier_id" uuid NOT NULL,
  "route_id" uuid,
  "supplier_order_external_id" text,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "tracking_number" text,
  "tracking_url" text,
  "cost" numeric(10,2),
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."integration_keys" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "key_name" character varying(120) NOT NULL,
  "encrypted_value" text NOT NULL,
  "updated_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."integration_secrets" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "service_key" text NOT NULL,
  "field_key" text NOT NULL,
  "service_name" text NOT NULL,
  "category" text NOT NULL,
  "label" text NOT NULL,
  "value_encrypted" text NOT NULL,
  "last_four" text,
  "is_set" boolean NOT NULL DEFAULT true,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_by" text
);
CREATE TABLE IF NOT EXISTS public."inventory_items" (
  "id" text NOT NULL DEFAULT gen_random_uuid(),
  "sku" text,
  "name" text NOT NULL,
  "description" text,
  "category" text,
  "brand" text,
  "unit" text NOT NULL,
  "quantity_on_hand" numeric(12,2) NOT NULL DEFAULT 0,
  "reorder_level" numeric(12,2) NOT NULL DEFAULT 0,
  "reorder_quantity" numeric(12,2),
  "unit_cost" numeric(12,2),
  "supplier" text,
  "supplier_sku" text,
  "location" text,
  "active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "tenant_id" uuid,
  "search_vector" tsvector,
  "account_id" uuid,
  "supplier_id" uuid,
  "variety" text,
  "product_variant_id" uuid,
  "supplier_catalog_product_id" uuid,
  "supplier_catalog_variant_id" uuid
);
CREATE TABLE IF NOT EXISTS public."inventory_levels" (
  "location_id" uuid NOT NULL,
  "variant_id" uuid NOT NULL,
  "seller_id" uuid NOT NULL,
  "on_hand" integer NOT NULL DEFAULT 0,
  "reserved" integer NOT NULL DEFAULT 0,
  "reorder_point" integer,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "tenant_id" uuid NOT NULL DEFAULT '652fd2be-d19a-4778-835d-db38094d7718'::uuid
);
CREATE TABLE IF NOT EXISTS public."inventory_transactions" (
  "id" text NOT NULL DEFAULT gen_random_uuid(),
  "inventory_item_id" text NOT NULL,
  "transaction_type" text NOT NULL,
  "quantity" numeric(12,2) NOT NULL,
  "unit_cost" numeric(12,2),
  "reason" text,
  "reference_number" text,
  "supplier" text,
  "order_id" text,
  "booking_id" text,
  "performed_by" text,
  "notes" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "tenant_id" uuid,
  "search_vector" tsvector,
  "journal_id" uuid
);
CREATE TABLE IF NOT EXISTS public."newsletter_subscribers" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "email" text NOT NULL,
  "source" text NOT NULL DEFAULT 'storefront'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."order_fulfillment_logs" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "order_id" uuid,
  "order_item_id" uuid,
  "sku" text,
  "supplier" text NOT NULL,
  "status" text NOT NULL,
  "payload" jsonb,
  "response" jsonb,
  "error" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."order_items" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "order_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "product_variant_id" uuid,
  "design_publication_id" uuid,
  "design_file_snapshot_url" text,
  "quantity" integer NOT NULL DEFAULT 1,
  "unit_price" numeric(10,2) NOT NULL,
  "supplier_catalog_variant_id" uuid
);
CREATE TABLE IF NOT EXISTS public."order_shipping_estimates" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "order_id" uuid,
  "supplier_id" uuid,
  "shipping_profile_id" uuid,
  "method_name" text NOT NULL,
  "destination_country" text NOT NULL,
  "destination_zip" text,
  "estimated_cost" numeric(10,2) NOT NULL,
  "currency" text NOT NULL DEFAULT 'USD'::text,
  "min_days" integer,
  "max_days" integer,
  "item_count" integer NOT NULL DEFAULT 1,
  "selected" boolean NOT NULL DEFAULT false,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."orders" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "customer_id" uuid,
  "stripe_payment_intent_id" text,
  "status" text NOT NULL DEFAULT 'pending_payment'::text,
  "total" numeric(10,2) NOT NULL DEFAULT 0,
  "shipping_address" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "shipping_method" text,
  "shipping_cost" numeric(10,2),
  "shipping_estimate_id" uuid
);
CREATE TABLE IF NOT EXISTS public."partner_portals" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "kind" text NOT NULL DEFAULT 'storefront'::text,
  "ingest_url" text,
  "site_url" text,
  "status" text NOT NULL DEFAULT 'active'::text,
  "metadata" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."partner_pushes" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "portal_id" uuid NOT NULL,
  "product_id" uuid NOT NULL,
  "status" text NOT NULL DEFAULT 'queued'::text,
  "external_id" text,
  "external_url" text,
  "error" text,
  "payload" jsonb,
  "pushed_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."platform_admins" (
  "user_id" uuid NOT NULL,
  "granted_by" uuid,
  "granted_at" timestamp with time zone NOT NULL DEFAULT now(),
  "expires_at" timestamp with time zone,
  "reason" text NOT NULL,
  "tenant_id" uuid NOT NULL DEFAULT '652fd2be-d19a-4778-835d-db38094d7718'::uuid
);
CREATE TABLE IF NOT EXISTS public."platform_module_permissions" (
  "id" uuid,
  "tenant_id" uuid,
  "staff_id" uuid,
  "module_code" text,
  "access_level" text,
  "granted_by" uuid,
  "granted_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS public."platform_permission_registry" (
  "permission_code" text,
  "module" text,
  "description" text,
  "created_at" timestamp with time zone,
  "tenant_id" uuid NOT NULL DEFAULT '652fd2be-d19a-4778-835d-db38094d7718'::uuid
);
CREATE TABLE IF NOT EXISTS public."platform_role_values" (
  "tenant_id" uuid,
  "value" text NOT NULL,
  "source" text NOT NULL,
  "status" text NOT NULL,
  "canonical" text,
  "reason" text NOT NULL,
  "retire_after" text,
  "changed_at" timestamp with time zone NOT NULL DEFAULT now(),
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."portal_module_permissions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "portal_user_id" uuid NOT NULL,
  "module_key" text NOT NULL,
  "permission_level" text NOT NULL,
  "granted_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."portal_permission_audit_log" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "portal_user_id" uuid NOT NULL,
  "changed_by" uuid,
  "change_type" text NOT NULL,
  "key" text NOT NULL,
  "old_value" text,
  "new_value" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."portal_users" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "role_type" text NOT NULL,
  "portal" text NOT NULL,
  "parent_id" uuid,
  "display_name" text,
  "email" text,
  "phone" text,
  "is_owner" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "invited_by" uuid,
  "invited_at" timestamp with time zone,
  "accepted_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."product_canvas_templates" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "product_mapping_id" uuid,
  "category_path" character varying(512) NOT NULL,
  "view_angle" product_view_angle NOT NULL DEFAULT 'FRONT'::product_view_angle,
  "mockup_image_url" text,
  "displacement_map_url" text,
  "print_zone_x" integer NOT NULL,
  "print_zone_y" integer NOT NULL,
  "print_zone_width" integer NOT NULL,
  "print_zone_height" integer NOT NULL,
  "physical_width_inches" numeric(6,2) NOT NULL,
  "physical_height_inches" numeric(6,2) NOT NULL,
  "archetype_class" character varying(64) NOT NULL DEFAULT 'APPAREL'::character varying,
  "normalized_x" numeric(5,4) NOT NULL DEFAULT 0.150,
  "normalized_y" numeric(5,4) NOT NULL DEFAULT 0.150,
  "normalized_width" numeric(5,4) NOT NULL DEFAULT 0.700,
  "normalized_height" numeric(5,4) NOT NULL DEFAULT 0.700,
  "hardware_modifiers" jsonb,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."product_collections" (
  "product_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "collection_id" uuid NOT NULL
);
CREATE TABLE IF NOT EXISTS public."product_questions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "product_id" uuid NOT NULL,
  "product_name" text,
  "author_name" text NOT NULL DEFAULT 'Guest'::text,
  "body" text NOT NULL,
  "answer" text,
  "answered_at" timestamp with time zone,
  "visible" boolean NOT NULL DEFAULT false,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."product_reviews" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "product_id" uuid NOT NULL,
  "author_name" text NOT NULL,
  "rating" integer NOT NULL,
  "title" text,
  "body" text NOT NULL,
  "visible" boolean NOT NULL DEFAULT false,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."product_taxonomy_links" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "path" text NOT NULL,
  "product_id" uuid NOT NULL,
  "is_primary" boolean NOT NULL DEFAULT false,
  "rule" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."product_variants" (
  "id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "product_id" uuid NOT NULL,
  "sku" text NOT NULL,
  "size" text,
  "color" text,
  "price" numeric(10,2) NOT NULL,
  "compare_at_price" numeric(10,2),
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."products" (
  "id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "category_id" uuid,
  "brand_id" uuid,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "description" text,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."profiles" (
  "id" uuid NOT NULL,
  "active_tenant_id" uuid,
  "display_name" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "stripe_customer_id" text
);
CREATE TABLE IF NOT EXISTS public."projects" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "owner_id" uuid,
  "name" text NOT NULL,
  "collection_id" uuid,
  "canvas_state" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "active_supplier_catalog_product_id" uuid,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."provider_jobs" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "product_id" uuid,
  "design_id" uuid,
  "provider" text,
  "job_type" text NOT NULL,
  "status" text NOT NULL DEFAULT 'queued'::text,
  "request_payload" jsonb,
  "response_payload" jsonb,
  "error_message" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "finished_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS public."quarantine" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "source_product_id" text NOT NULL,
  "title" text,
  "brand" text,
  "supplier" text,
  "supplier_product_type" text,
  "reason" text,
  "resolved" boolean DEFAULT false,
  "resolved_by" text,
  "resolved_category" text,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."seller_appeals" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "violation_id" uuid,
  "seller_id" uuid,
  "status" text,
  "appeal_text" text,
  "evidence_urls" jsonb,
  "decision" text,
  "decided_by" uuid,
  "decided_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "appeal_type" text
);
CREATE TABLE IF NOT EXISTS public."seller_investigations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "seller_id" uuid,
  "violation_id" uuid,
  "investigator_id" uuid,
  "status" text,
  "priority" text,
  "findings" text,
  "notes" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "investigation_type" text,
  "order_id" text
);
CREATE TABLE IF NOT EXISTS public."seller_violations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "seller_id" uuid NOT NULL,
  "violation_type" text NOT NULL,
  "severity" text,
  "status" text,
  "description" text,
  "policy_id" uuid,
  "listing_id" uuid,
  "order_id" uuid,
  "evidence" jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."shipping_profiles" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid,
  "supplier_id" uuid NOT NULL,
  "profile_name" text NOT NULL,
  "method_name" text NOT NULL DEFAULT 'Standard'::text,
  "origin_country" text,
  "destination_countries" text[] NOT NULL DEFAULT '{}'::text[],
  "first_item_cost" numeric(10,2),
  "additional_item_cost" numeric(10,2),
  "currency" text NOT NULL DEFAULT 'USD'::text,
  "min_days" integer,
  "max_days" integer,
  "is_default" boolean NOT NULL DEFAULT false,
  "raw_payload" jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."social_accounts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "metricool_brand_id" text NOT NULL,
  "network" text NOT NULL,
  "handle" text,
  "status" text NOT NULL DEFAULT 'connected'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "external_account_id" text,
  "display_name" text,
  "avatar_url" text,
  "access_token_encrypted" text,
  "refresh_token_encrypted" text,
  "token_expires_at" timestamp with time zone,
  "scopes" text[],
  "connected_by" uuid,
  "metadata" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."social_post_networks" (
  "social_post_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "network" text NOT NULL,
  "metricool_post_id" text,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "social_account_id" uuid,
  "external_post_id" text,
  "external_url" text,
  "error" text,
  "published_at" timestamp with time zone,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."social_posts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "source_type" text NOT NULL,
  "source_id" uuid,
  "caption" text NOT NULL,
  "media_urls" text[] NOT NULL DEFAULT '{}'::text[],
  "product_url" text,
  "scheduled_at" timestamp with time zone,
  "metricool_post_id" text,
  "status" text NOT NULL DEFAULT 'draft'::text,
  "approved_by" uuid,
  "error" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "published_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS public."supplier_catalog_products" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "supplier_id" uuid NOT NULL,
  "external_id" text NOT NULL,
  "external_id_type" text NOT NULL,
  "name" text NOT NULL,
  "brand_name" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "category_id" uuid,
  "variant_count" integer,
  "image_url" text,
  "images" jsonb,
  "slug" text,
  "is_hidden" boolean NOT NULL DEFAULT false
);
CREATE TABLE IF NOT EXISTS public."supplier_catalog_variants" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "supplier_id" uuid NOT NULL,
  "supplier_catalog_product_id" uuid NOT NULL,
  "external_id" text NOT NULL,
  "name" text NOT NULL,
  "size" text,
  "color" text,
  "print_specs" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "price_snapshot" numeric(10,2),
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."supplier_fulfillment_locations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "supplier_id" uuid NOT NULL,
  "location_code" text,
  "country" text NOT NULL,
  "region" text,
  "city" text,
  "is_active" boolean NOT NULL DEFAULT true,
  "raw_payload" jsonb,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."supplier_import_items" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "import_id" uuid NOT NULL,
  "external_id" text NOT NULL,
  "raw" jsonb NOT NULL,
  "status" text NOT NULL DEFAULT 'pending'::text,
  "error" text
);
CREATE TABLE IF NOT EXISTS public."supplier_imports" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "supplier_id" uuid NOT NULL,
  "source_type" text NOT NULL,
  "source_url" text,
  "status" text NOT NULL DEFAULT 'queued'::text,
  "total_rows" integer NOT NULL DEFAULT 0,
  "imported_rows" integer NOT NULL DEFAULT 0,
  "error" text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."supplier_product_mappings" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "supplier_id" uuid NOT NULL,
  "supplier_catalog_variant_id" uuid,
  "product_sku" text NOT NULL,
  "supplier_sku" text NOT NULL,
  "print_job_config" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "printful_sync_product_id" bigint,
  "printful_external_id" character varying(255),
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."suppliers" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "kind" text NOT NULL,
  "catalog_source" text NOT NULL,
  "api_base_url" text,
  "ordering_status" text NOT NULL DEFAULT 'catalog_only'::text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_actions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "action_type" text NOT NULL,
  "target_ref" text,
  "amount" numeric(12,2),
  "status" text NOT NULL,
  "requested_by" uuid,
  "approved_by" uuid,
  "executed_at" timestamp with time zone,
  "idempotency_key" text,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_attachments" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "message_id" uuid,
  "event_id" uuid,
  "storage_key" text NOT NULL,
  "filename" text,
  "mime_declared" text,
  "mime_detected" text,
  "size_bytes" bigint,
  "sha256" text,
  "visibility" text NOT NULL,
  "scan_status" text NOT NULL,
  "uploaded_by_staff_id" uuid,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_canned_replies" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "title" text NOT NULL,
  "body" text NOT NULL,
  "category_code" text,
  "locale" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_categories" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "code" text NOT NULL,
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_code" text,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "name" text NOT NULL,
  "parent_code" text,
  "default_team_id" uuid,
  "default_sla_policy_id" uuid,
  "regulated" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "sort_order" integer NOT NULL DEFAULT 0,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_channel_threads" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "channel" text NOT NULL,
  "thread_key" text NOT NULL,
  "conversation_id" uuid NOT NULL,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_channels" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "code" text NOT NULL,
  "name" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "sending_domain" text,
  "allow_list" jsonb NOT NULL,
  "block_list" jsonb NOT NULL,
  "spam_quarantine" boolean NOT NULL DEFAULT true,
  "reopen_window_days" integer NOT NULL DEFAULT 14,
  "max_attachment_bytes" bigint,
  "max_ticket_attachment_bytes" bigint,
  "blocked_extensions" text[] NOT NULL,
  "config" jsonb NOT NULL,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_contacts" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "display_name" text,
  "email_normalized" text,
  "phone_normalized" text,
  "locale" text,
  "timezone" text,
  "is_blocked" boolean NOT NULL DEFAULT false,
  "abuse_score" numeric NOT NULL DEFAULT 0,
  "is_vip" boolean NOT NULL DEFAULT false,
  "customer_id" uuid,
  "staff_id" uuid,
  "seller_id" uuid,
  "merged_into_id" uuid,
  "metadata" jsonb NOT NULL,
  "row_version" integer NOT NULL DEFAULT 1,
  "deleted_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_escalation_rules" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "name" text NOT NULL,
  "trigger_type" text NOT NULL,
  "condition" jsonb NOT NULL,
  "action" text NOT NULL,
  "action_config" jsonb NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_macros" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "name" text NOT NULL,
  "description" text,
  "actions" jsonb NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_organizations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "org_type" text NOT NULL,
  "name" text NOT NULL,
  "email" text,
  "phone" text,
  "metadata" jsonb NOT NULL,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_queues" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "name" text NOT NULL,
  "owner_type" text NOT NULL,
  "owner_staff_id" uuid,
  "owner_team_id" uuid,
  "filter" jsonb NOT NULL,
  "is_shared" boolean NOT NULL DEFAULT false,
  "sort_order" integer NOT NULL DEFAULT 0,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_side_conversations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "subject" text NOT NULL,
  "status" text NOT NULL,
  "created_by_staff_id" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "closed_at" timestamp with time zone,
  "row_version" integer NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS public."support_sla_policies" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "name" text NOT NULL,
  "first_response_minutes" integer,
  "next_reply_minutes" integer,
  "resolution_minutes" integer,
  "uses_business_hours" boolean NOT NULL DEFAULT true,
  "business_hours_id" uuid,
  "is_default" boolean NOT NULL DEFAULT false,
  "is_active" boolean NOT NULL DEFAULT true,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_team_members" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "team_id" uuid NOT NULL,
  "staff_id" uuid NOT NULL,
  "role" text,
  "max_concurrent" integer,
  "is_available" boolean NOT NULL DEFAULT true,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_teams" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "scope" text NOT NULL,
  "tenant_id" uuid,
  "inherits_from_id" uuid,
  "locked_by_master" boolean NOT NULL DEFAULT false,
  "code" text NOT NULL,
  "name" text NOT NULL,
  "description" text,
  "is_active" boolean NOT NULL DEFAULT true,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_ticket_events" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "actor_staff_id" uuid,
  "actor_label" text,
  "event_type" text NOT NULL,
  "detail" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "actor_type" text,
  "actor_id" uuid,
  "visibility" text NOT NULL,
  "payload" jsonb,
  "idempotency_key" text,
  "request_id" text,
  "ip" text,
  "user_agent" text
);
CREATE TABLE IF NOT EXISTS public."support_ticket_participants" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "participant_kind" text NOT NULL,
  "contact_id" uuid,
  "staff_id" uuid,
  "email" text,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_ticket_relations" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_id" uuid NOT NULL,
  "related_ticket_id" uuid NOT NULL,
  "relation_type" text NOT NULL,
  "row_version" integer NOT NULL DEFAULT 1,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."support_tickets" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "ticket_ref" text NOT NULL,
  "requester_type" text NOT NULL,
  "requester_customer_id" uuid,
  "requester_staff_id" uuid,
  "requester_seller_id" uuid,
  "requester_user_id" uuid,
  "requester_name" text,
  "requester_email" text,
  "subject" text NOT NULL,
  "status" text NOT NULL,
  "priority" text NOT NULL,
  "assigned_staff_id" uuid,
  "conversation_id" uuid NOT NULL,
  "last_message_at" timestamp with time zone,
  "resolved_at" timestamp with time zone,
  "closed_at" timestamp with time zone,
  "metadata" jsonb NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "category" text NOT NULL,
  "first_public_reply_at" timestamp with time zone,
  "last_requester_reply_at" timestamp with time zone,
  "merged_into_id" uuid,
  "contact_id" uuid,
  "organization_id" uuid,
  "requester_phone" text,
  "requester_locale" text,
  "requester_timezone" text,
  "subcategory_id" uuid,
  "ticket_type" text,
  "severity_impact" text,
  "source_channel" text,
  "tags" text[] NOT NULL,
  "visibility_level" text NOT NULL,
  "restricted_team_id" uuid,
  "assigned_team_id" uuid,
  "pending_reason" text,
  "on_hold" boolean NOT NULL DEFAULT false,
  "follow_up_of_id" uuid,
  "parent_ticket_id" uuid,
  "problem_ticket_id" uuid,
  "incident_id" uuid,
  "spam_flag" boolean NOT NULL DEFAULT false,
  "locked_by_staff_id" uuid,
  "locked_until" timestamp with time zone,
  "first_response_due_at" timestamp with time zone,
  "next_reply_due_at" timestamp with time zone,
  "resolution_due_at" timestamp with time zone,
  "first_response_breached_at" timestamp with time zone,
  "resolution_breached_at" timestamp with time zone,
  "reopened_count" integer NOT NULL DEFAULT 0,
  "reopened_at" timestamp with time zone,
  "auto_close_at" timestamp with time zone,
  "sla_policy_id" uuid,
  "business_hours_id" uuid,
  "csat_score" integer,
  "csat_comment" text,
  "csat_requested_at" timestamp with time zone,
  "csat_answered_at" timestamp with time zone,
  "time_spent_seconds" bigint NOT NULL DEFAULT 0,
  "message_count" integer NOT NULL DEFAULT 0,
  "public_reply_count" integer NOT NULL DEFAULT 0,
  "search_vector" tsvector,
  "row_version" integer NOT NULL DEFAULT 1,
  "deleted_at" timestamp with time zone,
  "order_id" uuid,
  "product_id" uuid
);
CREATE TABLE IF NOT EXISTS public."tenant_settings" (
  "tenant_id" uuid NOT NULL,
  "section" text NOT NULL,
  "data" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_by" text
);
CREATE TABLE IF NOT EXISTS public."tenants" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "type" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."trust_policies" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "code" text NOT NULL,
  "title" text NOT NULL,
  "body" text NOT NULL,
  "status" text NOT NULL DEFAULT 'active'::text,
  "version" integer NOT NULL DEFAULT 1,
  "updated_by" uuid,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."user_session_tabs" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "session_id" uuid,
  "tab_id" character varying(255) NOT NULL,
  "title" character varying(255) NOT NULL,
  "module_path" character varying(512) NOT NULL,
  "params" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "form_data_cache" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "scroll_position" integer NOT NULL DEFAULT 0,
  "tab_order" integer NOT NULL,
  "group_id" character varying(255),
  "group_title" character varying(255),
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."user_tenants" (
  "user_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "role" text NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."user_workspace_sessions" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL,
  "active_tab_id" character varying(255),
  "max_tabs" integer NOT NULL DEFAULT 15,
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."variant_fulfillment_routes" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "product_variant_id" uuid NOT NULL,
  "supplier_id" uuid NOT NULL,
  "supplier_catalog_variant_id" uuid NOT NULL,
  "priority" smallint NOT NULL DEFAULT 1,
  "region" text NOT NULL DEFAULT 'US'::text,
  "technique" text,
  "cost_snapshot" numeric(10,2),
  "lead_time_days" integer,
  "is_active" boolean NOT NULL DEFAULT true,
  "created_at" timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public."verification_tasks" (
  "id" uuid NOT NULL DEFAULT gen_random_uuid(),
  "tenant_id" uuid NOT NULL,
  "seller_id" uuid NOT NULL,
  "task_type" text NOT NULL,
  "status" text,
  "evidence_url" text,
  "notes" text,
  "reviewed_by" uuid,
  "reviewed_at" timestamp with time zone,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

ALTER TABLE public."acct_ap_bill_lines" ADD CONSTRAINT "acct_ap_bill_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_ap_bills" ADD CONSTRAINT "acct_ap_bills_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_ap_payments" ADD CONSTRAINT "acct_ap_payments_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_ar_invoice_lines" ADD CONSTRAINT "acct_ar_invoice_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_ar_invoices" ADD CONSTRAINT "acct_ar_invoices_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_ar_receipts" ADD CONSTRAINT "acct_ar_receipts_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_bank_accounts" ADD CONSTRAINT "acct_bank_accounts_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_bank_transactions" ADD CONSTRAINT "acct_bank_transactions_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_chart_of_accounts" ADD CONSTRAINT "acct_chart_of_accounts_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_currencies" ADD CONSTRAINT "acct_currencies_pkey" PRIMARY KEY (code);
ALTER TABLE public."acct_customers" ADD CONSTRAINT "acct_customers_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_disputes" ADD CONSTRAINT "acct_disputes_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_estimates" ADD CONSTRAINT "acct_estimates_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_fiscal_years" ADD CONSTRAINT "acct_fiscal_years_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_gift_card_transactions" ADD CONSTRAINT "acct_gift_card_transactions_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_gift_cards" ADD CONSTRAINT "acct_gift_cards_tenant_id_code_key" UNIQUE (tenant_id, code);
ALTER TABLE public."acct_gift_cards" ADD CONSTRAINT "acct_gift_cards_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_journal_batches" ADD CONSTRAINT "acct_journal_batches_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_journal_entries" ADD CONSTRAINT "acct_journal_entries_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_journal_lines" ADD CONSTRAINT "acct_journal_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_periods" ADD CONSTRAINT "acct_periods_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_recurring_invoices" ADD CONSTRAINT "acct_recurring_invoices_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_refund_policies" ADD CONSTRAINT "acct_refund_policies_tenant_id_key" UNIQUE (tenant_id);
ALTER TABLE public."acct_refund_policies" ADD CONSTRAINT "acct_refund_policies_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_refunds" ADD CONSTRAINT "acct_refunds_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_tax_filings" ADD CONSTRAINT "acct_tax_filings_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_tax_rates" ADD CONSTRAINT "acct_tax_rates_pkey" PRIMARY KEY (id);
ALTER TABLE public."acct_vendors" ADD CONSTRAINT "acct_vendors_pkey" PRIMARY KEY (id);
ALTER TABLE public."admin_impersonation_sessions" ADD CONSTRAINT "admin_impersonation_sessions_pkey" PRIMARY KEY (id);
ALTER TABLE public."brands" ADD CONSTRAINT "brands_slug_tenant_id_key" UNIQUE (slug, tenant_id);
ALTER TABLE public."brands" ADD CONSTRAINT "brands_pkey" PRIMARY KEY (id);
ALTER TABLE public."cart_items" ADD CONSTRAINT "cart_items_pkey" PRIMARY KEY (id);
ALTER TABLE public."cart_items" ADD CONSTRAINT "cart_items_quantity_check" CHECK ((quantity > 0));
ALTER TABLE public."carts" ADD CONSTRAINT "carts_pkey" PRIMARY KEY (id);
ALTER TABLE public."carts" ADD CONSTRAINT "carts_status_check" CHECK ((status = ANY (ARRAY['active'::text, 'converted'::text, 'abandoned'::text])));
ALTER TABLE public."categories" ADD CONSTRAINT "categories_slug_tenant_id_key" UNIQUE (slug, tenant_id);
ALTER TABLE public."categories" ADD CONSTRAINT "categories_pkey" PRIMARY KEY (id);
ALTER TABLE public."categories" ADD CONSTRAINT "categories_level_check" CHECK (((level >= 1) AND (level <= 5)));
ALTER TABLE public."collections" ADD CONSTRAINT "collections_slug_tenant_id_key" UNIQUE (slug, tenant_id);
ALTER TABLE public."collections" ADD CONSTRAINT "collections_pkey" PRIMARY KEY (id);
ALTER TABLE public."collections" ADD CONSTRAINT "collections_type_check" CHECK ((type = ANY (ARRAY['holiday'::text, 'relationship'::text, 'theme'::text, 'evergreen'::text])));
ALTER TABLE public."contact_message" ADD CONSTRAINT "contact_message_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_campaign_members" ADD CONSTRAINT "crm_campaign_members_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_campaigns" ADD CONSTRAINT "crm_campaigns_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_conversations" ADD CONSTRAINT "crm_conversations_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_customer_preferences" ADD CONSTRAINT "crm_customer_preferences_pkey" PRIMARY KEY (customer_id);
ALTER TABLE public."crm_customer_tag_assignments" ADD CONSTRAINT "crm_customer_tag_assignments_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_customer_tags" ADD CONSTRAINT "crm_customer_tags_pkey" PRIMARY KEY (customer_id, tag_id);
ALTER TABLE public."crm_customers" ADD CONSTRAINT "crm_customers_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_documents" ADD CONSTRAINT "crm_documents_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_leads" ADD CONSTRAINT "crm_leads_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_messages" ADD CONSTRAINT "crm_messages_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_notes" ADD CONSTRAINT "crm_notes_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_segment_memberships" ADD CONSTRAINT "crm_segment_memberships_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_segments" ADD CONSTRAINT "crm_segments_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_tags" ADD CONSTRAINT "crm_tags_pkey" PRIMARY KEY (id);
ALTER TABLE public."crm_tasks" ADD CONSTRAINT "crm_tasks_pkey" PRIMARY KEY (id);
ALTER TABLE public."customer_addresses" ADD CONSTRAINT "customer_addresses_pkey" PRIMARY KEY (id);
ALTER TABLE public."design_assets" ADD CONSTRAINT "design_assets_pkey" PRIMARY KEY (id);
ALTER TABLE public."design_files" ADD CONSTRAINT "design_files_pkey" PRIMARY KEY (id);
ALTER TABLE public."design_publications" ADD CONSTRAINT "design_publications_id_key" UNIQUE (id);
ALTER TABLE public."design_publications" ADD CONSTRAINT "design_publications_pkey" PRIMARY KEY (id, tenant_id);
ALTER TABLE public."design_publications" ADD CONSTRAINT "design_publications_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'published'::text, 'archived'::text])));
ALTER TABLE public."designs" ADD CONSTRAINT "designs_pkey" PRIMARY KEY (id);
ALTER TABLE public."designs" ADD CONSTRAINT "designs_source_check" CHECK ((source = ANY (ARRAY['konva'::text, 'upload'::text, 'ai_draft'::text])));
ALTER TABLE public."designs" ADD CONSTRAINT "designs_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'needs_review'::text, 'ready_to_publish'::text, 'publishing'::text, 'published'::text, 'publish_failed'::text, 'approved'::text, 'archived'::text])));
ALTER TABLE public."dmca_counter_notices" ADD CONSTRAINT "dmca_counter_notices_pkey" PRIMARY KEY (id);
ALTER TABLE public."dmca_details" ADD CONSTRAINT "dmca_details_pkey" PRIMARY KEY (id);
ALTER TABLE public."dmca_strikes" ADD CONSTRAINT "dmca_strikes_pkey" PRIMARY KEY (id);
ALTER TABLE public."dmca_takedown_log" ADD CONSTRAINT "dmca_takedown_log_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_fulfillment_lines" ADD CONSTRAINT "erp_fulfillment_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_fulfillment_orders" ADD CONSTRAINT "erp_fulfillment_orders_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_inventory_balances" ADD CONSTRAINT "erp_inventory_balances_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_inventory_lots" ADD CONSTRAINT "erp_inventory_lots_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_inventory_movements" ADD CONSTRAINT "erp_inventory_movements_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_inventory_transactions" ADD CONSTRAINT "erp_inventory_transactions_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_order_addresses" ADD CONSTRAINT "erp_order_addresses_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_order_lines" ADD CONSTRAINT "erp_order_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_order_notes" ADD CONSTRAINT "erp_order_notes_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_order_status_history" ADD CONSTRAINT "erp_order_status_history_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_orders" ADD CONSTRAINT "erp_orders_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_purchase_order_lines" ADD CONSTRAINT "erp_purchase_order_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_purchase_orders" ADD CONSTRAINT "erp_purchase_orders_tenant_id_po_number_key" UNIQUE (tenant_id, po_number);
ALTER TABLE public."erp_purchase_orders" ADD CONSTRAINT "erp_purchase_orders_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_replenishment_rules" ADD CONSTRAINT "erp_replenishment_rules_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_return_authorizations" ADD CONSTRAINT "erp_return_authorizations_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_return_lines" ADD CONSTRAINT "erp_return_lines_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_shipment_packages" ADD CONSTRAINT "erp_shipment_packages_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_shipments" ADD CONSTRAINT "erp_shipments_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_warehouse_locations" ADD CONSTRAINT "erp_warehouse_locations_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_warehouse_zones" ADD CONSTRAINT "erp_warehouse_zones_pkey" PRIMARY KEY (id);
ALTER TABLE public."erp_warehouses" ADD CONSTRAINT "erp_warehouses_pkey" PRIMARY KEY (id);
ALTER TABLE public."fulfillment_items" ADD CONSTRAINT "fulfillment_items_pkey" PRIMARY KEY (id);
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_id_key" UNIQUE (id);
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_pkey" PRIMARY KEY (id, tenant_id);
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'submitted'::text, 'in_production'::text, 'shipped'::text, 'delivered'::text, 'failed'::text, 'cancelled'::text])));
ALTER TABLE public."integration_keys" ADD CONSTRAINT "integration_keys_tenant_id_key_name_key" UNIQUE (tenant_id, key_name);
ALTER TABLE public."integration_keys" ADD CONSTRAINT "integration_keys_pkey" PRIMARY KEY (id);
ALTER TABLE public."integration_secrets" ADD CONSTRAINT "integration_secrets_service_key_field_key_key" UNIQUE (service_key, field_key);
ALTER TABLE public."integration_secrets" ADD CONSTRAINT "integration_secrets_pkey" PRIMARY KEY (id);
ALTER TABLE public."inventory_items" ADD CONSTRAINT "inventory_items_pkey" PRIMARY KEY (id);
ALTER TABLE public."inventory_levels" ADD CONSTRAINT "inventory_levels_pkey" PRIMARY KEY (location_id, variant_id, seller_id);
ALTER TABLE public."inventory_transactions" ADD CONSTRAINT "inventory_transactions_pkey" PRIMARY KEY (id);
ALTER TABLE public."newsletter_subscribers" ADD CONSTRAINT "newsletter_subscribers_email_key" UNIQUE (email);
ALTER TABLE public."newsletter_subscribers" ADD CONSTRAINT "newsletter_subscribers_pkey" PRIMARY KEY (id);
ALTER TABLE public."order_fulfillment_logs" ADD CONSTRAINT "order_fulfillment_logs_pkey" PRIMARY KEY (id);
ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_pkey" PRIMARY KEY (id);
ALTER TABLE public."order_shipping_estimates" ADD CONSTRAINT "order_shipping_estimates_pkey" PRIMARY KEY (id);
ALTER TABLE public."orders" ADD CONSTRAINT "orders_id_key" UNIQUE (id);
ALTER TABLE public."orders" ADD CONSTRAINT "orders_pkey" PRIMARY KEY (id, tenant_id);
ALTER TABLE public."orders" ADD CONSTRAINT "orders_status_check" CHECK ((status = ANY (ARRAY['pending_payment'::text, 'paid'::text, 'fulfilling'::text, 'shipped'::text, 'delivered'::text, 'refunded'::text, 'cancelled'::text])));
ALTER TABLE public."partner_portals" ADD CONSTRAINT "partner_portals_tenant_id_slug_key" UNIQUE (tenant_id, slug);
ALTER TABLE public."partner_portals" ADD CONSTRAINT "partner_portals_pkey" PRIMARY KEY (id);
ALTER TABLE public."partner_pushes" ADD CONSTRAINT "partner_pushes_pkey" PRIMARY KEY (id);
ALTER TABLE public."platform_admins" ADD CONSTRAINT "platform_admins_pkey" PRIMARY KEY (user_id);
ALTER TABLE public."platform_role_values" ADD CONSTRAINT "platform_role_values_pkey" PRIMARY KEY (value, source);
ALTER TABLE public."portal_module_permissions" ADD CONSTRAINT "portal_module_permissions_pkey" PRIMARY KEY (id);
ALTER TABLE public."portal_permission_audit_log" ADD CONSTRAINT "portal_permission_audit_log_pkey" PRIMARY KEY (id);
ALTER TABLE public."portal_users" ADD CONSTRAINT "portal_users_pkey" PRIMARY KEY (id);
ALTER TABLE public."product_canvas_templates" ADD CONSTRAINT "product_canvas_templates_pkey" PRIMARY KEY (id);
ALTER TABLE public."product_collections" ADD CONSTRAINT "product_collections_pkey" PRIMARY KEY (product_id, collection_id);
ALTER TABLE public."product_questions" ADD CONSTRAINT "product_questions_pkey" PRIMARY KEY (id);
ALTER TABLE public."product_reviews" ADD CONSTRAINT "product_reviews_pkey" PRIMARY KEY (id);
ALTER TABLE public."product_reviews" ADD CONSTRAINT "product_reviews_rating_check" CHECK (((rating >= 1) AND (rating <= 5)));
ALTER TABLE public."product_taxonomy_links" ADD CONSTRAINT "product_taxonomy_links_path_product_id_key" UNIQUE (path, product_id);
ALTER TABLE public."product_taxonomy_links" ADD CONSTRAINT "product_taxonomy_links_pkey" PRIMARY KEY (id);
ALTER TABLE public."product_variants" ADD CONSTRAINT "product_variants_id_key" UNIQUE (id);
ALTER TABLE public."product_variants" ADD CONSTRAINT "product_variants_tenant_id_sku_key" UNIQUE (tenant_id, sku);
ALTER TABLE public."product_variants" ADD CONSTRAINT "product_variants_pkey" PRIMARY KEY (id, tenant_id);
ALTER TABLE public."products" ADD CONSTRAINT "products_id_key" UNIQUE (id);
ALTER TABLE public."products" ADD CONSTRAINT "products_tenant_id_slug_key" UNIQUE (tenant_id, slug);
ALTER TABLE public."products" ADD CONSTRAINT "products_pkey" PRIMARY KEY (id, tenant_id);
ALTER TABLE public."products" ADD CONSTRAINT "products_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'published'::text, 'archived'::text])));
ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id);
ALTER TABLE public."projects" ADD CONSTRAINT "projects_pkey" PRIMARY KEY (id);
ALTER TABLE public."provider_jobs" ADD CONSTRAINT "provider_jobs_pkey" PRIMARY KEY (id);
ALTER TABLE public."quarantine" ADD CONSTRAINT "quarantine_pkey" PRIMARY KEY (id);
ALTER TABLE public."seller_appeals" ADD CONSTRAINT "seller_appeals_pkey" PRIMARY KEY (id);
ALTER TABLE public."seller_investigations" ADD CONSTRAINT "seller_investigations_pkey" PRIMARY KEY (id);
ALTER TABLE public."seller_violations" ADD CONSTRAINT "seller_violations_pkey" PRIMARY KEY (id);
ALTER TABLE public."shipping_profiles" ADD CONSTRAINT "shipping_profiles_supplier_id_profile_name_method_name_key" UNIQUE (supplier_id, profile_name, method_name);
ALTER TABLE public."shipping_profiles" ADD CONSTRAINT "shipping_profiles_pkey" PRIMARY KEY (id);
ALTER TABLE public."social_accounts" ADD CONSTRAINT "social_accounts_tenant_id_metricool_brand_id_network_key" UNIQUE (tenant_id, metricool_brand_id, network);
ALTER TABLE public."social_accounts" ADD CONSTRAINT "social_accounts_pkey" PRIMARY KEY (id);
ALTER TABLE public."social_accounts" ADD CONSTRAINT "social_accounts_network_check" CHECK ((network = ANY (ARRAY['facebook'::text, 'instagram'::text, 'tiktok'::text, 'pinterest'::text, 'threads'::text, 'x'::text, 'linkedin'::text, 'youtube'::text])));
ALTER TABLE public."social_accounts" ADD CONSTRAINT "social_accounts_status_check" CHECK ((status = ANY (ARRAY['connected'::text, 'disconnected'::text, 'needs_reconnect'::text])));
ALTER TABLE public."social_post_networks" ADD CONSTRAINT "social_post_networks_pkey" PRIMARY KEY (social_post_id, network);
ALTER TABLE public."social_post_networks" ADD CONSTRAINT "social_post_networks_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'scheduled'::text, 'published'::text, 'failed'::text])));
ALTER TABLE public."social_posts" ADD CONSTRAINT "social_posts_id_key" UNIQUE (id);
ALTER TABLE public."social_posts" ADD CONSTRAINT "social_posts_pkey" PRIMARY KEY (id, tenant_id);
ALTER TABLE public."social_posts" ADD CONSTRAINT "social_posts_source_type_check" CHECK ((source_type = ANY (ARRAY['product'::text, 'design'::text, 'design_publication'::text, 'collection'::text, 'custom'::text])));
ALTER TABLE public."social_posts" ADD CONSTRAINT "social_posts_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'scheduled'::text, 'publishing'::text, 'published'::text, 'failed'::text, 'cancelled'::text])));
ALTER TABLE public."supplier_catalog_products" ADD CONSTRAINT "scp_supplier_external" UNIQUE (supplier_id, external_id);
ALTER TABLE public."supplier_catalog_products" ADD CONSTRAINT "supplier_catalog_products_supplier_id_external_id_key" UNIQUE (supplier_id, external_id);
ALTER TABLE public."supplier_catalog_products" ADD CONSTRAINT "supplier_catalog_products_pkey" PRIMARY KEY (id);
ALTER TABLE public."supplier_catalog_variants" ADD CONSTRAINT "scv_supplier_external" UNIQUE (supplier_id, external_id);
ALTER TABLE public."supplier_catalog_variants" ADD CONSTRAINT "supplier_catalog_variants_supplier_id_external_id_key" UNIQUE (supplier_id, external_id);
ALTER TABLE public."supplier_catalog_variants" ADD CONSTRAINT "supplier_catalog_variants_pkey" PRIMARY KEY (id);
ALTER TABLE public."supplier_fulfillment_locations" ADD CONSTRAINT "supplier_fulfillment_locations_supplier_id_location_code_key" UNIQUE (supplier_id, location_code);
ALTER TABLE public."supplier_fulfillment_locations" ADD CONSTRAINT "supplier_fulfillment_locations_pkey" PRIMARY KEY (id);
ALTER TABLE public."supplier_import_items" ADD CONSTRAINT "supplier_import_items_pkey" PRIMARY KEY (id);
ALTER TABLE public."supplier_import_items" ADD CONSTRAINT "supplier_import_items_status_check" CHECK ((status = ANY (ARRAY['pending'::text, 'mapped'::text, 'duplicate'::text, 'failed'::text])));
ALTER TABLE public."supplier_imports" ADD CONSTRAINT "supplier_imports_pkey" PRIMARY KEY (id);
ALTER TABLE public."supplier_imports" ADD CONSTRAINT "supplier_imports_source_type_check" CHECK ((source_type = ANY (ARRAY['shopify_public_json'::text, 'feed_xml'::text, 'feed_csv'::text, 'feed_json'::text, 'browser_catalog'::text])));
ALTER TABLE public."supplier_imports" ADD CONSTRAINT "supplier_imports_status_check" CHECK ((status = ANY (ARRAY['queued'::text, 'fetching'::text, 'mapping'::text, 'awaiting_approval'::text, 'approved'::text, 'failed'::text])));
ALTER TABLE public."supplier_product_mappings" ADD CONSTRAINT "supplier_product_mappings_tenant_id_product_sku_key" UNIQUE (tenant_id, product_sku);
ALTER TABLE public."supplier_product_mappings" ADD CONSTRAINT "supplier_product_mappings_pkey" PRIMARY KEY (id);
ALTER TABLE public."suppliers" ADD CONSTRAINT "suppliers_slug_key" UNIQUE (slug);
ALTER TABLE public."suppliers" ADD CONSTRAINT "suppliers_pkey" PRIMARY KEY (id);
ALTER TABLE public."suppliers" ADD CONSTRAINT "suppliers_catalog_source_check" CHECK ((catalog_source = ANY (ARRAY['api'::text, 'browser_catalog'::text, 'feed_xml'::text, 'feed_csv'::text, 'feed_json'::text, 'shopify_public_json'::text, 'manual'::text])));
ALTER TABLE public."suppliers" ADD CONSTRAINT "suppliers_kind_check" CHECK ((kind = ANY (ARRAY['pod'::text, 'dropship'::text, 'marketplace'::text, 'seller'::text])));
ALTER TABLE public."suppliers" ADD CONSTRAINT "suppliers_ordering_status_check" CHECK ((ordering_status = ANY (ARRAY['catalog_only'::text, 'live'::text, 'manual_order'::text])));
ALTER TABLE public."support_actions" ADD CONSTRAINT "support_actions_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_attachments" ADD CONSTRAINT "support_attachments_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_canned_replies" ADD CONSTRAINT "support_canned_replies_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_categories" ADD CONSTRAINT "support_categories_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_channel_threads" ADD CONSTRAINT "support_channel_threads_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_channels" ADD CONSTRAINT "support_channels_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_contacts" ADD CONSTRAINT "support_contacts_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_escalation_rules" ADD CONSTRAINT "support_escalation_rules_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_macros" ADD CONSTRAINT "support_macros_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_organizations" ADD CONSTRAINT "support_organizations_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_queues" ADD CONSTRAINT "support_queues_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_side_conversations" ADD CONSTRAINT "support_side_conversations_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_sla_policies" ADD CONSTRAINT "support_sla_policies_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_team_members" ADD CONSTRAINT "support_team_members_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_teams" ADD CONSTRAINT "support_teams_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_ticket_events" ADD CONSTRAINT "support_ticket_events_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_ticket_participants" ADD CONSTRAINT "support_ticket_participants_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_ticket_relations" ADD CONSTRAINT "support_ticket_relations_pkey" PRIMARY KEY (id);
ALTER TABLE public."support_tickets" ADD CONSTRAINT "support_tickets_pkey" PRIMARY KEY (id);
ALTER TABLE public."tenant_settings" ADD CONSTRAINT "tenant_settings_pkey" PRIMARY KEY (tenant_id, section);
ALTER TABLE public."tenants" ADD CONSTRAINT "tenants_slug_key" UNIQUE (slug);
ALTER TABLE public."tenants" ADD CONSTRAINT "tenants_pkey" PRIMARY KEY (id);
ALTER TABLE public."tenants" ADD CONSTRAINT "tenants_type_check" CHECK ((type = ANY (ARRAY['platform'::text, 'seller'::text, 'partner'::text])));
ALTER TABLE public."trust_policies" ADD CONSTRAINT "trust_policies_tenant_id_code_key" UNIQUE (tenant_id, code);
ALTER TABLE public."trust_policies" ADD CONSTRAINT "trust_policies_pkey" PRIMARY KEY (id);
ALTER TABLE public."trust_policies" ADD CONSTRAINT "trust_policies_status_check" CHECK ((status = ANY (ARRAY['active'::text, 'draft'::text, 'archived'::text])));
ALTER TABLE public."user_session_tabs" ADD CONSTRAINT "unique_tab_per_session" UNIQUE (session_id, tab_id);
ALTER TABLE public."user_session_tabs" ADD CONSTRAINT "user_session_tabs_pkey" PRIMARY KEY (id);
ALTER TABLE public."user_tenants" ADD CONSTRAINT "user_tenants_pkey" PRIMARY KEY (user_id, tenant_id);
ALTER TABLE public."user_tenants" ADD CONSTRAINT "user_tenants_role_check" CHECK ((role = ANY (ARRAY['platform_admin'::text, 'tenant_admin'::text, 'seller'::text, 'staff'::text, 'customer'::text])));
ALTER TABLE public."user_workspace_sessions" ADD CONSTRAINT "unique_user_session" UNIQUE (user_id);
ALTER TABLE public."user_workspace_sessions" ADD CONSTRAINT "user_workspace_sessions_pkey" PRIMARY KEY (id);
ALTER TABLE public."variant_fulfillment_routes" ADD CONSTRAINT "variant_fulfillment_routes_tenant_id_product_variant_id_sup_key" UNIQUE (tenant_id, product_variant_id, supplier_id, region);
ALTER TABLE public."variant_fulfillment_routes" ADD CONSTRAINT "variant_fulfillment_routes_pkey" PRIMARY KEY (id);

ALTER TABLE public."acct_ap_bill_lines" ADD CONSTRAINT "fk_acct_ap_bill_lines_bill_id" FOREIGN KEY (bill_id) REFERENCES acct_ap_bills(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ap_bill_lines" ADD CONSTRAINT "fk_acct_ap_bill_lines_expense_account_id" FOREIGN KEY (expense_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ap_bill_lines" ADD CONSTRAINT "fk_acct_ap_bill_lines_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_ap_bills" ADD CONSTRAINT "fk_acct_ap_bills_posted_journal_id" FOREIGN KEY (posted_journal_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ap_bills" ADD CONSTRAINT "fk_acct_ap_bills_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_ap_bills" ADD CONSTRAINT "fk_acct_ap_bills_vendor_id" FOREIGN KEY (vendor_id) REFERENCES acct_vendors(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ap_payments" ADD CONSTRAINT "fk_acct_ap_payments_cash_account_id" FOREIGN KEY (cash_account_id) REFERENCES acct_bank_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ap_payments" ADD CONSTRAINT "fk_acct_ap_payments_posted_journal_id" FOREIGN KEY (posted_journal_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ap_payments" ADD CONSTRAINT "fk_acct_ap_payments_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_ap_payments" ADD CONSTRAINT "fk_acct_ap_payments_vendor_id" FOREIGN KEY (vendor_id) REFERENCES acct_vendors(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_invoice_lines" ADD CONSTRAINT "fk_acct_ar_invoice_lines_invoice_id" FOREIGN KEY (invoice_id) REFERENCES acct_ar_invoices(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_invoice_lines" ADD CONSTRAINT "fk_acct_ar_invoice_lines_revenue_account_id" FOREIGN KEY (revenue_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_invoice_lines" ADD CONSTRAINT "fk_acct_ar_invoice_lines_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_ar_invoices" ADD CONSTRAINT "fk_acct_ar_invoices_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_invoices" ADD CONSTRAINT "fk_acct_ar_invoices_posted_journal_id" FOREIGN KEY (posted_journal_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_invoices" ADD CONSTRAINT "fk_acct_ar_invoices_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_ar_receipts" ADD CONSTRAINT "fk_acct_ar_receipts_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_receipts" ADD CONSTRAINT "fk_acct_ar_receipts_deposit_account_id" FOREIGN KEY (deposit_account_id) REFERENCES acct_bank_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_receipts" ADD CONSTRAINT "fk_acct_ar_receipts_posted_journal_id" FOREIGN KEY (posted_journal_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."acct_ar_receipts" ADD CONSTRAINT "fk_acct_ar_receipts_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_bank_accounts" ADD CONSTRAINT "fk_acct_bank_accounts_gl_account_id" FOREIGN KEY (gl_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_bank_accounts" ADD CONSTRAINT "fk_acct_bank_accounts_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_bank_transactions" ADD CONSTRAINT "fk_acct_bank_transactions_bank_account_id" FOREIGN KEY (bank_account_id) REFERENCES acct_bank_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_bank_transactions" ADD CONSTRAINT "fk_acct_bank_transactions_matched_journal_line_id" FOREIGN KEY (matched_journal_line_id) REFERENCES acct_journal_lines(id) ON DELETE SET NULL;
ALTER TABLE public."acct_bank_transactions" ADD CONSTRAINT "fk_acct_bank_transactions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_chart_of_accounts" ADD CONSTRAINT "fk_acct_chart_of_accounts_parent_account_id" FOREIGN KEY (parent_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_chart_of_accounts" ADD CONSTRAINT "fk_acct_chart_of_accounts_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_currencies" ADD CONSTRAINT "fk_acct_currencies_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_customers" ADD CONSTRAINT "fk_acct_customers_ar_account_id" FOREIGN KEY (ar_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_customers" ADD CONSTRAINT "fk_acct_customers_default_revenue_account_id" FOREIGN KEY (default_revenue_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_customers" ADD CONSTRAINT "fk_acct_customers_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_fiscal_years" ADD CONSTRAINT "fk_acct_fiscal_years_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_gift_card_transactions" ADD CONSTRAINT "acct_gift_card_transactions_gift_card_id_fkey" FOREIGN KEY (gift_card_id) REFERENCES acct_gift_cards(id);
ALTER TABLE public."acct_journal_batches" ADD CONSTRAINT "fk_acct_journal_batches_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_journal_entries" ADD CONSTRAINT "fk_acct_journal_entries_batch_id" FOREIGN KEY (batch_id) REFERENCES acct_journal_batches(id) ON DELETE SET NULL;
ALTER TABLE public."acct_journal_entries" ADD CONSTRAINT "fk_acct_journal_entries_period_id" FOREIGN KEY (period_id) REFERENCES acct_periods(id) ON DELETE SET NULL;
ALTER TABLE public."acct_journal_entries" ADD CONSTRAINT "fk_acct_journal_entries_reversal_of_id" FOREIGN KEY (reversal_of_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."acct_journal_entries" ADD CONSTRAINT "fk_acct_journal_entries_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_journal_lines" ADD CONSTRAINT "fk_acct_journal_lines_account_id" FOREIGN KEY (account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_journal_lines" ADD CONSTRAINT "fk_acct_journal_lines_journal_entry_id" FOREIGN KEY (journal_entry_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."acct_journal_lines" ADD CONSTRAINT "fk_acct_journal_lines_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_periods" ADD CONSTRAINT "fk_acct_periods_fiscal_year_id" FOREIGN KEY (fiscal_year_id) REFERENCES acct_fiscal_years(id) ON DELETE SET NULL;
ALTER TABLE public."acct_periods" ADD CONSTRAINT "fk_acct_periods_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."acct_tax_filings" ADD CONSTRAINT "acct_tax_filings_tax_rate_id_fkey" FOREIGN KEY (tax_rate_id) REFERENCES acct_tax_rates(id);
ALTER TABLE public."acct_vendors" ADD CONSTRAINT "fk_acct_vendors_ap_account_id" FOREIGN KEY (ap_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_vendors" ADD CONSTRAINT "fk_acct_vendors_default_expense_account_id" FOREIGN KEY (default_expense_account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."acct_vendors" ADD CONSTRAINT "fk_acct_vendors_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."admin_impersonation_sessions" ADD CONSTRAINT "fk_admin_impersonation_sessions_admin_actor_id" FOREIGN KEY (admin_actor_id) REFERENCES platform_admins(user_id) ON DELETE SET NULL;
ALTER TABLE public."admin_impersonation_sessions" ADD CONSTRAINT "fk_admin_impersonation_sessions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."brands" ADD CONSTRAINT "brands_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id);
ALTER TABLE public."cart_items" ADD CONSTRAINT "cart_items_cart_id_fkey" FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE;
ALTER TABLE public."cart_items" ADD CONSTRAINT "cart_items_product_variant_id_fkey" FOREIGN KEY (product_variant_id) REFERENCES product_variants(id);
ALTER TABLE public."cart_items" ADD CONSTRAINT "cart_items_supplier_catalog_variant_id_fkey" FOREIGN KEY (supplier_catalog_variant_id) REFERENCES supplier_catalog_variants(id);
ALTER TABLE public."categories" ADD CONSTRAINT "categories_parent_id_fkey" FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE CASCADE;
ALTER TABLE public."categories" ADD CONSTRAINT "categories_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id);
ALTER TABLE public."collections" ADD CONSTRAINT "collections_parent_id_fkey" FOREIGN KEY (parent_id) REFERENCES collections(id) ON DELETE SET NULL;
ALTER TABLE public."collections" ADD CONSTRAINT "collections_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id);
ALTER TABLE public."crm_campaign_members" ADD CONSTRAINT "fk_crm_campaign_members_campaign_id" FOREIGN KEY (campaign_id) REFERENCES crm_campaigns(id) ON DELETE SET NULL;
ALTER TABLE public."crm_campaign_members" ADD CONSTRAINT "fk_crm_campaign_members_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_campaign_members" ADD CONSTRAINT "fk_crm_campaign_members_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_campaigns" ADD CONSTRAINT "fk_crm_campaigns_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_conversations" ADD CONSTRAINT "fk_crm_conversations_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_conversations" ADD CONSTRAINT "fk_crm_conversations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_customer_preferences" ADD CONSTRAINT "fk_crm_customer_preferences_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_customer_preferences" ADD CONSTRAINT "fk_crm_customer_preferences_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_customer_tag_assignments" ADD CONSTRAINT "fk_crm_customer_tag_assignments_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_customer_tag_assignments" ADD CONSTRAINT "fk_crm_customer_tag_assignments_tag_id" FOREIGN KEY (tag_id) REFERENCES crm_tags(id) ON DELETE SET NULL;
ALTER TABLE public."crm_customer_tag_assignments" ADD CONSTRAINT "fk_crm_customer_tag_assignments_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_customer_tags" ADD CONSTRAINT "fk_crm_customer_tags_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_customer_tags" ADD CONSTRAINT "fk_crm_customer_tags_tag_id" FOREIGN KEY (tag_id) REFERENCES crm_tags(id) ON DELETE SET NULL;
ALTER TABLE public."crm_customer_tags" ADD CONSTRAINT "fk_crm_customer_tags_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_customers" ADD CONSTRAINT "fk_crm_customers_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_documents" ADD CONSTRAINT "fk_crm_documents_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_documents" ADD CONSTRAINT "fk_crm_documents_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."crm_documents" ADD CONSTRAINT "fk_crm_documents_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_leads" ADD CONSTRAINT "fk_crm_leads_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_leads" ADD CONSTRAINT "fk_crm_leads_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_messages" ADD CONSTRAINT "fk_crm_messages_conversation_id" FOREIGN KEY (conversation_id) REFERENCES crm_conversations(id) ON DELETE SET NULL;
ALTER TABLE public."crm_messages" ADD CONSTRAINT "fk_crm_messages_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_messages" ADD CONSTRAINT "fk_crm_messages_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_notes" ADD CONSTRAINT "fk_crm_notes_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_notes" ADD CONSTRAINT "fk_crm_notes_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."crm_notes" ADD CONSTRAINT "fk_crm_notes_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_segment_memberships" ADD CONSTRAINT "fk_crm_segment_memberships_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_segment_memberships" ADD CONSTRAINT "fk_crm_segment_memberships_segment_id" FOREIGN KEY (segment_id) REFERENCES crm_segments(id) ON DELETE SET NULL;
ALTER TABLE public."crm_segment_memberships" ADD CONSTRAINT "fk_crm_segment_memberships_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_segments" ADD CONSTRAINT "fk_crm_segments_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_tags" ADD CONSTRAINT "fk_crm_tags_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."crm_tasks" ADD CONSTRAINT "fk_crm_tasks_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."crm_tasks" ADD CONSTRAINT "fk_crm_tasks_lead_id" FOREIGN KEY (lead_id) REFERENCES crm_leads(id) ON DELETE SET NULL;
ALTER TABLE public."crm_tasks" ADD CONSTRAINT "fk_crm_tasks_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."customer_addresses" ADD CONSTRAINT "customer_addresses_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public."design_files" ADD CONSTRAINT "design_files_design_id_fkey" FOREIGN KEY (design_id) REFERENCES designs(id) ON DELETE CASCADE;
ALTER TABLE public."design_files" ADD CONSTRAINT "fk_design_files_design_id" FOREIGN KEY (design_id) REFERENCES designs(id) ON DELETE CASCADE;
ALTER TABLE public."design_publications" ADD CONSTRAINT "design_publications_collection_id_fkey" FOREIGN KEY (collection_id) REFERENCES collections(id);
ALTER TABLE public."design_publications" ADD CONSTRAINT "design_publications_design_id_fkey" FOREIGN KEY (design_id) REFERENCES designs(id) ON DELETE CASCADE;
ALTER TABLE public."design_publications" ADD CONSTRAINT "design_publications_product_variant_id_tenant_id_fkey" FOREIGN KEY (product_variant_id, tenant_id) REFERENCES product_variants(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."design_publications" ADD CONSTRAINT "fk_design_publications_design_id" FOREIGN KEY (design_id) REFERENCES designs(id) ON DELETE CASCADE;
ALTER TABLE public."design_publications" ADD CONSTRAINT "fk_design_publications_product_variant_id" FOREIGN KEY (product_variant_id) REFERENCES product_variants(id) ON DELETE CASCADE;
ALTER TABLE public."designs" ADD CONSTRAINT "designs_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."dmca_counter_notices" ADD CONSTRAINT "fk_dmca_counter_notices_dmca_details_id" FOREIGN KEY (dmca_details_id) REFERENCES dmca_details(id) ON DELETE SET NULL;
ALTER TABLE public."dmca_counter_notices" ADD CONSTRAINT "fk_dmca_counter_notices_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."dmca_counter_notices" ADD CONSTRAINT "fk_dmca_counter_notices_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."dmca_details" ADD CONSTRAINT "fk_dmca_details_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."dmca_details" ADD CONSTRAINT "fk_dmca_details_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."dmca_strikes" ADD CONSTRAINT "fk_dmca_strikes_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."dmca_strikes" ADD CONSTRAINT "fk_dmca_strikes_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."dmca_takedown_log" ADD CONSTRAINT "fk_dmca_takedown_log_dmca_details_id" FOREIGN KEY (dmca_details_id) REFERENCES dmca_details(id) ON DELETE SET NULL;
ALTER TABLE public."dmca_takedown_log" ADD CONSTRAINT "fk_dmca_takedown_log_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."dmca_takedown_log" ADD CONSTRAINT "fk_dmca_takedown_log_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."erp_fulfillment_lines" ADD CONSTRAINT "fk_erp_fulfillment_lines_order_line_id" FOREIGN KEY (order_line_id) REFERENCES erp_order_lines(id) ON DELETE SET NULL;
ALTER TABLE public."erp_fulfillment_lines" ADD CONSTRAINT "fk_erp_fulfillment_lines_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_fulfillment_orders" ADD CONSTRAINT "fk_erp_fulfillment_orders_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."erp_fulfillment_orders" ADD CONSTRAINT "fk_erp_fulfillment_orders_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_fulfillment_orders" ADD CONSTRAINT "fk_erp_fulfillment_orders_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_balances" ADD CONSTRAINT "fk_erp_inventory_balances_location_id" FOREIGN KEY (location_id) REFERENCES erp_warehouse_locations(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_balances" ADD CONSTRAINT "fk_erp_inventory_balances_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_inventory_balances" ADD CONSTRAINT "fk_erp_inventory_balances_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_lots" ADD CONSTRAINT "fk_erp_inventory_lots_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_inventory_movements" ADD CONSTRAINT "fk_erp_inventory_movements_from_location_id" FOREIGN KEY (from_location_id) REFERENCES erp_warehouse_locations(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_movements" ADD CONSTRAINT "fk_erp_inventory_movements_lot_id" FOREIGN KEY (lot_id) REFERENCES erp_inventory_lots(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_movements" ADD CONSTRAINT "fk_erp_inventory_movements_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_inventory_movements" ADD CONSTRAINT "fk_erp_inventory_movements_to_location_id" FOREIGN KEY (to_location_id) REFERENCES erp_warehouse_locations(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_movements" ADD CONSTRAINT "fk_erp_inventory_movements_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_inventory_transactions" ADD CONSTRAINT "fk_erp_inventory_transactions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_inventory_transactions" ADD CONSTRAINT "fk_erp_inventory_transactions_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_order_addresses" ADD CONSTRAINT "fk_erp_order_addresses_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."erp_order_addresses" ADD CONSTRAINT "fk_erp_order_addresses_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_order_lines" ADD CONSTRAINT "fk_erp_order_lines_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."erp_order_lines" ADD CONSTRAINT "fk_erp_order_lines_sku_id" FOREIGN KEY (sku_id) REFERENCES product_variants(id) ON DELETE RESTRICT;
ALTER TABLE public."erp_order_lines" ADD CONSTRAINT "fk_erp_order_lines_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_order_notes" ADD CONSTRAINT "fk_erp_order_notes_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."erp_order_notes" ADD CONSTRAINT "fk_erp_order_notes_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_order_status_history" ADD CONSTRAINT "fk_erp_order_status_history_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."erp_order_status_history" ADD CONSTRAINT "fk_erp_order_status_history_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_orders" ADD CONSTRAINT "fk_erp_orders_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_purchase_order_lines" ADD CONSTRAINT "erp_purchase_order_lines_purchase_order_id_fkey" FOREIGN KEY (purchase_order_id) REFERENCES erp_purchase_orders(id) ON DELETE CASCADE;
ALTER TABLE public."erp_purchase_orders" ADD CONSTRAINT "erp_purchase_orders_ap_bill_id_fkey" FOREIGN KEY (ap_bill_id) REFERENCES acct_ap_bills(id);
ALTER TABLE public."erp_purchase_orders" ADD CONSTRAINT "erp_purchase_orders_vendor_id_fkey" FOREIGN KEY (vendor_id) REFERENCES acct_vendors(id);
ALTER TABLE public."erp_replenishment_rules" ADD CONSTRAINT "fk_erp_replenishment_rules_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_replenishment_rules" ADD CONSTRAINT "fk_erp_replenishment_rules_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_return_authorizations" ADD CONSTRAINT "fk_erp_return_authorizations_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."erp_return_authorizations" ADD CONSTRAINT "fk_erp_return_authorizations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_return_lines" ADD CONSTRAINT "fk_erp_return_lines_order_line_id" FOREIGN KEY (order_line_id) REFERENCES erp_order_lines(id) ON DELETE SET NULL;
ALTER TABLE public."erp_return_lines" ADD CONSTRAINT "fk_erp_return_lines_rma_id" FOREIGN KEY (rma_id) REFERENCES erp_return_authorizations(id) ON DELETE SET NULL;
ALTER TABLE public."erp_return_lines" ADD CONSTRAINT "fk_erp_return_lines_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_shipment_packages" ADD CONSTRAINT "fk_erp_shipment_packages_package_id" FOREIGN KEY (package_id) REFERENCES erp_shipment_packages(id) ON DELETE SET NULL;
ALTER TABLE public."erp_shipment_packages" ADD CONSTRAINT "fk_erp_shipment_packages_shipment_id" FOREIGN KEY (shipment_id) REFERENCES erp_shipments(id) ON DELETE SET NULL;
ALTER TABLE public."erp_shipment_packages" ADD CONSTRAINT "fk_erp_shipment_packages_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_shipments" ADD CONSTRAINT "fk_erp_shipments_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_stock_levels" ADD CONSTRAINT "fk_erp_stock_levels_location_id" FOREIGN KEY (location_id) REFERENCES erp_warehouse_locations(id) ON DELETE SET NULL;
ALTER TABLE public."erp_stock_levels" ADD CONSTRAINT "fk_erp_stock_levels_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_stock_levels" ADD CONSTRAINT "fk_erp_stock_levels_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_warehouse_locations" ADD CONSTRAINT "fk_erp_warehouse_locations_parent_location_id" FOREIGN KEY (parent_location_id) REFERENCES erp_warehouse_locations(id) ON DELETE SET NULL;
ALTER TABLE public."erp_warehouse_locations" ADD CONSTRAINT "fk_erp_warehouse_locations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_warehouse_locations" ADD CONSTRAINT "fk_erp_warehouse_locations_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_warehouse_locations" ADD CONSTRAINT "fk_erp_warehouse_locations_zone_id" FOREIGN KEY (zone_id) REFERENCES erp_warehouse_zones(id) ON DELETE SET NULL;
ALTER TABLE public."erp_warehouse_zones" ADD CONSTRAINT "fk_erp_warehouse_zones_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."erp_warehouse_zones" ADD CONSTRAINT "fk_erp_warehouse_zones_warehouse_id" FOREIGN KEY (warehouse_id) REFERENCES erp_warehouses(id) ON DELETE SET NULL;
ALTER TABLE public."erp_warehouses" ADD CONSTRAINT "fk_erp_warehouses_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."fulfillment_items" ADD CONSTRAINT "fulfillment_items_fulfillment_order_id_tenant_id_fkey" FOREIGN KEY (fulfillment_order_id, tenant_id) REFERENCES fulfillment_orders(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."fulfillment_items" ADD CONSTRAINT "fulfillment_items_order_item_id_fkey" FOREIGN KEY (order_item_id) REFERENCES order_items(id) ON DELETE CASCADE;
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_order_id_tenant_id_fkey" FOREIGN KEY (order_id, tenant_id) REFERENCES orders(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_route_id_fkey" FOREIGN KEY (route_id) REFERENCES variant_fulfillment_routes(id);
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."fulfillment_orders" ADD CONSTRAINT "fulfillment_orders_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."inventory_items" ADD CONSTRAINT "fk_inventory_items_account_id" FOREIGN KEY (account_id) REFERENCES acct_chart_of_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_items" ADD CONSTRAINT "fk_inventory_items_product_variant_id" FOREIGN KEY (product_variant_id) REFERENCES product_variants(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_items" ADD CONSTRAINT "fk_inventory_items_supplier_catalog_product_id" FOREIGN KEY (supplier_catalog_product_id) REFERENCES supplier_catalog_products(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_items" ADD CONSTRAINT "fk_inventory_items_supplier_catalog_variant_id" FOREIGN KEY (supplier_catalog_variant_id) REFERENCES supplier_catalog_variants(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_items" ADD CONSTRAINT "fk_inventory_items_supplier_id" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_items" ADD CONSTRAINT "fk_inventory_items_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."inventory_levels" ADD CONSTRAINT "fk_inventory_levels_location_id" FOREIGN KEY (location_id) REFERENCES erp_warehouse_locations(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_levels" ADD CONSTRAINT "fk_inventory_levels_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."inventory_transactions" ADD CONSTRAINT "fk_inventory_transactions_journal_id" FOREIGN KEY (journal_id) REFERENCES acct_journal_entries(id) ON DELETE SET NULL;
ALTER TABLE public."inventory_transactions" ADD CONSTRAINT "fk_inventory_transactions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_order_id_tenant_id_fkey" FOREIGN KEY (order_id, tenant_id) REFERENCES orders(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_product_variant_id_tenant_id_fkey" FOREIGN KEY (product_variant_id, tenant_id) REFERENCES product_variants(id, tenant_id);
ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_supplier_catalog_variant_id_fkey" FOREIGN KEY (supplier_catalog_variant_id) REFERENCES supplier_catalog_variants(id) ON DELETE SET NULL;
ALTER TABLE public."order_shipping_estimates" ADD CONSTRAINT "order_shipping_estimates_shipping_profile_id_fkey" FOREIGN KEY (shipping_profile_id) REFERENCES shipping_profiles(id) ON DELETE SET NULL;
ALTER TABLE public."order_shipping_estimates" ADD CONSTRAINT "order_shipping_estimates_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
ALTER TABLE public."order_shipping_estimates" ADD CONSTRAINT "order_shipping_estimates_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."orders" ADD CONSTRAINT "orders_shipping_estimate_id_fkey" FOREIGN KEY (shipping_estimate_id) REFERENCES order_shipping_estimates(id) ON DELETE SET NULL;
ALTER TABLE public."orders" ADD CONSTRAINT "orders_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."partner_pushes" ADD CONSTRAINT "partner_pushes_portal_id_fkey" FOREIGN KEY (portal_id) REFERENCES partner_portals(id) ON DELETE CASCADE;
ALTER TABLE public."partner_pushes" ADD CONSTRAINT "partner_pushes_product_id_fkey" FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;
ALTER TABLE public."platform_admins" ADD CONSTRAINT "fk_platform_admins_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."platform_admins" ADD CONSTRAINT "fk_platform_admins_user_id" FOREIGN KEY (user_id) REFERENCES portal_users(id) ON DELETE SET NULL;
ALTER TABLE public."platform_module_permissions" ADD CONSTRAINT "fk_platform_module_permissions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."platform_permission_registry" ADD CONSTRAINT "fk_platform_permission_registry_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."platform_role_values" ADD CONSTRAINT "fk_platform_role_values_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."portal_module_permissions" ADD CONSTRAINT "fk_portal_module_permissions_portal_user_id" FOREIGN KEY (portal_user_id) REFERENCES portal_users(id) ON DELETE SET NULL;
ALTER TABLE public."portal_module_permissions" ADD CONSTRAINT "fk_portal_module_permissions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."portal_permission_audit_log" ADD CONSTRAINT "fk_portal_permission_audit_log_portal_user_id" FOREIGN KEY (portal_user_id) REFERENCES portal_users(id) ON DELETE SET NULL;
ALTER TABLE public."portal_permission_audit_log" ADD CONSTRAINT "fk_portal_permission_audit_log_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."portal_users" ADD CONSTRAINT "fk_portal_users_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."portal_users" ADD CONSTRAINT "fk_portal_users_user_id" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public."product_canvas_templates" ADD CONSTRAINT "product_canvas_templates_product_mapping_id_fkey" FOREIGN KEY (product_mapping_id) REFERENCES supplier_product_mappings(id) ON DELETE CASCADE;
ALTER TABLE public."product_collections" ADD CONSTRAINT "product_collections_collection_id_fkey" FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE;
ALTER TABLE public."product_collections" ADD CONSTRAINT "product_collections_product_id_tenant_id_fkey" FOREIGN KEY (product_id, tenant_id) REFERENCES products(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."product_taxonomy_links" ADD CONSTRAINT "product_taxonomy_links_product_id_fkey" FOREIGN KEY (product_id) REFERENCES supplier_catalog_products(id) ON DELETE CASCADE;
ALTER TABLE public."product_variants" ADD CONSTRAINT "product_variants_product_id_tenant_id_fkey" FOREIGN KEY (product_id, tenant_id) REFERENCES products(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."products" ADD CONSTRAINT "products_brand_id_fkey" FOREIGN KEY (brand_id) REFERENCES brands(id);
ALTER TABLE public."products" ADD CONSTRAINT "products_category_id_fkey" FOREIGN KEY (category_id) REFERENCES categories(id);
ALTER TABLE public."products" ADD CONSTRAINT "products_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_active_tenant_id_fkey" FOREIGN KEY (active_tenant_id) REFERENCES tenants(id);
ALTER TABLE public."quarantine" ADD CONSTRAINT "fk_quarantine_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."seller_appeals" ADD CONSTRAINT "fk_seller_appeals_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."seller_appeals" ADD CONSTRAINT "fk_seller_appeals_violation_id" FOREIGN KEY (violation_id) REFERENCES seller_violations(id) ON DELETE SET NULL;
ALTER TABLE public."seller_investigations" ADD CONSTRAINT "fk_seller_investigations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."seller_investigations" ADD CONSTRAINT "fk_seller_investigations_violation_id" FOREIGN KEY (violation_id) REFERENCES seller_violations(id) ON DELETE SET NULL;
ALTER TABLE public."seller_violations" ADD CONSTRAINT "fk_seller_violations_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."seller_violations" ADD CONSTRAINT "fk_seller_violations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."shipping_profiles" ADD CONSTRAINT "shipping_profiles_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."shipping_profiles" ADD CONSTRAINT "shipping_profiles_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."social_accounts" ADD CONSTRAINT "social_accounts_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."social_post_networks" ADD CONSTRAINT "social_post_networks_social_account_id_fkey" FOREIGN KEY (social_account_id) REFERENCES social_accounts(id) ON DELETE SET NULL;
ALTER TABLE public."social_post_networks" ADD CONSTRAINT "social_post_networks_social_post_id_tenant_id_fkey" FOREIGN KEY (social_post_id, tenant_id) REFERENCES social_posts(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."social_posts" ADD CONSTRAINT "social_posts_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_catalog_products" ADD CONSTRAINT "fk_supplier_catalog_products_supplier_id" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
ALTER TABLE public."supplier_catalog_products" ADD CONSTRAINT "supplier_catalog_products_category_id_fkey" FOREIGN KEY (category_id) REFERENCES categories(id);
ALTER TABLE public."supplier_catalog_products" ADD CONSTRAINT "supplier_catalog_products_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_catalog_variants" ADD CONSTRAINT "fk_supplier_catalog_variants_catalog_product_id" FOREIGN KEY (supplier_catalog_product_id) REFERENCES supplier_catalog_products(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_catalog_variants" ADD CONSTRAINT "supplier_catalog_variants_supplier_catalog_product_id_fkey" FOREIGN KEY (supplier_catalog_product_id) REFERENCES supplier_catalog_products(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_catalog_variants" ADD CONSTRAINT "supplier_catalog_variants_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_fulfillment_locations" ADD CONSTRAINT "supplier_fulfillment_locations_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_import_items" ADD CONSTRAINT "supplier_import_items_import_id_fkey" FOREIGN KEY (import_id) REFERENCES supplier_imports(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_imports" ADD CONSTRAINT "supplier_imports_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_imports" ADD CONSTRAINT "supplier_imports_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."supplier_product_mappings" ADD CONSTRAINT "supplier_product_mappings_supplier_catalog_variant_id_fkey" FOREIGN KEY (supplier_catalog_variant_id) REFERENCES supplier_catalog_variants(id);
ALTER TABLE public."supplier_product_mappings" ADD CONSTRAINT "supplier_product_mappings_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id);
ALTER TABLE public."support_actions" ADD CONSTRAINT "fk_support_actions_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_actions" ADD CONSTRAINT "fk_support_actions_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_attachments" ADD CONSTRAINT "fk_support_attachments_message_id" FOREIGN KEY (message_id) REFERENCES crm_messages(id) ON DELETE SET NULL;
ALTER TABLE public."support_attachments" ADD CONSTRAINT "fk_support_attachments_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_attachments" ADD CONSTRAINT "fk_support_attachments_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_canned_replies" ADD CONSTRAINT "fk_support_canned_replies_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_categories" ADD CONSTRAINT "fk_support_categories_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_channel_threads" ADD CONSTRAINT "fk_support_channel_threads_conversation_id" FOREIGN KEY (conversation_id) REFERENCES crm_conversations(id) ON DELETE SET NULL;
ALTER TABLE public."support_channel_threads" ADD CONSTRAINT "fk_support_channel_threads_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_channels" ADD CONSTRAINT "fk_support_channels_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_contacts" ADD CONSTRAINT "fk_support_contacts_customer_id" FOREIGN KEY (customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."support_contacts" ADD CONSTRAINT "fk_support_contacts_merged_into_id" FOREIGN KEY (merged_into_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_contacts" ADD CONSTRAINT "fk_support_contacts_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_escalation_rules" ADD CONSTRAINT "fk_support_escalation_rules_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_macros" ADD CONSTRAINT "fk_support_macros_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_organizations" ADD CONSTRAINT "fk_support_organizations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_queues" ADD CONSTRAINT "fk_support_queues_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_side_conversations" ADD CONSTRAINT "fk_support_side_conversations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_side_conversations" ADD CONSTRAINT "fk_support_side_conversations_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_sla_policies" ADD CONSTRAINT "fk_support_sla_policies_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_team_members" ADD CONSTRAINT "fk_support_team_members_team_id" FOREIGN KEY (team_id) REFERENCES support_teams(id) ON DELETE SET NULL;
ALTER TABLE public."support_team_members" ADD CONSTRAINT "fk_support_team_members_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_teams" ADD CONSTRAINT "fk_support_teams_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_ticket_events" ADD CONSTRAINT "fk_support_ticket_events_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_ticket_events" ADD CONSTRAINT "fk_support_ticket_events_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_ticket_participants" ADD CONSTRAINT "fk_support_ticket_participants_contact_id" FOREIGN KEY (contact_id) REFERENCES support_contacts(id) ON DELETE SET NULL;
ALTER TABLE public."support_ticket_participants" ADD CONSTRAINT "fk_support_ticket_participants_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_ticket_participants" ADD CONSTRAINT "fk_support_ticket_participants_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_ticket_relations" ADD CONSTRAINT "fk_support_ticket_relations_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."support_ticket_relations" ADD CONSTRAINT "fk_support_ticket_relations_ticket_id" FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_assigned_team_id" FOREIGN KEY (assigned_team_id) REFERENCES support_teams(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_contact_id" FOREIGN KEY (contact_id) REFERENCES support_contacts(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_conversation_id" FOREIGN KEY (conversation_id) REFERENCES crm_conversations(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_follow_up_of_id" FOREIGN KEY (follow_up_of_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_merged_into_id" FOREIGN KEY (merged_into_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_order_id" FOREIGN KEY (order_id) REFERENCES erp_orders(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_organization_id" FOREIGN KEY (organization_id) REFERENCES support_organizations(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_parent_ticket_id" FOREIGN KEY (parent_ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_problem_ticket_id" FOREIGN KEY (problem_ticket_id) REFERENCES support_tickets(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_product_id" FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_requester_customer_id" FOREIGN KEY (requester_customer_id) REFERENCES crm_customers(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_restricted_team_id" FOREIGN KEY (restricted_team_id) REFERENCES support_teams(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_sla_policy_id" FOREIGN KEY (sla_policy_id) REFERENCES support_sla_policies(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_subcategory_id" FOREIGN KEY (subcategory_id) REFERENCES support_categories(id) ON DELETE SET NULL;
ALTER TABLE public."support_tickets" ADD CONSTRAINT "fk_support_tickets_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."user_session_tabs" ADD CONSTRAINT "user_session_tabs_session_id_fkey" FOREIGN KEY (session_id) REFERENCES user_workspace_sessions(id) ON DELETE CASCADE;
ALTER TABLE public."user_tenants" ADD CONSTRAINT "user_tenants_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."variant_fulfillment_routes" ADD CONSTRAINT "variant_fulfillment_routes_product_variant_id_tenant_id_fkey" FOREIGN KEY (product_variant_id, tenant_id) REFERENCES product_variants(id, tenant_id) ON DELETE CASCADE;
ALTER TABLE public."variant_fulfillment_routes" ADD CONSTRAINT "variant_fulfillment_routes_supplier_catalog_variant_id_fkey" FOREIGN KEY (supplier_catalog_variant_id) REFERENCES supplier_catalog_variants(id) ON DELETE CASCADE;
ALTER TABLE public."variant_fulfillment_routes" ADD CONSTRAINT "variant_fulfillment_routes_supplier_id_fkey" FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;
ALTER TABLE public."variant_fulfillment_routes" ADD CONSTRAINT "variant_fulfillment_routes_tenant_id_fkey" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public."verification_tasks" ADD CONSTRAINT "fk_verification_tasks_tenant_id" FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;

CREATE INDEX categories_parent_idx ON public.categories USING btree (parent_id, sort_order);
CREATE INDEX design_assets_design_idx ON public.design_assets USING btree (design_id);
CREATE INDEX design_assets_kind_idx ON public.design_assets USING btree (kind);
CREATE INDEX design_assets_project_idx ON public.design_assets USING btree (project_id);
CREATE INDEX designs_collection_idx ON public.designs USING btree (collection_id);
CREATE INDEX designs_project_idx ON public.designs USING btree (project_id);
CREATE INDEX designs_status_idx ON public.designs USING btree (status);
CREATE INDEX idx_acct_disputes_tenant_status ON public.acct_disputes USING btree (tenant_id, status);
CREATE INDEX idx_acct_refunds_tenant_status ON public.acct_refunds USING btree (tenant_id, status);
CREATE INDEX idx_canvas_templates_category ON public.product_canvas_templates USING btree (category_path);
CREATE INDEX idx_canvas_templates_lookup ON public.product_canvas_templates USING btree (product_mapping_id, view_angle);
CREATE INDEX idx_cart_items_cart ON public.cart_items USING btree (cart_id);
CREATE INDEX idx_carts_customer ON public.carts USING btree (customer_id);
CREATE INDEX idx_carts_session ON public.carts USING btree (session_id);
CREATE INDEX idx_collections_parent ON public.collections USING btree (parent_id);
CREATE INDEX idx_customer_addresses_user ON public.customer_addresses USING btree (user_id);
CREATE INDEX idx_erp_po_lines_po ON public.erp_purchase_order_lines USING btree (purchase_order_id);
CREATE INDEX idx_erp_po_tenant_status ON public.erp_purchase_orders USING btree (tenant_id, status);
CREATE INDEX idx_gct_card ON public.acct_gift_card_transactions USING btree (gift_card_id, created_at);
CREATE INDEX idx_integration_secrets_category ON public.integration_secrets USING btree (category);
CREATE INDEX idx_integration_secrets_service ON public.integration_secrets USING btree (service_key);
CREATE INDEX idx_order_shipping_estimates_order ON public.order_shipping_estimates USING btree (order_id);
CREATE INDEX idx_sc_products_category_id ON public.supplier_catalog_products USING btree (category_id);
CREATE INDEX idx_sc_products_image_url ON public.supplier_catalog_products USING btree (image_url DESC NULLS LAST);
CREATE INDEX idx_sc_variants_product_id ON public.supplier_catalog_variants USING btree (supplier_catalog_product_id);
CREATE INDEX idx_shipping_profiles_supplier ON public.shipping_profiles USING btree (supplier_id);
CREATE INDEX idx_user_session_tabs_groups ON public.user_session_tabs USING btree (session_id, group_id);
CREATE INDEX idx_user_session_tabs_lookup ON public.user_session_tabs USING btree (session_id, tab_order);
CREATE INDEX order_fulfillment_logs_order_idx ON public.order_fulfillment_logs USING btree (order_id, created_at DESC);
CREATE INDEX partner_pushes_tenant_product_idx ON public.partner_pushes USING btree (tenant_id, product_id, created_at DESC);
CREATE INDEX product_questions_product_idx ON public.product_questions USING btree (product_id, visible, created_at DESC);
CREATE INDEX product_reviews_product_idx ON public.product_reviews USING btree (product_id, visible, created_at DESC);
CREATE INDEX product_taxonomy_links_path_idx ON public.product_taxonomy_links USING btree (path);
CREATE INDEX product_taxonomy_links_product_idx ON public.product_taxonomy_links USING btree (product_id);
CREATE INDEX projects_collection_idx ON public.projects USING btree (collection_id);
CREATE INDEX projects_owner_idx ON public.projects USING btree (owner_id);
CREATE INDEX projects_updated_idx ON public.projects USING btree (updated_at DESC);
CREATE INDEX provider_jobs_design_idx ON public.provider_jobs USING btree (design_id);
CREATE INDEX provider_jobs_product_idx ON public.provider_jobs USING btree (product_id);
CREATE INDEX provider_jobs_status_idx ON public.provider_jobs USING btree (status);
CREATE INDEX routes_variant_priority_idx ON public.variant_fulfillment_routes USING btree (product_variant_id, region, priority) WHERE is_active;
CREATE UNIQUE INDEX social_accounts_tenant_network_external_key ON public.social_accounts USING btree (tenant_id, network, external_account_id) WHERE (external_account_id IS NOT NULL);
CREATE INDEX social_post_networks_post_idx ON public.social_post_networks USING btree (social_post_id);
CREATE UNIQUE INDEX social_post_networks_post_network_account_key ON public.social_post_networks USING btree (social_post_id, network, social_account_id);
CREATE INDEX social_posts_due_idx ON public.social_posts USING btree (status, scheduled_at DESC) WHERE (status = 'scheduled'::text);
CREATE INDEX social_posts_tenant_schedule_idx ON public.social_posts USING btree (tenant_id, status, scheduled_at);
CREATE INDEX social_posts_tenant_scheduled_idx ON public.social_posts USING btree (tenant_id, scheduled_at DESC);
CREATE UNIQUE INDEX supplier_catalog_products_slug_uidx ON public.supplier_catalog_products USING btree (slug);
CREATE INDEX supplier_import_items_import_idx ON public.supplier_import_items USING btree (import_id, external_id);
CREATE INDEX supplier_product_mappings_variant_idx ON public.supplier_product_mappings USING btree (supplier_catalog_variant_id);
CREATE INDEX trust_policies_tenant_idx ON public.trust_policies USING btree (tenant_id, status);

CREATE OR REPLACE FUNCTION public.current_tenant_id()
 RETURNS uuid
 LANGUAGE sql
 STABLE
AS $function$
  select active_tenant_id from public.profiles where id = auth.uid()
$function$
;
CREATE OR REPLACE FUNCTION public.taxonomy_link_count(p_path text)
 RETURNS bigint
 LANGUAGE sql
 STABLE
AS $function$
  select count(*)
  from public.product_taxonomy_links
  where path = p_path
$function$
;
CREATE OR REPLACE FUNCTION public.taxonomy_link_products(p_path text, p_limit integer, p_offset integer)
 RETURNS SETOF supplier_catalog_products
 LANGUAGE sql
 STABLE
AS $function$
  select p.*
  from public.product_taxonomy_links l
  join public.supplier_catalog_products p on p.id = l.product_id
  where l.path = p_path
    and p.is_hidden = false
  order by p.created_at desc
  limit p_limit
  offset p_offset
$function$
;

ALTER TABLE public."design_assets" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."user_tenants" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."profiles" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."tenants" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."suppliers" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."supplier_catalog_products" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."supplier_catalog_variants" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."supplier_import_items" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."design_files" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."product_collections" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."variant_fulfillment_routes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."fulfillment_items" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."fulfillment_orders" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."order_items" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."brands" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."products" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."product_variants" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."design_publications" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."collections" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."categories" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."contact_message" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."newsletter_subscribers" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."orders" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."social_posts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_ticket_events" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_ticket_participants" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_ticket_relations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_teams" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_team_members" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_queues" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_categories" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_contacts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_organizations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_tickets" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_macros" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_canned_replies" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_sla_policies" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_attachments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_actions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_channel_threads" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_channels" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_escalation_rules" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."support_side_conversations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_customers" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_leads" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_conversations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_messages" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_tasks" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_campaigns" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_campaign_members" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_tags" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_customer_tags" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_customer_tag_assignments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_segments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_segment_memberships" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_orders" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_order_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_order_addresses" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_order_notes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_order_status_history" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_fulfillment_orders" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_fulfillment_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_shipments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_shipment_packages" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_return_authorizations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_return_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_inventory_balances" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_inventory_movements" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_inventory_lots" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_inventory_transactions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_warehouses" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_warehouse_locations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_warehouse_zones" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_stock_levels" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_replenishment_rules" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."inventory_levels" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."inventory_transactions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."platform_admins" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."platform_module_permissions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."platform_permission_registry" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."platform_role_values" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."portal_users" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."portal_module_permissions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."portal_permission_audit_log" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."admin_impersonation_sessions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_chart_of_accounts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_journal_entries" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_journal_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_journal_batches" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_customers" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_vendors" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_bank_accounts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_bank_transactions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_ar_invoices" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_ar_invoice_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_ar_receipts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_ap_bills" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_ap_bill_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_ap_payments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_fiscal_years" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_periods" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_currencies" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."dmca_takedown_log" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."dmca_strikes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."dmca_counter_notices" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."dmca_details" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."seller_violations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."seller_investigations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."seller_appeals" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."quarantine" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."verification_tasks" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."inventory_items" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_documents" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_notes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."crm_customer_preferences" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."integration_secrets" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."customer_addresses" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."shipping_profiles" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."supplier_fulfillment_locations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."order_shipping_estimates" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."tenant_settings" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."cart_items" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."designs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."provider_jobs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."trust_policies" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_refunds" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_disputes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_refund_policies" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_gift_cards" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_gift_card_transactions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_estimates" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_recurring_invoices" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_tax_rates" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."acct_tax_filings" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_purchase_orders" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."erp_purchase_order_lines" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."user_session_tabs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."user_workspace_sessions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."partner_pushes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."product_reviews" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."product_canvas_templates" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."projects" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."product_questions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."carts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."integration_keys" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."order_fulfillment_logs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."partner_portals" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."social_accounts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."social_post_networks" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."supplier_imports" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."supplier_product_mappings" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."product_taxonomy_links" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "acct_ap_bill_lines_tenant_isolation" ON public."acct_ap_bill_lines" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_ap_bills_tenant_isolation" ON public."acct_ap_bills" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_ap_payments_tenant_isolation" ON public."acct_ap_payments" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_ar_invoice_lines_tenant_isolation" ON public."acct_ar_invoice_lines" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_ar_invoices_tenant_isolation" ON public."acct_ar_invoices" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_ar_receipts_tenant_isolation" ON public."acct_ar_receipts" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_bank_accounts_tenant_isolation" ON public."acct_bank_accounts" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_bank_transactions_tenant_isolation" ON public."acct_bank_transactions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_chart_of_accounts_tenant_isolation" ON public."acct_chart_of_accounts" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_currencies_tenant_isolation" ON public."acct_currencies" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_customers_tenant_isolation" ON public."acct_customers" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_service_all" ON public."acct_disputes" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_service_all" ON public."acct_estimates" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_fiscal_years_tenant_isolation" ON public."acct_fiscal_years" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_service_all" ON public."acct_gift_card_transactions" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_service_all" ON public."acct_gift_cards" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_journal_batches_tenant_isolation" ON public."acct_journal_batches" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_journal_entries_tenant_isolation" ON public."acct_journal_entries" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_journal_lines_tenant_isolation" ON public."acct_journal_lines" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_periods_tenant_isolation" ON public."acct_periods" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "acct_service_all" ON public."acct_recurring_invoices" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_service_all" ON public."acct_refund_policies" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_service_all" ON public."acct_refunds" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_service_all" ON public."acct_tax_filings" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_service_all" ON public."acct_tax_rates" AS PERMISSIVE FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "acct_vendors_tenant_isolation" ON public."acct_vendors" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "admin_impersonation_sessions_tenant_isolation" ON public."admin_impersonation_sessions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "Public can view brands" ON public."brands" AS PERMISSIVE FOR SELECT TO public USING (true);
CREATE POLICY "Public can view shared taxonomy" ON public."categories" AS PERMISSIVE FOR SELECT TO public USING (((tenant_id IS NULL) OR (tenant_id = current_tenant_id())));
CREATE POLICY "Public can view collections" ON public."collections" AS PERMISSIVE FOR SELECT TO public USING (true);
CREATE POLICY "crm_campaign_members_tenant_isolation" ON public."crm_campaign_members" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_campaigns_tenant_isolation" ON public."crm_campaigns" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_conversations_tenant_isolation" ON public."crm_conversations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_customer_preferences_tenant_isolation" ON public."crm_customer_preferences" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_customer_tag_assignments_tenant_isolation" ON public."crm_customer_tag_assignments" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_customer_tags_tenant_isolation" ON public."crm_customer_tags" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_customers_tenant_isolation" ON public."crm_customers" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_documents_tenant_isolation" ON public."crm_documents" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_leads_tenant_isolation" ON public."crm_leads" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_messages_tenant_isolation" ON public."crm_messages" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_notes_tenant_isolation" ON public."crm_notes" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_segment_memberships_tenant_isolation" ON public."crm_segment_memberships" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_segments_tenant_isolation" ON public."crm_segments" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_tags_tenant_isolation" ON public."crm_tags" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "crm_tasks_tenant_isolation" ON public."crm_tasks" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "Users manage own addresses" ON public."customer_addresses" AS PERMISSIVE FOR ALL TO public USING ((auth.uid() = user_id)) WITH CHECK ((auth.uid() = user_id));
CREATE POLICY "dmca_counter_notices_tenant_isolation" ON public."dmca_counter_notices" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "dmca_details_tenant_isolation" ON public."dmca_details" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "dmca_strikes_tenant_isolation" ON public."dmca_strikes" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "dmca_takedown_log_tenant_isolation" ON public."dmca_takedown_log" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_fulfillment_lines_tenant_isolation" ON public."erp_fulfillment_lines" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_fulfillment_orders_tenant_isolation" ON public."erp_fulfillment_orders" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_inventory_balances_tenant_isolation" ON public."erp_inventory_balances" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_inventory_lots_tenant_isolation" ON public."erp_inventory_lots" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_inventory_movements_tenant_isolation" ON public."erp_inventory_movements" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_inventory_transactions_tenant_isolation" ON public."erp_inventory_transactions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_order_addresses_tenant_isolation" ON public."erp_order_addresses" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_order_lines_tenant_isolation" ON public."erp_order_lines" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_order_notes_tenant_isolation" ON public."erp_order_notes" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_order_status_history_tenant_isolation" ON public."erp_order_status_history" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_orders_tenant_isolation" ON public."erp_orders" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_replenishment_rules_tenant_isolation" ON public."erp_replenishment_rules" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_return_authorizations_tenant_isolation" ON public."erp_return_authorizations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_return_lines_tenant_isolation" ON public."erp_return_lines" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_shipment_packages_tenant_isolation" ON public."erp_shipment_packages" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_shipments_tenant_isolation" ON public."erp_shipments" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_stock_levels_tenant_isolation" ON public."erp_stock_levels" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_warehouse_locations_tenant_isolation" ON public."erp_warehouse_locations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_warehouse_zones_tenant_isolation" ON public."erp_warehouse_zones" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "erp_warehouses_tenant_isolation" ON public."erp_warehouses" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "service_role_all" ON public."integration_secrets" AS PERMISSIVE FOR ALL TO public USING (true) WITH CHECK (true);
CREATE POLICY "inventory_items_tenant_isolation" ON public."inventory_items" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "inventory_levels_tenant_isolation" ON public."inventory_levels" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "inventory_transactions_tenant_isolation" ON public."inventory_transactions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "svc_ins" ON public."newsletter_subscribers" AS PERMISSIVE FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "order_shipping_estimates_tenant" ON public."order_shipping_estimates" AS PERMISSIVE FOR ALL TO public USING (((tenant_id IS NULL) OR (tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid)));
CREATE POLICY "platform_admins_tenant_isolation" ON public."platform_admins" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "platform_module_permissions_tenant_isolation" ON public."platform_module_permissions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "platform_permission_registry_tenant_isolation" ON public."platform_permission_registry" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "platform_role_values_tenant_isolation" ON public."platform_role_values" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "portal_module_permissions_tenant_isolation" ON public."portal_module_permissions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "portal_permission_audit_log_tenant_isolation" ON public."portal_permission_audit_log" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "portal_users_tenant_isolation" ON public."portal_users" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "Public can view variants of published products" ON public."product_variants" AS PERMISSIVE FOR SELECT TO public USING ((EXISTS ( SELECT 1
   FROM products p
  WHERE ((p.id = product_variants.product_id) AND (p.status = 'published'::text)))));
CREATE POLICY "Public can view published products" ON public."products" AS PERMISSIVE FOR SELECT TO public USING ((status = 'published'::text));
CREATE POLICY "Tenant members can manage their products" ON public."products" AS PERMISSIVE FOR ALL TO public USING ((tenant_id = current_tenant_id()));
CREATE POLICY "quarantine_tenant_isolation" ON public."quarantine" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "seller_appeals_tenant_isolation" ON public."seller_appeals" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "seller_investigations_tenant_isolation" ON public."seller_investigations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "seller_violations_tenant_isolation" ON public."seller_violations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "shipping_profiles_tenant" ON public."shipping_profiles" AS PERMISSIVE FOR ALL TO public USING (((tenant_id IS NULL) OR (tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid)));
CREATE POLICY "Tenant members can manage their social posts" ON public."social_posts" AS PERMISSIVE FOR ALL TO public USING ((tenant_id = current_tenant_id()));
CREATE POLICY "supplier_fulfillment_locations_tenant" ON public."supplier_fulfillment_locations" AS PERMISSIVE FOR ALL TO public USING (true);
CREATE POLICY "support_actions_tenant_isolation" ON public."support_actions" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_attachments_tenant_isolation" ON public."support_attachments" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_canned_replies_tenant_isolation" ON public."support_canned_replies" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_categories_tenant_isolation" ON public."support_categories" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_channel_threads_tenant_isolation" ON public."support_channel_threads" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_channels_tenant_isolation" ON public."support_channels" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_contacts_tenant_isolation" ON public."support_contacts" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_escalation_rules_tenant_isolation" ON public."support_escalation_rules" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_macros_tenant_isolation" ON public."support_macros" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_organizations_tenant_isolation" ON public."support_organizations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_queues_tenant_isolation" ON public."support_queues" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_side_conversations_tenant_isolation" ON public."support_side_conversations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_sla_policies_tenant_isolation" ON public."support_sla_policies" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_team_members_tenant_isolation" ON public."support_team_members" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_teams_tenant_isolation" ON public."support_teams" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_ticket_events_tenant_isolation" ON public."support_ticket_events" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_ticket_participants_tenant_isolation" ON public."support_ticket_participants" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_ticket_relations_tenant_isolation" ON public."support_ticket_relations" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "support_tickets_tenant_isolation" ON public."support_tickets" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));
CREATE POLICY "verification_tasks_tenant_isolation" ON public."verification_tasks" AS PERMISSIVE FOR ALL TO public USING (((tenant_id = (current_setting('app.current_tenant_id'::text, true))::uuid) OR (current_setting('app.current_tenant_id'::text, true) IS NULL)));

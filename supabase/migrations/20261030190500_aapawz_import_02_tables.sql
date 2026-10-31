-- CREATE TABLE for missing in-scope tables (topo-ordered by FK)
-- Lane 3 schema import (owner order 2026-10-30 18:48 CDT): additive only.
-- Source of record: AAPawZ supabase/schema.sql + supabase/migrations.

CREATE TABLE IF NOT EXISTS "public"."acct_ap_payment_applications" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "payment_id" "uuid" NOT NULL,
    "bill_id" "uuid" NOT NULL,
    "applied_amount" numeric(24,6) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_ap_payment_applications_applied_amount_check" CHECK (("applied_amount" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."acct_ar_collections_cases" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "invoice_id" "uuid",
    "priority" "text" DEFAULT 'normal'::"text" NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "assigned_to" "uuid",
    "next_action_at" timestamp with time zone,
    "dispute_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "reason" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_ar_collections_cases_status_allowed" CHECK (("status" = ANY (ARRAY['open'::"text", 'in_progress'::"text", 'promised'::"text", 'escalated'::"text", 'written_off'::"text", 'settled'::"text", 'closed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_ar_credit_memos" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "memo_number" "text" NOT NULL,
    "memo_date" "date" NOT NULL,
    "currency" character(3) NOT NULL,
    "subtotal" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "total" numeric(24,6) DEFAULT 0 NOT NULL,
    "status" "public"."acct_document_status" DEFAULT 'draft'::"public"."acct_document_status" NOT NULL,
    "applied_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "reason" "text",
    "posted_journal_id" "uuid"
);

CREATE TABLE IF NOT EXISTS "public"."acct_ar_receipt_applications" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "receipt_id" "uuid" NOT NULL,
    "invoice_id" "uuid" NOT NULL,
    "applied_amount" numeric(24,6) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_ar_receipt_applications_applied_amount_check" CHECK (("applied_amount" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."acct_asset_classes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "asset_account_id" "uuid" NOT NULL,
    "accumulated_depreciation_account_id" "uuid" NOT NULL,
    "depreciation_expense_account_id" "uuid" NOT NULL,
    "default_useful_life_months" integer DEFAULT 60 NOT NULL,
    "default_method" "text" DEFAULT 'straight_line'::"text" NOT NULL,
    "residual_percent" numeric(9,6) DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_attachments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "text" NOT NULL,
    "file_name" "text" NOT NULL,
    "storage_path" "text" NOT NULL,
    "mime_type" "text",
    "size_bytes" bigint,
    "sha256" "text",
    "uploaded_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_audit_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "actor_user_id" "uuid",
    "event_time" timestamp with time zone DEFAULT "now"() NOT NULL,
    "action" "text" NOT NULL,
    "table_name" "text",
    "record_id" "text",
    "before_data" "jsonb",
    "after_data" "jsonb",
    "ip_address" "inet",
    "user_agent" "text",
    "request_id" "text",
    "correlation_id" "text"
);

CREATE TABLE IF NOT EXISTS "public"."acct_bank_statements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "bank_account_id" "uuid" NOT NULL,
    "statement_start" "date" NOT NULL,
    "statement_end" "date" NOT NULL,
    "opening_balance" numeric(24,6) NOT NULL,
    "closing_balance" numeric(24,6) NOT NULL,
    "imported_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "provider_statement_id" "text"
);

CREATE TABLE IF NOT EXISTS "public"."acct_close_checklists" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "period_id" "uuid" NOT NULL,
    "task_code" "text" NOT NULL,
    "task_name" "text" NOT NULL,
    "sequence_no" integer DEFAULT 0 NOT NULL,
    "required" boolean DEFAULT true NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "assigned_to" "uuid",
    "completed_by" "uuid",
    "completed_at" timestamp with time zone,
    "notes" "text",
    CONSTRAINT "acct_close_checklists_status_allowed" CHECK (("status" = ANY (ARRAY['open'::"text", 'in_progress'::"text", 'blocked'::"text", 'completed'::"text", 'skipped'::"text", 'reopened'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_consolidation_groups" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "reporting_currency" character(3) NOT NULL,
    "consolidation_method" "text" DEFAULT 'full'::"text" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_customer_statements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "statement_number" "text" NOT NULL,
    "period_start" "date" NOT NULL,
    "period_end" "date" NOT NULL,
    "opening_balance" numeric(14,2) DEFAULT 0 NOT NULL,
    "charges_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "payments_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "credits_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "closing_balance" numeric(14,2) DEFAULT 0 NOT NULL,
    "aging_current" numeric(14,2) DEFAULT 0 NOT NULL,
    "aging_1_30" numeric(14,2) DEFAULT 0 NOT NULL,
    "aging_31_60" numeric(14,2) DEFAULT 0 NOT NULL,
    "aging_61_90" numeric(14,2) DEFAULT 0 NOT NULL,
    "aging_over_90" numeric(14,2) DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "document_url" "text",
    "sent_at" timestamp with time zone,
    "generated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_customer_statements_check" CHECK (("period_end" >= "period_start")),
    CONSTRAINT "acct_customer_statements_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'generated'::"text", 'sent'::"text", 'viewed'::"text", 'void'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_dimensions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "data_type" "text" DEFAULT 'text'::"text" NOT NULL,
    "is_required" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_entities" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "parent_entity_id" "uuid",
    "code" "text" NOT NULL,
    "legal_name" "text" NOT NULL,
    "display_name" "text",
    "entity_type" "text" DEFAULT 'legal_entity'::"text" NOT NULL,
    "country_code" character(2),
    "tax_identifier" "text",
    "functional_currency" character(3) NOT NULL,
    "reporting_currency" character(3),
    "fiscal_year_start_month" smallint DEFAULT 1 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_entities_fiscal_year_start_month_check" CHECK ((("fiscal_year_start_month" >= 1) AND ("fiscal_year_start_month" <= 12)))
);

CREATE TABLE IF NOT EXISTS "public"."acct_exchange_rates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "rate_date" "date" NOT NULL,
    "from_currency" character(3) NOT NULL,
    "to_currency" character(3) NOT NULL,
    "rate" numeric(24,12) NOT NULL,
    "rate_type" "text" DEFAULT 'spot'::"text" NOT NULL,
    "source" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_exchange_rates_rate_check" CHECK (("rate" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."acct_import_jobs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "source_file_name" "text",
    "source_uri" "text",
    "status" "text" DEFAULT 'queued'::"text" NOT NULL,
    "total_rows" integer DEFAULT 0 NOT NULL,
    "processed_rows" integer DEFAULT 0 NOT NULL,
    "success_rows" integer DEFAULT 0 NOT NULL,
    "error_rows" integer DEFAULT 0 NOT NULL,
    "error_report_uri" "text",
    "started_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_import_jobs_status_allowed" CHECK (("status" = ANY (ARRAY['queued'::"text", 'validating'::"text", 'running'::"text", 'completed'::"text", 'completed_with_errors'::"text", 'failed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_integration_idempotency" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "provider" "text" NOT NULL,
    "idempotency_key" "text" NOT NULL,
    "request_hash" "text",
    "response_payload" "jsonb",
    "status_code" integer,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_pay_periods" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "period_start" "date" NOT NULL,
    "period_end" "date" NOT NULL,
    "pay_date" "date" NOT NULL,
    "frequency" "text" DEFAULT 'biweekly'::"text" NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "locked_at" timestamp with time zone,
    "locked_by" "uuid",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_pay_periods_check" CHECK (("period_end" >= "period_start")),
    CONSTRAINT "acct_pay_periods_check1" CHECK (("pay_date" >= "period_end")),
    CONSTRAINT "acct_pay_periods_frequency_check" CHECK (("frequency" = ANY (ARRAY['weekly'::"text", 'biweekly'::"text", 'semimonthly'::"text", 'monthly'::"text"]))),
    CONSTRAINT "acct_pay_periods_status_check" CHECK (("status" = ANY (ARRAY['open'::"text", 'locked'::"text", 'processing'::"text", 'paid'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_payment_terms" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "due_days" integer DEFAULT 0 NOT NULL,
    "discount_days" integer,
    "discount_percent" numeric(9,6)
);

CREATE TABLE IF NOT EXISTS "public"."acct_payouts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "payout_number" "text" NOT NULL,
    "provider" "text" DEFAULT 'stripe'::"text" NOT NULL,
    "provider_payout_id" "text",
    "destination_type" "text" DEFAULT 'bank_account'::"text" NOT NULL,
    "destination_last4" "text",
    "gross_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "fee_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "refund_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "chargeback_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "net_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "period_start" "date",
    "period_end" "date",
    "scheduled_for" "date",
    "status" "text" DEFAULT 'scheduled'::"text" NOT NULL,
    "arrived_at" timestamp with time zone,
    "failure_reason" "text",
    "gl_journal_entry_id" "uuid",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_payouts_destination_type_check" CHECK (("destination_type" = ANY (ARRAY['bank_account'::"text", 'debit_card'::"text", 'check'::"text", 'wallet'::"text"]))),
    CONSTRAINT "acct_payouts_provider_check" CHECK (("provider" = ANY (ARRAY['stripe'::"text", 'square'::"text", 'adyen'::"text", 'manual'::"text", 'ach'::"text", 'other'::"text"]))),
    CONSTRAINT "acct_payouts_status_check" CHECK (("status" = ANY (ARRAY['scheduled'::"text", 'in_transit'::"text", 'paid'::"text", 'failed'::"text", 'cancelled'::"text", 'reversed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_reconciliations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "bank_account_id" "uuid" NOT NULL,
    "period_id" "uuid",
    "as_of_date" "date" NOT NULL,
    "statement_balance" numeric(24,6) NOT NULL,
    "gl_balance" numeric(24,6) NOT NULL,
    "outstanding_deposits" numeric(24,6) DEFAULT 0 NOT NULL,
    "outstanding_payments" numeric(24,6) DEFAULT 0 NOT NULL,
    "adjustments" numeric(24,6) DEFAULT 0 NOT NULL,
    "difference" numeric(24,6) GENERATED ALWAYS AS ((((("statement_balance" - "gl_balance") + "outstanding_deposits") - "outstanding_payments") + "adjustments")) STORED,
    "status" "public"."acct_reconciliation_status" DEFAULT 'open'::"public"."acct_reconciliation_status" NOT NULL,
    "prepared_by" "uuid",
    "reviewed_by" "uuid",
    "completed_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."acct_tax_jurisdictions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "country_code" character(2),
    "state_code" "text",
    "locality" "text",
    "registration_number" "text"
);

CREATE TABLE IF NOT EXISTS "public"."acct_workflows" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "entity_type" "text" NOT NULL,
    "threshold_amount" numeric(24,6),
    "rules" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."activity_log" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "entity" "text",
    "entityId" "text",
    "action" "text",
    "summary" "text",
    "actor" "text" DEFAULT 'system'::"text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ad_account_tiers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text UNIQUE NOT NULL,
  spend_threshold double precision DEFAULT 0,
  benefits jsonb DEFAULT '{}'::jsonb,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid UNIQUE NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  tenant_id uuid,
  name text NOT NULL,
  status text DEFAULT 'active',
  verified boolean DEFAULT false,
  tier text DEFAULT 'standard',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE public.ad_advertisers (
    id            BIGSERIAL PRIMARY KEY,
    user_id       UUID UNIQUE,
    display_name  TEXT,
    is_system     BOOLEAN NOT NULL DEFAULT false,
    status        VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT ad_advertisers_status_chk
        CHECK (status IN ('active','suspended','closed')),
    CONSTRAINT ad_advertisers_identity_chk
        CHECK (is_system OR user_id IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS public.ad_audiences (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  name text NOT NULL,
  criteria jsonb NOT NULL DEFAULT '{}'::jsonb,
  size integer DEFAULT 0,
  reach integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_budget_tiers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  min_daily_budget double precision,
  max_daily_budget double precision,
  recommendation text,
  features jsonb DEFAULT '{}'::jsonb,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_campaign_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid REFERENCES public.organizations(id) ON DELETE CASCADE,
  name text NOT NULL,
  category text,
  objective public.ad_campaign_objective,
  template jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE public.ad_events (
    id            BIGSERIAL,
    event_time    TIMESTAMPTZ NOT NULL DEFAULT now(),
    event_type    VARCHAR(20) NOT NULL,
    request_id    UUID NOT NULL,
    tracking_id   UUID,
    campaign_id   BIGINT,
    creative_id   BIGINT,
    placement_id  SMALLINT,
    page_id       BIGINT,
    category_id   UUID,
    ad_uid        UUID,
    device_type   VARCHAR(20),
    language_code VARCHAR(20),
    state_code    CHAR(2),
    cpm_cents     INTEGER,
    PRIMARY KEY (id, event_time),
    CONSTRAINT ad_events_type_chk
        CHECK (event_type IN ('request','eligible','served','impression','click'))
) PARTITION BY RANGE (event_time);

CREATE TABLE IF NOT EXISTS public.ad_exchange_partners (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  protocol text NOT NULL DEFAULT 'openrtb',
  endpoint text,
  status text DEFAULT 'active',
  revenue_share double precision,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_markers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_ref uuid,
  position double precision NOT NULL DEFAULT 0,
  type text NOT NULL DEFAULT 'ad',
  duration integer NOT NULL DEFAULT 0,
  enabled boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE public.ad_placements (
    id            SMALLSERIAL PRIMARY KEY,
    code          VARCHAR(50) NOT NULL UNIQUE,
    name          VARCHAR(100) NOT NULL,
    max_per_page  SMALLINT NOT NULL,
    active        BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.ad_rate_card (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  placement_key text NOT NULL UNIQUE,
  model text NOT NULL DEFAULT 'cpm',
  cpm_cents integer NOT NULL DEFAULT 1000,
  currency text NOT NULL DEFAULT 'USD',
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.ad_rate_cards (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    active      BOOLEAN NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.ad_tiers (
    id                    SMALLSERIAL PRIMARY KEY,
    code                  VARCHAR(20) NOT NULL UNIQUE,
    name                  VARCHAR(50) NOT NULL,
    priority              SMALLINT NOT NULL,
    max_ads_per_page      SMALLINT NOT NULL,
    frequency_cap_daily   SMALLINT NOT NULL,
    active                BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS "public"."add_ons" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "title" "text" NOT NULL,
    "price" "text",
    "icon" "text" DEFAULT 'Sparkles'::"text",
    "order" integer DEFAULT 0,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE public.admin_manual_overrides (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  override_type text NOT NULL CHECK (override_type IN ('price', 'commission', 'kpi', 'status', 'hold')),
  target_type text NOT NULL,
  target_id text NOT NULL,
  target_label text,
  field text NOT NULL,
  before_value jsonb,
  after_value jsonb,
  reason text NOT NULL CHECK (btrim(reason) <> ''),
  actor_id uuid,
  actor_email text,
  reverts_override_id uuid REFERENCES public.admin_manual_overrides(id),
  ip_address text,
  applied_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_ab_tests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  name text NOT NULL,
  prompt_id uuid,
  control_prompt text NOT NULL DEFAULT '',
  variant_prompt text NOT NULL DEFAULT '',
  traffic_split int NOT NULL DEFAULT 50 CHECK (traffic_split BETWEEN 0 AND 100),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','running','paused','completed')),
  starts_at timestamptz,
  ends_at timestamptz,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_agents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid REFERENCES public.tenants(id),
  key text NOT NULL,
  name text NOT NULL,
  description text,
  capabilities jsonb NOT NULL DEFAULT '[]'::jsonb,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','disabled')),
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_budget_alerts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  period text NOT NULL,
  limit_usd numeric(14,2) NOT NULL,
  observed_spend numeric(14,2) NOT NULL,
  notified_count int NOT NULL DEFAULT 0,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_disclosures (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid,
  tag text NOT NULL,
  audience text NOT NULL,
  title text,
  body text,
  version integer NOT NULL DEFAULT 1,
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_intent_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid,
  actor_auth_user_id uuid,
  actor_lens text NOT NULL,
  grant_id uuid,
  agent_id text NOT NULL DEFAULT 'pawzsly',
  agent_version text,
  capability_code text NOT NULL,
  object_type text NOT NULL,
  object_id text,
  from_state text,
  to_state text,
  purpose_code text NOT NULL,
  tool_name text,
  result text NOT NULL CHECK (result IN
    ('allowed', 'denied', 'executed', 'failed', 'guest_deferred')),
  denial_code text,
  denial_reason text,
  token_id text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_mcp_connections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid REFERENCES public.tenants(id),
  name text NOT NULL,
  endpoint_url text NOT NULL,
  transport text NOT NULL DEFAULT 'http' CHECK (transport IN ('http','sse','stdio')),
  status text NOT NULL DEFAULT 'registered' CHECK (status IN ('registered','connected','unreachable','disabled')),
  last_checked_at timestamptz,
  last_check_ok boolean,
  last_latency_ms int,
  last_error text,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_purposes (
  tenant_id uuid,
  purpose_code text PRIMARY KEY,
  display_name text NOT NULL,
  allowed_capabilities text[] NOT NULL DEFAULT '{}',
  allowed_objects text[] NOT NULL DEFAULT '{}',
  audit_posture text NOT NULL DEFAULT 'always'
    CHECK (audit_posture IN ('always', 'sampled')),
  description text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid,
  function text NOT NULL,
  subject_type text,
  subject_id uuid,
  model_id uuid,
  prompt_id uuid,
  input jsonb NOT NULL DEFAULT '{}'::jsonb,
  output jsonb NOT NULL DEFAULT '{}'::jsonb,
  output_text text,
  state text NOT NULL DEFAULT 'proposed',
  decided_by uuid,
  decided_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."analytics_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "event_name" "text" NOT NULL,
    "event_data" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "page_path" "text" DEFAULT ''::"text" NOT NULL,
    "session_id" "text" DEFAULT ''::"text" NOT NULL,
    "value" numeric(12,2),
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.analytics_export_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  definition_id uuid,
  definition_name text NOT NULL,
  schedule text,
  status text NOT NULL CHECK (status IN ('succeeded','failed')),
  row_count int,
  truncated boolean NOT NULL DEFAULT false,
  csv_text text,
  error text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.api_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid,
  label text NOT NULL DEFAULT '',
  key_prefix text NOT NULL,
  key_hash text NOT NULL UNIQUE,
  tier text NOT NULL DEFAULT 'partner',
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now(),
  last_used_at timestamptz,
  revoked_at timestamptz
);

CREATE TABLE IF NOT EXISTS "public"."app_password_credentials" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "email" "text" NOT NULL,
    "password_hash" "text" NOT NULL,
    "display_name" "text",
    "active" boolean DEFAULT true NOT NULL,
    "last_login_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."attributes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "data_type" "text" DEFAULT 'enum'::"text" NOT NULL,
    "unit" "text",
    "is_variant_axis" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "attributes_data_type_check" CHECK (("data_type" = ANY (ARRAY['enum'::"text", 'text'::"text", 'number'::"text", 'boolean'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."availability" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "staffId" "text",
    "date" "text",
    "startTime" "text",
    "endTime" "text",
    "status" "text" DEFAULT 'open'::"text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."blocked_times" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "date" "text",
    "startTime" "text",
    "endTime" "text",
    "reason" "text",
    "staffId" "text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."bookings" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "ownerName" "text" NOT NULL,
    "dogName" "text",
    "breed" "text",
    "service" "text",
    "size" "text" DEFAULT 'SMALL'::"text",
    "date" "text",
    "time" "text",
    "notes" "text",
    "phone" "text",
    "email" "text",
    "status" "text" DEFAULT 'PENDING'::"text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "servicePrice" "text",
    "depositAmount" "text",
    "balanceDue" "text",
    "stripeCheckoutSessionId" "text",
    "stripePaymentIntentId" "text",
    "paymentStatus" "text" DEFAULT 'UNPAID'::"text",
    "address" "text",
    "groomerId" "text",
    "bookingType" "text" DEFAULT 'BOOKING'::"text",
    "consultationReason" "text",
    "customerId" "text",
    "dogId" "text",
    "groomingRequestId" "text",
    "tenant_id" "uuid",
    "search_vector" "tsvector" GENERATED ALWAYS AS ("setweight"("to_tsvector"('"english"'::"regconfig", "public"."search_text"(VARIADIC ARRAY["ownerName", "dogName", "breed", "service", "size", "date", "time", "notes", "phone", "email", "status", "address", "bookingType", "consultationReason", "paymentStatus"])), 'A'::"char")) STORED,
    "itemsJson" "text",
    "subtotalCents" integer,
    "taxCents" integer,
    "totalCents" integer,
    "paidCents" integer DEFAULT 0,
    "payMode" "text",
    "weightLbs" "text",
    "breedId" "text",
    "birthDate" "text",
    "questionnaireJson" "text",
    "abandonedAt" timestamp with time zone,
    "promoCode" "text",
    "promoDiscountCents" integer DEFAULT 0 NOT NULL,
    "pointsRedeemed" integer DEFAULT 0 NOT NULL,
    "pointsDiscountCents" integer DEFAULT 0 NOT NULL
);

create table public.brand_opt_outs (
  id uuid not null default gen_random_uuid(),
  tenant_id uuid not null,
  brand_id uuid not null,
  strength text not null,
  status text not null default 'filed',
  claimant_name text not null,
  claimant_email text not null,
  claimant_phone text null,
  claimant_company text null,
  is_agent boolean not null default false,
  represented_owner text null,
  trademark_registration text null,
  attestation_authority boolean not null default false,
  attestation_accuracy boolean not null default false,
  signature_text text null,
  signed_at timestamp with time zone null,
  claim_ticket_ref text null,
  details text null,
  verified_by text null,
  verified_at timestamp with time zone null,
  applied_at timestamp with time zone null,
  decision_reason text null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  constraint brand_opt_outs_pkey primary key (id),
  constraint brand_opt_outs_tenant_id_fkey
    foreign key (tenant_id) references public.tenants (id),
  constraint brand_opt_outs_brand_id_fkey
    foreign key (brand_id) references public.brands (id),
  constraint brand_opt_outs_strength_check
    check (strength in ('by_approval', 'ever')),
  constraint brand_opt_outs_status_check
    check (status in ('filed', 'verified', 'applied', 'rejected', 'withdrawn'))
);

CREATE TABLE IF NOT EXISTS public.breed_enrichment_cache (
  species text NOT NULL,
  breed_key text NOT NULL,
  payload jsonb NOT NULL,
  source text NOT NULL,
  fetched_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (species, breed_key)
);

CREATE TABLE IF NOT EXISTS public.catalog_bundles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  name text NOT NULL,
  slug text NOT NULL,
  description text,
  status text NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'active', 'archived')),
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.chargeback_details (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  ticket_id uuid NOT NULL,
  dispute_id text,
  processor text,
  amount numeric(12,2),
  processor_deadline_at timestamptz,
  evidence_package_ref text,
  outcome text,
  outcome_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chargeback_details_ticket_key UNIQUE (ticket_id),
  CONSTRAINT chargeback_details_ticket_fkey
    FOREIGN KEY (tenant_id, ticket_id)
    REFERENCES public.support_tickets(tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "public"."cms_global_content" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "content_key" "text" NOT NULL,
    "label" "text" NOT NULL,
    "value_text" "text",
    "value_json" "jsonb",
    "content_group" "text" DEFAULT 'general'::"text" NOT NULL,
    "locale" "text" DEFAULT 'en-US'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_global_content_content_group_check" CHECK (("content_group" = ANY (ARRAY['general'::"text", 'contact'::"text", 'social'::"text", 'hours'::"text", 'footer'::"text", 'email_template'::"text", 'sms_template'::"text", 'legal'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."cms_pages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "slug" "text" NOT NULL,
    "title" "text" NOT NULL,
    "page_type" "text" DEFAULT 'standard'::"text" NOT NULL,
    "body" "text",
    "body_format" "text" DEFAULT 'richtext'::"text" NOT NULL,
    "blocks" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "excerpt" "text",
    "featured_image_url" "text",
    "parent_page_id" "uuid",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "published_at" timestamp with time zone,
    "scheduled_for" timestamp with time zone,
    "version" integer DEFAULT 1 NOT NULL,
    "requires_acceptance" boolean DEFAULT false NOT NULL,
    "policy_effective_date" "date",
    "locale" "text" DEFAULT 'en-US'::"text" NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "updated_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_pages_body_format_check" CHECK (("body_format" = ANY (ARRAY['richtext'::"text", 'markdown'::"text", 'html'::"text", 'blocks'::"text"]))),
    CONSTRAINT "cms_pages_page_type_check" CHECK (("page_type" = ANY (ARRAY['standard'::"text", 'home'::"text", 'services'::"text", 'about'::"text", 'contact'::"text", 'policy'::"text", 'landing'::"text", 'blog_post'::"text", 'faq'::"text", 'gallery'::"text", 'custom'::"text"]))),
    CONSTRAINT "cms_pages_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'in_review'::"text", 'scheduled'::"text", 'published'::"text", 'archived'::"text"]))),
    CONSTRAINT "cms_pages_version_check" CHECK (("version" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_audit_log" (
    "id" bigint NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "actor_user_id" "uuid",
    "action" "text" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid",
    "before_data" "jsonb",
    "after_data" "jsonb",
    "request_id" "text",
    "correlation_id" "text",
    "ip_address" "inet",
    "user_agent" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_batch_slips" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "warehouse_id" "uuid",
    "batch_number" "text" NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "document_uri" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "printed_at" timestamp with time zone,
    CONSTRAINT "commerce_batch_slips_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'open'::"text", 'submitted'::"text", 'settled'::"text", 'reconciled'::"text", 'void'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_brands" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" DEFAULT '00000000-0000-0000-0000-000000000001'::"uuid",
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "logo_url" "text",
    "description" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.commerce_catalog_item_taxonomy (
  tenant_id uuid NOT NULL,
  item_id uuid NOT NULL,
  node_id text NOT NULL,
  PRIMARY KEY (item_id, node_id)
);

CREATE TABLE IF NOT EXISTS "public"."commerce_categories" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "parent_id" "uuid",
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "image_url" "text",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "ecommerce_published" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_customer_addresses" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "address_type" "text" DEFAULT 'shipping'::"text" NOT NULL,
    "first_name" "text",
    "last_name" "text",
    "company" "text",
    "line1" "text" NOT NULL,
    "line2" "text",
    "city" "text" NOT NULL,
    "state" "text",
    "postal_code" "text",
    "country_code" "text" DEFAULT 'US'::"text" NOT NULL,
    "phone" "text",
    "is_default" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_customer_payment_methods" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "provider" "text" DEFAULT 'stripe'::"text" NOT NULL,
    "provider_customer_id" "text",
    "provider_token" "text" NOT NULL,
    "method_type" "text" DEFAULT 'card'::"text" NOT NULL,
    "brand" "text",
    "last4" "text",
    "exp_month" smallint,
    "exp_year" smallint,
    "billing_zip" "text",
    "is_default" boolean DEFAULT false NOT NULL,
    "is_verified" boolean DEFAULT false NOT NULL,
    "verified_at" timestamp with time zone,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "last_used_at" timestamp with time zone,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_customer_payment_methods_exp_month_check" CHECK ((("exp_month" IS NULL) OR (("exp_month" >= 1) AND ("exp_month" <= 12)))),
    CONSTRAINT "commerce_customer_payment_methods_exp_year_check" CHECK ((("exp_year" IS NULL) OR (("exp_year" >= 2000) AND ("exp_year" <= 2200)))),
    CONSTRAINT "commerce_customer_payment_methods_last4_check" CHECK ((("last4" IS NULL) OR ("last4" ~ '^[0-9]{4}$'::"text"))),
    CONSTRAINT "commerce_customer_payment_methods_method_type_check" CHECK (("method_type" = ANY (ARRAY['card'::"text", 'bank_account'::"text", 'wallet'::"text", 'link'::"text"]))),
    CONSTRAINT "commerce_customer_payment_methods_provider_check" CHECK (("provider" = ANY (ARRAY['stripe'::"text", 'square'::"text", 'adyen'::"text", 'authorize_net'::"text", 'other'::"text"]))),
    CONSTRAINT "commerce_customer_payment_methods_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'expired'::"text", 'removed'::"text", 'failed'::"text", 'requires_action'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_export_jobs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "export_type" "text" NOT NULL,
    "period_start" "date",
    "period_end" "date",
    "status" "text" DEFAULT 'queued'::"text" NOT NULL,
    "file_uri" "text",
    "row_count" integer DEFAULT 0 NOT NULL,
    "error_message" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone,
    CONSTRAINT "commerce_export_jobs_status_allowed" CHECK (("status" = ANY (ARRAY['queued'::"text", 'running'::"text", 'completed'::"text", 'failed'::"text", 'cancelled'::"text", 'expired'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_fulfillment_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "fulfillment_id" "uuid",
    "order_id" "uuid",
    "event_type" "text" NOT NULL,
    "old_status" "text",
    "new_status" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.commerce_gift_card_designs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  name text NOT NULL,
  image_url text NOT NULL,
  published boolean NOT NULL DEFAULT false,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."commerce_idempotency" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "idempotency_key" "text" NOT NULL,
    "operation" "text" NOT NULL,
    "request_hash" "text",
    "response_status" integer,
    "response_body" "jsonb",
    "resource_type" "text",
    "resource_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."commerce_loyalty_accounts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "program_code" "text" DEFAULT 'default'::"text" NOT NULL,
    "points_balance" bigint DEFAULT 0 NOT NULL,
    "lifetime_points" bigint DEFAULT 0 NOT NULL,
    "tier" "text" DEFAULT 'standard'::"text" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_loyalty_accounts_status_allowed" CHECK (("status" = ANY (ARRAY['active'::"text", 'suspended'::"text", 'closed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_modules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" DEFAULT 'commerce'::"text" NOT NULL,
    "name" "text" DEFAULT 'Commerce / POS'::"text" NOT NULL,
    "version" "text" DEFAULT '1.0.0'::"text" NOT NULL,
    "enabled" boolean DEFAULT true NOT NULL,
    "configuration" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_order_channels" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "channel_type" "text" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "configuration" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_order_items" (
    "id" "text" NOT NULL,
    "tenant_id" "uuid",
    "order_id" "text" NOT NULL,
    "product_id" "text",
    "name" "text",
    "quantity" integer,
    "unit_price" "text",
    "created_at" timestamp with time zone DEFAULT "now"()
);

CREATE TABLE IF NOT EXISTS "public"."commerce_outbox_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "aggregate_type" "text" NOT NULL,
    "aggregate_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "attempts" integer DEFAULT 0 NOT NULL,
    "available_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "processed_at" timestamp with time zone,
    "last_error" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_outbox_events_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'publishing'::"text", 'published'::"text", 'failed'::"text", 'dead_letter'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_payment_methods" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "method_type" "text" NOT NULL,
    "processor" "text",
    "gl_account_id" "uuid",
    "active" boolean DEFAULT true NOT NULL,
    "configuration" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_posting_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "source_type" "text" NOT NULL,
    "source_id" "uuid" NOT NULL,
    "journal_batch_id" "uuid",
    "journal_entry_id" "uuid",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "idempotency_key" "text" NOT NULL,
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "posted_at" timestamp with time zone,
    CONSTRAINT "commerce_posting_events_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'posted'::"text", 'failed'::"text", 'reversed'::"text", 'skipped'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_price_lists" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "list_type" "text" DEFAULT 'retail'::"text" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "valid_from" timestamp with time zone,
    "valid_to" timestamp with time zone,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_procurement_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "purchase_order_id" "uuid",
    "event_type" "text" NOT NULL,
    "old_status" "text",
    "new_status" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_products" (
    "id" "text" NOT NULL,
    "tenant_id" "uuid" DEFAULT '00000000-0000-0000-0000-000000000001'::"uuid",
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "description" "text",
    "short_description" "text",
    "base_price" "text" NOT NULL,
    "sale_price" "text",
    "compare_at_price" "text",
    "image" "text",
    "alt" "text",
    "badge" "text",
    "category" "text",
    "category_id" bigint,
    "featured" boolean DEFAULT false,
    "is_hidden" boolean DEFAULT false,
    "inventory_count" integer DEFAULT 0,
    "specs" "text",
    "materials" "text",
    "ingredients" "text",
    "directions" "text",
    "warranty" "text",
    "stripe_price_id" "text",
    "stripe_product_id" "text",
    "sort_order" integer DEFAULT 0,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "brand_id" "uuid",
    "visible" boolean DEFAULT true NOT NULL,
    "stock" integer
);

CREATE TABLE IF NOT EXISTS "public"."commerce_return_actions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "rma_id" "uuid" NOT NULL,
    "action_type" "text" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "assigned_to" "uuid",
    "notes" "text",
    "completed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_return_actions_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'rejected'::"text", 'completed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_return_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "rma_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "old_status" "text",
    "new_status" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_shipping_labels" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "shipment_id" "uuid",
    "label_type" "text" DEFAULT 'shipping'::"text" NOT NULL,
    "label_uri" "text",
    "carrier" "text",
    "tracking_number" "text",
    "postage_amount" numeric(24,6),
    "printed_by" "uuid",
    "printed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_store_credits" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "credit_number" "text" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "original_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "balance" numeric(24,6) DEFAULT 0 NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "issued_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone,
    CONSTRAINT "commerce_store_credits_status_allowed" CHECK (("status" = ANY (ARRAY['active'::"text", 'partially_used'::"text", 'used'::"text", 'expired'::"text", 'revoked'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_plans" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "billing_interval" "text" NOT NULL,
    "interval_count" integer DEFAULT 1 NOT NULL,
    "price" numeric(24,6) DEFAULT 0 NOT NULL,
    "setup_fee" numeric(24,6) DEFAULT 0 NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "trial_days" integer DEFAULT 0 NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    CONSTRAINT "commerce_subscription_plans_interval_count_check" CHECK (("interval_count" > 0))
);

CREATE TABLE IF NOT EXISTS public.commerce_supplier_orders (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id          uuid NOT NULL,
  order_id           text NOT NULL,
  supplier_id        text NOT NULL,
  status             text NOT NULL DEFAULT 'to_order'
                     CHECK (status IN ('to_order','ordered','shipped','cancelled')),
  items              jsonb NOT NULL DEFAULT '[]'::jsonb,
  ship_to            text,
  customer_email     text,
  supplier_order_ref text,
  carrier            text,
  tracking_number    text,
  placed_by          text,
  placed_at          timestamptz,
  shipped_at         timestamptz,
  notes              text,
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now(),
  UNIQUE (order_id, supplier_id)
);

CREATE TABLE IF NOT EXISTS public.commerce_suppliers (
  id          text PRIMARY KEY,
  name        text NOT NULL,
  site_url    text,
  order_url   text,
  method      text NOT NULL DEFAULT 'manual' CHECK (method IN ('manual','csv','api')),
  active      boolean NOT NULL DEFAULT true,
  notes       text,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."commerce_webhook_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "provider" "text" NOT NULL,
    "external_event_id" "text" NOT NULL,
    "event_type" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "signature_valid" boolean,
    "status" "text" DEFAULT 'received'::"text" NOT NULL,
    "processed_at" timestamp with time zone,
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_webhook_events_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'delivering'::"text", 'delivered'::"text", 'failed'::"text", 'dead_letter'::"text", 'ignored'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.commitment_booking_fields (
  commitment_id uuid NOT NULL,
  tenant_id uuid NOT NULL REFERENCES public.tenants (id) ON DELETE CASCADE,
  legacy_id text NOT NULL UNIQUE,
  owner_name text,
  dog_name text,
  breed text,
  service text,
  size text,
  date_text text,
  time_text text,
  notes text,
  phone text,
  email text,
  service_price text,
  deposit_amount text,
  balance_due text,
  stripe_checkout_session_id text,
  stripe_payment_intent_id text,
  payment_status text,
  address text,
  groomer_id text,
  booking_type text,
  consultation_reason text,
  customer_id text,
  dog_id text,
  grooming_request_id text,
  items_json text,
  subtotal_cents integer,
  tax_cents integer,
  total_cents integer,
  paid_cents integer,
  pay_mode text,
  weight_lbs text,
  breed_id text,
  birth_date text,
  questionnaire_json text,
  abandoned_at timestamptz,
  promo_code text,
  promo_discount_cents integer,
  points_redeemed integer,
  points_discount_cents integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT commitment_booking_fields_tenant_commitment_fk
    FOREIGN KEY (tenant_id, commitment_id) REFERENCES public.crm_appointments (tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "public"."communications" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "customerId" "text" NOT NULL,
    "channel" "text" DEFAULT 'EMAIL'::"text",
    "direction" "text" DEFAULT 'OUTBOUND'::"text",
    "subject" "text",
    "body" "text",
    "status" "text" DEFAULT 'SENT'::"text",
    "relatedBookingId" "text",
    "sentAt" timestamp with time zone DEFAULT "now"(),
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."contact_messages" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "name" "text" NOT NULL,
    "email" "text",
    "subject" "text",
    "message" "text",
    "status" "text" DEFAULT 'UNREAD'::"text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_commission_plans" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "calc_basis" "text" DEFAULT 'service_revenue'::"text" NOT NULL,
    "default_rate_percent" numeric(6,3) DEFAULT 0 NOT NULL,
    "flat_amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "includes_tips" boolean DEFAULT false NOT NULL,
    "includes_addons" boolean DEFAULT true NOT NULL,
    "includes_retail" boolean DEFAULT false NOT NULL,
    "retail_rate_percent" numeric(6,3) DEFAULT 0 NOT NULL,
    "deduct_refunds" boolean DEFAULT true NOT NULL,
    "deduct_product_cost" boolean DEFAULT false NOT NULL,
    "minimum_guarantee" numeric(12,2),
    "payout_frequency" "text" DEFAULT 'biweekly'::"text" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "effective_from" "date" DEFAULT CURRENT_DATE NOT NULL,
    "effective_to" "date",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_commission_plans_calc_basis_check" CHECK (("calc_basis" = ANY (ARRAY['service_revenue'::"text", 'gross_sale'::"text", 'net_after_products'::"text", 'net_after_discounts'::"text", 'flat_per_appointment'::"text", 'tiered_revenue'::"text"]))),
    CONSTRAINT "crm_commission_plans_check" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "crm_commission_plans_default_rate_percent_check" CHECK ((("default_rate_percent" >= (0)::numeric) AND ("default_rate_percent" <= (100)::numeric))),
    CONSTRAINT "crm_commission_plans_flat_amount_check" CHECK (("flat_amount" >= (0)::numeric)),
    CONSTRAINT "crm_commission_plans_minimum_guarantee_check" CHECK ((("minimum_guarantee" IS NULL) OR ("minimum_guarantee" >= (0)::numeric))),
    CONSTRAINT "crm_commission_plans_payout_frequency_check" CHECK (("payout_frequency" = ANY (ARRAY['weekly'::"text", 'biweekly'::"text", 'semimonthly'::"text", 'monthly'::"text"]))),
    CONSTRAINT "crm_commission_plans_retail_rate_percent_check" CHECK ((("retail_rate_percent" >= (0)::numeric) AND ("retail_rate_percent" <= (100)::numeric)))
);

CREATE TABLE IF NOT EXISTS "public"."crm_communication_preferences" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "channel" "text" NOT NULL,
    "opted_in" boolean DEFAULT false NOT NULL,
    "source" "text",
    "consented_at" timestamp with time zone,
    "revoked_at" timestamp with time zone,
    CONSTRAINT "crm_communication_preferences_channel_check" CHECK (("channel" = ANY (ARRAY['email'::"text", 'sms'::"text", 'phone'::"text", 'push'::"text", 'marketing'::"text", 'transactional'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_customer_behavior" (
    "customer_id" "uuid" NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "frequent_visitor" boolean DEFAULT false NOT NULL,
    "high_lifetime_value" boolean DEFAULT false NOT NULL,
    "frequent_no_show" boolean DEFAULT false NOT NULL,
    "cancellation_risk" boolean DEFAULT false NOT NULL,
    "price_sensitive" boolean DEFAULT false NOT NULL,
    "online_booking_only" boolean DEFAULT false NOT NULL,
    "due_for_rebooking" boolean DEFAULT false NOT NULL,
    "frequency_declining" boolean DEFAULT false NOT NULL,
    "missing_documents" boolean DEFAULT false NOT NULL,
    "vaccine_expiring" boolean DEFAULT false NOT NULL,
    "outstanding_balance_flag" boolean DEFAULT false NOT NULL,
    "no_upcoming_appointment" boolean DEFAULT false NOT NULL,
    "intake_incomplete" boolean DEFAULT false NOT NULL,
    "birthday_this_month" boolean DEFAULT false NOT NULL,
    "rebooking_campaign_eligible" boolean DEFAULT false NOT NULL,
    "win_back_candidate" boolean DEFAULT false NOT NULL,
    "new_customer_nurture_eligible" boolean DEFAULT false NOT NULL,
    "inactive_90_plus" boolean DEFAULT false NOT NULL,
    "last_calculated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_customer_contact_methods" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "type" "text" NOT NULL,
    "value" "text" NOT NULL,
    "normalized_value" "text" NOT NULL,
    "label" "text",
    "is_primary" boolean DEFAULT false NOT NULL,
    "is_verified" boolean DEFAULT false NOT NULL,
    "verified_at" timestamp with time zone,
    "opt_in" boolean,
    "opted_in_at" timestamp with time zone,
    "opted_out_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_customer_contact_methods_type_check" CHECK (("type" = ANY (ARRAY['email'::"text", 'phone'::"text", 'mobile'::"text", 'other'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_external_identities" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "provider" "text" NOT NULL,
    "external_id" "text" NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_funnel_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "anonymous_session_id" "text",
    "customer_id" "uuid",
    "lead_id" "uuid",
    "event_type" "text" NOT NULL,
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "source" "text",
    "landing_page" "text",
    "campaign" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    CONSTRAINT "crm_funnel_events_event_type_check" CHECK (("event_type" = ANY (ARRAY['website_visit'::"text", 'account_created'::"text", 'intake_started'::"text", 'intake_completed'::"text", 'booking_started'::"text", 'booking_completed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_households" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "primary_customer_id" "uuid",
    "source_household_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_households_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'inactive'::"text", 'merged'::"text", 'archived'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_idempotency_keys" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "idempotency_key" "text" NOT NULL,
    "operation" "text" NOT NULL,
    "request_hash" "text",
    "response_status" integer,
    "response_body" "jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."crm_lead_sources" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "category" "text" DEFAULT 'other'::"text" NOT NULL,
    "utm_source" "text",
    "utm_medium" "text",
    "utm_campaign" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_lead_sources_category_check" CHECK (("category" = ANY (ARRAY['website'::"text", 'google'::"text", 'referral'::"text", 'social_media'::"text", 'phone'::"text", 'walk_in'::"text", 'campaign'::"text", 'other'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_locations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "code" "text",
    "address_line1" "text",
    "address_line2" "text",
    "city" "text",
    "state" "text",
    "postal_code" "text",
    "country" "text" DEFAULT 'US'::"text" NOT NULL,
    "phone" "text",
    "email" "text",
    "timezone" "text" DEFAULT 'America/Chicago'::"text" NOT NULL,
    "latitude" numeric(10,7),
    "longitude" numeric(10,7),
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_search_index" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "search_text" "text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_service_packages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "description" "text",
    "package_type" "text" DEFAULT 'bundle'::"text" NOT NULL,
    "price" numeric(12,2) DEFAULT 0 NOT NULL,
    "visit_count" integer,
    "valid_days" integer,
    "discount_percent" numeric(6,3),
    "is_active" boolean DEFAULT true NOT NULL,
    "bookable_online" boolean DEFAULT true NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_service_packages_discount_percent_check" CHECK ((("discount_percent" IS NULL) OR (("discount_percent" >= (0)::numeric) AND ("discount_percent" <= (100)::numeric)))),
    CONSTRAINT "crm_service_packages_package_type_check" CHECK (("package_type" = ANY (ARRAY['bundle'::"text", 'prepaid_visits'::"text", 'membership'::"text", 'seasonal'::"text"]))),
    CONSTRAINT "crm_service_packages_price_check" CHECK (("price" >= (0)::numeric)),
    CONSTRAINT "crm_service_packages_valid_days_check" CHECK ((("valid_days" IS NULL) OR ("valid_days" > 0))),
    CONSTRAINT "crm_service_packages_visit_count_check" CHECK ((("visit_count" IS NULL) OR ("visit_count" > 0)))
);

CREATE TABLE IF NOT EXISTS "public"."crm_services" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "code" "text",
    "description" "text",
    "category" "text",
    "default_duration_minutes" integer DEFAULT 60 NOT NULL,
    "default_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "deposit_required" boolean DEFAULT false NOT NULL,
    "default_deposit_amount" numeric(18,4) DEFAULT 0 NOT NULL,
    "rebooking_interval_days" integer,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "service_category" "text" DEFAULT 'full_groom'::"text" NOT NULL,
    "is_add_on" boolean DEFAULT false NOT NULL,
    "parent_service_id" "uuid",
    "bookable_online" boolean DEFAULT true NOT NULL,
    "image_url" "text",
    CONSTRAINT "crm_services_default_duration_minutes_check" CHECK ((("default_duration_minutes" >= 5) AND ("default_duration_minutes" <= 1440))),
    CONSTRAINT "crm_services_service_category_check" CHECK (("service_category" = ANY (ARRAY['full_groom'::"text", 'bath_and_brush'::"text", 'a_la_carte'::"text", 'add_on'::"text", 'package'::"text", 'other'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_settings" (
    "tenant_id" "uuid" NOT NULL,
    "default_timezone" "text" DEFAULT 'America/Chicago'::"text" NOT NULL,
    "default_currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "default_appointment_duration_minutes" integer DEFAULT 120 NOT NULL,
    "default_rebooking_days" integer DEFAULT 42 NOT NULL,
    "inactive_after_days" integer DEFAULT 90 NOT NULL,
    "at_risk_after_days" integer DEFAULT 90 NOT NULL,
    "birthday_campaign_enabled" boolean DEFAULT true NOT NULL,
    "vaccine_reminder_enabled" boolean DEFAULT true NOT NULL,
    "rebooking_automation_enabled" boolean DEFAULT true NOT NULL,
    "require_upfront_deposit" boolean DEFAULT false NOT NULL,
    "deposit_percent" numeric(5,2),
    "deposit_flat_amount" numeric(12,2),
    "cancellation_cutoff_minutes" integer DEFAULT 1440 NOT NULL,
    "no_show_penalty_amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "max_booking_horizon_days" integer DEFAULT 90 NOT NULL,
    "station_turnaround_buffer_minutes" integer DEFAULT 15 NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "online_booking_enabled" boolean DEFAULT false NOT NULL,
    "online_booking_requires_approval" boolean DEFAULT true NOT NULL,
    "online_booking_lead_time_hours" integer DEFAULT 24 NOT NULL,
    "new_client_booking_enabled" boolean DEFAULT false NOT NULL,
    "waitlist_enabled" boolean DEFAULT false NOT NULL,
    "notification_frequency" "text" DEFAULT 'immediate'::"text" NOT NULL,
    CONSTRAINT "crm_settings_default_appointment_duration_minutes_check" CHECK ((("default_appointment_duration_minutes" >= 5) AND ("default_appointment_duration_minutes" <= 1440))),
    CONSTRAINT "crm_settings_notification_frequency_check" CHECK (("notification_frequency" = ANY (ARRAY['immediate'::"text", 'hourly_digest'::"text", 'daily_digest'::"text", 'off'::"text"]))),
    CONSTRAINT "crm_settings_online_booking_lead_time_hours_check" CHECK (("online_booking_lead_time_hours" >= 0))
);

CREATE TABLE IF NOT EXISTS "public"."currencies" (
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "symbol" "text" NOT NULL,
    "precision" integer DEFAULT 2 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.customer_ai_disclosure_acks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  customer_id uuid,
  user_id uuid,
  feature text NOT NULL,
  acknowledged_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."customer_notifications" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "tenant_id" "uuid" DEFAULT '00000000-0000-0000-0000-000000000001'::"uuid" NOT NULL,
    "customerId" "text" NOT NULL,
    "type" "text" NOT NULL,
    "title" "text" NOT NULL,
    "body" "text",
    "link" "text",
    "relatedId" "text",
    "readAt" timestamp with time zone,
    "createdAt" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.customer_wishlist_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  customer_id uuid NOT NULL REFERENCES public.crm_customers(id) ON DELETE CASCADE,
  product_id text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, customer_id, product_id)
);

CREATE TABLE IF NOT EXISTS public.dmca_designated_agent (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  agent_name text,
  agent_email text,
  agent_address text,
  agent_phone text,
  registered_at timestamptz,
  renewal_due_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT dmca_designated_agent_tenant_uniq UNIQUE (tenant_id)
);

CREATE TABLE IF NOT EXISTS public.dropship_pipe_mappings (
  supplier_id   text NOT NULL,
  product_id    text NOT NULL,
  sku           text NOT NULL DEFAULT '',
  cache_key     text NOT NULL,
  supplier_sku  text NOT NULL,
  options       jsonb NOT NULL DEFAULT '{}'::jsonb,
  source        text NOT NULL DEFAULT 'model',
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (supplier_id, product_id, sku)
);

CREATE TABLE IF NOT EXISTS "public"."email_messages" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "customerId" "text",
    "toEmail" "text" NOT NULL,
    "template" "text",
    "subject" "text",
    "body" "text",
    "status" "text" DEFAULT 'QUEUED'::"text",
    "relatedBookingId" "text",
    "relatedInvoiceId" "text",
    "relatedOrderId" "text",
    "providerMessageId" "text",
    "sentAt" timestamp with time zone,
    "failedAt" timestamp with time zone,
    "errorMessage" "text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_audit_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid",
    "action" "text" NOT NULL,
    "before_data" "jsonb",
    "after_data" "jsonb",
    "actor_id" "uuid",
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "request_id" "text",
    "ip_address" "inet"
);

CREATE TABLE IF NOT EXISTS "public"."erp_carriers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "api_provider" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_document_sequences" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "document_type" "text" NOT NULL,
    "prefix" "text" NOT NULL,
    "next_number" bigint DEFAULT 1 NOT NULL,
    "padding" integer DEFAULT 6 NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_document_sequences_next_number_check" CHECK (("next_number" > 0)),
    CONSTRAINT "erp_document_sequences_padding_check" CHECK ((("padding" >= 1) AND ("padding" <= 18)))
);

CREATE TABLE IF NOT EXISTS "public"."erp_goods_receipts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "receipt_number" "text" NOT NULL,
    "purchase_order_id" "uuid",
    "warehouse_id" "uuid" NOT NULL,
    "status" "public"."erp_receipt_status" DEFAULT 'draft'::"public"."erp_receipt_status" NOT NULL,
    "received_at" timestamp with time zone,
    "received_by" "uuid",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_idempotency_keys" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "idempotency_key" "text" NOT NULL,
    "operation" "text" NOT NULL,
    "response_status" integer,
    "response_body" "jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_count_sessions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "count_number" "text" NOT NULL,
    "warehouse_id" "uuid" NOT NULL,
    "location_id" "uuid",
    "count_type" "text" DEFAULT 'cycle'::"text" NOT NULL,
    "status" "public"."erp_count_status" DEFAULT 'draft'::"public"."erp_count_status" NOT NULL,
    "scheduled_for" "date",
    "started_at" timestamp with time zone,
    "submitted_at" timestamp with time zone,
    "approved_at" timestamp with time zone,
    "posted_at" timestamp with time zone,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_transfers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "transfer_number" "text" NOT NULL,
    "from_warehouse_id" "uuid" NOT NULL,
    "to_warehouse_id" "uuid" NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "requested_at" timestamp with time zone,
    "shipped_at" timestamp with time zone,
    "received_at" timestamp with time zone,
    "notes" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_inventory_transfers_check" CHECK (("from_warehouse_id" <> "to_warehouse_id")),
    CONSTRAINT "erp_inventory_transfers_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'requested'::"text", 'approved'::"text", 'in_transit'::"text", 'received'::"text", 'partially_received'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."erp_packages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "fulfillment_id" "uuid" NOT NULL,
    "package_number" "text" NOT NULL,
    "package_type" "text",
    "weight" numeric(18,6),
    "weight_uom" "text" DEFAULT 'LB'::"text",
    "length" numeric(18,6),
    "width" numeric(18,6),
    "height" numeric(18,6),
    "dimension_uom" "text" DEFAULT 'IN'::"text",
    "packed_by" "uuid",
    "packed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_pick_waves" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "wave_number" "text" NOT NULL,
    "warehouse_id" "uuid" NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "priority" integer DEFAULT 0 NOT NULL,
    "released_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_pick_waves_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'released'::"text", 'picking'::"text", 'picked'::"text", 'packed'::"text", 'shipped'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."erp_product_categories" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "parent_id" "uuid",
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_return_inspections" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "rma_id" "uuid" NOT NULL,
    "return_line_id" "uuid" NOT NULL,
    "condition_code" "text",
    "disposition" "public"."erp_return_disposition",
    "notes" "text",
    "inspected_by" "uuid",
    "inspected_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_return_refunds" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "rma_id" "uuid" NOT NULL,
    "amount" numeric(18,4) NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "payment_reference" "text",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "processed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_return_refunds_amount_check" CHECK (("amount" > (0)::numeric)),
    CONSTRAINT "erp_return_refunds_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'rejected'::"text", 'processing'::"text", 'completed'::"text", 'failed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."erp_tracking_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "shipment_id" "uuid" NOT NULL,
    "event_code" "text" NOT NULL,
    "event_status" "text",
    "location_text" "text",
    "event_at" timestamp with time zone NOT NULL,
    "raw_payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_vendors" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "vendor_number" "text" NOT NULL,
    "name" "text" NOT NULL,
    "email" "text",
    "phone" "text",
    "tax_identifier" "text",
    "payment_terms" "text",
    "currency" "text" DEFAULT 'USD'::"text",
    "is_active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.feedback_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  name text,
  email text NOT NULL,
  topic text NOT NULL DEFAULT 'general',
  rating integer CHECK (rating IS NULL OR (rating >= 1 AND rating <= 5)),
  message text NOT NULL,
  source text NOT NULL DEFAULT 'site',
  page_path text,
  support_ticket_id uuid REFERENCES public.support_tickets(id),
  status text NOT NULL DEFAULT 'new'
    CHECK (status IN ('new', 'reviewed', 'closed')),
  created_at timestamptz NOT NULL DEFAULT now()
);

create table if not exists public.fsm_transitions (
  id uuid primary key default gen_random_uuid(),
  type text not null,
  from_state text not null,
  event text not null,
  guard text,
  to_state text not null,
  note text,
  created_at timestamptz not null default now(),
  unique (type, from_state, event, guard)
);

CREATE TABLE IF NOT EXISTS "public"."gallery_photos" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "alt" "text" NOT NULL,
    "category" "text" DEFAULT 'GROOMING'::"text",
    "image" "text" NOT NULL,
    "order" integer DEFAULT 0,
    "visible" boolean DEFAULT true,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.gated_brands (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  brand text NOT NULL,
  match_key text NOT NULL,
  tier text NOT NULL CHECK (tier IN ('hard_ban', 'authorized_only')),
  evidence_note text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS geo_zip_cache (
  cell_key    text PRIMARY KEY,
  zip         text NOT NULL,
  expires_at  timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS public.google_ga4_daily (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  property_id text NOT NULL,
  report_date date NOT NULL,
  sessions integer NOT NULL DEFAULT 0,
  users integer NOT NULL DEFAULT 0,
  conversions numeric NOT NULL DEFAULT 0,
  revenue numeric NOT NULL DEFAULT 0,
  pulled_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (property_id, report_date)
);

CREATE TABLE IF NOT EXISTS public.google_ga4_landing_pages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  property_id text NOT NULL,
  report_date date NOT NULL,
  landing_page text NOT NULL,
  sessions integer NOT NULL DEFAULT 0,
  pulled_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (property_id, report_date, landing_page)
);

CREATE TABLE IF NOT EXISTS public.google_indexing_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  url text NOT NULL,
  page_type text,
  notify_type text NOT NULL DEFAULT 'URL_UPDATED'
    CHECK (notify_type IN ('URL_UPDATED', 'URL_DELETED')),
  source text NOT NULL DEFAULT 'sweep'
    CHECK (source IN ('sweep', 'admin')),
  status text NOT NULL DEFAULT 'submitted'
    CHECK (status IN ('submitted', 'failed')),
  last_error text,
  attempts integer NOT NULL DEFAULT 0,
  last_submitted_at timestamptz,
  content_modified_at timestamptz,
  last_attempt_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (url)
);

CREATE TABLE IF NOT EXISTS public.google_merchant_sync_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  mode text NOT NULL CHECK (mode IN ('full', 'incremental')),
  inserted integer NOT NULL DEFAULT 0,
  updated integer NOT NULL DEFAULT 0,
  deleted integer NOT NULL DEFAULT 0,
  failed integer NOT NULL DEFAULT 0,
  skipped integer NOT NULL DEFAULT 0,
  detail text,
  started_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.google_merchant_sync_state (
  offer_id text PRIMARY KEY,
  catalog_item_id text NOT NULL,
  content_hash text NOT NULL,
  state text NOT NULL DEFAULT 'pushed'
    CHECK (state IN ('pushed', 'failed', 'deleted')),
  google_product_name text,
  last_error text,
  pushed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.google_property_sync_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  leg text NOT NULL
    CHECK (leg IN ('search_console', 'ga4')),
  status text NOT NULL
    CHECK (status IN ('ok', 'disabled', 'error', 'skipped')),
  detail text,
  rows_upserted integer NOT NULL DEFAULT 0,
  started_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.google_search_console_daily (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  property_url text NOT NULL,
  page_url text NOT NULL,
  report_date date NOT NULL,
  clicks integer NOT NULL DEFAULT 0,
  impressions integer NOT NULL DEFAULT 0,
  ctr double precision NOT NULL DEFAULT 0,
  position double precision NOT NULL DEFAULT 0,
  pulled_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (property_url, page_url, report_date)
);

CREATE TABLE IF NOT EXISTS public.google_search_console_sitemaps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  property_url text NOT NULL,
  sitemap_path text NOT NULL,
  last_submitted timestamptz,
  last_downloaded timestamptz,
  is_pending boolean NOT NULL DEFAULT false,
  warnings integer NOT NULL DEFAULT 0,
  errors integer NOT NULL DEFAULT 0,
  pulled_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (property_url, sitemap_path)
);

CREATE TABLE IF NOT EXISTS public.identity_grants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  scope text NOT NULL,
  role text,
  membership_role text,
  tenant_id uuid,
  display_name text,
  station_name text,
  status text NOT NULL DEFAULT 'active',
  source text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."invoice_items" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "invoiceId" "text" NOT NULL,
    "description" "text",
    "quantity" integer DEFAULT 1,
    "unitPrice" "text",
    "totalPrice" "text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.marketing_suppressions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  contact text NOT NULL,
  channel text NOT NULL CHECK (channel IN ('email', 'sms')),
  source text NOT NULL,
  reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, contact, channel)
);

CREATE TABLE IF NOT EXISTS "public"."membership_plans" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "price" numeric(10,2),
    "billing_interval" "text" DEFAULT 'month'::"text" NOT NULL,
    "benefits" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    CONSTRAINT "membership_plans_billing_interval_check" CHECK (("billing_interval" = ANY (ARRAY['month'::"text", 'year'::"text"]))),
    CONSTRAINT "membership_plans_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'inactive'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."merchandising_modules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "logic" "text" NOT NULL,
    CONSTRAINT "merchandising_modules_logic_check" CHECK (("logic" = ANY (ARRAY['rule'::"text", 'behavioral'::"text", 'curated'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.message_flags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  message_id uuid NOT NULL REFERENCES public.crm_messages(id),
  reporter_type text NOT NULL CHECK (reporter_type IN ('customer','seller','staff')),
  reporter_id uuid,
  reason text,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','dismissed','actioned')),
  reviewed_by uuid,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."newsletter" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "email" "text" NOT NULL,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."oauth_states" (
    "nonce" "text" NOT NULL,
    "portal" "text" NOT NULL,
    "redirect_to" "text" DEFAULT '/customer/dashboard'::"text" NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "used" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "redirect_uri" "text",
    "return_origin" "text",
    "browser_hash" "text"
);

create table if not exists public.onboarding_cases (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  user_id uuid,
  applicant_email text not null,
  type text not null check (type in (
    'individual_seller','business_seller','groomer','pharmacy',
    'veterinarian','manufacturer','franchise')),
  state text not null default 'DRAFT' check (state in (
    'DRAFT','CLASSIFIED','AGE_CLEARED','ACCOUNT_VERIFIED','IN_GATES',
    'READY_FOR_REVIEW','UNDER_REVIEW','NEEDS_INFO','BLOCKED_PENDING',
    'APPROVED','ACTIVE','RESTRICTED','SUSPENDED','OFFBOARDED','REJECTED')),
  config_version integer not null default 1,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS public.order_cases (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  order_id text NOT NULL,
  customer_id text,
  customer_email text,
  subject text NOT NULL,
  reason text,
  note text,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','closed')),
  resolution_note text,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz,
  closed_by text
);

CREATE TABLE IF NOT EXISTS public.order_customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  auth_user_id uuid,
  email text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."page_components" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "page_type" "text" NOT NULL,
    "region" "text" NOT NULL,
    "component" "text" NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_enabled" boolean DEFAULT true NOT NULL,
    "settings" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.pawzly_ai_preferences (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  user_id uuid NOT NULL,
  capability text NOT NULL,
  allowed boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, user_id, capability)
);

CREATE TABLE IF NOT EXISTS pawzly_chat_sessions (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     uuid NOT NULL,
  auth_user_id  text NOT NULL,
  email         text,
  title         text,
  last_urgency  text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.paypal_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider text NOT NULL DEFAULT 'paypal',
  provider_event_id text NOT NULL UNIQUE,
  event_type text NOT NULL,
  payload jsonb NOT NULL,
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'processed', 'failed')),
  attempts integer NOT NULL DEFAULT 0,
  last_error text,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz
);

CREATE TABLE IF NOT EXISTS "public"."payroll_tax_forms" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "form_type" "text" NOT NULL,
    "year" integer NOT NULL,
    "quarter" integer,
    "payload" "jsonb",
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "filed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.pdp_behavior_scores (
  kind text NOT NULL,
  item text NOT NULL,
  peer text NOT NULL DEFAULT '',
  score numeric NOT NULL,
  computed_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (kind, item, peer)
);

CREATE TABLE IF NOT EXISTS "public"."perk_ledger" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "points" integer NOT NULL,
    "source" "text" NOT NULL,
    "source_id" "text",
    "note" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "perk_ledger_source_check" CHECK (("source" = ANY (ARRAY['order'::"text", 'booking'::"text", 'subscription'::"text", 'redemption'::"text", 'manual'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."perk_rules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "event" "text" NOT NULL,
    "points_per_dollar" numeric DEFAULT 1 NOT NULL,
    "multiplier" numeric DEFAULT 1 NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "perk_rules_event_check" CHECK (("event" = ANY (ARRAY['order_completed'::"text", 'booking_completed'::"text", 'subscription_purchased'::"text", 'subscription_renewed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."platform_admin_access_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "actor_user_id" "uuid" NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "reason" "text" NOT NULL,
    "accessed_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "revoked_at" timestamp with time zone,
    "ip_address" "inet"
);

CREATE TABLE IF NOT EXISTS "public"."platform_backups" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "backup_type" "text" DEFAULT 'full'::"text" NOT NULL,
    "scope" "text" DEFAULT 'tenant'::"text" NOT NULL,
    "status" "text" DEFAULT 'queued'::"text" NOT NULL,
    "storage_url" "text",
    "size_bytes" bigint,
    "checksum_sha256" "text",
    "row_counts" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "started_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "expires_at" timestamp with time zone,
    "error_message" "text",
    "requested_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "platform_backups_backup_type_check" CHECK (("backup_type" = ANY (ARRAY['full'::"text", 'incremental'::"text", 'export'::"text", 'pre_migration'::"text"]))),
    CONSTRAINT "platform_backups_scope_check" CHECK (("scope" = ANY (ARRAY['tenant'::"text", 'module'::"text", 'table_subset'::"text"]))),
    CONSTRAINT "platform_backups_size_bytes_check" CHECK ((("size_bytes" IS NULL) OR ("size_bytes" >= 0))),
    CONSTRAINT "platform_backups_status_check" CHECK (("status" = ANY (ARRAY['queued'::"text", 'running'::"text", 'completed'::"text", 'failed'::"text", 'expired'::"text", 'deleted'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."platform_customer_identity_links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "crm_customer_id" "uuid" NOT NULL,
    "acct_customer_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."platform_db_contract_metadata" (
    "table_name" "text" NOT NULL,
    "typescript_type_name" "text" NOT NULL,
    "description" "text",
    "is_tenant_scoped" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE public.platform_feature_flags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  audience text NOT NULL CHECK (audience IN ('seller', 'customer', 'employee', 'vet', 'global')),
  flag_key text NOT NULL CHECK (btrim(flag_key) <> ''),
  description text,
  enabled boolean NOT NULL DEFAULT false,
  created_by text,
  updated_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, audience, flag_key)
);

CREATE TABLE IF NOT EXISTS "public"."platform_feature_tree_coverage" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "feature_path" "text" NOT NULL,
    "module" "text" NOT NULL,
    "backing_table" "text",
    "is_implemented" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."platform_integration_health_registry" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "integration_code" "text" NOT NULL,
    "display_name" "text" NOT NULL,
    "category" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "tenant_id" "uuid",
    "status" "text" DEFAULT 'unknown'::"text" NOT NULL,
    "last_checked_at" timestamp with time zone,
    "last_success_at" timestamp with time zone,
    "last_error" "text",
    "latency_ms" integer,
    "consecutive_failures" integer DEFAULT 0 NOT NULL,
    CONSTRAINT "platform_integration_health_registry_status_check" CHECK (("status" = ANY (ARRAY['healthy'::"text", 'degraded'::"text", 'down'::"text", 'unknown'::"text", 'disabled'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.platform_objects (
  tenant_id uuid,
  object_code text PRIMARY KEY,
  display_name text NOT NULL,
  canonical_table text NOT NULL,
  state_machine jsonb NOT NULL,
  owner_module text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."platform_quick_action_registry" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "action_code" "text" NOT NULL,
    "module" "text" NOT NULL,
    "display_name" "text" NOT NULL,
    "api_route" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."platform_quick_links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "label" "text" NOT NULL,
    "url" "text" NOT NULL,
    "icon" "text",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "opens_new_tab" boolean DEFAULT true NOT NULL,
    "visible_to_roles" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."platform_reserved_slugs" (
    "slug" "text" NOT NULL,
    "reason" "text" DEFAULT 'reserved'::"text" NOT NULL
);

CREATE TABLE public.platform_subscription_offers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  name text NOT NULL CHECK (btrim(name) <> ''),
  category text NOT NULL CHECK (category IN ('shipping','ai_services','gift_cards','platform','other')),
  description text,
  price_cents integer NOT NULL CHECK (price_cents >= 0),
  cadence text NOT NULL CHECK (cadence IN ('day','week','month','year')),
  applicable_user_types text[] NOT NULL CHECK (cardinality(applicable_user_types) > 0 AND applicable_user_types <@ ARRAY['customer','seller','healthcare','employee']::text[]),
  is_active boolean NOT NULL DEFAULT false,
  stripe_product_id text,
  stripe_price_id text,
  created_by text,
  updated_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id)
);

CREATE TABLE IF NOT EXISTS "public"."platform_workflow_transition_validation" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "entity_type" "text" NOT NULL,
    "from_status" "text",
    "to_status" "text" NOT NULL,
    "is_allowed" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."policies" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "title" "text" NOT NULL,
    "body" "text" NOT NULL,
    "order" integer DEFAULT 0,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.policy_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  scope text NOT NULL,
  key text NOT NULL,
  value text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid,
  UNIQUE (tenant_id, scope, key)
);

CREATE TABLE IF NOT EXISTS "public"."portal_account_links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "provider" "text" NOT NULL,
    "provider_sub" "text" NOT NULL,
    "email" "text" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "tenant_id" "uuid",
    "picture_url" "text",
    "display_name" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_used_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

create table if not exists public.portal_user_preferences (
  user_id uuid primary key,
  tenant_id uuid,
  portal_theme text
    check (portal_theme in ('white', 'black', 'blue', 'orange', 'turquoise')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS "public"."pricing_packages" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "name" "text" NOT NULL,
    "smallPrice" "text",
    "mediumPrice" "text",
    "largePrice" "text",
    "xlargePrice" "text",
    "description" "text",
    "featured" boolean DEFAULT false,
    "order" integer DEFAULT 0,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "durationMinutes" integer DEFAULT 120,
    "depositAmount" "text" DEFAULT '$25.00'::"text",
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.privacy_request_details (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  ticket_id uuid NOT NULL,
  request_type text NOT NULL
    CHECK (request_type IN ('access','deletion','correction','opt_out')),
  identity_verified_at timestamptz,
  verification_method text,
  statutory_due_at timestamptz,
  extension_granted_at timestamptz,
  fulfillment_log jsonb NOT NULL DEFAULT '[]',
  outcome text,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT privacy_request_details_ticket_key UNIQUE (ticket_id),
  CONSTRAINT privacy_request_details_ticket_fkey
    FOREIGN KEY (tenant_id, ticket_id)
    REFERENCES public.support_tickets(tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "public"."product_media" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "product_id" "uuid" NOT NULL,
    "variant_id" "uuid",
    "media_type" "text" DEFAULT 'image'::"text" NOT NULL,
    "url" "text" NOT NULL,
    "alt_text" "text",
    "width" integer,
    "height" integer,
    "sort_order" integer DEFAULT 0 NOT NULL,
    CONSTRAINT "product_media_media_type_check" CHECK (("media_type" = ANY (ARRAY['image'::"text", 'video'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."promos" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "code" "text" NOT NULL,
    "kind" "text" DEFAULT 'standard'::"text" NOT NULL,
    "promo_type" "text" NOT NULL,
    "value" "text" DEFAULT 0 NOT NULL,
    "applies_to" "jsonb" DEFAULT '["services"]'::"jsonb" NOT NULL,
    "eligibility" "text" DEFAULT 'all'::"text" NOT NULL,
    "starts_at" timestamp with time zone,
    "ends_at" timestamp with time zone,
    "max_total_uses" integer,
    "max_uses_per_user" integer DEFAULT 1 NOT NULL,
    "one_per_pet" boolean DEFAULT false NOT NULL,
    "stackable" boolean DEFAULT false NOT NULL,
    "placements" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "description" "text",
    "fine_print" "text",
    "cta_label" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "qualifying_names" "jsonb",
    "min_subtotal_cents" integer,
    "requires_recent_booking" boolean DEFAULT false NOT NULL,
    "requires_birthday_month" boolean DEFAULT false NOT NULL,
    CONSTRAINT "promos_eligibility_check" CHECK (("eligibility" = ANY (ARRAY['new'::"text", 'existing'::"text", 'all'::"text"]))),
    CONSTRAINT "promos_kind_check" CHECK (("kind" = ANY (ARRAY['standard'::"text", 'cause'::"text"]))),
    CONSTRAINT "promos_promo_type_check" CHECK (("promo_type" = ANY (ARRAY['percent_off'::"text", 'dollars_off'::"text", 'free_addon'::"text"]))),
    CONSTRAINT "promos_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'published'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.return_policy_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  scope text NOT NULL DEFAULT 'global'
    CHECK (scope IN ('global', 'category')),
  category_id uuid,
  category_label text,
  window_days integer NOT NULL CHECK (window_days > 0 AND window_days <= 3650),
  is_legal_minimum boolean NOT NULL DEFAULT false,
  notes text,
  is_active boolean NOT NULL DEFAULT true,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."route_redirects" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "from_path" "text" NOT NULL,
    "to_path" "text" NOT NULL,
    "match_type" "text" DEFAULT 'exact'::"text" NOT NULL,
    "status_code" smallint DEFAULT 301 NOT NULL,
    "reason" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "route_redirects_match_type_check" CHECK (("match_type" = ANY (ARRAY['exact'::"text", 'prefix'::"text"]))),
    CONSTRAINT "route_redirects_status_code_check" CHECK (("status_code" = ANY (ARRAY[301, 302, 410])))
);

CREATE TABLE IF NOT EXISTS public.search_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  query text NOT NULL,
  surface text NOT NULL DEFAULT 'header',
  result_count int,
  clicked_ref text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_email_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid,
  name text NOT NULL,
  subject text,
  body text,
  template_type text,
  is_active boolean DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_tax_remittance_filings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  jurisdiction text NOT NULL,
  period_start date NOT NULL,
  period_end date NOT NULL,
  tax_collected numeric(14,2),
  amount_remitted numeric(14,2) NOT NULL CHECK (amount_remitted >= 0),
  filed_at date,
  confirmation_number text,
  status text NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'filed', 'accepted', 'amended')),
  notes text,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (period_end >= period_start)
);

CREATE TABLE IF NOT EXISTS "public"."sellers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "seller_type" "text" NOT NULL,
    "legal_name" "text" NOT NULL,
    "display_name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "email" "text",
    "phone" "text",
    "website" "text",
    "tax_id_last4" "text",
    "commission_rate" numeric(5,4),
    "status" "text" DEFAULT 'applied'::"text" NOT NULL,
    "approved_at" timestamp with time zone,
    "approved_by" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "sellers_commission_rate_check" CHECK ((("commission_rate" >= (0)::numeric) AND ("commission_rate" <= (1)::numeric))),
    CONSTRAINT "sellers_seller_type_check" CHECK (("seller_type" = ANY (ARRAY['first_party'::"text", 'marketplace'::"text"]))),
    CONSTRAINT "sellers_status_check" CHECK (("status" = ANY (ARRAY['applied'::"text", 'approved'::"text", 'suspended'::"text", 'closed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."seo_overrides" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid",
    "static_path" "text",
    "title" "text",
    "h1" "text",
    "meta_description" "text",
    "og_image_url" "text",
    "robots" "text",
    "seo_copy" "text",
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "seo_overrides_entity_type_check" CHECK (("entity_type" = ANY (ARRAY['node'::"text", 'brand_placement'::"text", 'product'::"text", 'related_search_page'::"text", 'static'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."seo_templates" (
    "tenant_id" "uuid" NOT NULL,
    "page_type" "text" NOT NULL,
    "title_template" "text" NOT NULL,
    "h1_template" "text" NOT NULL,
    "meta_template" "text" NOT NULL,
    "og_type" "text" DEFAULT 'website'::"text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "seo_templates_page_type_check" CHECK (("page_type" = ANY (ARRAY['shop_landing'::"text", 'animal'::"text", 'department'::"text", 'subcategory'::"text", 'category'::"text", 'brand'::"text", 'product'::"text", 'related_search'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."service_items" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "category" "text" NOT NULL,
    "name" "text" NOT NULL,
    "price" "text",
    "isPackage" boolean DEFAULT false,
    "smallPrice" "text",
    "mediumPrice" "text",
    "largePrice" "text",
    "xlargePrice" "text",
    "order" integer DEFAULT 0,
    "visible" boolean DEFAULT true,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL,
    "memberPrice" "text",
    "memberSmallPrice" "text",
    "memberMediumPrice" "text",
    "memberLargePrice" "text",
    "memberXlargePrice" "text",
    "isTreatment" boolean DEFAULT false,
    "treatmentNote" "text"
);

CREATE TABLE IF NOT EXISTS "public"."service_pricing" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "serviceName" "text",
    "size" "text",
    "price" "text",
    "depositAmount" "text",
    "durationMinutes" integer DEFAULT 120,
    "active" boolean DEFAULT true,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."services" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "title" "text" NOT NULL,
    "description" "text" NOT NULL,
    "icon" "text" DEFAULT 'Scissors'::"text",
    "image" "text",
    "alt" "text",
    "order" integer DEFAULT 0,
    "visible" boolean DEFAULT true,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid",
    "search_vector" "tsvector" GENERATED ALWAYS AS ("setweight"("to_tsvector"('"english"'::"regconfig", "public"."search_text"(VARIADIC ARRAY["title", "description", "icon"])), 'A'::"char")) STORED
);

CREATE TABLE IF NOT EXISTS public.ship_from_addresses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid,
  name text NOT NULL DEFAULT '',
  street text NOT NULL DEFAULT '',
  city text NOT NULL DEFAULT '',
  state text NOT NULL DEFAULT '',
  zip text NOT NULL DEFAULT '',
  phone text NOT NULL DEFAULT '',
  is_default boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS shipping_memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL,
  stripe_customer_id text,
  stripe_subscription_id text UNIQUE,
  stripe_checkout_session_id text,
  status text NOT NULL DEFAULT 'pending',
  billing_interval text NOT NULL DEFAULT 'monthly',
  current_period_end timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

create table if not exists shop_category_images (
  node_id uuid primary key,
  image_url text not null,
  width int,
  height int,
  source text not null default 'auto',
  updated_at timestamptz not null default now()
);

create table if not exists shop_image_dims (
  url text primary key,
  width int,
  height int,
  checked_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS public.site_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  key text NOT NULL UNIQUE,
  name text NOT NULL,
  description text,
  blocks jsonb NOT NULL DEFAULT '[]'::jsonb,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

create table if not exists public.social_oauth_tokens (
  social_account_id uuid primary key references public.social_accounts(id) on delete cascade,
  tenant_id uuid not null,
  access_token_ciphertext bytea not null,
  refresh_token_ciphertext bytea,
  key_id text not null default 'prod-1',
  expires_at timestamptz,
  scopes text[] not null default '{}',
  updated_at timestamptz not null default now()
);

create table if not exists public.social_platform_apps (
  platform public.social_platform primary key,
  client_id text,
  client_secret_ciphertext text,
  access_token_ciphertext text,       
  extra_ciphertext text,              
  enabled boolean not null default true,
  updated_by uuid,
  updated_at timestamptz not null default now()
);

create table if not exists public.social_platform_capabilities (
  platform public.social_platform primary key,
  can_publish_text boolean not null default false,
  can_publish_image boolean not null default false,
  can_publish_video boolean not null default false,
  can_publish_carousel boolean not null default false,
  max_chars int check (max_chars > 0),
  max_video_seconds int check (max_video_seconds > 0),
  requires_public_media_url boolean not null default false,
  requires_app_review boolean not null default false,
  notes text,
  updated_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS "public"."sources" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid",
    "name" "text" NOT NULL,
    "type" "text" DEFAULT 'feed'::"text" NOT NULL,
    "feed_url" "text",
    "last_sync" timestamp with time zone,
    "product_count" integer DEFAULT 0,
    "last_error" "text",
    "created_at" timestamp with time zone DEFAULT "now"()
);

CREATE TABLE IF NOT EXISTS "public"."staff" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "name" "text" NOT NULL,
    "role" "text" DEFAULT 'Groomer'::"text",
    "bio" "text",
    "active" boolean DEFAULT true,
    "sortOrder" integer DEFAULT 0,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "userId" "text",
    "avatar" "text",
    "email" "text",
    "phone" "text",
    "rating" "text",
    "tenant_id" "uuid",
    "search_vector" "tsvector" GENERATED ALWAYS AS ("setweight"("to_tsvector"('"english"'::"regconfig", "public"."search_text"(VARIADIC ARRAY["name", "role", "bio", "email", "phone", "rating"])), 'A'::"char")) STORED
);

create table if not exists public.state_rules (
  id uuid primary key default gen_random_uuid(),
  jurisdiction text not null,
  telemedicine_vcpr_allowed boolean not null,
  effective_date date,
  source_url text,
  checked_at timestamptz,
  unique (jurisdiction)
);

CREATE TABLE IF NOT EXISTS "public"."stg_feed" (
    "supplier" "text" NOT NULL,
    "source_product_id" "text" NOT NULL,
    "source_variant_id" "text",
    "title" "text",
    "handle" "text",
    "description_html" "text",
    "vendor" "text",
    "product_type" "text",
    "tags" "text"[],
    "variant_title" "text",
    "sku" "text",
    "price" numeric,
    "compare_at_price" numeric,
    "available" boolean,
    "weight_grams" integer,
    "image_urls" "text"[],
    "created_at" timestamp with time zone DEFAULT "now"()
);

CREATE TABLE public.stripe_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider text NOT NULL DEFAULT 'stripe',
  provider_event_id text NOT NULL UNIQUE,
  event_type text NOT NULL,
  api_version text,
  livemode boolean,
  payload jsonb NOT NULL,
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'processing', 'processed', 'failed', 'dead')),
  attempts integer NOT NULL DEFAULT 0,
  available_at timestamptz NOT NULL DEFAULT now(),
  claimed_at timestamptz,
  claimed_by text,
  progress jsonb NOT NULL DEFAULT '{}'::jsonb,
  last_error text,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz
);

CREATE TABLE IF NOT EXISTS "public"."subscription_plans" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "name" "text" NOT NULL,
    "size_tier" "text" NOT NULL,
    "weight_range" "text" NOT NULL,
    "monthly_price_cents" integer,
    "visits_per_month" integer DEFAULT 4 NOT NULL,
    "annual_prepay_months" integer DEFAULT 12 NOT NULL,
    "annual_prepay_charge_months" integer DEFAULT 10 NOT NULL,
    "multi_pet_discount_percent" numeric DEFAULT 10 NOT NULL,
    "includes" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "excludes" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "terms" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    CONSTRAINT "subscription_plans_size_tier_check" CHECK (("size_tier" = ANY (ARRAY['SMALL'::"text", 'MEDIUM'::"text", 'LARGE'::"text", 'XLARGE'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."supplier_category_mapping" (
    "supplier" "text" DEFAULT 'petdropshipper'::"text" NOT NULL,
    "supplier_product_type" "text" NOT NULL,
    "lookup_key" "text" NOT NULL,
    "landing" "text",
    "primary_category" "text" NOT NULL,
    "categories" "text"[] NOT NULL,
    "product_count" integer,
    "in_taxonomy" boolean DEFAULT true NOT NULL,
    "notes" "text",
    "pet_scope" "text"
);

CREATE TABLE IF NOT EXISTS public.support_automations (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope            text NOT NULL DEFAULT 'tenant' CHECK (scope IN ('master','tenant')),
  tenant_id        uuid,
  inherits_from_id uuid REFERENCES public.support_automations(id) ON DELETE SET NULL,
  locked_by_master boolean NOT NULL DEFAULT false,
  name             text NOT NULL,
  trigger_event    text NOT NULL CHECK (trigger_event IN ('ticket_created','ticket_updated','message_received','time_based')),
  conditions       jsonb NOT NULL DEFAULT '{}'::jsonb,
  actions          jsonb NOT NULL DEFAULT '[]'::jsonb,
  dry_run          boolean NOT NULL DEFAULT false,
  kill_switch      boolean NOT NULL DEFAULT false,
  is_active        boolean NOT NULL DEFAULT true,
  row_version      integer NOT NULL DEFAULT 1,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now(),
  CHECK ((scope = 'master' AND tenant_id IS NULL) OR (scope = 'tenant' AND tenant_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS public.support_business_hours (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope            text NOT NULL DEFAULT 'tenant' CHECK (scope IN ('master','tenant')),
  tenant_id        uuid,
  inherits_from_id uuid REFERENCES public.support_business_hours(id) ON DELETE SET NULL,
  locked_by_master boolean NOT NULL DEFAULT false,
  name             text NOT NULL,
  timezone         text NOT NULL DEFAULT 'UTC',
  schedule         jsonb NOT NULL DEFAULT '{}'::jsonb,  
  is_default       boolean NOT NULL DEFAULT false,
  is_active        boolean NOT NULL DEFAULT true,
  row_version      integer NOT NULL DEFAULT 1,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now(),
  CHECK ((scope = 'master' AND tenant_id IS NULL) OR (scope = 'tenant' AND tenant_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS public.support_case_details (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  ticket_id uuid NOT NULL,
  case_type text NOT NULL
    CHECK (case_type IN ('legal','law_enforcement','trust_safety')),
  deadline_at timestamptz,
  status text NOT NULL DEFAULT 'open',
  payload jsonb NOT NULL DEFAULT '{}',
  legal_hold boolean NOT NULL DEFAULT false,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT support_case_details_ticket_key UNIQUE (ticket_id),
  CONSTRAINT support_case_details_ticket_fkey
    FOREIGN KEY (tenant_id, ticket_id)
    REFERENCES public.support_tickets(tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS public.support_contact_orgs (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id       uuid NOT NULL,
  contact_id      uuid NOT NULL REFERENCES public.support_contacts(id) ON DELETE CASCADE,
  organization_id uuid NOT NULL REFERENCES public.support_organizations(id) ON DELETE CASCADE,
  role            text,
  row_version     integer NOT NULL DEFAULT 1,
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (contact_id, organization_id)
);

CREATE TABLE IF NOT EXISTS public.support_jobs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid,
  type text NOT NULL
    CHECK (type IN ('sla_sweep','auto_close','email_ingest_retry',
                    'csat_dispatch','retention','virus_scan','webhook_delivery')),
  payload jsonb NOT NULL DEFAULT '{}',
  status text NOT NULL DEFAULT 'queued'
    CHECK (status IN ('queued','running','succeeded','failed','dead_letter')),
  attempts integer NOT NULL DEFAULT 0,
  max_attempts integer NOT NULL DEFAULT 5,
  next_attempt_at timestamptz,
  last_error text,
  started_at timestamptz,
  finished_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.support_permissions (
  code        text PRIMARY KEY,
  description text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.support_report_daily (
  id                       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id                uuid NOT NULL,
  rollup_date              date NOT NULL,
  grain                    text NOT NULL DEFAULT 'total'
    CHECK (grain IN ('total','team','category','team_category')),
  team_id                  uuid REFERENCES public.support_teams(id) ON DELETE SET NULL,
  category                 text,  
  tickets_created          integer NOT NULL DEFAULT 0,
  tickets_resolved         integer NOT NULL DEFAULT 0,
  tickets_closed           integer NOT NULL DEFAULT 0,
  tickets_reopened         integer NOT NULL DEFAULT 0,  
  first_response_count     integer NOT NULL DEFAULT 0,
  first_response_minutes_sum numeric NOT NULL DEFAULT 0,
  resolution_count         integer NOT NULL DEFAULT 0,
  resolution_minutes_sum   numeric NOT NULL DEFAULT 0,
  sla_due_count            integer NOT NULL DEFAULT 0,  
  sla_met_count            integer NOT NULL DEFAULT 0,
  sla_breached_count       integer NOT NULL DEFAULT 0,
  messages_count           integer NOT NULL DEFAULT 0,  
  public_reply_count       integer NOT NULL DEFAULT 0,
  csat_count               integer NOT NULL DEFAULT 0,
  csat_score_sum           integer NOT NULL DEFAULT 0,
  time_spent_seconds       bigint NOT NULL DEFAULT 0,
  backlog_open_end         integer NOT NULL DEFAULT 0,  
  row_version              integer NOT NULL DEFAULT 1,
  created_at               timestamptz NOT NULL DEFAULT now(),
  updated_at               timestamptz NOT NULL DEFAULT now(),
  CHECK ((grain = 'total'         AND team_id IS NULL     AND category IS NULL)
      OR (grain = 'team'          AND team_id IS NOT NULL AND category IS NULL)
      OR (grain = 'category'      AND team_id IS NULL     AND category IS NOT NULL)
      OR (grain = 'team_category' AND team_id IS NOT NULL AND category IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS public.support_templates (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope            text NOT NULL DEFAULT 'tenant' CHECK (scope IN ('master','tenant')),
  tenant_id        uuid,
  inherits_from_id uuid REFERENCES public.support_templates(id) ON DELETE SET NULL,
  locked_by_master boolean NOT NULL DEFAULT false,
  code             text NOT NULL,
  name             text NOT NULL,
  channel          text NOT NULL DEFAULT 'email' CHECK (channel IN ('email','sms','in_app')),
  subject          text,
  body             text NOT NULL,
  locale           text NOT NULL DEFAULT 'en-US',
  locked           boolean NOT NULL DEFAULT false,
  is_active        boolean NOT NULL DEFAULT true,
  row_version      integer NOT NULL DEFAULT 1,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now(),
  CHECK ((scope = 'master' AND tenant_id IS NULL) OR (scope = 'tenant' AND tenant_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS public.support_ticket_counters (
  tenant_id  uuid PRIMARY KEY,
  last_ref   bigint NOT NULL DEFAULT 0 CHECK (last_ref >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sync_jobs (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id        uuid NOT NULL,
  job_type         text NOT NULL CHECK (job_type IN (
                     'stripe_product_sync', 'algolia_reindex', 'feed_followthrough'
                   )),
  payload          jsonb NOT NULL DEFAULT '{}'::jsonb,
  result           jsonb,
  status           text NOT NULL DEFAULT 'queued' CHECK (status IN (
                     'queued', 'running', 'succeeded', 'failed', 'dead'
                   )),
  attempts         integer NOT NULL DEFAULT 0,
  last_error       text,
  idempotency_key  text NOT NULL UNIQUE,
  scheduled_for    timestamptz NOT NULL DEFAULT now(),
  started_at       timestamptz,
  finished_at      timestamptz,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."tags" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "color" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."taxes" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "rate" numeric(6,4) NOT NULL,
    "type" "text" DEFAULT 'sales'::"text" NOT NULL,
    "is_compound" boolean DEFAULT false NOT NULL,
    "is_enabled" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.taxonomy_category_bridge (
  old_category_id   bigint PRIMARY KEY,
  taxonomy_node_id  uuid NOT NULL,
  method            text NOT NULL,
  created_at        timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."taxonomy_nodes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "parent_id" "uuid",
    "animal_id" "uuid",
    "node_type" "text" NOT NULL,
    "name" "text" NOT NULL,
    "display_name" "text",
    "slug" "text" NOT NULL,
    "path" "text" NOT NULL,
    "depth" smallint NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_associated" boolean DEFAULT false NOT NULL,
    "is_featured" boolean DEFAULT false NOT NULL,
    "is_gated" boolean DEFAULT false NOT NULL,
    "source_text" "text",
    "status" "text" DEFAULT 'published'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "pets" "text"[],
    "product_count" integer DEFAULT 0,
    CONSTRAINT "taxonomy_nodes_node_type_check" CHECK (("node_type" = ANY (ARRAY['animal'::"text", 'department'::"text", 'subcategory'::"text", 'category'::"text"]))),
    CONSTRAINT "taxonomy_nodes_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'published'::"text", 'archived'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."tenant_locations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "address" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "timezone" "text" DEFAULT 'America/Chicago'::"text" NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."tenant_memberships" (
    "tenant_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "role" "text" DEFAULT 'staff'::"text" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "id" "uuid" DEFAULT "gen_random_uuid"(),
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_active_at" timestamp with time zone,
    "mfa_enabled" boolean DEFAULT false NOT NULL,
    "mfa_method" "text",
    "mfa_enrolled_at" timestamp with time zone,
    "mfa_reset_requested_at" timestamp with time zone,
    "mfa_reset_by" "uuid",
    "invited_by" "uuid",
    "invited_email" "text",
    "invite_token_hash" "text",
    "invite_sent_at" timestamp with time zone,
    "invite_expires_at" timestamp with time zone,
    "invite_accepted_at" timestamp with time zone,
    CONSTRAINT "tenant_memberships_mfa_method_check" CHECK ((("mfa_method" IS NULL) OR ("mfa_method" = ANY (ARRAY['totp'::"text", 'sms'::"text", 'email'::"text", 'webauthn'::"text"])))),
    CONSTRAINT "tenant_memberships_role_check" CHECK (("role" = ANY (ARRAY['owner'::"text", 'admin'::"text", 'manager'::"text", 'staff'::"text", 'viewer'::"text", 'groomer'::"text", 'front_desk'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.tenant_printer_settings (
  tenant_id          uuid PRIMARY KEY,
  receipt_paper      text    NOT NULL DEFAULT '80mm',
  receipt_auto_print boolean NOT NULL DEFAULT true,
  label_paper        text    NOT NULL DEFAULT '4x6',
  label_auto_print   boolean NOT NULL DEFAULT true,
  document_paper     text    NOT NULL DEFAULT 'letter',
  document_auto_print boolean NOT NULL DEFAULT true,
  updated_at         timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.tenant_wordpress_connections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL UNIQUE REFERENCES public.tenants(id) ON DELETE CASCADE,
  site_url text NOT NULL,
  username text NOT NULL,
  password_ciphertext text NOT NULL,
  status text NOT NULL DEFAULT 'connected' CHECK (status IN ('connected', 'error', 'disconnected')),
  site_name text,
  wp_user_name text,
  wp_user_slug text,
  wp_roles jsonb,
  last_verified_at timestamptz,
  last_error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."testimonials" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "quote" "text" NOT NULL,
    "author" "text",
    "rating" integer DEFAULT 5,
    "visible" boolean DEFAULT true,
    "order" integer DEFAULT 0,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL
);

create table if not exists public.user_notifications (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  user_id uuid not null,
  notification_type text not null,
  title text not null,
  body text,
  priority text not null default 'normal',
  is_read boolean not null default false,
  action_url text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS "public"."vendors" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "code" "text" NOT NULL,
    "contact_name" "text",
    "email" "text",
    "phone" "text",
    "payment_terms" "text" DEFAULT 'NET30'::"text" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "vendors_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'inactive'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_account_dimension_rules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "account_id" "uuid" NOT NULL,
    "dimension_id" "uuid" NOT NULL,
    "is_required" boolean DEFAULT false NOT NULL,
    "allowed_values" "jsonb"
);

CREATE TABLE IF NOT EXISTS "public"."acct_allocations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "allocation_type" "text" DEFAULT 'percentage'::"text" NOT NULL,
    "source_account_id" "uuid" NOT NULL,
    "driver_dimension_id" "uuid",
    "effective_from" "date" NOT NULL,
    "effective_to" "date",
    "active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_ap_purchase_orders" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "vendor_id" "uuid" NOT NULL,
    "po_number" "text" NOT NULL,
    "order_date" "date" NOT NULL,
    "expected_date" "date",
    "currency" character(3) NOT NULL,
    "subtotal" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "total" numeric(24,6) DEFAULT 0 NOT NULL,
    "status" "public"."acct_document_status" DEFAULT 'draft'::"public"."acct_document_status" NOT NULL,
    "approved_by" "uuid"
);

CREATE TABLE IF NOT EXISTS "public"."acct_books" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "book_type" "text" DEFAULT 'primary'::"text" NOT NULL,
    "accounting_basis" "text" DEFAULT 'accrual'::"text" NOT NULL,
    "currency" character(3) NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL,
    "is_adjustment_book" boolean DEFAULT false NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_budget_versions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "fiscal_year" integer NOT NULL,
    "version_no" integer DEFAULT 1 NOT NULL,
    "scenario" "text" DEFAULT 'budget'::"text" NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "currency" character(3) NOT NULL,
    "approved_by" "uuid",
    "approved_at" timestamp with time zone,
    CONSTRAINT "acct_budget_versions_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'under_review'::"text", 'approved'::"text", 'active'::"text", 'locked'::"text", 'archived'::"text", 'rejected'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_consolidation_members" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "consolidation_group_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "ownership_percent" numeric(9,6) DEFAULT 100 NOT NULL,
    "consolidation_percent" numeric(9,6) DEFAULT 100 NOT NULL,
    "effective_from" "date" NOT NULL,
    "effective_to" "date"
);

CREATE TABLE IF NOT EXISTS "public"."acct_consolidation_runs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "consolidation_group_id" "uuid" NOT NULL,
    "period_id" "uuid" NOT NULL,
    "status" "public"."acct_posting_status" DEFAULT 'draft'::"public"."acct_posting_status" NOT NULL,
    "reporting_currency" character(3) NOT NULL,
    "fx_adjustment" numeric(24,6) DEFAULT 0 NOT NULL,
    "elimination_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "journal_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_dimension_values" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "dimension_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "parent_value_id" "uuid",
    "is_active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_estimate_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "estimate_id" "uuid" NOT NULL,
    "line_number" integer DEFAULT 1 NOT NULL,
    "service_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(12,3) DEFAULT 1 NOT NULL,
    "unit_price" numeric(14,4) DEFAULT 0 NOT NULL,
    "discount_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "tax_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "line_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_estimate_lines_line_number_check" CHECK (("line_number" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."acct_expense_reports" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "employee_id" "text",
    "report_number" "text" NOT NULL,
    "report_date" "date" NOT NULL,
    "currency" character(3) NOT NULL,
    "total_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "status" "public"."acct_document_status" DEFAULT 'draft'::"public"."acct_document_status" NOT NULL,
    "submitted_at" timestamp with time zone,
    "approved_at" timestamp with time zone,
    "posted_journal_id" "uuid"
);

CREATE TABLE IF NOT EXISTS "public"."acct_fixed_assets" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "asset_class_id" "uuid" NOT NULL,
    "asset_number" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "acquisition_date" "date" NOT NULL,
    "placed_in_service_date" "date",
    "original_cost" numeric(24,6) DEFAULT 0 NOT NULL,
    "residual_value" numeric(24,6) DEFAULT 0 NOT NULL,
    "accumulated_depreciation" numeric(24,6) DEFAULT 0 NOT NULL,
    "useful_life_months" integer,
    "status" "public"."acct_asset_status" DEFAULT 'draft'::"public"."acct_asset_status" NOT NULL,
    "location" "text",
    "serial_number" "text",
    "disposal_date" "date",
    "disposal_proceeds" numeric(24,6),
    "disposal_gain_loss" numeric(24,6),
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_intercompany_partners" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "from_entity_id" "uuid" NOT NULL,
    "to_entity_id" "uuid" NOT NULL,
    "due_from_account_id" "uuid" NOT NULL,
    "due_to_account_id" "uuid" NOT NULL,
    "markup_percent" numeric(12,8) DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_intercompany_transactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "from_entity_id" "uuid" NOT NULL,
    "to_entity_id" "uuid" NOT NULL,
    "transaction_date" "date" NOT NULL,
    "currency" character(3) NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "description" "text",
    "source_type" "text",
    "source_id" "text",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "from_journal_id" "uuid",
    "to_journal_id" "uuid",
    "elimination_required" boolean DEFAULT true NOT NULL,
    CONSTRAINT "acct_intercompany_transactions_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'pending'::"text", 'matched'::"text", 'posted'::"text", 'eliminated'::"text", 'disputed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_leases" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "lease_number" "text" NOT NULL,
    "counterparty_name" "text" NOT NULL,
    "commencement_date" "date" NOT NULL,
    "end_date" "date" NOT NULL,
    "currency" character(3) NOT NULL,
    "payment_frequency" "text" DEFAULT 'monthly'::"text" NOT NULL,
    "initial_direct_cost" numeric(24,6) DEFAULT 0 NOT NULL,
    "lease_incentive" numeric(24,6) DEFAULT 0 NOT NULL,
    "discount_rate" numeric(18,12) DEFAULT 0 NOT NULL,
    "right_of_use_asset" numeric(24,6) DEFAULT 0 NOT NULL,
    "lease_liability" numeric(24,6) DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    CONSTRAINT "acct_leases_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'active'::"text", 'expired'::"text", 'terminated'::"text", 'renewed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_payroll_runs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "pay_period_id" "uuid" NOT NULL,
    "run_number" "text" NOT NULL,
    "run_type" "text" DEFAULT 'regular'::"text" NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "gross_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "net_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "employee_tax_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "employer_tax_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "deduction_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "commission_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "employee_count" integer DEFAULT 0 NOT NULL,
    "provider" "text",
    "provider_reference" "text",
    "gl_journal_entry_id" "uuid",
    "approved_by" "uuid",
    "approved_at" timestamp with time zone,
    "processed_at" timestamp with time zone,
    "error_message" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_payroll_runs_employee_count_check" CHECK (("employee_count" >= 0)),
    CONSTRAINT "acct_payroll_runs_run_type_check" CHECK (("run_type" = ANY (ARRAY['regular'::"text", 'off_cycle'::"text", 'bonus'::"text", 'correction'::"text", 'final'::"text"]))),
    CONSTRAINT "acct_payroll_runs_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'calculating'::"text", 'review'::"text", 'approved'::"text", 'submitted'::"text", 'paid'::"text", 'failed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_reconciliation_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "reconciliation_id" "uuid" NOT NULL,
    "bank_transaction_id" "uuid",
    "journal_line_id" "uuid",
    "item_type" "text" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "status" "text" DEFAULT 'unresolved'::"text" NOT NULL,
    "notes" "text",
    CONSTRAINT "acct_reconciliation_items_status_allowed" CHECK (("status" = ANY (ARRAY['unmatched'::"text", 'matched'::"text", 'partially_matched'::"text", 'ignored'::"text", 'disputed'::"text", 'resolved'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_recurring_invoice_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "recurring_invoice_id" "uuid" NOT NULL,
    "line_number" integer DEFAULT 1 NOT NULL,
    "service_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(12,3) DEFAULT 1 NOT NULL,
    "unit_price" numeric(14,4) DEFAULT 0 NOT NULL,
    "tax_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "line_total" numeric(14,2) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_recurring_invoice_lines_line_number_check" CHECK (("line_number" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."acct_revenue_contracts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "contract_number" "text" NOT NULL,
    "contract_date" "date" NOT NULL,
    "start_date" "date",
    "end_date" "date",
    "currency" character(3) NOT NULL,
    "total_transaction_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_revenue_contracts_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'active'::"text", 'fulfilled'::"text", 'modified'::"text", 'cancelled'::"text", 'expired'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_tax_codes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "jurisdiction_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "tax_type" "public"."acct_tax_type" NOT NULL,
    "rate" numeric(12,8) DEFAULT 0 NOT NULL,
    "recoverable_percent" numeric(9,6) DEFAULT 0 NOT NULL,
    "payable_account_id" "uuid",
    "receivable_account_id" "uuid",
    "effective_from" "date" NOT NULL,
    "effective_to" "date",
    "is_compound" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_workflow_instances" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "workflow_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "entity_id" "text" NOT NULL,
    "status" "public"."acct_workflow_status" DEFAULT 'pending'::"public"."acct_workflow_status" NOT NULL,
    "current_step" integer DEFAULT 1 NOT NULL,
    "started_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.ad_account_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  role text NOT NULL,
  permissions jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_account_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  kind text NOT NULL CHECK (kind IN ('marketing', 'branding')),
  settings jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE (account_id, kind)
);

CREATE TABLE IF NOT EXISTS public.ad_account_verifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  kind text NOT NULL DEFAULT 'business',
  status text NOT NULL DEFAULT 'pending',
  documents jsonb DEFAULT '[]'::jsonb,
  notes text,
  reviewed_by uuid,
  reviewed_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_automations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid REFERENCES public.organizations(id) ON DELETE CASCADE,
  account_id uuid REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  name text NOT NULL,
  trigger_config jsonb NOT NULL DEFAULT '{}'::jsonb,
  action_config jsonb NOT NULL DEFAULT '{}'::jsonb,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE public.ad_campaigns (
    id                        BIGSERIAL PRIMARY KEY,

    advertiser_id             BIGINT NOT NULL
        REFERENCES public.ad_advertisers(id),

    tier_id                   SMALLINT NOT NULL
        REFERENCES public.ad_tiers(id),

    name                      VARCHAR(200) NOT NULL,

    status                    VARCHAR(20) NOT NULL DEFAULT 'draft',

    special_category          TEXT,

    category_match_mode       VARCHAR(20) NOT NULL DEFAULT 'exact',

    starts_at                 TIMESTAMPTZ NOT NULL,
    ends_at                   TIMESTAMPTZ NOT NULL,

    daily_budget_cents        BIGINT NOT NULL DEFAULT 0,
    lifetime_budget_cents     BIGINT NOT NULL DEFAULT 0,

    lifetime_spend_millicents BIGINT NOT NULL DEFAULT 0,
    lifetime_spend_cents      BIGINT GENERATED ALWAYS AS
        (lifetime_spend_millicents / 1000) STORED,

    created_at                TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at                TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT ad_campaigns_status_chk
        CHECK (status IN ('draft','scheduled','preflight','approved',
                          'active','paused','ended')),
    CONSTRAINT ad_campaigns_match_mode_chk
        CHECK (category_match_mode IN ('exact','descendants')),
    CHECK (ends_at > starts_at),
    CHECK (daily_budget_cents >= 0),
    CHECK (lifetime_budget_cents >= 0),
    CHECK (lifetime_spend_millicents >= 0)
);

CREATE TABLE IF NOT EXISTS public.ad_catalog_feeds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  name text NOT NULL,
  source text NOT NULL DEFAULT 'commerce_catalog',
  status text DEFAULT 'active',
  item_count integer DEFAULT 0,
  last_sync_at timestamptz,
  settings jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_inventory_forecasts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  placement_id uuid NOT NULL REFERENCES public.ad_placements(id) ON DELETE CASCADE,
  date date NOT NULL,
  projected_impressions integer DEFAULT 0,
  booked_impressions integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  UNIQUE (placement_id, date)
);

CREATE TABLE IF NOT EXISTS public.ad_marketplace_listings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  placement_keys text[],
  price_model text DEFAULT 'cpm',
  floor_price double precision,
  status text DEFAULT 'draft',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  user_id uuid,
  type text NOT NULL DEFAULT 'info',
  title text NOT NULL,
  body text,
  read_at timestamptz,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_payment_methods (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  provider text NOT NULL DEFAULT 'stripe',
  provider_ref text,
  method_type text NOT NULL DEFAULT 'card',
  brand text,
  last4 text,
  is_default boolean DEFAULT false,
  status text DEFAULT 'active',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE public.ad_rate_card_items (
    id            BIGSERIAL PRIMARY KEY,

    rate_card_id  SMALLINT NOT NULL
        REFERENCES public.ad_rate_cards(id),

    tier_id       SMALLINT NOT NULL
        REFERENCES public.ad_tiers(id),

    placement_id  SMALLINT NOT NULL
        REFERENCES public.ad_placements(id),

    cpm_cents     INTEGER NOT NULL,

    active        BOOLEAN NOT NULL DEFAULT true,

    CHECK (cpm_cents >= 0),
    UNIQUE (rate_card_id, tier_id, placement_id)
);

CREATE TABLE IF NOT EXISTS public.ad_team_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  user_id uuid,
  invited_email text,
  role text NOT NULL DEFAULT 'member',
  status text NOT NULL DEFAULT 'invited',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_ab_assignments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  test_id uuid NOT NULL REFERENCES public.ai_ab_tests(id) ON DELETE CASCADE,
  subject_key text NOT NULL,
  variant text NOT NULL CHECK (variant IN ('control','variant')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."attribute_values" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "attribute_id" "uuid" NOT NULL,
    "value" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."brand_placements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "brand_id" "uuid" NOT NULL,
    "node_id" "uuid" NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "published_at" timestamp with time zone,
    "unpublished_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "brand_placements_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'published'::"text", 'unpublished'::"text"])))
);

create table if not exists public.capabilities (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.onboarding_cases(id) on delete cascade,
  capability text not null,
  jurisdiction text not null,
  status text not null default 'UNVERIFIED',
  license_no text,
  expires_at timestamptz,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (case_id, capability, jurisdiction)
);

CREATE TABLE IF NOT EXISTS "public"."chart_of_accounts" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "type" "public"."account_type" NOT NULL,
    "subtype" "text",
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "description" "text",
    "is_system" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "opening_balance" numeric(18,4) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."cms_banners" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "banner_type" "text" DEFAULT 'hero'::"text" NOT NULL,
    "headline" "text",
    "subheadline" "text",
    "body" "text",
    "image_url" "text",
    "mobile_image_url" "text",
    "cta_label" "text",
    "cta_url" "text",
    "background_color" "text",
    "text_color" "text",
    "placement" "text" DEFAULT 'home'::"text" NOT NULL,
    "target_page_id" "uuid",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "starts_at" timestamp with time zone,
    "ends_at" timestamp with time zone,
    "dismissible" boolean DEFAULT false NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_banners_banner_type_check" CHECK (("banner_type" = ANY (ARRAY['hero'::"text", 'promo_bar'::"text", 'popup'::"text", 'inline'::"text", 'footer'::"text", 'alert'::"text"]))),
    CONSTRAINT "cms_banners_check" CHECK ((("ends_at" IS NULL) OR ("starts_at" IS NULL) OR ("ends_at" > "starts_at"))),
    CONSTRAINT "cms_banners_placement_check" CHECK (("placement" = ANY (ARRAY['home'::"text", 'all_pages'::"text", 'services'::"text", 'booking'::"text", 'portal'::"text", 'custom'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."cms_galleries" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "description" "text",
    "gallery_type" "text" DEFAULT 'before_after'::"text" NOT NULL,
    "page_id" "uuid",
    "is_published" boolean DEFAULT false NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_galleries_gallery_type_check" CHECK (("gallery_type" = ANY (ARRAY['before_after'::"text", 'portfolio'::"text", 'facility'::"text", 'team'::"text", 'general'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."cms_navigation" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "menu_key" "text" DEFAULT 'primary'::"text" NOT NULL,
    "label" "text" NOT NULL,
    "url" "text",
    "page_id" "uuid",
    "parent_id" "uuid",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "opens_new_tab" boolean DEFAULT false NOT NULL,
    "icon" "text",
    "visibility" "text" DEFAULT 'public'::"text" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_navigation_check" CHECK ((("url" IS NOT NULL) OR ("page_id" IS NOT NULL))),
    CONSTRAINT "cms_navigation_menu_key_check" CHECK (("menu_key" = ANY (ARRAY['primary'::"text", 'footer'::"text", 'mobile'::"text", 'utility'::"text", 'portal'::"text"]))),
    CONSTRAINT "cms_navigation_visibility_check" CHECK (("visibility" = ANY (ARRAY['public'::"text", 'authenticated'::"text", 'staff_only'::"text", 'hidden'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."cms_page_revisions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "page_id" "uuid" NOT NULL,
    "version" integer NOT NULL,
    "title" "text" NOT NULL,
    "body" "text",
    "blocks" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "change_note" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_page_revisions_version_check" CHECK (("version" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."cms_policy_acceptances" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "page_id" "uuid" NOT NULL,
    "page_version" integer NOT NULL,
    "customer_id" "uuid",
    "user_id" "uuid",
    "accepted_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "ip_address" "inet",
    "user_agent" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_policy_acceptances_check" CHECK ((("customer_id" IS NOT NULL) OR ("user_id" IS NOT NULL))),
    CONSTRAINT "cms_policy_acceptances_page_version_check" CHECK (("page_version" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."cms_seo" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "page_id" "uuid",
    "scope" "text" DEFAULT 'page'::"text" NOT NULL,
    "meta_title" "text",
    "meta_description" "text",
    "meta_keywords" "text"[],
    "canonical_url" "text",
    "og_title" "text",
    "og_description" "text",
    "og_image_url" "text",
    "twitter_card" "text",
    "robots_index" boolean DEFAULT true NOT NULL,
    "robots_follow" boolean DEFAULT true NOT NULL,
    "structured_data" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "sitemap_priority" numeric(2,1),
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_seo_check" CHECK (((("scope" = 'page'::"text") AND ("page_id" IS NOT NULL)) OR (("scope" = 'site_default'::"text") AND ("page_id" IS NULL)))),
    CONSTRAINT "cms_seo_scope_check" CHECK (("scope" = ANY (ARRAY['page'::"text", 'site_default'::"text"]))),
    CONSTRAINT "cms_seo_sitemap_priority_check" CHECK ((("sitemap_priority" IS NULL) OR (("sitemap_priority" >= (0)::numeric) AND ("sitemap_priority" <= (1)::numeric)))),
    CONSTRAINT "cms_seo_twitter_card_check" CHECK ((("twitter_card" IS NULL) OR ("twitter_card" = ANY (ARRAY['summary'::"text", 'summary_large_image'::"text"]))))
);

CREATE TABLE IF NOT EXISTS "public"."cms_slots" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "slot_key" "text" NOT NULL,
    "page_type" "text" NOT NULL,
    "node_id" "uuid",
    "max_items" integer DEFAULT 1 NOT NULL,
    "description" "text"
);

CREATE TABLE IF NOT EXISTS "public"."commerce_branches" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_id" "uuid",
    "crm_location_id" "uuid",
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "branch_type" "text" DEFAULT 'retail'::"text" NOT NULL,
    "timezone" "text" DEFAULT 'America/Chicago'::"text" NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "address" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "phone" "text",
    "email" "text",
    "active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_channel_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "channel_id" "uuid",
    "event_type" "text" NOT NULL,
    "external_event_id" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "processed" boolean DEFAULT false NOT NULL,
    "processed_at" timestamp with time zone,
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_customer_accounts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "price_list_id" "uuid",
    "default_payment_method_id" "uuid",
    "tax_exempt" boolean DEFAULT false NOT NULL,
    "tax_exemption_number" "text",
    "credit_limit" numeric(24,6) DEFAULT 0 NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.commerce_event_consumptions (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  event_id    uuid NOT NULL REFERENCES public.commerce_outbox_events(id) ON DELETE CASCADE,
  consumer    text NOT NULL,
  status      text NOT NULL DEFAULT 'consumed'
              CHECK (status IN ('consumed', 'failed')),
  attempts    integer NOT NULL DEFAULT 1,
  last_error  text,
  detail      jsonb NOT NULL DEFAULT '{}'::jsonb,
  consumed_at timestamptz,
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (event_id, consumer)
);

CREATE TABLE IF NOT EXISTS "public"."commerce_gift_cards" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "card_number" "text" NOT NULL,
    "customer_id" "uuid",
    "purchaser_customer_id" "uuid",
    "initial_value" numeric(24,6) DEFAULT 0 NOT NULL,
    "balance" numeric(24,6) DEFAULT 0 NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "issued_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone,
    "card_format" "text" DEFAULT 'digital'::"text" NOT NULL,
    "recipient_name" "text",
    "recipient_email" "text",
    "recipient_phone" "text",
    "sender_name" "text",
    "gift_message" "text",
    "holder_customer_id" "uuid",
    "last_used_at" timestamp with time zone,
    "delivered_at" timestamp with time zone,
    "reminder_sent_at" timestamp with time zone,
    "converted_store_credit_id" "uuid",
    "replaced_by_id" "uuid",
    "replaced_reason" "text",
    CONSTRAINT "commerce_gift_cards_card_format_check" CHECK (("card_format" = ANY (ARRAY['digital'::"text", 'physical'::"text"]))),
    CONSTRAINT "commerce_gift_cards_status_allowed" CHECK (("status" = ANY (ARRAY['active'::"text", 'redeemed'::"text", 'partially_redeemed'::"text", 'expired'::"text", 'cancelled'::"text", 'replaced'::"text", 'converted'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_order_channel_refs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "channel_id" "uuid" NOT NULL,
    "erp_order_id" "uuid" NOT NULL,
    "external_order_id" "text" NOT NULL,
    "external_status" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "imported_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_synced_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."commerce_promotions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "promotion_type" "text" NOT NULL,
    "value" numeric(24,6),
    "minimum_subtotal" numeric(24,6),
    "maximum_discount" numeric(24,6),
    "start_at" timestamp with time zone,
    "end_at" timestamp with time zone,
    "usage_limit" integer,
    "usage_count" integer DEFAULT 0 NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "rules" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "actions" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_commission_rules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "plan_id" "uuid" NOT NULL,
    "service_id" "uuid",
    "service_category" "text",
    "rate_percent" numeric(6,3),
    "flat_amount" numeric(12,2),
    "is_excluded" boolean DEFAULT false NOT NULL,
    "priority" integer DEFAULT 100 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_commission_rules_check" CHECK ((("service_id" IS NOT NULL) OR ("service_category" IS NOT NULL))),
    CONSTRAINT "crm_commission_rules_check1" CHECK (("is_excluded" OR ("rate_percent" IS NOT NULL) OR ("flat_amount" IS NOT NULL))),
    CONSTRAINT "crm_commission_rules_flat_amount_check" CHECK ((("flat_amount" IS NULL) OR ("flat_amount" >= (0)::numeric))),
    CONSTRAINT "crm_commission_rules_rate_percent_check" CHECK ((("rate_percent" IS NULL) OR (("rate_percent" >= (0)::numeric) AND ("rate_percent" <= (100)::numeric))))
);

CREATE TABLE IF NOT EXISTS "public"."crm_commission_tiers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "plan_id" "uuid" NOT NULL,
    "tier_order" integer NOT NULL,
    "min_revenue" numeric(14,2) DEFAULT 0 NOT NULL,
    "max_revenue" numeric(14,2),
    "rate_percent" numeric(6,3) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_commission_tiers_check" CHECK ((("max_revenue" IS NULL) OR ("max_revenue" > "min_revenue"))),
    CONSTRAINT "crm_commission_tiers_min_revenue_check" CHECK (("min_revenue" >= (0)::numeric)),
    CONSTRAINT "crm_commission_tiers_rate_percent_check" CHECK ((("rate_percent" >= (0)::numeric) AND ("rate_percent" <= (100)::numeric))),
    CONSTRAINT "crm_commission_tiers_tier_order_check" CHECK (("tier_order" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."crm_document_types" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "category" "text" NOT NULL,
    "required_for_booking" boolean DEFAULT false NOT NULL,
    "requires_signature" boolean DEFAULT false NOT NULL,
    "expiration_days" integer,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "body_template" "text",
    "body_format" "text" DEFAULT 'richtext'::"text" NOT NULL,
    "version" integer DEFAULT 1 NOT NULL,
    "effective_date" "date",
    "cms_page_id" "uuid",
    CONSTRAINT "crm_document_types_body_format_check" CHECK (("body_format" = ANY (ARRAY['richtext'::"text", 'markdown'::"text", 'html'::"text", 'pdf_url'::"text"]))),
    CONSTRAINT "crm_document_types_category_check" CHECK (("category" = ANY (ARRAY['waiver'::"text", 'intake'::"text", 'vaccination'::"text", 'agreement'::"text", 'authorization'::"text", 'other'::"text"]))),
    CONSTRAINT "crm_document_types_version_check" CHECK (("version" >= 1))
);

CREATE TABLE IF NOT EXISTS "public"."crm_holiday_blackouts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "location_id" "uuid",
    "name" "text" NOT NULL,
    "blackout_date" "date" NOT NULL,
    "end_date" "date",
    "blackout_type" "text" DEFAULT 'holiday'::"text" NOT NULL,
    "is_closed_all_day" boolean DEFAULT true NOT NULL,
    "opens_at" time without time zone,
    "closes_at" time without time zone,
    "blocks_online_booking" boolean DEFAULT true NOT NULL,
    "recurs_annually" boolean DEFAULT false NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_holiday_blackouts_blackout_type_check" CHECK (("blackout_type" = ANY (ARRAY['holiday'::"text", 'maintenance'::"text", 'training'::"text", 'weather'::"text", 'private_event'::"text", 'other'::"text"]))),
    CONSTRAINT "crm_holiday_blackouts_check" CHECK ((("end_date" IS NULL) OR ("end_date" >= "blackout_date")))
);

CREATE TABLE IF NOT EXISTS "public"."crm_operating_hours" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "location_id" "uuid",
    "day_of_week" smallint NOT NULL,
    "opens_at" time without time zone,
    "closes_at" time without time zone,
    "is_closed" boolean DEFAULT false NOT NULL,
    "accepts_online_booking" boolean DEFAULT true NOT NULL,
    "last_booking_at" time without time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_operating_hours_check" CHECK (("is_closed" OR (("opens_at" IS NOT NULL) AND ("closes_at" IS NOT NULL) AND ("closes_at" > "opens_at")))),
    CONSTRAINT "crm_operating_hours_day_of_week_check" CHECK ((("day_of_week" >= 0) AND ("day_of_week" <= 6)))
);

CREATE TABLE IF NOT EXISTS "public"."crm_pricing_rules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "rule_type" "text" NOT NULL,
    "service_id" "uuid",
    "service_category" "text",
    "match_key" "text",
    "min_value" numeric(12,3),
    "max_value" numeric(12,3),
    "adjustment_type" "text" DEFAULT 'fixed_price'::"text" NOT NULL,
    "adjustment_value" numeric(12,3) DEFAULT 0 NOT NULL,
    "priority" integer DEFAULT 100 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "effective_from" "date",
    "effective_to" "date",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_pricing_rules_adjustment_type_check" CHECK (("adjustment_type" = ANY (ARRAY['fixed_price'::"text", 'add_amount'::"text", 'multiply_percent'::"text", 'add_minutes'::"text"]))),
    CONSTRAINT "crm_pricing_rules_check" CHECK ((("max_value" IS NULL) OR ("min_value" IS NULL) OR ("max_value" >= "min_value"))),
    CONSTRAINT "crm_pricing_rules_check1" CHECK ((("effective_to" IS NULL) OR ("effective_from" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "crm_pricing_rules_rule_type_check" CHECK (("rule_type" = ANY (ARRAY['breed_size'::"text", 'weight_band'::"text", 'coat_type'::"text", 'behavior'::"text", 'duration'::"text", 'location'::"text", 'day_of_week'::"text", 'time_of_day'::"text", 'tier'::"text", 'custom'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_rebooking_recommendations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "pet_id" "uuid",
    "last_appointment_id" "uuid",
    "recommended_service_id" "uuid",
    "recommended_date" "date",
    "reason" "text",
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "snoozed_until" "date",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_rebooking_recommendations_status_check" CHECK (("status" = ANY (ARRAY['open'::"text", 'booked'::"text", 'link_sent'::"text", 'campaign_added'::"text", 'snoozed'::"text", 'dismissed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_service_location_availability" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "service_id" "uuid" NOT NULL,
    "location_id" "uuid" NOT NULL,
    "duration_minutes" integer,
    "price" numeric(18,4),
    "is_active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_service_package_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "package_id" "uuid" NOT NULL,
    "service_id" "uuid" NOT NULL,
    "quantity" integer DEFAULT 1 NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_service_package_items_quantity_check" CHECK (("quantity" > 0))
);

CREATE TABLE IF NOT EXISTS "public"."crm_shift_templates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "location_id" "uuid",
    "day_of_week" smallint NOT NULL,
    "starts_at" time without time zone NOT NULL,
    "ends_at" time without time zone NOT NULL,
    "break_minutes" integer DEFAULT 0 NOT NULL,
    "role" "text",
    "required_headcount" integer DEFAULT 1 NOT NULL,
    "color_label" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "effective_from" "date" DEFAULT CURRENT_DATE NOT NULL,
    "effective_to" "date",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_shift_templates_break_minutes_check" CHECK (("break_minutes" >= 0)),
    CONSTRAINT "crm_shift_templates_check" CHECK (("ends_at" > "starts_at")),
    CONSTRAINT "crm_shift_templates_check1" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "crm_shift_templates_day_of_week_check" CHECK ((("day_of_week" >= 0) AND ("day_of_week" <= 6))),
    CONSTRAINT "crm_shift_templates_required_headcount_check" CHECK (("required_headcount" >= 0))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "user_id" "uuid",
    "display_name" "text" NOT NULL,
    "first_name" "text",
    "last_name" "text",
    "email" "text",
    "phone" "text",
    "role" "text" DEFAULT 'staff'::"text" NOT NULL,
    "is_groomer" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "default_location_id" "uuid",
    "color_label" "text",
    "hire_date" "date",
    "termination_date" "date",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "image_url" "text",
    "bio" "text",
    "service_specialties" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "certifications" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "show_on_website" boolean DEFAULT false NOT NULL,
    "max_daily_appointments" integer,
    CONSTRAINT "crm_staff_max_daily_appointments_check" CHECK ((("max_daily_appointments" IS NULL) OR ("max_daily_appointments" > 0)))
);

CREATE TABLE IF NOT EXISTS "public"."crm_surcharges" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "surcharge_type" "text" NOT NULL,
    "calc_method" "text" DEFAULT 'flat_amount'::"text" NOT NULL,
    "amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "percent" numeric(6,3),
    "auto_apply" boolean DEFAULT false NOT NULL,
    "requires_approval" boolean DEFAULT false NOT NULL,
    "taxable" boolean DEFAULT true NOT NULL,
    "commissionable" boolean DEFAULT true NOT NULL,
    "applies_to_service_id" "uuid",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_surcharges_amount_check" CHECK (("amount" >= (0)::numeric)),
    CONSTRAINT "crm_surcharges_calc_method_check" CHECK (("calc_method" = ANY (ARRAY['flat_amount'::"text", 'percent_of_service'::"text", 'per_minute'::"text"]))),
    CONSTRAINT "crm_surcharges_percent_check" CHECK ((("percent" IS NULL) OR (("percent" >= (0)::numeric) AND ("percent" <= (100)::numeric)))),
    CONSTRAINT "crm_surcharges_surcharge_type_check" CHECK (("surcharge_type" = ANY (ARRAY['weekend'::"text", 'holiday'::"text", 'severe_matting'::"text", 'senior_pet'::"text", 'aggressive_pet'::"text", 'late_pickup'::"text", 'no_show'::"text", 'express'::"text", 'de_shedding'::"text", 'flea_treatment'::"text", 'special_handling'::"text", 'travel'::"text", 'other'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.dropship_pipe_attempts (
  attempt_key        text PRIMARY KEY,
  supplier_order_id  uuid NOT NULL REFERENCES public.commerce_supplier_orders(id),
  tenant_id          uuid NOT NULL,
  order_id           text NOT NULL,
  supplier_id        text NOT NULL,
  state              text NOT NULL DEFAULT 'pending'
                     CHECK (state IN ('pending','placing','placed','dry_run',
                                      'unknown_outcome','reconciled','failed','blocked')),
  mapped_payload     jsonb,
  supplier_order_ref text,
  last_error         text,
  attempts           int  NOT NULL DEFAULT 0,
  claimed_at         timestamptz,
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."erp_pick_tasks" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "wave_id" "uuid",
    "fulfillment_id" "uuid" NOT NULL,
    "warehouse_id" "uuid" NOT NULL,
    "assigned_to" "uuid",
    "status" "public"."erp_pick_status" DEFAULT 'pending'::"public"."erp_pick_status" NOT NULL,
    "priority" integer DEFAULT 0 NOT NULL,
    "started_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_products" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "category_id" "uuid",
    "source_product_id" "text",
    "product_type" "text" DEFAULT 'physical'::"text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "brand" "text",
    "is_inventory_item" boolean DEFAULT true NOT NULL,
    "is_sellable" boolean DEFAULT true NOT NULL,
    "is_purchasable" boolean DEFAULT true NOT NULL,
    "track_lots" boolean DEFAULT false NOT NULL,
    "track_serial_numbers" boolean DEFAULT false NOT NULL,
    "track_expiration" boolean DEFAULT false NOT NULL,
    "base_uom" "text" DEFAULT 'EA'::"text" NOT NULL,
    "standard_cost" numeric(18,6) DEFAULT 0 NOT NULL,
    "default_unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "reorder_point" numeric(18,4) DEFAULT 0 NOT NULL,
    "safety_stock" numeric(18,4) DEFAULT 0 NOT NULL,
    "maximum_stock" numeric(18,4),
    "lead_time_days" integer DEFAULT 0 NOT NULL,
    "minimum_order_quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "order_multiple" numeric(18,4) DEFAULT 1 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_shipping_methods" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "carrier_id" "uuid",
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "service_level" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."faqs" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "question" "text" NOT NULL,
    "answer" "text" NOT NULL,
    "order" integer DEFAULT 0,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "tenant_id" "uuid" NOT NULL,
    "node_id" "uuid",
    "slug" "text",
    "is_published" boolean DEFAULT true,
    "display_order" integer DEFAULT 0
);

create table if not exists public.fsm_child_instances (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.onboarding_cases(id) on delete cascade,
  child_key text not null,
  machine text not null,
  current_state text not null,
  return_state text,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (case_id, child_key)
);

CREATE TABLE IF NOT EXISTS "public"."journal_entries" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entry_date" "date" NOT NULL,
    "reference" "text",
    "memo" "text",
    "source" "text" DEFAULT 'manual'::"text" NOT NULL,
    "source_id" "text",
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "exchange_rate" numeric(18,8) DEFAULT 1.0 NOT NULL,
    "posted" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "created_by" "uuid"
);

create table if not exists public.jurisdiction_rules (
  type text not null,
  jurisdiction text not null,
  age_of_majority integer not null default 18,
  telemedicine_eligible boolean,
  required_documents jsonb not null default '[]'::jsonb,
  eligibility jsonb not null default '{}'::jsonb,
  majority_source_url text,
  source_url text,
  effective_date date,
  checked_at timestamptz,
  primary key (type, jurisdiction)
);

CREATE TABLE IF NOT EXISTS "public"."locations" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" DEFAULT '00000000-0000-0000-0000-000000000001'::"uuid",
    "name" "text" NOT NULL,
    "type" "text" DEFAULT 'Main Location'::"text",
    "address" "text",
    "city" "text",
    "state" "text",
    "zip" "text",
    "phone" "text",
    "email" "text",
    "manager" "text",
    "status" "text" DEFAULT 'Active'::"text",
    "station_count" integer DEFAULT 4,
    "operating_hours" "text" DEFAULT 'Mon-Sat: 8:00 AM – 6:00 PM'::"text",
    "is_default" boolean DEFAULT false,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "seller_id" "uuid",
    "location_type" "text",
    "slug" "text",
    "address_line1" "text",
    "address_line2" "text",
    "region" "text",
    "postal_code" "text",
    "country" character(2) DEFAULT 'US'::"bpchar",
    "latitude" numeric(9,6),
    "longitude" numeric(9,6),
    "timezone" "text" DEFAULT 'America/Chicago'::"text",
    "is_pickup_enabled" boolean DEFAULT false,
    "is_grooming_enabled" boolean DEFAULT false,
    "is_ship_from" boolean DEFAULT false
);

CREATE TABLE IF NOT EXISTS "public"."node_associations" (
    "source_node_id" "uuid" NOT NULL,
    "target_node_id" "uuid" NOT NULL,
    "reason" "text",
    "sort_order" integer DEFAULT 0 NOT NULL,
    CONSTRAINT "node_associations_check" CHECK (("source_node_id" <> "target_node_id"))
);

CREATE TABLE IF NOT EXISTS "public"."node_filters" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "node_id" "uuid" NOT NULL,
    "attribute_id" "uuid" NOT NULL,
    "sort_order" integer NOT NULL,
    "value_source" "text" NOT NULL,
    "display_type" "text" DEFAULT 'checkbox'::"text" NOT NULL,
    "ui_toggle" "text",
    "is_searchable" boolean DEFAULT false NOT NULL,
    "is_expanded_default" boolean DEFAULT false NOT NULL,
    "is_required" boolean DEFAULT false NOT NULL,
    "allow_new_values" boolean DEFAULT true NOT NULL,
    "added_by" "text" DEFAULT 'document'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "node_filters_added_by_check" CHECK (("added_by" = ANY (ARRAY['document'::"text", 'cms'::"text", 'admin'::"text"]))),
    CONSTRAINT "node_filters_display_type_check" CHECK (("display_type" = ANY (ARRAY['checkbox'::"text", 'range'::"text", 'rating'::"text", 'link'::"text"]))),
    CONSTRAINT "node_filters_ui_toggle_check" CHECK (("ui_toggle" = ANY (ARRAY['show_all'::"text", 'collapse'::"text"]))),
    CONSTRAINT "node_filters_value_source_check" CHECK (("value_source" = ANY (ARRAY['predefined'::"text", 'cms'::"text", 'computed'::"text", 'brand'::"text"])))
);

create table if not exists public.onboarding_events (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.onboarding_cases(id) on delete cascade,
  from_state text,
  to_state text not null,
  actor text not null,
  reason text,
  evidence_ref text,
  created_at timestamptz not null default now()
);

create table if not exists public.onboarding_gates (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.onboarding_cases(id) on delete cascade,
  gate_key text not null check (gate_key in (
    'G0','G1','G2','G3','G4','G5','G6','G7','G8',
    'G9','G10','G11','G12','G13','G14')),
  status text not null default 'pending' check (status in (
    'pending','in_progress','passed','failed','blocked','needs_info',
    'waived','not_applicable','pending_vendor')),
  attempts integer not null default 0,
  evidence_ref text,
  decided_by text,
  data jsonb not null default '{}'::jsonb,
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (case_id, gate_key)
);

CREATE TABLE IF NOT EXISTS public.partner_application_documents (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id       uuid,
  application_kind text NOT NULL,
  application_id  uuid,
  seller_id       uuid,
  doc_type        text,
  document_kind   text,
  document_type   text,
  wizard_step     int,
  step            int,
  file_name       text,
  filename        text,
  storage_path    text,
  storage_key     text,
  bucket          text,
  storage_bucket  text DEFAULT 'partner-documents',
  mime_type       text,
  mime_declared   text,
  mime_detected   text,
  size_bytes      bigint,
  sha256          text,
  status          text DEFAULT 'uploaded',
  verification_task_id uuid,
  created_at      timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pawzly_chat_messages (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id  uuid NOT NULL REFERENCES pawzly_chat_sessions(id) ON DELETE CASCADE,
  role        text NOT NULL CHECK (role IN ('user','assistant')),
  content     text NOT NULL,
  urgency     text,
  red_flags   jsonb,
  products    jsonb,
  triage_id   uuid,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.platform_account_subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  offer_id uuid NOT NULL,
  account_user_id uuid NOT NULL,
  account_email text NOT NULL,
  user_type text NOT NULL CHECK (user_type IN ('customer','seller','healthcare','employee')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','trialing','active','past_due','canceled','ended')),
  stripe_customer_id text,
  stripe_subscription_id text,
  stripe_checkout_session_id text,
  checkout_payload jsonb,
  cancel_payload jsonb,
  cancel_at_period_end boolean NOT NULL DEFAULT false,
  started_at timestamptz,
  current_period_end timestamptz,
  canceled_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT platform_account_subscriptions_offer_fk
    FOREIGN KEY (tenant_id, offer_id)
    REFERENCES public.platform_subscription_offers (tenant_id, id)
);

CREATE TABLE IF NOT EXISTS public.platform_capabilities (
  tenant_id uuid,
  capability_code text PRIMARY KEY,
  object_code text NOT NULL REFERENCES public.platform_objects (object_code),
  verb text NOT NULL CHECK (verb IN
    ('discover','inspect','draft','amend','transition','settle','converse',
     'publish','verify','enforce','measure','automate')),
  scope_mode text NOT NULL CHECK (scope_mode IN ('self','grant_scope','tenant','platform')),
  risk text NOT NULL CHECK (risk IN ('read','write','money','irreversible')),
  requires text[] NOT NULL DEFAULT '{}',
  reversible boolean NOT NULL DEFAULT true,
  audit text NOT NULL DEFAULT 'always',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.platform_lenses (
  tenant_id uuid,
  lens_code text PRIMARY KEY,
  object_code text NOT NULL REFERENCES public.platform_objects (object_code),
  audience text NOT NULL CHECK (audience IN
    ('owner','provider','operator','manager','platform','partner','agent')),
  surface_default text,
  transitions text[] NOT NULL DEFAULT '{}',
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."platform_vendor_identity_links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "acct_vendor_id" "uuid" NOT NULL,
    "erp_vendor_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."product_nodes" (
    "product_id" "uuid" NOT NULL,
    "node_id" "uuid" NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."promo_redemptions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "promo_id" "uuid" NOT NULL,
    "user_id" "uuid",
    "email" "text",
    "dog_id" "text",
    "booking_id" "text",
    "order_id" "text",
    "subscription_id" "text",
    "discount_cents" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."related_search_pages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "slug" "text" NOT NULL,
    "query_text" "text" NOT NULL,
    "legacy_path" "text",
    "target_node_id" "uuid",
    "filter_rule" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "legacy_traffic" integer DEFAULT 0 NOT NULL,
    "source" "text" NOT NULL,
    "lifecycle" "text" DEFAULT 'active'::"text" NOT NULL,
    "status" "text" DEFAULT 'published'::"text" NOT NULL,
    "group_name" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "related_search_pages_lifecycle_check" CHECK (("lifecycle" = ANY (ARRAY['active'::"text", 'retire_pending'::"text", 'retired'::"text"]))),
    CONSTRAINT "related_search_pages_source_check" CHECK (("source" = ANY (ARRAY['legacy_route'::"text", 'landing_related'::"text", 'manual'::"text"]))),
    CONSTRAINT "related_search_pages_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'published'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.seller_1099k_generations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  seller_id uuid NOT NULL,
  tax_year int NOT NULL CHECK (tax_year BETWEEN 2000 AND 2100),
  gross_amount numeric(14,2) NOT NULL DEFAULT 0,
  transaction_count int NOT NULL DEFAULT 0,
  basis text NOT NULL DEFAULT 'seller_orders gross (non-cancelled, non-refunded)',
  filing_status text NOT NULL DEFAULT 'not_filed' CHECK (filing_status IN ('not_filed','filed','accepted','rejected')),
  tax_document_id uuid,
  generated_by uuid,
  generated_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_ad_campaigns (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  name text NOT NULL,
  campaign_type text NOT NULL DEFAULT 'sponsored'
    CHECK (campaign_type IN ('sponsored', 'sem', 'flash')),
  status text NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'active', 'paused', 'ended')),
  budget_cents integer NOT NULL DEFAULT 0,
  spent_cents integer NOT NULL DEFAULT 0,
  starts_at timestamptz,
  ends_at timestamptz,
  listing_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_advertising_enrollments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'approved', 'declined')),
  note text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, seller_id)
);

CREATE TABLE IF NOT EXISTS "public"."seller_brand_authorizations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "seller_id" "uuid" NOT NULL,
    "brand_id" "uuid" NOT NULL,
    "authorization_type" "text" NOT NULL,
    "evidence_url" "text",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "valid_from" "date",
    "valid_until" "date",
    "reviewed_by" "text",
    "reviewed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "seller_brand_authorizations_authorization_type_check" CHECK (("authorization_type" = ANY (ARRAY['brand_owner'::"text", 'authorized_reseller'::"text", 'distributor'::"text"]))),
    CONSTRAINT "seller_brand_authorizations_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'rejected'::"text", 'expired'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."seller_category_approvals" (
    "seller_id" "uuid" NOT NULL,
    "node_id" "uuid" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "reviewed_at" timestamp with time zone,
    CONSTRAINT "seller_category_approvals_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'rejected'::"text"])))
);

create table if not exists public.seller_customer_messages (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  customer_key text not null,
  thread_id uuid,
  channel text not null default 'email',
  subject text,
  body text not null,
  status text not null default 'sent',
  created_at timestamptz not null default now()
);

create table if not exists public.seller_customer_notes (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  customer_key text not null,
  notes text not null default '',
  tags jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, seller_id, customer_key)
);

CREATE TABLE IF NOT EXISTS public.seller_data_processing (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  data_categories text[] NOT NULL DEFAULT '{}',
  purposes text,
  subprocessors text,
  retention text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, seller_id)
);

CREATE TABLE IF NOT EXISTS public.seller_dpa_acceptances (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  policy_id uuid,
  version text,
  signer_name text NOT NULL,
  signed_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_inventory_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL,
  low_stock_threshold integer NOT NULL DEFAULT 5
    CHECK (low_stock_threshold >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_live_settings (
  seller_id uuid PRIMARY KEY REFERENCES public.sellers(id) ON DELETE CASCADE,
  tenant_id uuid NOT NULL,
  video_provider text NOT NULL DEFAULT 'livekit'
    CHECK (video_provider IN ('livekit', 'webrtc', 'bitmovin')),
  stream_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.seller_live_streams (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  title text NOT NULL CHECK (btrim(title) <> ''),
  status text NOT NULL DEFAULT 'provisioning'
    CHECK (status IN ('provisioning', 'idle', 'active', 'ended')),
  mux_live_stream_id text UNIQUE,
  mux_playback_id text,
  stream_key text,
  recording_asset_id text,
  recording_playback_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  provisioned_at timestamptz,
  started_at timestamptz,
  ended_at timestamptz,
  replay_ready_at timestamptz,
  last_event_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now()
);

create table if not exists public.seller_login_activity (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  ip_address text,
  user_agent text,
  created_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS public.seller_notification_preferences (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  channel_in_portal boolean NOT NULL DEFAULT true,
  channel_email boolean NOT NULL DEFAULT true,
  channel_sms boolean NOT NULL DEFAULT false,
  event_orders boolean NOT NULL DEFAULT true,
  event_payments boolean NOT NULL DEFAULT true,
  event_governance boolean NOT NULL DEFAULT true,
  event_policies boolean NOT NULL DEFAULT true,
  event_listings boolean NOT NULL DEFAULT true,
  event_account boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_performance_alerts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL,
  kpi_key text NOT NULL,
  metric_value numeric,
  threshold numeric,
  status text NOT NULL DEFAULT 'open',
  detail jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_policy_enforcement (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL,
  policy_id uuid NOT NULL,
  stage text NOT NULL DEFAULT 'notice',
  severity text NOT NULL DEFAULT 'medium',
  rule_index integer,
  rule_matched jsonb NOT NULL DEFAULT '{}'::jsonb,
  action text NOT NULL DEFAULT 'notice',
  remediation_steps jsonb NOT NULL DEFAULT '[]'::jsonb,
  remediation_deadline timestamptz,
  remediation_completed_at timestamptz,
  remediation_completed_by uuid,
  status text NOT NULL DEFAULT 'open',
  violation_id uuid,
  evaluated_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_remediation_plans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'active',
  trigger_type text,
  trigger_ref text,
  kpi_key text,
  violation_id uuid,
  title text,
  requirements text,
  deadline timestamptz,
  notes text,
  created_by text,
  completed_at timestamptz,
  completed_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_sales_rewards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  reward_type text NOT NULL,
  amount_cents integer NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'issued'
    CHECK (status IN ('issued', 'applied', 'expired')),
  reason text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_self_serve_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  user_id uuid NOT NULL,
  case_id uuid,
  applicant_type text NOT NULL CHECK (applicant_type IN ('individual_seller', 'business_seller')),
  legal_name text NOT NULL,
  display_name text,
  gov_id_type text,
  gov_id_last4 text,
  tax_id_type text CHECK (tax_id_type IS NULL OR tax_id_type IN ('ssn', 'itin', 'ein')),
  tax_id_last4 text,
  owners jsonb NOT NULL DEFAULT '[]'::jsonb,
  categories jsonb NOT NULL DEFAULT '[]'::jsonb,
  warehouse jsonb,
  return_address jsonb,
  shipping_template jsonb,
  stripe_account_id text,
  payout_name_match text NOT NULL DEFAULT 'unverified'
    CHECK (payout_name_match IN ('unverified', 'matched', 'mismatch')),
  tax_form_status text NOT NULL DEFAULT 'not_required'
    CHECK (tax_form_status IN ('not_required', 'required_prompted', 'received')),
  tax_form_prompted_at timestamptz,
  tax_form_received_at timestamptz,
  tax_form_ticket_ref text,
  recorded_earnings numeric NOT NULL DEFAULT 0,
  completion_ticket_ref text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_social_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  network text NOT NULL
    CHECK (network IN ('pinterest', 'facebook', 'x', 'whatsapp', 'threads', 'instagram', 'tiktok', 'email', 'link')),
  listing_id uuid,
  external_id text,
  external_url text,
  status text NOT NULL DEFAULT 'published'
    CHECK (status IN ('published', 'failed')),
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.seller_solution_providers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  provider_name text NOT NULL,
  provider_type text NOT NULL DEFAULT 'other'
    CHECK (provider_type IN ('shipping', 'accounting', 'erp', 'marketing', 'other')),
  account_ref text,
  status text NOT NULL DEFAULT 'connected'
    CHECK (status IN ('connected', 'disconnected')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, seller_id, provider_name)
);

CREATE TABLE IF NOT EXISTS public.seller_stripe_accounts (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id           uuid NOT NULL,
  seller_id           uuid NOT NULL,
  stripe_account_id   text NOT NULL UNIQUE,
  charges_enabled     boolean NOT NULL DEFAULT false,
  payouts_enabled     boolean NOT NULL DEFAULT false,
  onboarding_complete boolean NOT NULL DEFAULT false,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, seller_id)
);

CREATE TABLE IF NOT EXISTS public.seller_tax_exemptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  exemption_type text NOT NULL
    CHECK (exemption_type IN ('resale', 'nonprofit', 'government', 'tribal', 'other')),
  certificate_ref text,
  jurisdiction text,
  valid_from date,
  valid_to date,
  status text NOT NULL DEFAULT 'pending_review'
    CHECK (status IN ('pending_review', 'active', 'expired', 'revoked')),
  notes text,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_to >= valid_from)
);

CREATE TABLE IF NOT EXISTS public.seller_webhooks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  url text NOT NULL,
  events text[] NOT NULL DEFAULT '{}',
  secret text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

create table if not exists public.social_data_deletion_requests (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid, seller_id uuid,
  source text not null default 'meta_callback',
  platform public.social_platform,
  platform_user_ref_hash text,          
  confirmation_code text not null unique,
  status text not null default 'received' check (status in ('received','in_progress','completed','rejected')),
  requested_at timestamptz not null default now(),
  completed_at timestamptz
);

create table if not exists public.social_media_assets (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  storage_bucket text not null default 'media',
  storage_path text not null,
  mime_type text not null, size_bytes bigint, sha256 text,
  created_by uuid,
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.social_oauth_states (
  state text primary key,
  tenant_id uuid not null, seller_id uuid not null, user_id uuid not null,
  platform public.social_platform not null,
  pkce_verifier text, shop text,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);

create table if not exists public.social_outbox_events (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null, seller_id uuid,
  aggregate_type text not null, aggregate_id uuid not null,
  event_type text not null, payload jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check (status in ('pending','processing','done','dead')),
  attempts int not null default 0,
  next_attempt_at timestamptz not null default now(),
  processed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.social_post_series (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  author_id uuid,
  name text not null, body text, title text, link_url text, listing_id uuid,
  target_account_ids uuid[] not null default '{}',
  media_asset_ids uuid[] not null default '{}',
  platform_specific jsonb not null default '{}'::jsonb,
  frequency text not null check (frequency in ('daily','weekly','monthly')),
  interval int not null default 1 check (interval >= 1),
  time_local time not null default '09:00',
  timezone text not null default 'America/Chicago',
  weekday int, monthday int,
  status text not null default 'active' check (status in ('active','paused','ended')),
  next_run_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.social_post_targets (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.social_posts(id) on delete restrict,
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  social_account_id uuid not null references public.social_accounts(id) on delete restrict,
  platform public.social_platform not null,
  platform_post_id text, platform_url text,
  body_override text check (char_length(body_override) <= 25000),
  status public.social_target_status not null default 'queued',
  idempotency_key text,               
  handoff_completed_at timestamptz,   
  metadata jsonb not null default '{}'::jsonb,
  error_code text, error_message text,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (post_id, social_account_id),
  check (not (platform = 'snapchat' and status = 'published'))  
);

create table if not exists public.social_schedule_slots (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid not null references public.sellers(id),
  weekday int not null check (weekday between 0 and 6),
  time_local time not null,
  timezone text not null default 'America/Chicago',
  label text, is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.social_webhook_endpoints (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  seller_id uuid references public.sellers(id) on delete restrict,
  url text not null check (char_length(url) <= 2048),
  secret_ciphertext text not null,           
  status text not null default 'active' check (status in ('active','paused','revoked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS "public"."subscriptions" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "plan_id" "text" NOT NULL,
    "email" "text" NOT NULL,
    "user_id" "uuid",
    "customer_id" "text",
    "dog_id" "text",
    "dog_name" "text",
    "status" "text" DEFAULT 'PENDING'::"text" NOT NULL,
    "billing_interval" "text" DEFAULT 'monthly'::"text" NOT NULL,
    "price_cents" integer DEFAULT 0 NOT NULL,
    "visits_included" integer DEFAULT 4 NOT NULL,
    "visits_used" integer DEFAULT 0 NOT NULL,
    "stripe_subscription_id" "text",
    "stripe_checkout_session_id" "text",
    "current_period_start" timestamp with time zone,
    "current_period_end" timestamp with time zone,
    "cancel_at_period_end" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "reminder_sent_period" timestamp with time zone,
    "reminder_sent_at" timestamp with time zone,
    CONSTRAINT "subscriptions_billing_interval_check" CHECK (("billing_interval" = ANY (ARRAY['monthly'::"text", 'annual'::"text"]))),
    CONSTRAINT "subscriptions_status_check" CHECK (("status" = ANY (ARRAY['PENDING'::"text", 'ACTIVE'::"text", 'PAUSED'::"text", 'CANCELLED'::"text", 'PAST_DUE'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."supply_service_map" (
    "node_id" "uuid" NOT NULL,
    "service_id" "uuid" NOT NULL,
    "is_default" boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS public.support_holidays (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope            text NOT NULL DEFAULT 'tenant' CHECK (scope IN ('master','tenant')),
  tenant_id        uuid,
  inherits_from_id uuid REFERENCES public.support_holidays(id) ON DELETE SET NULL,
  locked_by_master boolean NOT NULL DEFAULT false,
  business_hours_id uuid REFERENCES public.support_business_hours(id) ON DELETE CASCADE,
  holiday_date     date NOT NULL,
  name             text NOT NULL,
  row_version      integer NOT NULL DEFAULT 1,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now(),
  CHECK ((scope = 'master' AND tenant_id IS NULL) OR (scope = 'tenant' AND tenant_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS "public"."transaction_tags" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "tag_id" "uuid" NOT NULL,
    "source" "text" NOT NULL,
    "source_id" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_allocation_rules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "allocation_id" "uuid" NOT NULL,
    "destination_account_id" "uuid" NOT NULL,
    "percentage" numeric(12,8),
    "fixed_amount" numeric(24,6),
    "dimensions" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_ap_approvals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "bill_id" "uuid",
    "purchase_order_id" "uuid",
    "approver_id" "uuid",
    "sequence_no" integer DEFAULT 1 NOT NULL,
    "status" "public"."acct_workflow_status" DEFAULT 'pending'::"public"."acct_workflow_status" NOT NULL,
    "acted_at" timestamp with time zone,
    "comments" "text"
);

CREATE TABLE IF NOT EXISTS "public"."acct_ap_purchase_order_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "purchase_order_id" "uuid" NOT NULL,
    "line_no" integer NOT NULL,
    "description" "text" NOT NULL,
    "quantity" numeric(24,6) DEFAULT 1 NOT NULL,
    "unit_cost" numeric(24,6) DEFAULT 0 NOT NULL,
    "expense_account_id" "uuid",
    "received_quantity" numeric(24,6) DEFAULT 0 NOT NULL,
    "billed_quantity" numeric(24,6) DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_asset_books" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "asset_id" "uuid" NOT NULL,
    "book_id" "uuid" NOT NULL,
    "depreciation_method" "text" DEFAULT 'straight_line'::"text" NOT NULL,
    "convention" "text" DEFAULT 'full_month'::"text" NOT NULL,
    "useful_life_months" integer NOT NULL,
    "depreciation_start_date" "date",
    "in_service_cost" numeric(24,6) DEFAULT 0 NOT NULL,
    "accumulated_depreciation" numeric(24,6) DEFAULT 0 NOT NULL,
    "net_book_value" numeric(24,6) DEFAULT 0 NOT NULL,
    "last_depreciation_date" "date"
);

CREATE TABLE IF NOT EXISTS "public"."acct_asset_depreciation_runs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "book_id" "uuid" NOT NULL,
    "period_id" "uuid" NOT NULL,
    "run_date" "date" NOT NULL,
    "status" "public"."acct_posting_status" DEFAULT 'draft'::"public"."acct_posting_status" NOT NULL,
    "journal_id" "uuid",
    "created_by" "uuid",
    "posted_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."acct_book_account_mappings" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "source_account_id" "uuid" NOT NULL,
    "target_book_id" "uuid" NOT NULL,
    "target_account_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_budget_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "budget_id" "uuid" NOT NULL,
    "period_id" "uuid" NOT NULL,
    "account_id" "uuid" NOT NULL,
    "amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "dimensions" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "notes" "text"
);

CREATE TABLE IF NOT EXISTS "public"."acct_employees" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid",
    "user_id" "uuid",
    "employee_number" "text" NOT NULL,
    "first_name" "text" NOT NULL,
    "last_name" "text" NOT NULL,
    "legal_name" "text",
    "email" "text",
    "phone" "text",
    "date_of_birth" "date",
    "hire_date" "date" NOT NULL,
    "termination_date" "date",
    "employment_type" "text" DEFAULT 'w2_full_time'::"text" NOT NULL,
    "pay_type" "text" DEFAULT 'hourly'::"text" NOT NULL,
    "pay_rate" numeric(12,4) DEFAULT 0 NOT NULL,
    "salary_annual" numeric(14,2),
    "overtime_multiplier" numeric(4,2) DEFAULT 1.5 NOT NULL,
    "standard_hours_week" numeric(5,2) DEFAULT 40 NOT NULL,
    "default_location_id" "uuid",
    "tax_filing_status" "text",
    "federal_allowances" integer DEFAULT 0 NOT NULL,
    "state_code" "text",
    "ssn_last4" "text",
    "ssn_token" "text",
    "bank_account_token" "text",
    "payment_method" "text" DEFAULT 'direct_deposit'::"text" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "is_exempt" boolean DEFAULT false NOT NULL,
    "notes" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_employees_check" CHECK ((("termination_date" IS NULL) OR ("termination_date" >= "hire_date"))),
    CONSTRAINT "acct_employees_employment_type_check" CHECK (("employment_type" = ANY (ARRAY['w2_full_time'::"text", 'w2_part_time'::"text", 'w2_seasonal'::"text", '1099_contractor'::"text"]))),
    CONSTRAINT "acct_employees_federal_allowances_check" CHECK (("federal_allowances" >= 0)),
    CONSTRAINT "acct_employees_overtime_multiplier_check" CHECK (("overtime_multiplier" >= (1)::numeric)),
    CONSTRAINT "acct_employees_pay_rate_check" CHECK (("pay_rate" >= (0)::numeric)),
    CONSTRAINT "acct_employees_pay_type_check" CHECK (("pay_type" = ANY (ARRAY['hourly'::"text", 'salary'::"text", 'commission_only'::"text", 'hourly_plus_commission'::"text"]))),
    CONSTRAINT "acct_employees_payment_method_check" CHECK (("payment_method" = ANY (ARRAY['direct_deposit'::"text", 'check'::"text", 'cash'::"text"]))),
    CONSTRAINT "acct_employees_salary_annual_check" CHECK ((("salary_annual" IS NULL) OR ("salary_annual" >= (0)::numeric))),
    CONSTRAINT "acct_employees_ssn_last4_check" CHECK ((("ssn_last4" IS NULL) OR ("ssn_last4" ~ '^[0-9]{4}$'::"text"))),
    CONSTRAINT "acct_employees_standard_hours_week_check" CHECK (("standard_hours_week" >= (0)::numeric)),
    CONSTRAINT "acct_employees_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'on_leave'::"text", 'terminated'::"text", 'suspended'::"text"]))),
    CONSTRAINT "acct_employees_tax_filing_status_check" CHECK ((("tax_filing_status" IS NULL) OR ("tax_filing_status" = ANY (ARRAY['single'::"text", 'married_filing_jointly'::"text", 'married_filing_separately'::"text", 'head_of_household'::"text"]))))
);

CREATE TABLE IF NOT EXISTS "public"."acct_expense_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "expense_report_id" "uuid" NOT NULL,
    "expense_date" "date" NOT NULL,
    "merchant" "text",
    "description" "text" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "tax_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "expense_account_id" "uuid" NOT NULL,
    "receipt_uri" "text",
    "receipt_hash" "text",
    "dimensions" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_fx_revaluation_runs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "book_id" "uuid" NOT NULL,
    "period_id" "uuid" NOT NULL,
    "revaluation_date" "date" NOT NULL,
    "status" "public"."acct_posting_status" DEFAULT 'draft'::"public"."acct_posting_status" NOT NULL,
    "journal_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_lease_payments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "lease_id" "uuid" NOT NULL,
    "payment_date" "date" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "principal" numeric(24,6) DEFAULT 0 NOT NULL,
    "interest" numeric(24,6) DEFAULT 0 NOT NULL,
    "journal_id" "uuid",
    "status" "text" DEFAULT 'scheduled'::"text" NOT NULL,
    CONSTRAINT "acct_lease_payments_status_allowed" CHECK (("status" = ANY (ARRAY['scheduled'::"text", 'due'::"text", 'paid'::"text", 'late'::"text", 'waived'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_recurring_journals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "book_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "frequency" "text" NOT NULL,
    "interval_n" integer DEFAULT 1 NOT NULL,
    "next_run_date" "date" NOT NULL,
    "end_date" "date",
    "active" boolean DEFAULT true NOT NULL,
    "template" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "last_run_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."acct_revenue_performance_obligations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "contract_id" "uuid" NOT NULL,
    "obligation_code" "text" NOT NULL,
    "description" "text" NOT NULL,
    "standalone_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "allocated_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "recognition_method" "public"."acct_recognition_method" NOT NULL,
    "recognition_start" "date",
    "recognition_end" "date",
    "deferred_revenue_account_id" "uuid" NOT NULL,
    "revenue_account_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_workflow_actions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "workflow_instance_id" "uuid" NOT NULL,
    "step_no" integer NOT NULL,
    "approver_id" "uuid",
    "action" "text" NOT NULL,
    "comments" "text",
    "acted_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE public.ad_campaign_categories (
    campaign_id   BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    category_id   UUID NOT NULL
        REFERENCES public.taxonomy_nodes(id) ON DELETE CASCADE,
    PRIMARY KEY (campaign_id, category_id)
);

CREATE TABLE public.ad_campaign_daily (
    campaign_id       BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    delivery_date     DATE NOT NULL,
    impressions       BIGINT NOT NULL DEFAULT 0,
    clicks            BIGINT NOT NULL DEFAULT 0,
    spend_millicents  BIGINT NOT NULL DEFAULT 0,
    spend_cents       BIGINT GENERATED ALWAYS AS
        (spend_millicents / 1000) STORED,
    PRIMARY KEY (campaign_id, delivery_date),
    CHECK (impressions >= 0),
    CHECK (clicks >= 0),
    CHECK (spend_millicents >= 0)
);

CREATE TABLE public.ad_campaign_groups (
    id           BIGSERIAL PRIMARY KEY,
    campaign_id  BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    name         VARCHAR(200) NOT NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ad_campaign_groups_status_chk
        CHECK (status IN ('active','paused','archived'))
);

CREATE TABLE public.ad_campaign_placements (
    campaign_id   BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    placement_id  SMALLINT NOT NULL
        REFERENCES public.ad_placements(id),
    PRIMARY KEY (campaign_id, placement_id)
);

CREATE TABLE public.ad_campaign_rates (
    campaign_id       BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    placement_id      SMALLINT NOT NULL
        REFERENCES public.ad_placements(id),
    cpm_cents         INTEGER NOT NULL,
    rate_card_item_id BIGINT
        REFERENCES public.ad_rate_card_items(id),
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (campaign_id, placement_id),
    CHECK (cpm_cents >= 0)
);

CREATE TABLE public.ad_campaign_targeting (
    campaign_id        BIGINT PRIMARY KEY
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    device_mask        INTEGER NOT NULL DEFAULT 7,
    language_codes     TEXT[],
    state_codes        CHAR(2)[],
    include_logged_in  BOOLEAN NOT NULL DEFAULT true,
    include_anonymous  BOOLEAN NOT NULL DEFAULT true,
    CHECK (device_mask >= 0 AND device_mask <= 7)
);

CREATE TABLE public.ad_experiments (
    id           BIGSERIAL PRIMARY KEY,
    campaign_id  BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    name         VARCHAR(200) NOT NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ad_experiments_status_chk
        CHECK (status IN ('active','paused','completed'))
);

CREATE TABLE public.ad_frequency (
    ad_uid          UUID NOT NULL,
    campaign_id     BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
    frequency_date  DATE NOT NULL,
    impressions     INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (ad_uid, campaign_id, frequency_date),
    CHECK (impressions >= 0)
);

CREATE TABLE IF NOT EXISTS public.ad_groups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid NOT NULL REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  name text NOT NULL,
  budget double precision,
  placements text[],
  targeting jsonb NOT NULL DEFAULT '{}'::jsonb,
  delivery_type text DEFAULT 'standard',
  frequency_capping jsonb,
  status text DEFAULT 'draft',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_leads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid NOT NULL REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  first_name text,
  last_name text,
  email text,
  phone text,
  source text NOT NULL,
  status text DEFAULT 'new',
  metadata jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_programmatic_deals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  partner_id uuid NOT NULL REFERENCES public.ad_exchange_partners(id) ON DELETE CASCADE,
  campaign_id uuid REFERENCES public.ad_campaigns(id) ON DELETE SET NULL,
  deal_type text NOT NULL DEFAULT 'preferred',
  floor_price double precision,
  status text DEFAULT 'active',
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_rebates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  campaign_id uuid REFERENCES public.ad_campaigns(id) ON DELETE SET NULL,
  name text NOT NULL,
  rebate_type text NOT NULL DEFAULT 'credit',
  amount double precision,
  percent double precision,
  conditions jsonb DEFAULT '{}'::jsonb,
  status text DEFAULT 'active',
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_smart_links (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid REFERENCES public.ad_campaigns(id) ON DELETE SET NULL,
  slug text UNIQUE NOT NULL,
  destination_url text NOT NULL,
  title text,
  metadata jsonb DEFAULT '{}'::jsonb,
  clicks integer DEFAULT 0,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_sponsor_campaigns (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid NOT NULL REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  sponsor_name text NOT NULL,
  sponsor_logo_url text,
  sponsor_url text,
  disclosure text,
  starts_at timestamptz,
  ends_at timestamptz,
  status text DEFAULT 'active',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL REFERENCES public.ad_accounts(id) ON DELETE CASCADE,
  campaign_id uuid REFERENCES public.ad_campaigns(id) ON DELETE SET NULL,
  type text NOT NULL DEFAULT 'charge',
  amount double precision NOT NULL DEFAULT 0,
  currency text NOT NULL DEFAULT 'USD',
  status text NOT NULL DEFAULT 'pending',
  provider_ref text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."bank_accounts" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "account_id" "uuid" NOT NULL,
    "account_number" "text",
    "bank_name" "text",
    "bank_branch" "text",
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "opening_balance" numeric(18,4) DEFAULT 0 NOT NULL,
    "stripe_financial_connection_id" "text",
    "stripe_account_id" "text",
    "last_synced_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."cms_gallery_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "gallery_id" "uuid" NOT NULL,
    "image_url" "text" NOT NULL,
    "before_image_url" "text",
    "caption" "text",
    "alt_text" "text",
    "pet_id" "uuid",
    "staff_id" "uuid",
    "service_id" "uuid",
    "consent_on_file" boolean DEFAULT false NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_published" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."cms_slot_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "slot_id" "uuid" NOT NULL,
    "item_type" "text" NOT NULL,
    "headline" "text",
    "body" "text",
    "image_url" "text",
    "cta_label" "text",
    "cta_url" "text",
    "promo_code" "text",
    "location_id" "uuid",
    "starts_at" timestamp with time zone,
    "ends_at" timestamp with time zone,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "cms_slot_items_check" CHECK ((("ends_at" IS NULL) OR ("starts_at" IS NULL) OR ("ends_at" > "starts_at"))),
    CONSTRAINT "cms_slot_items_item_type_check" CHECK (("item_type" = ANY (ARRAY['promo'::"text", 'seasonal'::"text", 'seo_copy'::"text", 'banner'::"text"]))),
    CONSTRAINT "cms_slot_items_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'published'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_coupons" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "promotion_id" "uuid",
    "code" "text" NOT NULL,
    "customer_id" "uuid",
    "usage_limit" integer,
    "usage_count" integer DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "valid_from" timestamp with time zone,
    "valid_to" timestamp with time zone,
    CONSTRAINT "commerce_coupons_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'active'::"text", 'paused'::"text", 'expired'::"text", 'exhausted'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_departments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "branch_id" "uuid",
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.commerce_promotion_targets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  promotion_id uuid NOT NULL,
  target_kind text NOT NULL CHECK (target_kind IN ('product', 'taxonomy')),
  target_id text NOT NULL,
  target_label text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT commerce_promotion_targets_unique UNIQUE (promotion_id, target_kind, target_id),
  CONSTRAINT commerce_promotion_targets_promotion_fk FOREIGN KEY (tenant_id, promotion_id)
    REFERENCES public.commerce_promotions(tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscriptions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "subscription_number" "text" NOT NULL,
    "plan_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "pet_id" "uuid",
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "billing_interval" "text" NOT NULL,
    "interval_count" integer DEFAULT 1 NOT NULL,
    "price" numeric(24,6) DEFAULT 0 NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "start_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "trial_end_date" "date",
    "current_period_start" "date",
    "current_period_end" "date",
    "next_billing_date" "date",
    "default_payment_method_id" "uuid",
    "acct_contract_id" "uuid",
    "cancelled_at" timestamp with time zone,
    "cancellation_reason" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_subscriptions_status_allowed" CHECK (("status" = ANY (ARRAY['trialing'::"text", 'active'::"text", 'past_due'::"text", 'paused'::"text", 'cancelled'::"text", 'expired'::"text", 'unpaid'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.commitment_relations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants (id) ON DELETE CASCADE,
  commitment_id uuid NOT NULL,
  relation text NOT NULL CHECK (relation IN ('assigned_groomer', 'groomer_partner', 'booker')),
  staff_id uuid,
  user_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  ended_at timestamptz,
  created_by uuid,
  CONSTRAINT commitment_relations_tenant_commitment_fk
    FOREIGN KEY (tenant_id, commitment_id) REFERENCES public.crm_appointments (tenant_id, id) ON DELETE CASCADE,
  CONSTRAINT commitment_relations_tenant_staff_fk
    FOREIGN KEY (tenant_id, staff_id) REFERENCES public.crm_staff (tenant_id, id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_activity" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid",
    "pet_id" "uuid",
    "appointment_id" "uuid",
    "lead_id" "uuid",
    "activity_type" "text" NOT NULL,
    "channel" "text",
    "direction" "text",
    "subject" "text",
    "body" "text",
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "staff_id" "uuid",
    "external_id" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_activity_direction_check" CHECK (("direction" = ANY (ARRAY['inbound'::"text", 'outbound'::"text", 'internal'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_audit_log" (
    "id" bigint NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "actor_user_id" "uuid",
    "actor_staff_id" "uuid",
    "entity_type" "text" NOT NULL,
    "entity_id" "uuid",
    "action" "text" NOT NULL,
    "before_data" "jsonb",
    "after_data" "jsonb",
    "ip_address" "inet",
    "user_agent" "text",
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_automation_workflows" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "workflow_type" "text" NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "trigger_definition" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "condition_definition" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "action_definition" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "allow_reentry" boolean DEFAULT false NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_automation_workflows_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'active'::"text", 'paused'::"text", 'archived'::"text"]))),
    CONSTRAINT "crm_automation_workflows_workflow_type_check" CHECK (("workflow_type" = ANY (ARRAY['rebooking'::"text", 'appointment_reminder'::"text", 'vaccine_reminder'::"text", 'unsigned_document'::"text", 'birthday'::"text", 'win_back'::"text", 'payment_reminder'::"text", 'custom'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_document_versions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "document_id" "uuid" NOT NULL,
    "version_no" integer NOT NULL,
    "storage_path" "text" NOT NULL,
    "checksum" "text",
    "uploaded_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_duplicate_candidates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "record_a" "uuid" NOT NULL,
    "record_b" "uuid" NOT NULL,
    "match_score" numeric(8,5) NOT NULL,
    "match_reasons" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "reviewed_by" "uuid",
    "reviewed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_duplicate_candidates_check" CHECK (("record_a" <> "record_b")),
    CONSTRAINT "crm_duplicate_candidates_entity_type_check" CHECK (("entity_type" = ANY (ARRAY['customer'::"text", 'household'::"text", 'pet'::"text"]))),
    CONSTRAINT "crm_duplicate_candidates_match_score_check" CHECK ((("match_score" >= (0)::numeric) AND ("match_score" <= (1)::numeric))),
    CONSTRAINT "crm_duplicate_candidates_status_check" CHECK (("status" = ANY (ARRAY['open'::"text", 'confirmed'::"text", 'dismissed'::"text", 'merged'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_lead_activities" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "lead_id" "uuid" NOT NULL,
    "activity_type" "text" NOT NULL,
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "staff_id" "uuid",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_lead_activities_activity_type_check" CHECK (("activity_type" = ANY (ARRAY['created'::"text", 'contacted'::"text", 'call'::"text", 'email'::"text", 'sms'::"text", 'website_visit'::"text", 'form_submit'::"text", 'intake_completed'::"text", 'appointment_created'::"text", 'appointment_cancelled'::"text", 'converted'::"text", 'lost'::"text", 'note'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_merge_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "entity_type" "text" NOT NULL,
    "source_record_id" "uuid" NOT NULL,
    "surviving_record_id" "uuid" NOT NULL,
    "merged_by" "uuid",
    "snapshot" "jsonb" NOT NULL,
    "merged_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_message_templates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "channel" "text" NOT NULL,
    "subject" "text",
    "body" "text" NOT NULL,
    "variables" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "category" "text",
    "is_system" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_message_templates_channel_check" CHECK (("channel" = ANY (ARRAY['email'::"text", 'sms'::"text", 'phone'::"text", 'push'::"text", 'in_app'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_needs_attention" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid",
    "pet_id" "uuid",
    "appointment_id" "uuid",
    "priority" "text" DEFAULT 'normal'::"text" NOT NULL,
    "issue_code" "text" NOT NULL,
    "issue" "text" NOT NULL,
    "recommendation" "text",
    "due_by" timestamp with time zone,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "resolved_at" timestamp with time zone,
    "resolved_by" "uuid",
    CONSTRAINT "crm_needs_attention_priority_check" CHECK (("priority" = ANY (ARRAY['low'::"text", 'normal'::"text", 'high'::"text", 'urgent'::"text"]))),
    CONSTRAINT "crm_needs_attention_status_check" CHECK (("status" = ANY (ARRAY['open'::"text", 'snoozed'::"text", 'resolved'::"text", 'dismissed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_permanent_alerts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid",
    "pet_id" "uuid",
    "severity" "text" DEFAULT 'warning'::"text" NOT NULL,
    "title" "text" NOT NULL,
    "body" "text" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "resolved_at" timestamp with time zone,
    CONSTRAINT "crm_permanent_alerts_severity_check" CHECK (("severity" = ANY (ARRAY['info'::"text", 'warning'::"text", 'critical'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_availability" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "location_id" "uuid",
    "day_of_week" smallint NOT NULL,
    "available_from" time without time zone NOT NULL,
    "available_to" time without time zone NOT NULL,
    "availability_type" "text" DEFAULT 'preferred'::"text" NOT NULL,
    "effective_from" "date" DEFAULT CURRENT_DATE NOT NULL,
    "effective_to" "date",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_availability_availability_type_check" CHECK (("availability_type" = ANY (ARRAY['preferred'::"text", 'available'::"text", 'unavailable'::"text"]))),
    CONSTRAINT "crm_staff_availability_check" CHECK (("available_to" > "available_from")),
    CONSTRAINT "crm_staff_availability_check1" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "crm_staff_availability_day_of_week_check" CHECK ((("day_of_week" >= 0) AND ("day_of_week" <= 6)))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_commission_assignments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "plan_id" "uuid" NOT NULL,
    "override_rate_percent" numeric(6,3),
    "effective_from" "date" DEFAULT CURRENT_DATE NOT NULL,
    "effective_to" "date",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_commission_assignments_check" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "crm_staff_commission_assignments_override_rate_percent_check" CHECK ((("override_rate_percent" IS NULL) OR (("override_rate_percent" >= (0)::numeric) AND ("override_rate_percent" <= (100)::numeric))))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_documents" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "document_type" "text" NOT NULL,
    "name" "text" NOT NULL,
    "storage_path" "text",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "uploaded_at" timestamp with time zone,
    "expires_at" "date",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_documents_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'submitted'::"text", 'approved'::"text", 'expired'::"text", 'rejected'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_incident_reports" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "appointment_id" "uuid",
    "pet_id" "uuid",
    "severity" "text" DEFAULT 'low'::"text" NOT NULL,
    "description" "text" NOT NULL,
    "action_taken" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_incident_reports_severity_check" CHECK (("severity" = ANY (ARRAY['low'::"text", 'medium'::"text", 'high'::"text", 'critical'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_performance_notes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "note_type" "text" DEFAULT 'review'::"text" NOT NULL,
    "body" "text" NOT NULL,
    "rating" numeric(3,1),
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_shifts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "location_id" "uuid",
    "shift_template_id" "uuid",
    "shift_date" "date" NOT NULL,
    "starts_at" timestamp with time zone NOT NULL,
    "ends_at" timestamp with time zone NOT NULL,
    "break_minutes" integer DEFAULT 0 NOT NULL,
    "role" "text",
    "status" "text" DEFAULT 'scheduled'::"text" NOT NULL,
    "published_at" timestamp with time zone,
    "confirmed_at" timestamp with time zone,
    "checked_in_at" timestamp with time zone,
    "checked_out_at" timestamp with time zone,
    "is_overtime" boolean DEFAULT false NOT NULL,
    "swap_requested_by" "uuid",
    "swap_approved_by" "uuid",
    "notes" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_shifts_break_minutes_check" CHECK (("break_minutes" >= 0)),
    CONSTRAINT "crm_staff_shifts_check" CHECK (("ends_at" > "starts_at")),
    CONSTRAINT "crm_staff_shifts_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'scheduled'::"text", 'published'::"text", 'confirmed'::"text", 'in_progress'::"text", 'completed'::"text", 'no_show'::"text", 'cancelled'::"text", 'swapped'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_time_clock_entries" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "clock_in" timestamp with time zone NOT NULL,
    "clock_out" timestamp with time zone,
    "source" "text" DEFAULT 'portal'::"text" NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_time_clock_entries_check" CHECK ((("clock_out" IS NULL) OR ("clock_out" > "clock_in")))
);

CREATE TABLE IF NOT EXISTS "public"."crm_staff_training_records" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "training_name" "text" NOT NULL,
    "completed_at" "date",
    "expires_at" "date",
    "certificate_uri" "text",
    "status" "text" DEFAULT 'in_progress'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_staff_training_records_status_check" CHECK (("status" = ANY (ARRAY['in_progress'::"text", 'completed'::"text", 'expired'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_time_off_requests" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "request_type" "text" DEFAULT 'pto'::"text" NOT NULL,
    "starts_on" "date" NOT NULL,
    "ends_on" "date" NOT NULL,
    "is_partial_day" boolean DEFAULT false NOT NULL,
    "starts_at_time" time without time zone,
    "ends_at_time" time without time zone,
    "hours_requested" numeric(6,2),
    "reason" "text",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "reviewed_by" "uuid",
    "reviewed_at" timestamp with time zone,
    "review_note" "text",
    "blocks_booking" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_time_off_requests_check" CHECK (("ends_on" >= "starts_on")),
    CONSTRAINT "crm_time_off_requests_hours_requested_check" CHECK ((("hours_requested" IS NULL) OR ("hours_requested" >= (0)::numeric))),
    CONSTRAINT "crm_time_off_requests_request_type_check" CHECK (("request_type" = ANY (ARRAY['pto'::"text", 'unpaid'::"text", 'sick'::"text", 'bereavement'::"text", 'jury_duty'::"text", 'parental'::"text", 'other'::"text"]))),
    CONSTRAINT "crm_time_off_requests_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'denied'::"text", 'cancelled'::"text", 'withdrawn'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_waitlist" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "pet_id" "uuid",
    "service_id" "uuid",
    "location_id" "uuid",
    "preferred_groomer_id" "uuid",
    "requested_start_at" timestamp with time zone,
    "requested_end_at" timestamp with time zone,
    "priority" integer DEFAULT 100 NOT NULL,
    "status" "text" DEFAULT 'waiting'::"text" NOT NULL,
    "expires_at" timestamp with time zone,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_waitlist_status_check" CHECK (("status" = ANY (ARRAY['waiting'::"text", 'offered'::"text", 'booked'::"text", 'expired'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."customers" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "firstName" "text",
    "lastName" "text",
    "email" "text",
    "phone" "text",
    "stripeCustomerId" "text",
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "address" "text",
    "addressLine2" "text",
    "city" "text",
    "state" "text",
    "postalCode" "text",
    "customerStatus" "text" DEFAULT 'ACTIVE'::"text",
    "emailMarketingOptIn" boolean DEFAULT false,
    "smsMarketingOptIn" boolean DEFAULT false,
    "emailTransactionalOptIn" boolean DEFAULT true,
    "smsTransactionalOptIn" boolean DEFAULT true,
    "userId" "text",
    "search_vector" "tsvector" GENERATED ALWAYS AS ("setweight"("to_tsvector"('"english"'::"regconfig", "public"."search_text"(VARIADIC ARRAY["firstName", "lastName", "email", "phone", "address", "addressLine2", "city", "state", "postalCode", "customerStatus"])), 'A'::"char")) STORED,
    "tenant_id" "uuid",
    "ar_account_id" "uuid",
    "ap_account_id" "uuid",
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL
);

CREATE TABLE public.employee_notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  staff_id uuid NOT NULL REFERENCES public.crm_staff (id),
  notification_type text NOT NULL,
  title text,
  body text,
  is_read boolean DEFAULT false,
  link text,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."erp_product_variants" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "product_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "attributes" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."invoices" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "customerId" "text" NOT NULL,
    "bookingId" "text",
    "number" "text",
    "status" "text" DEFAULT 'OPEN'::"text",
    "subtotal" "text",
    "depositPaid" "text",
    "balanceDue" "text",
    "total" "text",
    "stripeInvoiceId" "text",
    "sentAt" timestamp with time zone,
    "paidAt" timestamp with time zone,
    "createdAt" timestamp with time zone DEFAULT "now"(),
    "updatedAt" timestamp with time zone DEFAULT "now"(),
    "search_vector" "tsvector" GENERATED ALWAYS AS ("setweight"("to_tsvector"('"english"'::"regconfig", "public"."search_text"(VARIADIC ARRAY["id", "customerId", "bookingId", "number", "status", "subtotal", "depositPaid", "balanceDue", "total", "stripeInvoiceId"])), 'A'::"char")) STORED,
    "tenant_id" "uuid",
    "ar_account_id" "uuid",
    "tax_id" "uuid",
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "amount_paid" numeric(18,4) DEFAULT 0 NOT NULL,
    "dueDate" "date",
    "notes" "text"
);

CREATE TABLE IF NOT EXISTS "public"."journal_lines" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "journal_id" "uuid" NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "account_id" "uuid" NOT NULL,
    "customer_id" "text",
    "invoice_id" "text",
    "payment_id" "text",
    "order_id" "text",
    "product_id" "text",
    "inventory_item_id" "text",
    "tax_id" "uuid",
    "description" "text",
    "debit" numeric(18,4) DEFAULT 0 NOT NULL,
    "credit" numeric(18,4) DEFAULT 0 NOT NULL,
    "fc_debit" numeric(18,4) DEFAULT 0 NOT NULL,
    "fc_credit" numeric(18,4) DEFAULT 0 NOT NULL,
    "fc_currency" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."location_hour_exceptions" (
    "location_id" "uuid" NOT NULL,
    "on_date" "date" NOT NULL,
    "opens" time without time zone,
    "closes" time without time zone,
    "is_closed" boolean DEFAULT true NOT NULL,
    "note" "text"
);

CREATE TABLE IF NOT EXISTS "public"."location_hours" (
    "location_id" "uuid" NOT NULL,
    "day_of_week" smallint NOT NULL,
    "opens" time without time zone,
    "closes" time without time zone,
    "is_closed" boolean DEFAULT false NOT NULL,
    CONSTRAINT "location_hours_day_of_week_check" CHECK ((("day_of_week" >= 0) AND ("day_of_week" <= 6)))
);

CREATE TABLE IF NOT EXISTS "public"."node_filter_values" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "node_filter_id" "uuid" NOT NULL,
    "attribute_value_id" "uuid" NOT NULL,
    "sort_order" integer NOT NULL,
    "is_visible" boolean DEFAULT true NOT NULL,
    "added_by" "text" DEFAULT 'document'::"text" NOT NULL,
    "needs_review" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "node_filter_values_added_by_check" CHECK (("added_by" = ANY (ARRAY['document'::"text", 'cms'::"text", 'admin'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."payment_transactions" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "customer_id" "text",
    "booking_id" "text",
    "order_id" "text",
    "invoice_id" "text",
    "provider" "text" DEFAULT 'stripe'::"text" NOT NULL,
    "provider_transaction_id" "text",
    "transaction_type" "text" NOT NULL,
    "status" "text" DEFAULT 'PENDING'::"text" NOT NULL,
    "amount" numeric(12,2) NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "failure_code" "text",
    "failure_message" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "processed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "tenant_id" "uuid",
    "search_vector" "tsvector" GENERATED ALWAYS AS ("setweight"("to_tsvector"('"english"'::"regconfig", "public"."search_text"(VARIADIC ARRAY["id", "customer_id", "booking_id", "order_id", "invoice_id", "provider", "provider_transaction_id", "transaction_type", "status", ("amount")::"text", "currency", "failure_code", "failure_message", ("metadata")::"text"])), 'A'::"char")) STORED,
    "deposit_account_id" "uuid",
    "ar_account_id" "uuid",
    "connected_account_id" "text",
    "application_fee_amount" numeric DEFAULT 0 NOT NULL,
    CONSTRAINT "payment_transactions_amount_nonnegative" CHECK (("amount" >= (0)::numeric)),
    CONSTRAINT "payment_transactions_application_fee_amount_check" CHECK (("application_fee_amount" >= (0)::numeric)),
    CONSTRAINT "payment_transactions_status_check" CHECK (("status" = ANY (ARRAY['PENDING'::"text", 'PROCESSING'::"text", 'SUCCEEDED'::"text", 'FAILED'::"text", 'CANCELLED'::"text"]))),
    CONSTRAINT "payment_transactions_type_check" CHECK (("transaction_type" = ANY (ARRAY['AUTHORIZATION'::"text", 'CAPTURE'::"text", 'PAYMENT'::"text", 'REFUND'::"text", 'VOID'::"text", 'CHARGEBACK'::"text", 'ADJUSTMENT'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."payroll_employees" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "text",
    "user_id" "text",
    "name" "text" NOT NULL,
    "email" "text",
    "pay_type" "text" DEFAULT 'hourly'::"text" NOT NULL,
    "pay_rate" numeric(18,4) DEFAULT 0 NOT NULL,
    "pay_schedule" "text" DEFAULT 'biweekly'::"text" NOT NULL,
    "hire_date" "date",
    "termination_date" "date",
    "is_active" boolean DEFAULT true NOT NULL,
    "wage_account_id" "uuid",
    "tax_payable_account_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."payroll_runs" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "number" "text" NOT NULL,
    "pay_period_start" "date" NOT NULL,
    "pay_period_end" "date" NOT NULL,
    "pay_date" "date" NOT NULL,
    "status" "public"."payroll_run_state" DEFAULT 'draft'::"public"."payroll_run_state" NOT NULL,
    "gross_wages" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_withheld" numeric(18,4) DEFAULT 0 NOT NULL,
    "net_paid" numeric(18,4) DEFAULT 0 NOT NULL,
    "employer_taxes" numeric(18,4) DEFAULT 0 NOT NULL,
    "journal_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.platform_lens_fields (
  tenant_id uuid,
  lens_code text NOT NULL REFERENCES public.platform_lenses (lens_code) ON DELETE CASCADE,
  field_path text NOT NULL,
  visibility text NOT NULL CHECK (visibility IN ('shown','hidden','masked')),
  label text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (lens_code, field_path)
);

CREATE TABLE IF NOT EXISTS public.platform_lens_labels (
  tenant_id uuid,
  lens_code text NOT NULL REFERENCES public.platform_lenses (lens_code) ON DELETE CASCADE,
  state text NOT NULL,
  label text NOT NULL,
  tone text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (lens_code, state)
);

CREATE TABLE IF NOT EXISTS public.platform_tools (
  tenant_id uuid,
  tool_name text PRIMARY KEY,
  display_name text NOT NULL,
  capability_code text NOT NULL REFERENCES public.platform_capabilities (capability_code),
  object_codes text[] NOT NULL DEFAULT '{}',
  purpose_codes text[] NOT NULL DEFAULT '{}',
  lens_mode text NOT NULL DEFAULT 'actor' CHECK (lens_mode = 'actor'),
  enabled boolean NOT NULL DEFAULT true,
  description text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."portal_customer_accounts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "auth_user_id" "uuid",
    "status" "text" DEFAULT 'invited'::"text" NOT NULL,
    "invited_by" "uuid",
    "invited_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "activated_at" timestamp with time zone,
    "last_login_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "portal_customer_accounts_status_check" CHECK (("status" = ANY (ARRAY['invited'::"text", 'active'::"text", 'suspended'::"text", 'revoked'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."portal_magic_links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "appointment_id" "uuid",
    "purpose" "text" DEFAULT 'login'::"text" NOT NULL,
    "token_hash" "text" NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone,
    "requested_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."product_attribute_values" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "product_id" "uuid" NOT NULL,
    "attribute_id" "uuid" NOT NULL,
    "attribute_value_id" "uuid",
    "value_text" "text",
    "value_numeric" numeric(14,4),
    CONSTRAINT "product_attribute_values_check" CHECK ((("attribute_value_id" IS NOT NULL) OR ("value_text" IS NOT NULL) OR ("value_numeric" IS NOT NULL)))
);

CREATE TABLE IF NOT EXISTS "public"."product_relations" (
    "module_id" "uuid" NOT NULL,
    "product_id" "uuid" NOT NULL,
    "related_product_id" "uuid" NOT NULL,
    "score" numeric(10,4) DEFAULT 0 NOT NULL,
    "source" "text" DEFAULT 'computed'::"text" NOT NULL,
    CONSTRAINT "product_relations_check" CHECK (("product_id" <> "related_product_id")),
    CONSTRAINT "product_relations_source_check" CHECK (("source" = ANY (ARRAY['curated'::"text", 'computed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."related_search_page_products" (
    "page_id" "uuid" NOT NULL,
    "product_id" "uuid" NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL
);

CREATE TABLE public.seller_live_promotions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  live_stream_id uuid NOT NULL
    REFERENCES public.seller_live_streams(id) ON DELETE CASCADE,
  listing_id uuid NOT NULL REFERENCES public.seller_listings(id),
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (live_stream_id, listing_id)
);

CREATE TABLE IF NOT EXISTS public.seller_webhook_deliveries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL REFERENCES public.sellers(id),
  webhook_id uuid NOT NULL REFERENCES public.seller_webhooks(id) ON DELETE CASCADE,
  event_type text NOT NULL,
  status text NOT NULL DEFAULT 'failed'
    CHECK (status IN ('delivered', 'failed')),
  response_status integer,
  error text,
  created_at timestamptz NOT NULL DEFAULT now()
);

create table if not exists public.social_post_media (
  post_id uuid not null references public.social_posts(id) on delete cascade,
  media_asset_id uuid not null references public.social_media_assets(id) on delete restrict,
  tenant_id uuid not null, position int not null default 0,
  primary key (post_id, media_asset_id)
);

create table if not exists public.social_publish_attempts (
  id uuid primary key default gen_random_uuid(),
  post_target_id uuid not null references public.social_post_targets(id) on delete restrict,
  tenant_id uuid not null, seller_id uuid not null,
  attempt_no int not null,
  idempotency_key text not null unique,  
  result text, error_code text, error_message text,
  http_status int, provider_request_id text,
  started_at timestamptz not null default now(),
  finished_at timestamptz
);

create table if not exists public.social_webhook_deliveries (
  id uuid primary key default gen_random_uuid(),
  endpoint_id uuid not null references public.social_webhook_endpoints(id) on delete restrict,
  tenant_id uuid not null,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check (status in ('pending','delivered','failed')),
  response_status int,
  delivered_at timestamptz,
  created_at timestamptz not null default now()
);

CREATE TABLE IF NOT EXISTS public.support_contact_notes (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id      uuid NOT NULL,
  contact_id     uuid NOT NULL REFERENCES public.support_contacts(id) ON DELETE CASCADE,
  author_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  body           text NOT NULL,
  row_version    integer NOT NULL DEFAULT 1,
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.support_drafts (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   uuid NOT NULL,
  ticket_id   uuid REFERENCES public.support_tickets(id) ON DELETE CASCADE,
  staff_id    uuid NOT NULL REFERENCES public.crm_staff(id) ON DELETE CASCADE,
  body        text NOT NULL DEFAULT '',
  metadata    jsonb NOT NULL DEFAULT '{}'::jsonb,
  row_version integer NOT NULL DEFAULT 1,
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.support_notification_prefs (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   uuid NOT NULL,
  staff_id    uuid NOT NULL REFERENCES public.crm_staff(id) ON DELETE CASCADE,
  event_kind  text NOT NULL,
  channel     text NOT NULL CHECK (channel IN ('in_app','email','push')),
  enabled     boolean NOT NULL DEFAULT true,
  digest      boolean NOT NULL DEFAULT false,
  row_version integer NOT NULL DEFAULT 1,
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, staff_id, event_kind, channel)
);

CREATE TABLE IF NOT EXISTS public.support_notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  recipient_staff_id uuid,
  kind text NOT NULL,
  channel text NOT NULL DEFAULT 'in_app'
    CHECK (channel IN ('in_app','email','push')),
  ticket_id uuid,
  ref text,
  read_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT support_notifications_ticket_fkey
    FOREIGN KEY (tenant_id, ticket_id)
    REFERENCES public.support_tickets(tenant_id, id) ON DELETE CASCADE,
  CONSTRAINT support_notifications_recipient_fkey
    FOREIGN KEY (recipient_staff_id) REFERENCES public.crm_staff(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS public.support_routing_rules (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope            text NOT NULL DEFAULT 'tenant' CHECK (scope IN ('master','tenant')),
  tenant_id        uuid,
  inherits_from_id uuid REFERENCES public.support_routing_rules(id) ON DELETE SET NULL,
  locked_by_master boolean NOT NULL DEFAULT false,
  name             text NOT NULL,
  rule_order       integer NOT NULL DEFAULT 0,   
  conditions       jsonb NOT NULL DEFAULT '{}'::jsonb,
  strategy         text NOT NULL DEFAULT 'manual'
    CHECK (strategy IN ('round_robin','least_loaded','skills_based','manual')),
  target_team_id   uuid REFERENCES public.support_teams(id) ON DELETE SET NULL,
  target_staff_id  uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  set_priority     text CHECK (set_priority IS NULL OR set_priority IN ('low','normal','high','urgent')),
  set_tags         text[] NOT NULL DEFAULT '{}'::text[],
  sla_policy_id    uuid REFERENCES public.support_sla_policies(id) ON DELETE SET NULL,
  is_active        boolean NOT NULL DEFAULT true,
  row_version      integer NOT NULL DEFAULT 1,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now(),
  CHECK ((scope = 'master' AND tenant_id IS NULL) OR (scope = 'tenant' AND tenant_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS public.support_side_conversation_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  side_conversation_id uuid NOT NULL,
  author_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  author_label text,
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT side_messages_conversation_fk
    FOREIGN KEY (tenant_id, side_conversation_id)
    REFERENCES public.support_side_conversations (tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS public.support_side_conversation_participants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  side_conversation_id uuid NOT NULL,
  staff_id uuid REFERENCES public.crm_staff(id) ON DELETE CASCADE,
  email text,
  added_by_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT side_participants_identity_ck CHECK (staff_id IS NOT NULL OR email IS NOT NULL),
  CONSTRAINT side_participants_conversation_fk
    FOREIGN KEY (tenant_id, side_conversation_id)
    REFERENCES public.support_side_conversations (tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS public.support_signatures (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   uuid NOT NULL,
  staff_id    uuid NOT NULL REFERENCES public.crm_staff(id) ON DELETE CASCADE,
  team_id     uuid REFERENCES public.support_teams(id) ON DELETE SET NULL,
  body        text NOT NULL,
  is_default  boolean NOT NULL DEFAULT false,
  row_version integer NOT NULL DEFAULT 1,
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.support_staff_skills (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   uuid NOT NULL,
  staff_id    uuid NOT NULL REFERENCES public.crm_staff(id) ON DELETE CASCADE,
  skill_code  text NOT NULL,
  level       integer NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 5),
  row_version integer NOT NULL DEFAULT 1,
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (staff_id, skill_code)
);

CREATE TABLE IF NOT EXISTS public.support_ticket_access_grants (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id          uuid NOT NULL REFERENCES public.support_tickets(id) ON DELETE CASCADE,
  grantee_tenant_id  uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  level              text NOT NULL CHECK (level IN ('view','collaborate')),
  granted_by_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  granted_at         timestamptz NOT NULL DEFAULT now(),
  revoked_at         timestamptz,
  revoked_by_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  row_version        integer NOT NULL DEFAULT 1,
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.support_time_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  ticket_id uuid NOT NULL,
  staff_id uuid NOT NULL,
  seconds integer NOT NULL CHECK (seconds > 0),
  billable boolean NOT NULL DEFAULT false,
  note text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  row_version integer NOT NULL DEFAULT 1,
  CONSTRAINT support_time_entries_ticket_fk FOREIGN KEY (tenant_id, ticket_id)
    REFERENCES public.support_tickets (tenant_id, id) ON DELETE CASCADE,
  CONSTRAINT support_time_entries_staff_fk FOREIGN KEY (tenant_id, staff_id)
    REFERENCES public.crm_staff (tenant_id, id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS public.support_webhooks_outbound (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  name text NOT NULL,
  url text NOT NULL,
  event_types text[] NOT NULL DEFAULT '{}',
  secret text,
  is_active boolean NOT NULL DEFAULT true,
  created_by_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  row_version integer NOT NULL DEFAULT 1,
  CONSTRAINT support_webhooks_outbound_tenant_id_key UNIQUE (tenant_id, id)
);

CREATE TABLE IF NOT EXISTS "public"."acct_asset_depreciation_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "run_id" "uuid" NOT NULL,
    "asset_book_id" "uuid" NOT NULL,
    "depreciation_amount" numeric(24,6) NOT NULL,
    "accumulated_after" numeric(24,6) NOT NULL,
    "nbv_after" numeric(24,6) NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."acct_payroll_deductions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "deduction_code" "text" NOT NULL,
    "label" "text" NOT NULL,
    "deduction_type" "text" NOT NULL,
    "is_pretax" boolean DEFAULT true NOT NULL,
    "calc_method" "text" DEFAULT 'fixed_amount'::"text" NOT NULL,
    "amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "percent" numeric(6,3),
    "employer_match_percent" numeric(6,3),
    "annual_cap" numeric(14,2),
    "effective_from" "date" DEFAULT CURRENT_DATE NOT NULL,
    "effective_to" "date",
    "is_active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_payroll_deductions_amount_check" CHECK (("amount" >= (0)::numeric)),
    CONSTRAINT "acct_payroll_deductions_calc_method_check" CHECK (("calc_method" = ANY (ARRAY['fixed_amount'::"text", 'percent_of_gross'::"text"]))),
    CONSTRAINT "acct_payroll_deductions_check" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "acct_payroll_deductions_deduction_type_check" CHECK (("deduction_type" = ANY (ARRAY['health_insurance'::"text", 'dental'::"text", 'vision'::"text", 'retirement_401k'::"text", 'retirement_roth'::"text", 'hsa'::"text", 'fsa'::"text", 'garnishment'::"text", 'child_support'::"text", 'union_dues'::"text", 'loan_repayment'::"text", 'uniform'::"text", 'other'::"text"]))),
    CONSTRAINT "acct_payroll_deductions_employer_match_percent_check" CHECK ((("employer_match_percent" IS NULL) OR ("employer_match_percent" >= (0)::numeric))),
    CONSTRAINT "acct_payroll_deductions_percent_check" CHECK ((("percent" IS NULL) OR (("percent" >= (0)::numeric) AND ("percent" <= (100)::numeric))))
);

CREATE TABLE IF NOT EXISTS "public"."acct_payroll_run_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "payroll_run_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "regular_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "overtime_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "holiday_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "pto_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "regular_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "overtime_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "commission_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "bonus_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "tips_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "gross_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "federal_income_tax" numeric(14,2) DEFAULT 0 NOT NULL,
    "state_income_tax" numeric(14,2) DEFAULT 0 NOT NULL,
    "local_income_tax" numeric(14,2) DEFAULT 0 NOT NULL,
    "social_security_ee" numeric(14,2) DEFAULT 0 NOT NULL,
    "medicare_ee" numeric(14,2) DEFAULT 0 NOT NULL,
    "social_security_er" numeric(14,2) DEFAULT 0 NOT NULL,
    "medicare_er" numeric(14,2) DEFAULT 0 NOT NULL,
    "futa_er" numeric(14,2) DEFAULT 0 NOT NULL,
    "suta_er" numeric(14,2) DEFAULT 0 NOT NULL,
    "pretax_deductions" numeric(14,2) DEFAULT 0 NOT NULL,
    "posttax_deductions" numeric(14,2) DEFAULT 0 NOT NULL,
    "net_pay" numeric(14,2) DEFAULT 0 NOT NULL,
    "payment_status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "payment_reference" "text",
    "paystub_url" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_payroll_run_items_payment_status_check" CHECK (("payment_status" = ANY (ARRAY['pending'::"text", 'issued'::"text", 'paid'::"text", 'failed'::"text", 'voided'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_payroll_tax_forms" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "employee_id" "uuid",
    "vendor_id" "uuid",
    "form_type" "text" NOT NULL,
    "tax_year" integer NOT NULL,
    "period_label" "text",
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "document_url" "text",
    "filed_at" timestamp with time zone,
    "filed_by" "uuid",
    "confirmation_number" "text",
    "box_values" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_payroll_tax_forms_check" CHECK ((("employee_id" IS NOT NULL) OR ("vendor_id" IS NOT NULL) OR ("form_type" = ANY (ARRAY['940'::"text", '941'::"text"])))),
    CONSTRAINT "acct_payroll_tax_forms_form_type_check" CHECK (("form_type" = ANY (ARRAY['W-2'::"text", 'W-4'::"text", 'W-9'::"text", '1099-NEC'::"text", '1099-MISC'::"text", '940'::"text", '941'::"text", 'I-9'::"text", 'state_withholding'::"text"]))),
    CONSTRAINT "acct_payroll_tax_forms_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'generated'::"text", 'filed'::"text", 'accepted'::"text", 'rejected'::"text", 'amended'::"text", 'void'::"text"]))),
    CONSTRAINT "acct_payroll_tax_forms_tax_year_check" CHECK ((("tax_year" >= 2000) AND ("tax_year" <= 2200)))
);

CREATE TABLE IF NOT EXISTS "public"."acct_revenue_recognition_schedules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "obligation_id" "uuid" NOT NULL,
    "period_id" "uuid" NOT NULL,
    "scheduled_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "recognized_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "journal_id" "uuid",
    "status" "text" DEFAULT 'scheduled'::"text" NOT NULL,
    CONSTRAINT "acct_revenue_recognition_schedules_status_allowed" CHECK (("status" = ANY (ARRAY['scheduled'::"text", 'recognized'::"text", 'deferred'::"text", 'adjusted'::"text", 'reversed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."acct_timesheets" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "pay_period_id" "uuid",
    "work_date" "date" NOT NULL,
    "clock_in" timestamp with time zone,
    "clock_out" timestamp with time zone,
    "break_minutes" integer DEFAULT 0 NOT NULL,
    "regular_hours" numeric(6,2) DEFAULT 0 NOT NULL,
    "overtime_hours" numeric(6,2) DEFAULT 0 NOT NULL,
    "holiday_hours" numeric(6,2) DEFAULT 0 NOT NULL,
    "pto_hours" numeric(6,2) DEFAULT 0 NOT NULL,
    "unpaid_hours" numeric(6,2) DEFAULT 0 NOT NULL,
    "location_id" "uuid",
    "source" "text" DEFAULT 'manual'::"text" NOT NULL,
    "time_clock_entry_id" "uuid",
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "approved_by" "uuid",
    "approved_at" timestamp with time zone,
    "edit_reason" "text",
    "notes" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "acct_timesheets_break_minutes_check" CHECK (("break_minutes" >= 0)),
    CONSTRAINT "acct_timesheets_check" CHECK ((("clock_out" IS NULL) OR ("clock_in" IS NULL) OR ("clock_out" >= "clock_in"))),
    CONSTRAINT "acct_timesheets_holiday_hours_check" CHECK (("holiday_hours" >= (0)::numeric)),
    CONSTRAINT "acct_timesheets_overtime_hours_check" CHECK (("overtime_hours" >= (0)::numeric)),
    CONSTRAINT "acct_timesheets_pto_hours_check" CHECK (("pto_hours" >= (0)::numeric)),
    CONSTRAINT "acct_timesheets_regular_hours_check" CHECK (("regular_hours" >= (0)::numeric)),
    CONSTRAINT "acct_timesheets_source_check" CHECK (("source" = ANY (ARRAY['manual'::"text", 'time_clock'::"text", 'imported'::"text", 'scheduled_auto'::"text"]))),
    CONSTRAINT "acct_timesheets_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'submitted'::"text", 'approved'::"text", 'rejected'::"text", 'locked'::"text"]))),
    CONSTRAINT "acct_timesheets_unpaid_hours_check" CHECK (("unpaid_hours" >= (0)::numeric))
);

CREATE TABLE public.ad_creatives (
    id           BIGSERIAL PRIMARY KEY,

    campaign_id  BIGINT NOT NULL
        REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,

    group_id     BIGINT NOT NULL
        REFERENCES public.ad_campaign_groups(id) ON DELETE CASCADE,

    name         VARCHAR(200) NOT NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'active',

    asset_url    TEXT NOT NULL,
    click_url    TEXT NOT NULL,

    headline     TEXT,
    body         TEXT,
    cta          TEXT,

    width        INTEGER NOT NULL,
    height       INTEGER NOT NULL,

    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT ad_creatives_status_chk
        CHECK (status IN ('active','paused','archived')),
    CHECK (width > 0),
    CHECK (height > 0)
);

CREATE TABLE IF NOT EXISTS public.ad_frequency_caps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid NOT NULL REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  group_id uuid REFERENCES public.ad_groups(id) ON DELETE CASCADE,
  max_impressions integer NOT NULL DEFAULT 3,
  window_hours integer NOT NULL DEFAULT 24,
  scope text NOT NULL DEFAULT 'user',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_v2_campaign_billing (
  campaign_id            BIGINT PRIMARY KEY
    REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  account_id             UUID
    REFERENCES public.ad_accounts(id) ON DELETE SET NULL,
  billed_millicents      BIGINT NOT NULL DEFAULT 0
    CHECK (billed_millicents >= 0),
  pending_millicents     BIGINT NOT NULL DEFAULT 0
    CHECK (pending_millicents >= 0),
  pending_transaction_id UUID
    REFERENCES public.ad_transactions(id) ON DELETE SET NULL,
  last_transaction_id    UUID
    REFERENCES public.ad_transactions(id) ON DELETE SET NULL,
  last_charged_at        TIMESTAMPTZ,
  created_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (pending_millicents = 0 OR pending_transaction_id IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS "public"."bank_transactions" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "bank_account_id" "uuid" NOT NULL,
    "date" "date" NOT NULL,
    "type" "text" NOT NULL,
    "amount" numeric(18,4) NOT NULL,
    "description" "text",
    "reference" "text",
    "payee" "text",
    "is_reconciled" boolean DEFAULT false NOT NULL,
    "reconciled_at" timestamp with time zone,
    "reconciliation_id" "uuid",
    "matched_journal_id" "uuid",
    "matched_account_id" "uuid",
    "is_matched" boolean DEFAULT false NOT NULL,
    "stripe_transaction_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."bills" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "number" "text" NOT NULL,
    "vendor_id" "text" NOT NULL,
    "issue_date" "date" NOT NULL,
    "due_date" "date",
    "status" "public"."bill_status" DEFAULT 'draft'::"public"."bill_status" NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "exchange_rate" numeric(18,8) DEFAULT 1.0 NOT NULL,
    "subtotal" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_total" numeric(18,4) DEFAULT 0 NOT NULL,
    "total" numeric(18,4) DEFAULT 0 NOT NULL,
    "amount_paid" numeric(18,4) DEFAULT 0 NOT NULL,
    "ap_account_id" "uuid",
    "notes" "text",
    "journal_id" "uuid",
    "paid_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."checkouts" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "slug" "text" NOT NULL,
    "customer_id" "text",
    "invoice_id" "text",
    "amount" numeric(18,4) NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "description" "text",
    "status" "public"."checkout_status" DEFAULT 'active'::"public"."checkout_status" NOT NULL,
    "expires_at" timestamp with time zone,
    "paid_at" timestamp with time zone,
    "payment_id" "text",
    "provider" "text",
    "provider_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_orders" (
    "id" "text" NOT NULL,
    "tenant_id" "uuid",
    "stripe_checkout_id" "text",
    "stripe_payment_intent_id" "text",
    "customer_email" "text",
    "customer_id" "text",
    "total_amount" "text",
    "status" "text" DEFAULT 'confirmed'::"text",
    "fulfillment_status" "text" DEFAULT 'pending'::"text",
    "fulfillment_method" "text",
    "tracking_number" "text",
    "carrier" "text",
    "shipping_address" "text",
    "notes" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "tracking_status" "text" DEFAULT 'PRE_TRANSIT'::"text",
    "coupon_id" "uuid",
    "payment_status" "text" DEFAULT 'unpaid'::"text" NOT NULL,
    "email" "text",
    "subtotal" "text"
);

CREATE TABLE IF NOT EXISTS "public"."commerce_registers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "branch_id" "uuid" NOT NULL,
    "department_id" "uuid",
    "register_number" "text" NOT NULL,
    "name" "text" NOT NULL,
    "device_id" "text",
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_registers_status_allowed" CHECK (("status" = ANY (ARRAY['active'::"text", 'inactive'::"text", 'maintenance'::"text", 'retired'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "subscription_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "old_status" "text",
    "new_status" "text",
    "effective_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_invoices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "subscription_id" "uuid" NOT NULL,
    "invoice_number" "text" NOT NULL,
    "acct_invoice_id" "uuid",
    "period_start" "date" NOT NULL,
    "period_end" "date" NOT NULL,
    "subtotal" numeric(24,6) DEFAULT 0 NOT NULL,
    "discount_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "total" numeric(24,6) DEFAULT 0 NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "due_date" "date",
    "paid_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_subscription_invoices_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'open'::"text", 'paid'::"text", 'past_due'::"text", 'void'::"text", 'uncollectible'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_automation_enrollments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "workflow_id" "uuid" NOT NULL,
    "customer_id" "uuid",
    "pet_id" "uuid",
    "appointment_id" "uuid",
    "status" "text" DEFAULT 'running'::"text" NOT NULL,
    "current_step" integer DEFAULT 0 NOT NULL,
    "scheduled_for" timestamp with time zone,
    "started_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "last_error" "text",
    "context" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_automation_enrollments_status_check" CHECK (("status" = ANY (ARRAY['queued'::"text", 'running'::"text", 'waiting'::"text", 'completed'::"text", 'failed'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."customer_memberships" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "text" NOT NULL,
    "plan_id" "uuid" NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "started_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "ends_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."customer_statements" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "text" NOT NULL,
    "statement_type" "text" DEFAULT 'ar_aging'::"text" NOT NULL,
    "period_start" "date" NOT NULL,
    "period_end" "date" NOT NULL,
    "opening_balance" numeric(18,4) DEFAULT 0 NOT NULL,
    "closing_balance" numeric(18,4) DEFAULT 0 NOT NULL,
    "payload" "jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_product_skus" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "product_id" "uuid" NOT NULL,
    "variant_id" "uuid",
    "sku" "text" NOT NULL,
    "barcode" "text",
    "uom" "text" DEFAULT 'EA'::"text" NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "standard_cost" numeric(18,6) DEFAULT 0 NOT NULL,
    "weight" numeric(18,6),
    "weight_uom" "text",
    "length" numeric(18,6),
    "width" numeric(18,6),
    "height" numeric(18,6),
    "dimension_uom" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."estimates" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "number" "text" NOT NULL,
    "customer_id" "text" NOT NULL,
    "issue_date" "date" NOT NULL,
    "expiry_date" "date",
    "status" "public"."estimate_status" DEFAULT 'draft'::"public"."estimate_status" NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "exchange_rate" numeric(18,8) DEFAULT 1.0 NOT NULL,
    "subtotal" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_total" numeric(18,4) DEFAULT 0 NOT NULL,
    "total" numeric(18,4) DEFAULT 0 NOT NULL,
    "notes" "text",
    "terms" "text",
    "converted_invoice_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."offers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "seller_id" "uuid" NOT NULL,
    "variant_id" "uuid" NOT NULL,
    "price" numeric(10,2) NOT NULL,
    "compare_at_price" numeric(10,2),
    "member_price" numeric(10,2),
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "item_condition" "text" DEFAULT 'new'::"text" NOT NULL,
    "fulfillment_method" "text" DEFAULT 'retailer'::"text" NOT NULL,
    "handling_days" smallint DEFAULT 1 NOT NULL,
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "offers_compare_at_price_check" CHECK (("compare_at_price" >= (0)::numeric)),
    CONSTRAINT "offers_fulfillment_method_check" CHECK (("fulfillment_method" = ANY (ARRAY['retailer'::"text", 'seller'::"text"]))),
    CONSTRAINT "offers_item_condition_check" CHECK (("item_condition" = ANY (ARRAY['new'::"text", 'refurbished'::"text"]))),
    CONSTRAINT "offers_member_price_check" CHECK (("member_price" >= (0)::numeric)),
    CONSTRAINT "offers_price_check" CHECK (("price" >= (0)::numeric)),
    CONSTRAINT "offers_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'active'::"text", 'paused'::"text", 'suppressed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."payroll_timesheets" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "week_start" "date" NOT NULL,
    "week_end" "date" NOT NULL,
    "hours_regular" numeric(18,4) DEFAULT 0 NOT NULL,
    "hours_overtime" numeric(18,4) DEFAULT 0 NOT NULL,
    "hours_pto" numeric(18,4) DEFAULT 0 NOT NULL,
    "hours_sick" numeric(18,4) DEFAULT 0 NOT NULL,
    "notes" "text",
    "status" "text" DEFAULT 'draft'::"text" NOT NULL,
    "approved_by" "text",
    "approved_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."receipts" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "number" "text" NOT NULL,
    "customer_id" "text",
    "receipt_date" "date" NOT NULL,
    "kind" "public"."receipt_kind" DEFAULT 'sale'::"public"."receipt_kind" NOT NULL,
    "amount" numeric(18,4) NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "method" "public"."payment_method" DEFAULT 'cash'::"public"."payment_method" NOT NULL,
    "deposit_account_id" "uuid" NOT NULL,
    "revenue_account_id" "uuid",
    "notes" "text",
    "journal_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."reconciliations" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "bank_account_id" "uuid" NOT NULL,
    "start_date" "date" NOT NULL,
    "end_date" "date" NOT NULL,
    "opening_balance" numeric(18,4) NOT NULL,
    "closing_balance" numeric(18,4) NOT NULL,
    "state" "public"."rec_state" DEFAULT 'in_progress'::"public"."rec_state" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."recurring_invoices" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "text" NOT NULL,
    "name" "text" NOT NULL,
    "frequency" "public"."recurring_freq" DEFAULT 'monthly'::"public"."recurring_freq" NOT NULL,
    "interval_n" integer DEFAULT 1 NOT NULL,
    "start_date" "date" NOT NULL,
    "end_date" "date",
    "next_date" "date" NOT NULL,
    "last_run_date" "date",
    "is_active" boolean DEFAULT true NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "notes" "text",
    "terms" "text",
    "subtotal" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_total" numeric(18,4) DEFAULT 0 NOT NULL,
    "total" numeric(18,4) DEFAULT 0 NOT NULL,
    "auto_send" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."reviews" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "product_id" "uuid" NOT NULL,
    "customer_id" "text",
    "author_name" "text",
    "rating" smallint NOT NULL,
    "title" "text",
    "body" "text",
    "is_verified_purchase" boolean DEFAULT false,
    "is_published" boolean DEFAULT false,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "status" "text" DEFAULT 'published'::"text" NOT NULL,
    CONSTRAINT "reviews_rating_check" CHECK ((("rating" >= 1) AND ("rating" <= 5))),
    CONSTRAINT "reviews_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'published'::"text", 'rejected'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."sales_orders" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "number" "text" NOT NULL,
    "customer_id" "text" NOT NULL,
    "issue_date" "date" NOT NULL,
    "expected_date" "date",
    "status" "public"."order_status" DEFAULT 'draft'::"public"."order_status" NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "subtotal" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_total" numeric(18,4) DEFAULT 0 NOT NULL,
    "total" numeric(18,4) DEFAULT 0 NOT NULL,
    "notes" "text",
    "converted_invoice_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.support_webhook_deliveries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  webhook_id uuid NOT NULL,
  ticket_id uuid,
  event_type text NOT NULL,
  event_id uuid,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  status text NOT NULL DEFAULT 'queued'
    CHECK (status IN ('queued', 'recorded', 'delivered', 'failed')),
  attempts integer NOT NULL DEFAULT 0,
  signature text,
  response_status integer,
  last_error text,
  job_id uuid REFERENCES public.support_jobs(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  delivered_at timestamptz,
  CONSTRAINT support_webhook_deliveries_webhook_fk
    FOREIGN KEY (tenant_id, webhook_id)
    REFERENCES public.support_webhooks_outbound (tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "public"."variant_axis_values" (
    "variant_id" "uuid" NOT NULL,
    "attribute_value_id" "uuid" NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ad_analytics (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid NOT NULL REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  creative_id uuid REFERENCES public.ad_creatives(id) ON DELETE SET NULL,
  event_type text,
  placement text,
  date timestamptz DEFAULT now(),
  impressions integer DEFAULT 0,
  reach integer DEFAULT 0,
  clicks integer DEFAULT 0,
  spend double precision DEFAULT 0,
  conversions integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ad_campaign_splits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id uuid NOT NULL REFERENCES public.ad_campaigns(id) ON DELETE CASCADE,
  variant text NOT NULL,
  weight double precision NOT NULL DEFAULT 50,
  creative_id uuid REFERENCES public.ad_creatives(id) ON DELETE SET NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE public.ad_creative_assets (
    id          BIGSERIAL PRIMARY KEY,
    creative_id BIGINT NOT NULL
        REFERENCES public.ad_creatives(id) ON DELETE CASCADE,
    kind        VARCHAR(30) NOT NULL,
    asset_url   TEXT NOT NULL,
    meta        JSONB,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ad_creative_assets_kind_chk
        CHECK (kind IN ('audio','video','companion_image','captions','logo'))
);

CREATE TABLE public.ad_experiment_variants (
    id            BIGSERIAL PRIMARY KEY,
    experiment_id BIGINT NOT NULL
        REFERENCES public.ad_experiments(id) ON DELETE CASCADE,
    creative_id   BIGINT NOT NULL
        REFERENCES public.ad_creatives(id) ON DELETE CASCADE,
    weight        INTEGER NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (weight > 0),
    UNIQUE (experiment_id, creative_id)
);

CREATE TABLE IF NOT EXISTS "public"."bill_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "bill_id" "uuid" NOT NULL,
    "product_id" "text",
    "inventory_item_id" "text",
    "account_id" "uuid" NOT NULL,
    "tax_id" "uuid",
    "description" "text",
    "quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "discount" numeric(18,4) DEFAULT 0 NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_catalog_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid",
    "service_id" "uuid",
    "item_type" "text" DEFAULT 'product'::"text" NOT NULL,
    "sku" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "short_description" "text",
    "brand" "text",
    "unit_of_measure" "text" DEFAULT 'ea'::"text" NOT NULL,
    "taxable" boolean DEFAULT true NOT NULL,
    "tax_code_id" "uuid",
    "active" boolean DEFAULT true NOT NULL,
    "pos_enabled" boolean DEFAULT true NOT NULL,
    "ecommerce_enabled" boolean DEFAULT false NOT NULL,
    "purchasable" boolean DEFAULT true NOT NULL,
    "sellable" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_inventory_alerts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid",
    "warehouse_id" "uuid",
    "alert_type" "text" NOT NULL,
    "severity" "text" DEFAULT 'warning'::"text" NOT NULL,
    "current_quantity" numeric(24,6),
    "threshold_quantity" numeric(24,6),
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "resolved_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_inventory_alerts_status_allowed" CHECK (("status" = ANY (ARRAY['open'::"text", 'acknowledged'::"text", 'resolved'::"text", 'dismissed'::"text", 'expired'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_inventory_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid",
    "warehouse_id" "uuid",
    "location_id" "uuid",
    "movement_id" "uuid",
    "event_type" "text" NOT NULL,
    "quantity" numeric(24,6),
    "source_type" "text",
    "source_id" "uuid",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_register_sessions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "register_id" "uuid" NOT NULL,
    "opened_by" "uuid",
    "closed_by" "uuid",
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "opening_cash" numeric(24,6) DEFAULT 0 NOT NULL,
    "expected_cash" numeric(24,6) DEFAULT 0 NOT NULL,
    "counted_cash" numeric(24,6),
    "variance" numeric(24,6),
    "opened_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "closed_at" timestamp with time zone,
    "notes" "text",
    CONSTRAINT "commerce_register_sessions_status_allowed" CHECK (("status" = ANY (ARRAY['open'::"text", 'suspended'::"text", 'closed'::"text", 'reconciled'::"text", 'discrepancy'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."crm_automation_runs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "workflow_id" "uuid" NOT NULL,
    "enrollment_id" "uuid",
    "action_type" "text" NOT NULL,
    "status" "text" NOT NULL,
    "scheduled_for" timestamp with time zone,
    "executed_at" timestamp with time zone,
    "result" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_automation_runs_status_check" CHECK (("status" = ANY (ARRAY['queued'::"text", 'running'::"text", 'succeeded'::"text", 'failed'::"text", 'skipped'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."erp_goods_receipt_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "receipt_id" "uuid" NOT NULL,
    "purchase_order_line_id" "uuid",
    "sku_id" "uuid" NOT NULL,
    "location_id" "uuid" NOT NULL,
    "lot_id" "uuid",
    "quantity_received" numeric(18,4) NOT NULL,
    "unit_cost" numeric(18,6) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_goods_receipt_lines_quantity_received_check" CHECK (("quantity_received" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_cost_layers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "warehouse_id" "uuid" NOT NULL,
    "lot_id" "uuid",
    "costing_method" "text" DEFAULT 'average'::"text" NOT NULL,
    "quantity_remaining" numeric(18,4) DEFAULT 0 NOT NULL,
    "unit_cost" numeric(18,6) DEFAULT 0 NOT NULL,
    "source_movement_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_count_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "count_session_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "location_id" "uuid" NOT NULL,
    "expected_quantity" numeric(18,4) DEFAULT 0 NOT NULL,
    "counted_quantity" numeric(18,4),
    "variance_quantity" numeric(18,4),
    "unit_cost" numeric(18,6) DEFAULT 0 NOT NULL,
    "variance_value" numeric(20,6),
    "counted_by" "uuid",
    "counted_at" timestamp with time zone
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_reservations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "warehouse_id" "uuid" NOT NULL,
    "location_id" "uuid",
    "source_order_id" "uuid",
    "source_order_line_id" "uuid",
    "quantity" numeric(18,4) NOT NULL,
    "status" "text" DEFAULT 'reserved'::"text" NOT NULL,
    "priority" integer DEFAULT 0 NOT NULL,
    "expires_at" timestamp with time zone,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "released_at" timestamp with time zone,
    CONSTRAINT "erp_inventory_reservations_quantity_check" CHECK (("quantity" > (0)::numeric)),
    CONSTRAINT "erp_inventory_reservations_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'reserved'::"text", 'released'::"text", 'fulfilled'::"text", 'expired'::"text", 'cancelled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_serial_numbers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "serial_number" "text" NOT NULL,
    "lot_id" "uuid",
    "status" "public"."erp_inventory_status" DEFAULT 'available'::"public"."erp_inventory_status" NOT NULL,
    "location_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_inventory_transfer_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "transfer_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "quantity" numeric(18,4) NOT NULL,
    "shipped_quantity" numeric(18,4) DEFAULT 0 NOT NULL,
    "received_quantity" numeric(18,4) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_inventory_transfer_lines_check" CHECK (("shipped_quantity" <= "quantity")),
    CONSTRAINT "erp_inventory_transfer_lines_check1" CHECK (("received_quantity" <= "shipped_quantity")),
    CONSTRAINT "erp_inventory_transfer_lines_quantity_check" CHECK (("quantity" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."erp_package_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "package_id" "uuid" NOT NULL,
    "fulfillment_line_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "quantity" numeric(18,4) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_package_items_quantity_check" CHECK (("quantity" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."erp_pick_task_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "pick_task_id" "uuid" NOT NULL,
    "fulfillment_line_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "location_id" "uuid" NOT NULL,
    "quantity_requested" numeric(18,4) NOT NULL,
    "quantity_picked" numeric(18,4) DEFAULT 0 NOT NULL,
    "quantity_short" numeric(18,4) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_pick_task_lines_check" CHECK ((("quantity_picked" + "quantity_short") <= "quantity_requested")),
    CONSTRAINT "erp_pick_task_lines_quantity_picked_check" CHECK (("quantity_picked" >= (0)::numeric)),
    CONSTRAINT "erp_pick_task_lines_quantity_requested_check" CHECK (("quantity_requested" > (0)::numeric)),
    CONSTRAINT "erp_pick_task_lines_quantity_short_check" CHECK (("quantity_short" >= (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."erp_product_barcodes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "barcode" "text" NOT NULL,
    "barcode_type" "text" DEFAULT 'UPC'::"text" NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."erp_replenishment_recommendations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "warehouse_id" "uuid" NOT NULL,
    "vendor_id" "uuid",
    "status" "public"."erp_replenishment_status" DEFAULT 'recommended'::"public"."erp_replenishment_status" NOT NULL,
    "current_on_hand" numeric(18,4) DEFAULT 0 NOT NULL,
    "reserved_quantity" numeric(18,4) DEFAULT 0 NOT NULL,
    "available_quantity" numeric(18,4) DEFAULT 0 NOT NULL,
    "recommended_quantity" numeric(18,4) NOT NULL,
    "reason" "text",
    "recommended_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "approved_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_replenishment_recommendations_recommended_quantity_check" CHECK (("recommended_quantity" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."erp_uom_conversions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sku_id" "uuid",
    "from_uom" "text" NOT NULL,
    "to_uom" "text" NOT NULL,
    "conversion_factor" numeric(18,8) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "erp_uom_conversions_conversion_factor_check" CHECK (("conversion_factor" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."erp_vendor_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "vendor_id" "uuid" NOT NULL,
    "sku_id" "uuid" NOT NULL,
    "vendor_sku" "text",
    "unit_cost" numeric(18,6) DEFAULT 0 NOT NULL,
    "minimum_order_quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "order_multiple" numeric(18,4) DEFAULT 1 NOT NULL,
    "lead_time_days" integer DEFAULT 0 NOT NULL,
    "is_preferred" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."estimate_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "estimate_id" "uuid" NOT NULL,
    "product_id" "text",
    "account_id" "uuid" NOT NULL,
    "tax_id" "uuid",
    "description" "text",
    "quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "discount" numeric(18,4) DEFAULT 0 NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE public.fulfillment_packages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  order_id text NOT NULL REFERENCES public.commerce_orders(id) ON DELETE CASCADE,
  seller_order_id text REFERENCES public.commerce_orders(id) ON DELETE SET NULL,
  seller_id uuid,
  group_key text NOT NULL,
  source text NOT NULL DEFAULT 'quote'
    CHECK (source IN ('quote', 'legacy')),
  fulfillment_method text NOT NULL DEFAULT 'ship',
  origin_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  parcel_snapshot jsonb,
  packaging_plan text,
  service_level text,
  service_snapshot jsonb,
  state text NOT NULL DEFAULT 'awaiting_eligibility'
    CHECK (state IN (
      'awaiting_eligibility', 'ready_for_label', 'label_requested',
      'label_available', 'in_transit', 'out_for_delivery', 'delivered',
      'exception', 'cancelled'
    )),
  tracking_number text,
  carrier text,
  tracking_status text,
  label_id text,
  label_url text,
  label_provider text,
  label_cost_cents integer,
  label_test_mode boolean,
  label_purchased_at timestamptz,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, order_id, group_key)
);

CREATE TABLE IF NOT EXISTS "public"."payroll_run_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "payroll_run_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "timesheet_id" "uuid",
    "hours_regular" numeric(18,4) DEFAULT 0 NOT NULL,
    "hours_overtime" numeric(18,4) DEFAULT 0 NOT NULL,
    "gross_wages" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_withheld" numeric(18,4) DEFAULT 0 NOT NULL,
    "net_paid" numeric(18,4) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."purchase_orders" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "number" "text" NOT NULL,
    "vendor_id" "text" NOT NULL,
    "issue_date" "date" NOT NULL,
    "expected_date" "date",
    "status" "public"."order_status" DEFAULT 'draft'::"public"."order_status" NOT NULL,
    "currency" "text" DEFAULT 'USD'::"text" NOT NULL,
    "subtotal" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_total" numeric(18,4) DEFAULT 0 NOT NULL,
    "total" numeric(18,4) DEFAULT 0 NOT NULL,
    "notes" "text",
    "converted_bill_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "brand_id" "uuid",
    "po_number" "text"
);

CREATE TABLE IF NOT EXISTS "public"."receipt_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "receipt_id" "uuid" NOT NULL,
    "product_id" "text",
    "inventory_item_id" "text",
    "account_id" "uuid" NOT NULL,
    "description" "text",
    "quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "tax_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."recurring_invoice_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "recurring_id" "uuid" NOT NULL,
    "product_id" "text",
    "account_id" "uuid" NOT NULL,
    "tax_id" "uuid",
    "description" "text",
    "quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "discount" numeric(18,4) DEFAULT 0 NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."sales_order_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "sales_order_id" "uuid" NOT NULL,
    "product_id" "text",
    "inventory_item_id" "text",
    "account_id" "uuid" NOT NULL,
    "tax_id" "uuid",
    "description" "text",
    "quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "discount" numeric(18,4) DEFAULT 0 NOT NULL,
    "fulfilled_qty" numeric(18,4) DEFAULT 0 NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE public.seller_settlements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  seller_id uuid NOT NULL,
  order_id text NOT NULL REFERENCES public.commerce_orders(id),
  seller_order_id text,
  via text NOT NULL DEFAULT 'collect'
    CHECK (via IN ('collect', 'destination_charge')),
  state text NOT NULL DEFAULT 'pending'
    CHECK (state IN ('pending', 'settled', 'partially_reversed', 'reversed')),
  pending_reason text,
  items_cents bigint NOT NULL DEFAULT 0,
  shipping_cents bigint NOT NULL DEFAULT 0,
  discount_cents bigint NOT NULL DEFAULT 0,
  gross_cents bigint NOT NULL DEFAULT 0,
  commission_cents bigint NOT NULL DEFAULT 0,
  fees_cents bigint NOT NULL DEFAULT 0,
  fee_breakdown jsonb NOT NULL DEFAULT '{}'::jsonb,
  net_cents bigint NOT NULL DEFAULT 0,
  currency text NOT NULL DEFAULT 'usd',
  stripe_account_id text,
  stripe_transfer_id text,
  stripe_charge_id text,
  transfer_group text,
  idempotency_key text NOT NULL,
  execute_after timestamptz,
  executed_at timestamptz,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, order_id, seller_id),
  UNIQUE (idempotency_key)
);

CREATE TABLE IF NOT EXISTS public.catalog_bundle_components (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  bundle_id uuid NOT NULL REFERENCES public.catalog_bundles(id) ON DELETE CASCADE,
  catalog_item_id uuid NOT NULL REFERENCES public.commerce_catalog_items(id),
  sku_id uuid REFERENCES public.erp_product_skus(id),
  quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.catalog_gtins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES public.tenants(id),
  catalog_item_id uuid NOT NULL REFERENCES public.commerce_catalog_items(id) ON DELETE CASCADE,
  gtin text NOT NULL CHECK (gtin ~ '^[0-9]{8}$|^[0-9]{12}$|^[0-9]{13}$|^[0-9]{14}$'),
  gtin_type text NOT NULL CHECK (gtin_type IN ('GTIN-8','UPC-A','GTIN-13','GTIN-14')),
  is_primary boolean NOT NULL DEFAULT true,
  source text NOT NULL DEFAULT 'admin' CHECK (source IN ('admin','seller','import','supplier_feed')),
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."commerce_accounting_mappings" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "mapping_type" "text" NOT NULL,
    "catalog_item_id" "uuid",
    "payment_method_id" "uuid",
    "tax_code_id" "uuid",
    "revenue_account_id" "uuid",
    "inventory_account_id" "uuid",
    "cogs_account_id" "uuid",
    "cash_account_id" "uuid",
    "active" boolean DEFAULT true NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_barcodes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid" NOT NULL,
    "barcode" "text" NOT NULL,
    "barcode_type" "text" DEFAULT 'UPC'::"text" NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL,
    "active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_carts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid",
    "pet_id" "uuid",
    "register_session_id" "uuid",
    "channel_id" "uuid",
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "subtotal" numeric(24,6) DEFAULT 0 NOT NULL,
    "discount_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "shipping_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "total" numeric(24,6) DEFAULT 0 NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_carts_status_allowed" CHECK (("status" = ANY (ARRAY['active'::"text", 'abandoned'::"text", 'converted'::"text", 'expired'::"text", 'merged'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_cash_movements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "register_session_id" "uuid" NOT NULL,
    "movement_type" "text" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "reason" "text",
    "reference_type" "text",
    "reference_id" "uuid",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_catalog_category_map" (
    "catalog_item_id" "uuid" NOT NULL,
    "category_id" "uuid" NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_channel_products" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "channel_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid" NOT NULL,
    "external_product_id" "text",
    "external_variant_id" "text",
    "external_url" "text",
    "published" boolean DEFAULT false NOT NULL,
    "sync_status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "sync_error" "text",
    "last_synced_at" timestamp with time zone,
    CONSTRAINT "commerce_channel_products_sync_status_allowed" CHECK (("sync_status" = ANY (ARRAY['pending'::"text", 'syncing'::"text", 'synced'::"text", 'failed'::"text", 'out_of_sync'::"text", 'disabled'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_prices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "price_list_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid" NOT NULL,
    "price" numeric(24,6) NOT NULL,
    "compare_at_price" numeric(24,6),
    "minimum_price" numeric(24,6),
    "cost_price" numeric(24,6),
    "valid_from" timestamp with time zone DEFAULT "now"() NOT NULL,
    "valid_to" timestamp with time zone,
    CONSTRAINT "commerce_prices_price_check" CHECK (("price" >= (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_product_media" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid" NOT NULL,
    "media_type" "text" DEFAULT 'image'::"text" NOT NULL,
    "url" "text" NOT NULL,
    "alt_text" "text",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_primary" boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_product_tags" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid" NOT NULL,
    "tag" "text" NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_promotion_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "promotion_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid",
    "category_id" "uuid",
    "minimum_quantity" numeric(24,6),
    "discount_value" numeric(24,6)
);

CREATE TABLE IF NOT EXISTS "public"."commerce_register_closures" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "register_session_id" "uuid" NOT NULL,
    "closure_date" "date" NOT NULL,
    "transaction_count" integer DEFAULT 0 NOT NULL,
    "gross_sales" numeric(24,6) DEFAULT 0 NOT NULL,
    "discounts" numeric(24,6) DEFAULT 0 NOT NULL,
    "refunds" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax" numeric(24,6) DEFAULT 0 NOT NULL,
    "net_sales" numeric(24,6) DEFAULT 0 NOT NULL,
    "cash_sales" numeric(24,6) DEFAULT 0 NOT NULL,
    "card_sales" numeric(24,6) DEFAULT 0 NOT NULL,
    "other_sales" numeric(24,6) DEFAULT 0 NOT NULL,
    "expected_cash" numeric(24,6) DEFAULT 0 NOT NULL,
    "counted_cash" numeric(24,6),
    "variance" numeric(24,6),
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "closed_by" "uuid",
    "closed_at" timestamp with time zone,
    CONSTRAINT "commerce_register_closures_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'balanced'::"text", 'over'::"text", 'short'::"text", 'approved'::"text", 'disputed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "subscription_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid",
    "service_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(24,6) DEFAULT 1 NOT NULL,
    "unit_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "active" boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_plan_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "plan_id" "uuid" NOT NULL,
    "catalog_item_id" "uuid",
    "service_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(24,6) DEFAULT 1 NOT NULL,
    "recurring_price" numeric(24,6) DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."crm_product_recommendations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "customer_id" "uuid",
    "pet_id" "uuid",
    "appointment_id" "uuid",
    "catalog_item_id" "uuid",
    "product_name" "text" NOT NULL,
    "recommended_by" "uuid",
    "reason" "text",
    "priority" "text" DEFAULT 'suggested'::"text" NOT NULL,
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "presented_at" timestamp with time zone,
    "responded_at" timestamp with time zone,
    "resulting_sale_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_product_recommendations_check" CHECK ((("customer_id" IS NOT NULL) OR ("pet_id" IS NOT NULL))),
    CONSTRAINT "crm_product_recommendations_priority_check" CHECK (("priority" = ANY (ARRAY['suggested'::"text", 'recommended'::"text", 'required'::"text"]))),
    CONSTRAINT "crm_product_recommendations_status_check" CHECK (("status" = ANY (ARRAY['open'::"text", 'presented'::"text", 'accepted'::"text", 'declined'::"text", 'purchased'::"text", 'expired'::"text"])))
);

CREATE TABLE public.fulfillment_label_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  package_id uuid NOT NULL REFERENCES public.fulfillment_packages(id) ON DELETE CASCADE,
  order_id text NOT NULL REFERENCES public.commerce_orders(id) ON DELETE CASCADE,
  attempt_key text NOT NULL,
  provider text NOT NULL DEFAULT 'shippo',
  status text NOT NULL DEFAULT 'started'
    CHECK (status IN ('started', 'shipment_recorded', 'unknown', 'confirmed', 'failed')),
  shipment_id text,
  rate_id text,
  transaction_id text,
  error text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, package_id),
  UNIQUE (attempt_key)
);

CREATE TABLE public.fulfillment_package_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  package_id uuid NOT NULL REFERENCES public.fulfillment_packages(id) ON DELETE CASCADE,
  order_item_id text NOT NULL REFERENCES public.commerce_order_items(id) ON DELETE CASCADE,
  quantity integer NOT NULL CHECK (quantity > 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (package_id, order_item_id)
);

CREATE TABLE IF NOT EXISTS "public"."goods_receipts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "purchase_order_id" "uuid" NOT NULL,
    "location_id" "uuid" NOT NULL,
    "receipt_number" "text" NOT NULL,
    "received_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "received_by" "text",
    "notes" "text"
);

CREATE TABLE IF NOT EXISTS "public"."purchase_order_items" (
    "id" "uuid" DEFAULT "extensions"."uuid_generate_v4"() NOT NULL,
    "purchase_order_id" "uuid" NOT NULL,
    "product_id" "text",
    "inventory_item_id" "text",
    "account_id" "uuid" NOT NULL,
    "tax_id" "uuid",
    "description" "text",
    "quantity" numeric(18,4) DEFAULT 1 NOT NULL,
    "unit_price" numeric(18,4) DEFAULT 0 NOT NULL,
    "discount" numeric(18,4) DEFAULT 0 NOT NULL,
    "received_qty" numeric(18,4) DEFAULT 0 NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."purchase_order_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "purchase_order_id" "uuid" NOT NULL,
    "line_no" integer NOT NULL,
    "node_id" "uuid" NOT NULL,
    "variant_id" "uuid",
    "vendor_sku" "text",
    "description" "text",
    "qty_ordered" integer NOT NULL,
    "qty_received" integer DEFAULT 0 NOT NULL,
    "unit_cost" numeric(12,4),
    CONSTRAINT "purchase_order_lines_qty_ordered_check" CHECK (("qty_ordered" > 0)),
    CONSTRAINT "purchase_order_lines_qty_received_check" CHECK (("qty_received" >= 0))
);

CREATE TABLE public.seller_settlement_reversals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  settlement_id uuid NOT NULL REFERENCES public.seller_settlements(id),
  order_id text NOT NULL,
  seller_id uuid NOT NULL,
  stripe_refund_id text NOT NULL,
  stripe_reversal_id text,
  amount_cents bigint NOT NULL DEFAULT 0,
  commission_reversed_cents bigint NOT NULL DEFAULT 0,
  net_reversed_cents bigint NOT NULL DEFAULT 0,
  state text NOT NULL DEFAULT 'recorded'
    CHECK (state IN ('recorded', 'transfer_reversed', 'no_transfer')),
  idempotency_key text NOT NULL,
  error text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, stripe_refund_id, settlement_id),
  UNIQUE (idempotency_key)
);

CREATE TABLE IF NOT EXISTS public.shop_grid_cards (
  item_id uuid NOT NULL REFERENCES public.commerce_catalog_items(id),
  slug text NOT NULL UNIQUE,
  name text NOT NULL,
  brand text,
  short_description text,
  image text,
  price numeric NOT NULL,
  compare_at numeric,
  in_stock boolean NOT NULL DEFAULT true,
  is_new boolean NOT NULL DEFAULT false,
  is_best_seller boolean NOT NULL DEFAULT false,
  is_salon_favorite boolean NOT NULL DEFAULT false,
  option_size text,
  option_color text,
  rating_avg numeric,
  rating_count integer NOT NULL DEFAULT 0,
  taxonomy_node_ids text[] NOT NULL DEFAULT '{}',
  seller_id text,
  created_at timestamptz,
  refreshed_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "public"."vendor_invoices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "vendor_id" "uuid" NOT NULL,
    "purchase_order_id" "uuid",
    "invoice_number" "text" NOT NULL,
    "invoice_date" "date" NOT NULL,
    "due_date" "date",
    "subtotal" numeric(12,2),
    "tax" numeric(12,2),
    "total" numeric(12,2),
    "status" "text" DEFAULT 'received'::"text" NOT NULL,
    "paid_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "vendor_invoices_status_check" CHECK (("status" = ANY (ARRAY['received'::"text", 'matched'::"text", 'approved'::"text", 'paid'::"text", 'disputed'::"text", 'void'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_cart_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "cart_id" "uuid" NOT NULL,
    "line_no" integer NOT NULL,
    "catalog_item_id" "uuid",
    "sku_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(24,6) NOT NULL,
    "unit_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "discount_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "line_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    CONSTRAINT "commerce_cart_lines_quantity_check" CHECK (("quantity" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_sales" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sale_number" "text" NOT NULL,
    "cart_id" "uuid",
    "register_session_id" "uuid",
    "branch_id" "uuid",
    "customer_id" "uuid",
    "pet_id" "uuid",
    "appointment_id" "uuid",
    "erp_order_id" "uuid",
    "acct_invoice_id" "uuid",
    "source" "text" DEFAULT 'pos'::"text" NOT NULL,
    "status" "text" DEFAULT 'completed'::"text" NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "subtotal" numeric(24,6) DEFAULT 0 NOT NULL,
    "discount_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "shipping_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "total" numeric(24,6) DEFAULT 0 NOT NULL,
    "paid_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "refunded_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "change_due" numeric(24,6) DEFAULT 0 NOT NULL,
    "sale_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone,
    "voided_at" timestamp with time zone,
    "void_reason" "text",
    "created_by" "uuid",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_sales_status_allowed" CHECK (("status" = ANY (ARRAY['draft'::"text", 'open'::"text", 'pending'::"text", 'completed'::"text", 'partially_refunded'::"text", 'refunded'::"text", 'cancelled'::"text", 'void'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_invoice_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "subscription_invoice_id" "uuid" NOT NULL,
    "line_no" integer NOT NULL,
    "subscription_item_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(24,6) DEFAULT 1 NOT NULL,
    "unit_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "line_total" numeric(24,6) DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."goods_receipt_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "goods_receipt_id" "uuid" NOT NULL,
    "po_line_id" "uuid" NOT NULL,
    "qty_received" integer NOT NULL,
    "lot_number" "text",
    "expiry_date" "date",
    CONSTRAINT "goods_receipt_lines_qty_received_check" CHECK (("qty_received" > 0))
);

CREATE TABLE IF NOT EXISTS "public"."vendor_invoice_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "vendor_invoice_id" "uuid" NOT NULL,
    "po_line_id" "uuid" NOT NULL,
    "qty_invoiced" integer NOT NULL,
    "unit_cost" numeric(12,4) NOT NULL,
    CONSTRAINT "vendor_invoice_lines_qty_invoiced_check" CHECK (("qty_invoiced" > 0))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_checkout_sessions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "cart_id" "uuid",
    "sale_id" "uuid",
    "customer_id" "uuid",
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "amount_due" numeric(24,6) DEFAULT 0 NOT NULL,
    "amount_received" numeric(24,6) DEFAULT 0 NOT NULL,
    "change_due" numeric(24,6) DEFAULT 0 NOT NULL,
    "started_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone,
    CONSTRAINT "commerce_checkout_sessions_status_allowed" CHECK (("status" = ANY (ARRAY['open'::"text", 'pending'::"text", 'completed'::"text", 'expired'::"text", 'cancelled'::"text", 'failed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_coupon_redemptions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "coupon_id" "uuid" NOT NULL,
    "sale_id" "uuid",
    "customer_id" "uuid",
    "discount_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "redeemed_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_loyalty_transactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "loyalty_account_id" "uuid" NOT NULL,
    "sale_id" "uuid",
    "transaction_type" "text" NOT NULL,
    "points" bigint NOT NULL,
    "balance_before" bigint NOT NULL,
    "balance_after" bigint NOT NULL,
    "reason" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_loyalty_transactions_points_check" CHECK (("points" <> 0))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_order_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "erp_order_id" "uuid",
    "sale_id" "uuid",
    "event_type" "text" NOT NULL,
    "old_status" "text",
    "new_status" "text",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_payments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "payment_number" "text" NOT NULL,
    "sale_id" "uuid",
    "customer_id" "uuid",
    "payment_method_id" "uuid" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "tip_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "status" "text" DEFAULT 'succeeded'::"text" NOT NULL,
    "processor_transaction_id" "text",
    "authorization_code" "text",
    "external_reference" "text",
    "acct_receipt_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "staff_id" "uuid",
    "branch_id" "uuid",
    "location_id" "uuid",
    CONSTRAINT "commerce_payments_amount_check" CHECK (("amount" > (0)::numeric)),
    CONSTRAINT "commerce_payments_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'processing'::"text", 'authorized'::"text", 'captured'::"text", 'succeeded'::"text", 'failed'::"text", 'refunded'::"text", 'partially_refunded'::"text", 'cancelled'::"text", 'disputed'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_sale_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "sale_id" "uuid" NOT NULL,
    "line_no" integer NOT NULL,
    "catalog_item_id" "uuid",
    "sku_id" "uuid",
    "erp_order_line_id" "uuid",
    "service_id" "uuid",
    "pet_id" "uuid",
    "description" "text" NOT NULL,
    "quantity" numeric(24,6) NOT NULL,
    "unit_price" numeric(24,6) DEFAULT 0 NOT NULL,
    "gross_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "discount_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "taxable_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "line_total" numeric(24,6) DEFAULT 0 NOT NULL,
    "cost_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    CONSTRAINT "commerce_sale_lines_quantity_check" CHECK (("quantity" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."crm_commission_entries" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "staff_id" "uuid" NOT NULL,
    "plan_id" "uuid",
    "appointment_id" "uuid",
    "sale_id" "uuid",
    "service_id" "uuid",
    "earned_on" "date" DEFAULT CURRENT_DATE NOT NULL,
    "basis_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "rate_percent" numeric(6,3),
    "flat_amount" numeric(12,2),
    "tips_amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "retail_amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "commission_amount" numeric(14,2) DEFAULT 0 NOT NULL,
    "entry_type" "text" DEFAULT 'earned'::"text" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "payroll_run_id" "uuid",
    "reversal_of_id" "uuid",
    "calculation_detail" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "crm_commission_entries_entry_type_check" CHECK (("entry_type" = ANY (ARRAY['earned'::"text", 'adjustment'::"text", 'reversal'::"text", 'bonus'::"text", 'guarantee_topup'::"text"]))),
    CONSTRAINT "crm_commission_entries_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'approved'::"text", 'paid'::"text", 'reversed'::"text", 'disputed'::"text", 'void'::"text"])))
);

CREATE TABLE IF NOT EXISTS public.stripe_pending_charges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  kind text NOT NULL CHECK (kind IN ('pos_sale', 'manual_payment')),
  status text NOT NULL DEFAULT 'awaiting_payment'
    CHECK (status IN ('awaiting_payment', 'completing', 'completed', 'failed', 'expired', 'cancelled')),
  amount numeric NOT NULL CHECK (amount > 0),
  currency text NOT NULL DEFAULT 'USD',
  customer_id uuid,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  stripe_checkout_session_id text,
  stripe_payment_intent_id text,
  sale_id uuid,
  payment_id uuid,
  error text,
  created_by text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '24 hours')
);

CREATE TABLE IF NOT EXISTS "public"."commerce_deposits" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "deposit_number" "text" NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "pet_id" "uuid",
    "service_id" "uuid",
    "appointment_id" "uuid",
    "amount" numeric(24,6) NOT NULL,
    "currency" character(3) DEFAULT 'USD'::"bpchar" NOT NULL,
    "collected_at" timestamp with time zone,
    "method" "text",
    "status" "text" DEFAULT 'held'::"text" NOT NULL,
    "applied_invoice_id" "uuid",
    "payment_id" "uuid",
    "notes" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deposit_type" "text" DEFAULT 'booking'::"text" NOT NULL,
    "transferred_from_id" "uuid",
    "transferred_to_id" "uuid",
    "transferred_at" timestamp with time zone,
    "transfer_reason" "text",
    CONSTRAINT "commerce_deposits_amount_check" CHECK (("amount" > (0)::numeric)),
    CONSTRAINT "commerce_deposits_deposit_type_check" CHECK (("deposit_type" = ANY (ARRAY['booking'::"text", 'security'::"text", 'package_prepay'::"text", 'no_show_hold'::"text", 'other'::"text"]))),
    CONSTRAINT "commerce_deposits_status_check" CHECK (("status" = ANY (ARRAY['held'::"text", 'applied'::"text", 'released'::"text", 'forfeited'::"text", 'refunded'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_gift_card_transactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "gift_card_id" "uuid" NOT NULL,
    "sale_id" "uuid",
    "payment_id" "uuid",
    "transaction_type" "text" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "balance_before" numeric(24,6) NOT NULL,
    "balance_after" numeric(24,6) NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_gift_card_transactions_amount_check" CHECK (("amount" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_payment_allocations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "payment_id" "uuid" NOT NULL,
    "sale_id" "uuid" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    CONSTRAINT "commerce_payment_allocations_amount_check" CHECK (("amount" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_refunds" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "refund_number" "text" NOT NULL,
    "sale_id" "uuid",
    "payment_id" "uuid",
    "rma_id" "uuid",
    "amount" numeric(24,6) NOT NULL,
    "reason" "text",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "processor_reference" "text",
    "acct_credit_memo_id" "uuid",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "processed_at" timestamp with time zone,
    "refund_method" "text",
    "reason_code" "text",
    "requires_approval" boolean DEFAULT false NOT NULL,
    "approved_by" "uuid",
    "approved_at" timestamp with time zone,
    "rejected_by" "uuid",
    "rejected_at" timestamp with time zone,
    "rejection_reason" "text",
    "store_credit_id" "uuid",
    CONSTRAINT "commerce_refunds_amount_check" CHECK (("amount" > (0)::numeric)),
    CONSTRAINT "commerce_refunds_reason_code_check" CHECK ((("reason_code" IS NULL) OR ("reason_code" = ANY (ARRAY['service_issue'::"text", 'cancellation'::"text", 'no_show_waived'::"text", 'duplicate_charge'::"text", 'pricing_error'::"text", 'customer_dissatisfaction'::"text", 'pet_health'::"text", 'fraud'::"text", 'other'::"text"])))),
    CONSTRAINT "commerce_refunds_refund_method_check" CHECK ((("refund_method" IS NULL) OR ("refund_method" = ANY (ARRAY['original_payment'::"text", 'store_credit'::"text", 'gift_card'::"text", 'cash'::"text", 'check'::"text", 'manual'::"text"])))),
    CONSTRAINT "commerce_refunds_status_allowed" CHECK (("status" = ANY (ARRAY['pending'::"text", 'requires_approval'::"text", 'approved'::"text", 'rejected'::"text", 'processing'::"text", 'completed'::"text", 'failed'::"text", 'cancelled'::"text", 'void'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_sale_discounts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "sale_id" "uuid" NOT NULL,
    "sale_line_id" "uuid",
    "promotion_id" "uuid",
    "coupon_id" "uuid",
    "description" "text",
    "amount" numeric(24,6) DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_sale_taxes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "sale_id" "uuid" NOT NULL,
    "sale_line_id" "uuid",
    "tax_code_id" "uuid",
    "jurisdiction" "text",
    "rate" numeric(14,8) DEFAULT 0 NOT NULL,
    "taxable_amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "tax_amount" numeric(24,6) DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS "public"."commerce_subscription_payments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "subscription_invoice_id" "uuid" NOT NULL,
    "payment_id" "uuid" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_subscription_payments_amount_check" CHECK (("amount" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS public.pos_stock_alerts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  sale_id uuid NOT NULL,
  sale_line_id uuid,
  sku_id uuid,
  warehouse_id uuid,
  product_name text NOT NULL,
  sku_code text,
  quantity_sold numeric NOT NULL,
  quantity_available numeric NOT NULL,
  quantity_short numeric NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT pos_stock_alerts_short_positive CHECK (quantity_short > 0)
);

CREATE TABLE IF NOT EXISTS public.support_links (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id        uuid NOT NULL,
  ticket_id        uuid NOT NULL REFERENCES public.support_tickets(id) ON DELETE CASCADE,
  link_type        text NOT NULL CHECK (link_type IN ('order','payment','listing','seller','appointment','prescription')),
  order_id         text REFERENCES public.commerce_orders(id) ON DELETE SET NULL,
  payment_id       uuid REFERENCES public.commerce_payments(id) ON DELETE SET NULL,
  listing_id       uuid REFERENCES public.seller_listings(id) ON DELETE SET NULL,
  seller_id        uuid REFERENCES public.sellers(id) ON DELETE SET NULL,
  appointment_id   uuid REFERENCES public.crm_appointments(id) ON DELETE SET NULL,
  prescription_id  uuid REFERENCES public.prescriptions(id) ON DELETE SET NULL,
  created_by_staff_id uuid REFERENCES public.crm_staff(id) ON DELETE SET NULL,
  row_version      integer NOT NULL DEFAULT 1,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now(),
  CHECK (
    (link_type = 'order'        AND order_id IS NOT NULL        AND payment_id IS NULL AND listing_id IS NULL AND seller_id IS NULL AND appointment_id IS NULL AND prescription_id IS NULL)
    OR (link_type = 'payment'      AND payment_id IS NOT NULL      AND order_id IS NULL AND listing_id IS NULL AND seller_id IS NULL AND appointment_id IS NULL AND prescription_id IS NULL)
    OR (link_type = 'listing'      AND listing_id IS NOT NULL      AND order_id IS NULL AND payment_id IS NULL AND seller_id IS NULL AND appointment_id IS NULL AND prescription_id IS NULL)
    OR (link_type = 'seller'       AND seller_id IS NOT NULL       AND order_id IS NULL AND payment_id IS NULL AND listing_id IS NULL AND appointment_id IS NULL AND prescription_id IS NULL)
    OR (link_type = 'appointment'  AND appointment_id IS NOT NULL  AND order_id IS NULL AND payment_id IS NULL AND listing_id IS NULL AND seller_id IS NULL AND prescription_id IS NULL)
    OR (link_type = 'prescription' AND prescription_id IS NOT NULL AND order_id IS NULL AND payment_id IS NULL AND listing_id IS NULL AND seller_id IS NULL AND appointment_id IS NULL)
  )
);

CREATE TABLE IF NOT EXISTS "public"."commerce_disputes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "dispute_number" "text" NOT NULL,
    "refund_id" "uuid",
    "payment_id" "uuid",
    "sale_id" "uuid",
    "reason" "text",
    "status" "text" DEFAULT 'open'::"text" NOT NULL,
    "amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "processor_dispute_id" "text",
    "opened_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "responded_at" timestamp with time zone,
    "resolved_at" timestamp with time zone,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_disputes_status_check" CHECK (("status" = ANY (ARRAY['open'::"text", 'under_review'::"text", 'won'::"text", 'lost'::"text", 'accepted'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_receipts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "tenant_id" "uuid" NOT NULL,
    "sale_id" "uuid",
    "receipt_number" "text" NOT NULL,
    "receipt_type" "text" DEFAULT 'sale'::"text" NOT NULL,
    "delivery_method" "text" DEFAULT 'print'::"text" NOT NULL,
    "destination" "text",
    "document_uri" "text",
    "issued_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "receipt_for" "text" DEFAULT 'sale'::"text" NOT NULL,
    "refund_id" "uuid",
    "deposit_id" "uuid",
    "gift_card_id" "uuid",
    CONSTRAINT "commerce_receipts_receipt_for_check" CHECK (("receipt_for" = ANY (ARRAY['sale'::"text", 'deposit'::"text", 'refund'::"text", 'gift_card'::"text", 'store_credit'::"text", 'payment'::"text"])))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_refund_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "refund_id" "uuid" NOT NULL,
    "sale_line_id" "uuid" NOT NULL,
    "quantity" numeric(24,6) NOT NULL,
    "amount" numeric(24,6) DEFAULT 0 NOT NULL,
    "restock" boolean DEFAULT true NOT NULL,
    "disposition" "text",
    CONSTRAINT "commerce_refund_lines_quantity_check" CHECK (("quantity" > (0)::numeric))
);

CREATE TABLE IF NOT EXISTS "public"."commerce_store_credit_transactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "store_credit_id" "uuid" NOT NULL,
    "sale_id" "uuid",
    "refund_id" "uuid",
    "transaction_type" "text" NOT NULL,
    "amount" numeric(24,6) NOT NULL,
    "balance_before" numeric(24,6) NOT NULL,
    "balance_after" numeric(24,6) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "commerce_store_credit_transactions_amount_check" CHECK (("amount" > (0)::numeric))
);

-- APPLY LEDGER (2026-10-30, Lane 3): 523 of the 551 CREATEs above are live.
-- 28 could not be created additively — do not re-run blindly:
--  * organizations dangling FK (15): ad_accounts, ad_audiences, ad_campaign_templates,
--    ad_automations + dependents ad_account_roles, ad_account_settings,
--    ad_account_verifications, ad_catalog_feeds, ad_marketplace_listings,
--    ad_notifications, ad_payment_methods, ad_team_members, ad_rebates,
--    ad_transactions, ad_v2_campaign_billing. public.organizations is never
--    defined in AAPawZ's repo DDL — needs its DDL from AAPawZ's live DB.
--  * Ads v1/v2 type mismatch (9): ad_groups, ad_leads, ad_programmatic_deals,
--    ad_smart_links, ad_sponsor_campaigns, ad_frequency_caps, ad_analytics,
--    ad_campaign_splits, ad_inventory_forecasts. They declare uuid FK columns
--    against ad_campaigns.id (bigint) / ad_placements.id (smallint) — ERROR 42804.
--  * Excluded-module FK (2): commitment_booking_fields, commitment_relations
--    reference crm_appointments (Appointments — owner-excluded).
--  * seller_listings dependents (2): seller_live_promotions, support_links.
--    seller_listings itself has NO CREATE anywhere in AAPawZ's repo DDL.

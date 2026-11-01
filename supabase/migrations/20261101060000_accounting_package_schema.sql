-- Accounting package schema (owner's UNSAID ACCOUNTING 50-page
-- package, received 2026-11-01). Checkpoint-2 gap verdicts: of the
-- whole package only four tables and two column adds are missing
-- from the live schema; everything else builds over the existing
-- 90 acct_* tables. This migration is additive only.

-- 1. Gateway settlement clearing entries — per-charge clearing
-- detail behind the Settlement & Clearing Reconciler (in-clearing /
-- escrow reserve / released states that acct_payouts does not carry).
CREATE TABLE IF NOT EXISTS public.acct_gateway_clearing_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  payout_id uuid,
  gateway text NOT NULL DEFAULT 'stripe',
  external_charge_id text,
  external_payment_intent_id text,
  order_ref text,
  gross_amount numeric NOT NULL DEFAULT 0,
  fee_amount numeric NOT NULL DEFAULT 0,
  reserve_amount numeric NOT NULL DEFAULT 0,
  net_amount numeric NOT NULL DEFAULT 0,
  currency text NOT NULL DEFAULT 'USD',
  state text NOT NULL DEFAULT 'in_clearing',
  deposit_window_start timestamptz,
  deposit_window_end timestamptz,
  released_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS acct_gateway_clearing_tenant_state_idx
  ON public.acct_gateway_clearing_entries (tenant_id, state);
CREATE INDEX IF NOT EXISTS acct_gateway_clearing_tenant_payout_idx
  ON public.acct_gateway_clearing_entries (tenant_id, payout_id);
ALTER TABLE public.acct_gateway_clearing_entries ENABLE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
      AND tablename='acct_gateway_clearing_entries' AND policyname='acct_gateway_clearing_entries_tenant_isolation') THEN
    CREATE POLICY acct_gateway_clearing_entries_tenant_isolation ON public.acct_gateway_clearing_entries
      FOR ALL TO public
      USING ((tenant_id = (current_setting('app.current_tenant_id', true))::uuid)
             OR (current_setting('app.current_tenant_id', true) IS NULL));
  END IF;
END $$;

-- 2. Controls register — Controls & Compliance page: policy rules,
-- thresholds, owners, enforcement, evidence (evidence files ride
-- acct_attachments).
CREATE TABLE IF NOT EXISTS public.acct_controls (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  control_code text NOT NULL,
  domain text,
  process text,
  policy_rule text,
  threshold jsonb,
  owner_role text,
  enforcement text,
  frequency text,
  status text NOT NULL DEFAULT 'active',
  evidence_attachment_id uuid,
  last_evaluated_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS acct_controls_tenant_code_idx
  ON public.acct_controls (tenant_id, control_code);
ALTER TABLE public.acct_controls ENABLE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
      AND tablename='acct_controls' AND policyname='acct_controls_tenant_isolation') THEN
    CREATE POLICY acct_controls_tenant_isolation ON public.acct_controls
      FOR ALL TO public
      USING ((tenant_id = (current_setting('app.current_tenant_id', true))::uuid)
             OR (current_setting('app.current_tenant_id', true) IS NULL));
  END IF;
END $$;

-- 3. Price books — Pricing, Bundles & Units page (bundles already
-- exist as catalog_bundles; price books do not).
CREATE TABLE IF NOT EXISTS public.acct_price_books (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  code text NOT NULL,
  title text,
  method text NOT NULL DEFAULT 'fixed',
  qualifying_terms text,
  catalog_scope text,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS acct_price_books_tenant_code_idx
  ON public.acct_price_books (tenant_id, code);
ALTER TABLE public.acct_price_books ENABLE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
      AND tablename='acct_price_books' AND policyname='acct_price_books_tenant_isolation') THEN
    CREATE POLICY acct_price_books_tenant_isolation ON public.acct_price_books
      FOR ALL TO public
      USING ((tenant_id = (current_setting('app.current_tenant_id', true))::uuid)
             OR (current_setting('app.current_tenant_id', true) IS NULL));
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS public.acct_price_book_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  price_book_id uuid NOT NULL REFERENCES public.acct_price_books(id) ON DELETE CASCADE,
  catalog_product_id uuid,
  sku text,
  channel text,
  base_price numeric,
  override_price numeric,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS acct_price_book_lines_tenant_book_idx
  ON public.acct_price_book_lines (tenant_id, price_book_id);
ALTER TABLE public.acct_price_book_lines ENABLE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
      AND tablename='acct_price_book_lines' AND policyname='acct_price_book_lines_tenant_isolation') THEN
    CREATE POLICY acct_price_book_lines_tenant_isolation ON public.acct_price_book_lines
      FOR ALL TO public
      USING ((tenant_id = (current_setting('app.current_tenant_id', true))::uuid)
             OR (current_setting('app.current_tenant_id', true) IS NULL));
  END IF;
END $$;

-- 4. Receipt extractions — Receipt Capture & OCR page: extracted
-- fields per uploaded receipt (acct_attachments stays file-only).
CREATE TABLE IF NOT EXISTS public.acct_receipt_extractions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL,
  attachment_id uuid,
  vendor_name text,
  extracted_total numeric,
  tax_amount numeric,
  receipt_date date,
  ocr_score numeric,
  matched_bank_transaction_id uuid,
  status text NOT NULL DEFAULT 'pending',
  raw_extraction jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS acct_receipt_extractions_tenant_status_idx
  ON public.acct_receipt_extractions (tenant_id, status);
ALTER TABLE public.acct_receipt_extractions ENABLE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
      AND tablename='acct_receipt_extractions' AND policyname='acct_receipt_extractions_tenant_isolation') THEN
    CREATE POLICY acct_receipt_extractions_tenant_isolation ON public.acct_receipt_extractions
      FOR ALL TO public
      USING ((tenant_id = (current_setting('app.current_tenant_id', true))::uuid)
             OR (current_setting('app.current_tenant_id', true) IS NULL));
  END IF;
END $$;

-- 5. Audit trail hash chain (Audit Trail & Activity page shows a
-- cryptographic hash per entry; acct_audit_log had none).
ALTER TABLE public.acct_audit_log ADD COLUMN IF NOT EXISTS entry_hash text;
ALTER TABLE public.acct_audit_log ADD COLUMN IF NOT EXISTS prev_hash text;

-- 6. Vendor W-9 receipt date (1099 & Contractor Tax page tracks
-- W-9 status & date; the flag and tax number already exist).
ALTER TABLE public.acct_vendors ADD COLUMN IF NOT EXISTS w9_received_at timestamptz;

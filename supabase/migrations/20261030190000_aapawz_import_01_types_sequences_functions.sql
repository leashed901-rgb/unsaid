-- Enum types, sequences, functions (missing only)
-- Lane 3 schema import (owner order 2026-10-30 18:48 CDT): additive only.
-- Source of record: AAPawZ supabase/schema.sql + supabase/migrations.

CREATE TYPE "public"."account_type" AS ENUM (
    'asset',
    'liability',
    'equity',
    'income',
    'expense'
);

CREATE TYPE "public"."acct_account_type" AS ENUM (
    'asset',
    'liability',
    'equity',
    'revenue',
    'expense',
    'contra_asset',
    'contra_liability',
    'contra_equity',
    'statistical'
);

CREATE TYPE "public"."acct_asset_status" AS ENUM (
    'draft',
    'in_service',
    'held_for_sale',
    'disposed',
    'fully_depreciated',
    'retired'
);

CREATE TYPE "public"."acct_document_status" AS ENUM (
    'draft',
    'pending_approval',
    'approved',
    'posted',
    'partially_paid',
    'paid',
    'void',
    'cancelled',
    'rejected',
    'closed'
);

CREATE TYPE "public"."acct_normal_balance" AS ENUM (
    'debit',
    'credit'
);

CREATE TYPE "public"."acct_party_type" AS ENUM (
    'customer',
    'vendor',
    'employee',
    'other'
);

CREATE TYPE "public"."acct_payment_method" AS ENUM (
    'cash',
    'check',
    'ach',
    'wire',
    'card',
    'bank_transfer',
    'direct_debit',
    'virtual_card',
    'payment_link',
    'other'
);

CREATE TYPE "public"."acct_payment_status" AS ENUM (
    'pending',
    'processing',
    'succeeded',
    'failed',
    'cancelled',
    'refunded',
    'partially_refunded'
);

CREATE TYPE "public"."acct_period_status" AS ENUM (
    'future',
    'open',
    'soft_closed',
    'closed',
    'locked'
);

CREATE TYPE "public"."acct_posting_status" AS ENUM (
    'draft',
    'approved',
    'posted',
    'reversed',
    'void'
);

CREATE TYPE "public"."acct_recognition_method" AS ENUM (
    'point_in_time',
    'straight_line',
    'milestone',
    'usage',
    'percentage_complete',
    'manual'
);

CREATE TYPE "public"."acct_reconciliation_status" AS ENUM (
    'open',
    'in_progress',
    'reconciled',
    'reopened',
    'closed'
);

CREATE TYPE "public"."acct_source_type" AS ENUM (
    'manual',
    'invoice',
    'credit_memo',
    'customer_receipt',
    'vendor_bill',
    'vendor_credit',
    'vendor_payment',
    'bank',
    'expense',
    'payroll',
    'inventory',
    'fixed_asset',
    'lease',
    'revenue_recognition',
    'tax',
    'allocation',
    'intercompany',
    'consolidation',
    'opening_balance',
    'recurring',
    'import',
    'integration',
    'system'
);

CREATE TYPE "public"."acct_tax_type" AS ENUM (
    'sales',
    'vat',
    'gst',
    'use',
    'withholding',
    'excise',
    'payroll',
    'other'
);

CREATE TYPE "public"."acct_workflow_status" AS ENUM (
    'pending',
    'approved',
    'rejected',
    'cancelled'
);

CREATE TYPE "public"."bill_status" AS ENUM (
    'draft',
    'received',
    'partial',
    'paid',
    'void',
    'overdue'
);

CREATE TYPE "public"."checkout_status" AS ENUM (
    'active',
    'paid',
    'expired',
    'void'
);

CREATE TYPE "public"."erp_count_status" AS ENUM (
    'draft',
    'assigned',
    'counting',
    'submitted',
    'review',
    'approved',
    'posted',
    'cancelled'
);

CREATE TYPE "public"."erp_fulfillment_method" AS ENUM (
    'ship',
    'local_pickup',
    'curbside',
    'local_delivery',
    'digital',
    'third_party'
);

CREATE TYPE "public"."erp_fulfillment_status" AS ENUM (
    'pending',
    'released',
    'picking',
    'picked',
    'packing',
    'packed',
    'staged',
    'ready',
    'dispatched',
    'shipped',
    'delivered',
    'picked_up',
    'cancelled',
    'closed'
);

CREATE TYPE "public"."erp_inventory_movement_type" AS ENUM (
    'opening',
    'purchase_receipt',
    'sale',
    'return',
    'transfer',
    'adjustment',
    'damage',
    'scrap',
    'count_adjustment',
    'reservation',
    'reservation_release',
    'allocation',
    'deallocation',
    'pick',
    'unpick',
    'pack',
    'unpack',
    'ship',
    'receive',
    'putaway',
    'cycle_count',
    'reclassification',
    'cost_adjustment'
);

CREATE TYPE "public"."erp_inventory_status" AS ENUM (
    'available',
    'reserved',
    'allocated',
    'picked',
    'packed',
    'in_transit',
    'damaged',
    'quarantine',
    'blocked',
    'expired',
    'returned'
);

CREATE TYPE "public"."erp_order_line_status" AS ENUM (
    'open',
    'reserved',
    'allocated',
    'backordered',
    'picked',
    'packed',
    'shipped',
    'delivered',
    'cancelled',
    'returned',
    'closed'
);

CREATE TYPE "public"."erp_order_status" AS ENUM (
    'draft',
    'pending_payment',
    'confirmed',
    'on_hold',
    'allocated',
    'partially_allocated',
    'released',
    'picking',
    'partially_picked',
    'packed',
    'partially_shipped',
    'ready_for_pickup',
    'shipped',
    'delivered',
    'completed',
    'backordered',
    'cancelled',
    'returned',
    'closed'
);

CREATE TYPE "public"."erp_pick_status" AS ENUM (
    'pending',
    'assigned',
    'in_progress',
    'picked',
    'short',
    'cancelled',
    'closed'
);

CREATE TYPE "public"."erp_procurement_status" AS ENUM (
    'draft',
    'pending_approval',
    'approved',
    'sent',
    'partially_received',
    'received',
    'closed',
    'cancelled'
);

CREATE TYPE "public"."erp_receipt_status" AS ENUM (
    'draft',
    'receiving',
    'partially_received',
    'received',
    'posted',
    'cancelled'
);

CREATE TYPE "public"."erp_replenishment_status" AS ENUM (
    'open',
    'recommended',
    'approved',
    'ordered',
    'partially_received',
    'fulfilled',
    'cancelled'
);

CREATE TYPE "public"."erp_return_disposition" AS ENUM (
    'restock',
    'refurbish',
    'damaged',
    'scrap',
    'quarantine',
    'return_to_vendor',
    'exchange',
    'replacement'
);

CREATE TYPE "public"."erp_return_status" AS ENUM (
    'requested',
    'approved',
    'awaiting_package',
    'in_transit',
    'received',
    'inspection',
    'approved_for_refund',
    'rejected',
    'restocked',
    'refunded',
    'exchanged',
    'completed',
    'cancelled'
);

CREATE TYPE "public"."estimate_status" AS ENUM (
    'draft',
    'sent',
    'accepted',
    'rejected',
    'expired',
    'invoiced'
);

CREATE TYPE "public"."order_status" AS ENUM (
    'draft',
    'sent',
    'partial',
    'fulfilled',
    'closed',
    'void',
    'approved',
    'submitted',
    'partially_received',
    'received',
    'cancelled',
    'pending',
    'rejected'
);

CREATE TYPE "public"."payment_method" AS ENUM (
    'cash',
    'check',
    'card',
    'bank_transfer',
    'ach',
    'stripe',
    'paypal',
    'other'
);

CREATE TYPE "public"."payroll_run_state" AS ENUM (
    'draft',
    'approved',
    'paid',
    'posted',
    'void'
);

CREATE TYPE "public"."rec_state" AS ENUM (
    'in_progress',
    'reconciled',
    'reopened'
);

CREATE TYPE "public"."receipt_kind" AS ENUM (
    'sale',
    'refund',
    'advance',
    'on_account'
);

CREATE TYPE "public"."recurring_freq" AS ENUM (
    'weekly',
    'biweekly',
    'monthly',
    'quarterly',
    'yearly'
);

CREATE TYPE "public"."stock_movement_type" AS ENUM (
    'purchase',
    'sale',
    'adjustment',
    'transfer',
    'return',
    'opening'
);

do $$ begin create type public.social_platform as enum
  ('facebook','instagram','threads','whatsapp','tiktok','youtube','google_business','x','linkedin','reddit','pinterest','wordpress','bluesky','telegram','discord','slack','shopify','snapchat','messages');
exception when duplicate_object then null; end $$;

do $$ begin create type public.social_post_status as enum
  ('draft','pending_approval','approved','scheduled','publishing','published','partially_published','failed','needs_attention','cancelled');
exception when duplicate_object then null; end $$;

do $$ begin create type public.social_target_status as enum
  ('queued','uploading','publishing','published','failed','skipped','unknown','handoff_pending');
exception when duplicate_object then null; end $$;

DO $$ BEGIN
  CREATE TYPE public.ad_campaign_status AS ENUM ('draft', 'active', 'paused', 'completed');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.ad_campaign_objective AS ENUM ('brand_awareness', 'traffic', 'engagement', 'lead_generation', 'app_installs', 'sales');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE SEQUENCE IF NOT EXISTS "public"."categories_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

CREATE SEQUENCE IF NOT EXISTS public.support_ticket_ref_seq;

CREATE OR REPLACE FUNCTION "public"."acct_audit_row_change"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
BEGIN
    IF TG_OP='INSERT' THEN INSERT INTO acct_audit_log(tenant_id,actor_user_id,action,table_name,record_id,after_data) VALUES(NEW.tenant_id,auth.uid(),TG_OP,TG_TABLE_NAME,TO_JSONB(NEW)->>'id',TO_JSONB(NEW)); RETURN NEW;
    ELSIF TG_OP='UPDATE' THEN INSERT INTO acct_audit_log(tenant_id,actor_user_id,action,table_name,record_id,before_data,after_data) VALUES(COALESCE(NEW.tenant_id,OLD.tenant_id),auth.uid(),TG_OP,TG_TABLE_NAME,TO_JSONB(NEW)->>'id',TO_JSONB(OLD),TO_JSONB(NEW)); RETURN NEW;
    ELSE INSERT INTO acct_audit_log(tenant_id,actor_user_id,action,table_name,record_id,before_data) VALUES(OLD.tenant_id,auth.uid(),TG_OP,TG_TABLE_NAME,TO_JSONB(OLD)->>'id',TO_JSONB(OLD)); RETURN OLD; END IF;
END; $$;

CREATE OR REPLACE FUNCTION "public"."acct_block_posted_mutation"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
BEGIN
    IF TG_TABLE_NAME='acct_journal_entries' AND OLD.status IN ('posted','reversed') THEN
        IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Posted journal entries cannot be deleted'; END IF;
        IF TG_OP='UPDATE' AND (NEW.tenant_id <> OLD.tenant_id OR NEW.book_id <> OLD.book_id OR NEW.period_id <> OLD.period_id OR NEW.entry_date <> OLD.entry_date OR NEW.currency <> OLD.currency OR NEW.status <> OLD.status) THEN RAISE EXCEPTION 'Posted journal structure is immutable; use a reversal'; END IF;
    END IF;
    IF TG_TABLE_NAME='acct_journal_lines' THEN
        IF EXISTS(SELECT 1 FROM acct_journal_entries e WHERE e.id=OLD.journal_entry_id AND e.status IN ('posted','reversed')) THEN RAISE EXCEPTION 'Posted journal lines are immutable; use a reversal'; END IF;
    END IF;
    RETURN COALESCE(NEW,OLD);
END; $$;

CREATE OR REPLACE FUNCTION "public"."acct_is_tenant_member"("p_tenant_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$ SELECT platform_is_tenant_member(p_tenant_id); $$;

CREATE OR REPLACE FUNCTION "public"."acct_post_journal"("p_tenant_id" "uuid", "p_book_id" "uuid", "p_period_id" "uuid", "p_entry_date" "date", "p_currency" character, "p_lines" "jsonb", "p_source" "public"."acct_source_type" DEFAULT 'manual'::"public"."acct_source_type", "p_source_id" "text" DEFAULT NULL::"text", "p_reference" "text" DEFAULT NULL::"text", "p_memo" "text" DEFAULT NULL::"text", "p_idempotency_key" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
DECLARE v_batch uuid; v_entry uuid; v_entity uuid; v_line jsonb; v_line_no int := 0; v_debit numeric(24,6) := 0; v_credit numeric(24,6) := 0; v_existing uuid;
BEGIN
    IF NOT acct_is_tenant_member(p_tenant_id) THEN RAISE EXCEPTION 'Tenant access denied'; END IF;
    IF p_idempotency_key IS NOT NULL THEN
        SELECT id INTO v_existing FROM acct_journal_batches WHERE tenant_id=p_tenant_id AND idempotency_key=p_idempotency_key;
        IF v_existing IS NOT NULL THEN SELECT id INTO v_entry FROM acct_journal_entries WHERE batch_id=v_existing ORDER BY created_at LIMIT 1; RETURN v_entry; END IF;
    END IF;
    SELECT entity_id INTO v_entity FROM acct_books WHERE id=p_book_id AND tenant_id=p_tenant_id;
    IF v_entity IS NULL THEN RAISE EXCEPTION 'Book not found or not owned by tenant'; END IF;
    INSERT INTO acct_journal_batches(tenant_id,entity_id,book_id,batch_no,source,status,description,idempotency_key,created_by) VALUES(p_tenant_id,v_entity,p_book_id,'B-'||TO_CHAR(CLOCK_TIMESTAMP(),'YYYYMMDDHH24MISSMS'),p_source,'approved',p_memo,p_idempotency_key,auth.uid()) RETURNING id INTO v_batch;
    INSERT INTO acct_journal_entries(tenant_id,entity_id,book_id,batch_id,period_id,entry_date,posting_date,source,source_id,reference,memo,currency,status,created_by) VALUES(p_tenant_id,v_entity,p_book_id,v_batch,p_period_id,p_entry_date,p_entry_date,p_source,p_source_id,p_reference,p_memo,p_currency,'approved',auth.uid()) RETURNING id INTO v_entry;
    FOR v_line IN SELECT * FROM jsonb_array_elements(p_lines) LOOP
        v_line_no := v_line_no + 1;
        INSERT INTO acct_journal_lines(tenant_id,entity_id,journal_entry_id,line_no,account_id,description,debit,credit,transaction_currency,transaction_debit,transaction_credit,exchange_rate,customer_id,vendor_id,employee_id,project_id,department_id,location_id,tax_code_id,source_line_id,dimensions) VALUES(p_tenant_id,v_entity,v_entry,v_line_no,(v_line->>'account_id')::uuid,v_line->>'description',COALESCE((v_line->>'debit')::numeric,0),COALESCE((v_line->>'credit')::numeric,0),COALESCE(v_line->>'transaction_currency',p_currency),COALESCE((v_line->>'transaction_debit')::numeric,(v_line->>'debit')::numeric,0),COALESCE((v_line->>'transaction_credit')::numeric,(v_line->>'credit')::numeric,0),COALESCE((v_line->>'exchange_rate')::numeric,1),v_line->>'customer_id',v_line->>'vendor_id',v_line->>'employee_id',v_line->>'project_id',v_line->>'department_id',v_line->>'location_id',NULLIF(v_line->>'tax_code_id','')::uuid,v_line->>'source_line_id',COALESCE(v_line->'dimensions','{}'));
        v_debit := v_debit + COALESCE((v_line->>'debit')::numeric,0);
        v_credit := v_credit + COALESCE((v_line->>'credit')::numeric,0);
    END LOOP;
    IF v_debit <> v_credit OR v_debit <= 0 THEN RAISE EXCEPTION 'Journal not balanced: debit %, credit %',v_debit,v_credit; END IF;
    PERFORM acct_validate_journal_entry(v_entry);
    UPDATE acct_journal_batches SET status='posted',posted_by=auth.uid(),posted_at=now() WHERE id=v_batch;
    RETURN v_entry;
END; $$;

CREATE OR REPLACE FUNCTION "public"."acct_reverse_journal"("p_journal_id" "uuid", "p_reversal_date" "date", "p_memo" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
DECLARE v_old acct_journal_entries%rowtype; v_period uuid; v_lines jsonb := '[]'::jsonb; r record; v_new uuid;
BEGIN
    SELECT * INTO v_old FROM acct_journal_entries WHERE id=p_journal_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Journal not found'; END IF;
    IF v_old.status <> 'posted' THEN RAISE EXCEPTION 'Only posted journals can be reversed'; END IF;
    SELECT id INTO v_period FROM acct_periods WHERE book_id=v_old.book_id AND p_reversal_date BETWEEN start_date AND end_date AND status IN ('open','soft_closed') LIMIT 1;
    IF v_period IS NULL THEN RAISE EXCEPTION 'No open accounting period for reversal date'; END IF;
    FOR r IN SELECT * FROM acct_journal_lines WHERE journal_entry_id=p_journal_id ORDER BY line_no LOOP
        v_lines := v_lines || jsonb_build_array(jsonb_build_object('account_id',r.account_id,'description',COALESCE(p_memo,'Reversal')||': '||COALESCE(r.description,''),'debit',r.credit,'credit',r.debit,'transaction_currency',r.transaction_currency,'transaction_debit',r.transaction_credit,'transaction_credit',r.transaction_debit,'exchange_rate',r.exchange_rate,'customer_id',r.customer_id,'vendor_id',r.vendor_id,'dimensions',r.dimensions));
    END LOOP;
    SELECT jsonb_agg(x) INTO v_lines FROM jsonb_array_elements(v_lines) a, LATERAL jsonb_array_elements(a.value) x;
    v_new := acct_post_journal(v_old.tenant_id,v_old.book_id,v_period,p_reversal_date,v_old.currency,v_lines,'manual',v_old.id::text,'REV-'||v_old.entry_no,COALESCE(p_memo,'Reversal of '||v_old.entry_no));
    UPDATE acct_journal_entries SET reversal_of_id=p_journal_id WHERE id=v_new;
    UPDATE acct_journal_entries SET status='reversed' WHERE id=p_journal_id;
    RETURN v_new;
END; $$;

CREATE OR REPLACE FUNCTION "public"."acct_set_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$ BEGIN NEW.updated_at = now(); RETURN NEW; END; $$;

CREATE OR REPLACE FUNCTION "public"."acct_validate_journal_entry"("p_journal_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
DECLARE v_debit numeric(24,6); v_credit numeric(24,6); v_count integer; v_status acct_posting_status;
BEGIN
    SELECT status INTO v_status FROM acct_journal_entries WHERE id=p_journal_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Journal entry % not found', p_journal_id; END IF;
    IF v_status <> 'draft' AND v_status <> 'approved' THEN RAISE EXCEPTION 'Journal entry % cannot be posted from status %', p_journal_id, v_status; END IF;
    SELECT COUNT(*), COALESCE(SUM(debit),0), COALESCE(SUM(credit),0) INTO v_count,v_debit,v_credit FROM acct_journal_lines WHERE journal_entry_id=p_journal_id;
    IF v_count < 2 THEN RAISE EXCEPTION 'A journal entry requires at least two lines'; END IF;
    IF v_debit <= 0 OR v_credit <= 0 OR v_debit <> v_credit THEN RAISE EXCEPTION 'Journal % is not balanced: debit %, credit %', p_journal_id,v_debit,v_credit; END IF;
    UPDATE acct_journal_entries SET total_debit=v_debit,total_credit=v_credit,status='posted',posted_by=auth.uid(),posted_at=now() WHERE id=p_journal_id;
END; $$;

CREATE OR REPLACE FUNCTION "public"."apply_salon_favorite_rules"() RETURNS integer
    LANGUAGE "plpgsql"
    AS $$
DECLARE affected int;
BEGIN
  UPDATE products p SET is_salon_favorite = true
  WHERE p.is_salon_favorite = false
    AND (
      (p.brand ILIKE 'big barker' AND COALESCE((SELECT min(v.price) FROM product_variants v WHERE v.product_id = p.id), 0) >= 100)
      OR (p.brand ILIKE 'warren london' AND COALESCE((SELECT min(v.price) FROM product_variants v WHERE v.product_id = p.id), 0) >= 40)
      OR (p.brand ILIKE 'earthbath' AND COALESCE((SELECT min(v.price) FROM product_variants v WHERE v.product_id = p.id), 0) >= 40)
      OR (p.brand ILIKE '%sheri%' AND COALESCE((SELECT min(v.price) FROM product_variants v WHERE v.product_id = p.id), 0) >= 50)
    );
  GET DIAGNOSTICS affected = ROW_COUNT;
  RETURN affected;
END $$;

CREATE OR REPLACE FUNCTION "public"."apply_stock_movement"("p_tenant_id" "uuid", "p_inventory_item_id" "text", "p_date" "date", "p_type" "text", "p_quantity" numeric, "p_unit_cost" numeric DEFAULT 0, "p_source" "text" DEFAULT 'manual'::"text", "p_source_id" "text" DEFAULT NULL::"text", "p_reference" "text" DEFAULT NULL::"text", "p_notes" "text" DEFAULT NULL::"text") RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_id           text;
  v_item         inventory_items%rowtype;
  v_new_qty      numeric(18,4);
  v_new_cost     numeric(18,4);
  v_total_cost   numeric(18,4);
begin
  select * into v_item from inventory_items
   where id = p_inventory_item_id and tenant_id = p_tenant_id;
  if not found then raise exception 'Inventory item not found'; end if;
  v_new_qty := v_item.quantity_on_hand + p_quantity;
  if v_new_qty < 0 then
    raise exception 'Insufficient stock for item % (current: %, requested: %)',
      v_item.sku, v_item.quantity_on_hand, abs(p_quantity);
  end if;
  if p_quantity > 0 and p_unit_cost > 0 then
    v_total_cost := (v_item.quantity_on_hand * coalesce(v_item.unit_cost, 0)) + (p_quantity * p_unit_cost);
    v_new_cost := case when v_new_qty > 0 then v_total_cost / v_new_qty else 0 end;
  else
    v_new_cost := coalesce(v_item.unit_cost, 0);
  end if;
  insert into inventory_transactions (
    tenant_id, inventory_item_id, transaction_type, quantity, unit_cost,
    reason, reference_number, notes, performed_by
  ) values (
    p_tenant_id, p_inventory_item_id, p_type, p_quantity, p_unit_cost,
    p_source, p_reference, p_notes, auth.uid()::text
  )
  returning id into v_id;
  update inventory_items
     set quantity_on_hand = v_new_qty,
         unit_cost = v_new_cost,
         updated_at = now()
   where id = p_inventory_item_id;
  return v_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."assign_lms_role"("p_tenant_id" "uuid", "p_user_id" "uuid", "p_role" "text", "p_assigned_by" "uuid" DEFAULT NULL::"uuid", "p_expires_at" timestamp with time zone DEFAULT NULL::timestamp with time zone, "p_metadata" "jsonb" DEFAULT '{}'::"jsonb") RETURNS TABLE("assignment_id" "uuid", "role_id" "uuid", "role" "text", "status" "text", "is_active" boolean, "assigned_at" timestamp with time zone, "expires_at" timestamp with time zone)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
DECLARE
  v_role_id        uuid;
  v_assignment_id  uuid;
  v_now            timestamptz := now();
BEGIN
  IF p_role NOT IN (
        'learner', 'instructor', 'support_navigator',
        'org_admin', 'platform_admin'
      ) THEN
    RAISE EXCEPTION 'invalid_lms_role: %', p_role
      USING ERRCODE = 'check_violation',
            DETAIL = 'allowed: learner, instructor, support_navigator, org_admin, platform_admin';
  END IF;

  INSERT INTO lms.lms_roles AS lr
        (tenant_id, user_id, role, status, assigned_by, assigned_at, expires_at, metadata)
  VALUES (p_tenant_id, p_user_id, p_role, 'active', p_assigned_by, v_now, p_expires_at, p_metadata)
  ON CONFLICT ON CONSTRAINT ux_lms_roles_tenant_user_role DO UPDATE
     SET status        = 'active',
         assigned_by   = EXCLUDED.assigned_by,
         assigned_at   = v_now,
         expires_at    = EXCLUDED.expires_at,
         revoked_at    = NULL,
         revoke_reason = NULL,
         metadata      = lr.metadata || EXCLUDED.metadata,
         updated_at    = v_now
  RETURNING lr.id INTO v_role_id;

  UPDATE lms.lms_role_assignments AS lra
     SET is_active     = false,
         revoked_at    = v_now,
         revoked_by    = p_assigned_by,
         revoke_reason = 'superseded by new assignment',
         updated_at    = v_now
   WHERE lra.user_id   = p_user_id
     AND lra.tenant_id = p_tenant_id
     AND lra.role_id   = v_role_id
     AND lra.is_active = true;

  INSERT INTO lms.lms_role_assignments
        (tenant_id, user_id, role_id, scope_type, assigned_by, assigned_at, expires_at, is_active, metadata)
  VALUES (p_tenant_id, p_user_id, v_role_id, 'tenant', p_assigned_by, v_now, p_expires_at, true, p_metadata)
  RETURNING id INTO v_assignment_id;

  RETURN QUERY
    SELECT a.id        AS assignment_id,
           v_role_id   AS role_id,
           p_role      AS role,
           r.status    AS status,
           a.is_active AS is_active,
           a.assigned_at,
           a.expires_at
      FROM lms.lms_role_assignments a
      JOIN lms.lms_roles r ON r.id = v_role_id
     WHERE a.id = v_assignment_id;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."audit_portal_account_links"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_catalog'
    AS $$
BEGIN
    INSERT INTO public.crm_audit_log (
        tenant_id, actor_user_id, entity_type, entity_id, action, after_data, occurred_at
    ) VALUES (
        COALESCE(NEW.tenant_id, '00000000-0000-0000-0000-000000000001'::uuid),
        NULL,
        'portal_account_link',
        NEW.id,
        TG_OP,
        jsonb_build_object(
            'provider',            NEW.provider,
            'provider_sub',        NEW.provider_sub,
            'email',               NEW.email,
            'linked_entity_type',  NEW.entity_type,
            'linked_entity_id',    NEW.entity_id,
            'tenant_id',           NEW.tenant_id,
            'display_name',        NEW.display_name
        ),
        NOW()
    );
    RETURN NEW;
EXCEPTION WHEN OTHERS THEN
    RETURN NEW; -- best-effort: never block sign-in on audit failure
END;
$$;

CREATE OR REPLACE FUNCTION "public"."brand_supply_ok"("p_brand" "uuid", "p_node" "uuid" DEFAULT NULL::"uuid") RETURNS boolean
    LANGUAGE "sql" STABLE
    AS $$ SELECT brand_supply_source(p_brand, p_node) IS NOT NULL; $$;

CREATE OR REPLACE FUNCTION "public"."brand_supply_source"("p_brand" "uuid", "p_node" "uuid" DEFAULT NULL::"uuid") RETURNS "text"
    LANGUAGE "plpgsql" STABLE
    AS $$
DECLARE v_path TEXT;
BEGIN
  IF p_node IS NOT NULL THEN
    SELECT path INTO v_path FROM taxonomy_nodes WHERE id = p_node;
  END IF;

  IF EXISTS (SELECT 1
               FROM purchase_orders po
               JOIN purchase_order_lines l ON l.purchase_order_id = po.id
               JOIN taxonomy_nodes ln ON ln.id = l.node_id
              WHERE po.brand_id = p_brand
                AND po.status IN ('approved','partially_received','received','closed')
                AND (v_path IS NULL OR paths_related(ln.path, v_path))) THEN
    RETURN 'purchase_order';
  END IF;

  IF EXISTS (SELECT 1
               FROM seller_brand_authorizations a
               JOIN sellers s ON s.id = a.seller_id
              WHERE a.brand_id = p_brand AND a.status = 'approved'
                AND s.status = 'approved' AND s.seller_type = 'marketplace'
                AND (a.valid_until IS NULL OR a.valid_until >= current_date)
                AND (v_path IS NULL OR NOT EXISTS (
                      SELECT 1 FROM taxonomy_nodes g
                       WHERE g.tenant_id = s.tenant_id AND g.is_gated
                         AND (v_path = g.path OR v_path LIKE g.path || '/%')
                         AND NOT EXISTS (SELECT 1 FROM seller_category_approvals ca
                                          WHERE ca.seller_id = s.id AND ca.node_id = g.id
                                            AND ca.status = 'approved')))) THEN
    RETURN 'seller_authorization';
  END IF;

  RETURN NULL;
END $$;

CREATE OR REPLACE FUNCTION "public"."commerce_has_tenant_access"("p_tenant_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$ SELECT platform_is_tenant_member(p_tenant_id); $$;

CREATE OR REPLACE FUNCTION "public"."convert_purchase_order_to_bill"("p_tenant_id" "uuid", "p_po_id" "uuid") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_po        purchase_orders%rowtype;
  v_bill_id   uuid;
  v_bill_num  text;
  v_items     jsonb := '[]'::jsonb;
  v_item      purchase_order_items%rowtype;
begin
  select * into v_po from purchase_orders where id = p_po_id and tenant_id = p_tenant_id;
  if not found then raise exception 'Purchase order not found'; end if;
  if v_po.converted_bill_id is not null then
    return v_po.converted_bill_id;
  end if;

  v_bill_num := replace(v_po.number, 'PO-', 'BILL-');

  for v_item in select * from purchase_order_items where purchase_order_id = p_po_id loop
    v_items := v_items || jsonb_build_array(jsonb_build_object(
      'product_id', v_item.product_id,
      'inventory_item_id', v_item.inventory_item_id,
      'account_id', v_item.account_id,
      'tax_id', v_item.tax_id,
      'description', v_item.description,
      'quantity', v_item.quantity,
      'unit_price', v_item.unit_price,
      'discount', v_item.discount,
      'position', v_item.position
    ));
  end loop;

  v_bill_id := create_bill(
    p_tenant_id := p_tenant_id,
    p_number := v_bill_num,
    p_vendor_id := v_po.vendor_id,
    p_issue_date := v_po.issue_date,
    p_due_date := coalesce(v_po.expected_date, v_po.issue_date + 30),
    p_currency := v_po.currency,
    p_items := v_items,
    p_notes := v_po.notes,
    p_ap_account_id := null
  );

  update purchase_orders
     set converted_bill_id = v_bill_id, status = 'closed', updated_at = now()
   where id = p_po_id;

  return v_bill_id;
end;
$$;

CREATE OR REPLACE FUNCTION public.convert_sales_order_to_invoice(p_tenant_id uuid, p_so_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'lms', 'public', 'pg_catalog'
AS $function$
declare
  v_so        sales_orders%rowtype;
  v_inv_id    uuid;
  v_inv_number text;
  v_item      sales_order_items%rowtype;
  v_entity    uuid;
  v_acct_cust uuid;
  v_ar_acct   uuid;
  v_rev_acct  uuid;
  v_line_no   int := 0;
begin
  select * into v_so from sales_orders where id = p_so_id and tenant_id = p_tenant_id;
  if not found then raise exception 'Sales order not found'; end if;
  if v_so.converted_invoice_id is not null then
    return v_so.converted_invoice_id;
  end if;

  select id into v_entity from acct_entities where tenant_id = p_tenant_id limit 1;
  if v_entity is null then
    raise exception 'No accounting entity found for tenant. Seed acct_entities first.';
  end if;

  select id into v_ar_acct from acct_chart_of_accounts
   where tenant_id = p_tenant_id and code = '1200' limit 1;
  if v_ar_acct is null then
    raise exception 'No Accounts Receivable account found. Seed enterprise chart of accounts.';
  end if;

  select id into v_acct_cust from acct_customers
   where tenant_id = p_tenant_id and external_customer_id = v_so.customer_id::text limit 1;
  if v_acct_cust is null then
    insert into acct_customers (tenant_id, customer_number, external_customer_id,
                                legal_name, currency, ar_account_id)
    values (p_tenant_id,
            'CUST-' || upper(substr(v_so.customer_id::text, 1, 8)),
            v_so.customer_id::text, 'Customer', coalesce(v_so.currency, 'USD'), v_ar_acct)
    returning id into v_acct_cust;
  end if;

  select coalesce(
           (select default_revenue_account_id from acct_customers where id = v_acct_cust),
           (select id from acct_chart_of_accounts where tenant_id = p_tenant_id and code = '4000' limit 1))
    into v_rev_acct;

  select 'INV-' || to_char(now(), 'YYYY') || '-' || lpad((count(*) + 1)::text, 4, '0')
    into v_inv_number
    from acct_ar_invoices where tenant_id = p_tenant_id;

  insert into acct_ar_invoices (
    tenant_id, entity_id, customer_id, source_customer_id,
    invoice_number, invoice_date, due_date, currency,
    subtotal, tax_total, discount_total, total, amount_paid, status
  ) values (
    p_tenant_id, v_entity, v_acct_cust, v_so.customer_id::text,
    v_inv_number, current_date, current_date + 30, coalesce(v_so.currency, 'USD'),
    v_so.subtotal::numeric, (v_so.total::numeric - v_so.subtotal::numeric), 0,
    v_so.total::numeric, 0, 'posted'
  )
  returning id into v_inv_id;

  for v_item in select * from sales_order_items where sales_order_id = p_so_id loop
    v_line_no := v_line_no + 1;
    insert into acct_ar_invoice_lines (invoice_id, line_no, description, quantity, unit_price, discount_amount, line_subtotal, tax_amount, revenue_account_id)
    values (v_inv_id, v_line_no, v_item.description, v_item.quantity::numeric, v_item.unit_price,
            0, (v_item.quantity * v_item.unit_price), 0, v_rev_acct);
  end loop;

  update sales_orders
     set converted_invoice_id = v_inv_id::text, status = 'closed', updated_at = now()
   where id = p_so_id;

  return v_inv_id::text;
end;
$function$;

CREATE OR REPLACE FUNCTION "public"."create_bill"("p_tenant_id" "uuid", "p_number" "text", "p_vendor_id" "text", "p_issue_date" "date", "p_due_date" "date" DEFAULT NULL::"date", "p_currency" "text" DEFAULT 'USD'::"text", "p_items" "jsonb" DEFAULT NULL::"jsonb", "p_notes" "text" DEFAULT NULL::"text", "p_ap_account_id" "uuid" DEFAULT NULL::"uuid") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_bill_id     uuid;
  v_ap_acct     uuid := p_ap_account_id;
  v_subtotal    numeric(18,4) := 0;
  v_tax_total   numeric(18,4) := 0;
  v_total       numeric(18,4) := 0;
  v_item        jsonb;
  v_line_amt    numeric(18,4);
  v_tax_rate    numeric(6,4);
  v_lines       jsonb := '[]'::jsonb;
  v_journal_id  uuid;
begin
  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'No bill items provided';
  end if;

  if v_ap_acct is null then
    select id into v_ap_acct from chart_of_accounts
     where tenant_id = p_tenant_id and code = '2000' limit 1;
  end if;
  if v_ap_acct is null then
    raise exception 'No Accounts Payable account found. Seed standard chart of accounts.';
  end if;

  insert into bills (tenant_id, number, vendor_id, issue_date, due_date, currency, status,
                     subtotal, tax_total, total, ap_account_id, notes)
  values (p_tenant_id, p_number, p_vendor_id, p_issue_date, p_due_date, p_currency, 'received',
          0, 0, 0, v_ap_acct, p_notes)
  returning id into v_bill_id;

  for v_item in select jsonb_array_elements(p_items) loop
    v_line_amt := coalesce((v_item->>'quantity')::numeric, 1) * coalesce((v_item->>'unit_price')::numeric, 0)
                  - coalesce((v_item->>'discount')::numeric, 0);
    v_subtotal := v_subtotal + v_line_amt;

    v_tax_rate := 0;
    if v_item ? 'tax_id' and (v_item->>'tax_id') is not null then
      select rate into v_tax_rate from taxes where id = (v_item->>'tax_id')::uuid;
    end if;
    v_tax_total := v_tax_total + (v_line_amt * v_tax_rate);

    insert into bill_items (bill_id, product_id, inventory_item_id, account_id, tax_id,
                            description, quantity, unit_price, discount, position)
    values (v_bill_id,
            nullif(v_item->>'product_id','')::text,
            nullif(v_item->>'inventory_item_id','')::text,
            (v_item->>'account_id')::uuid,
            nullif(v_item->>'tax_id','')::uuid,
            v_item->>'description',
            coalesce((v_item->>'quantity')::numeric, 1),
            coalesce((v_item->>'unit_price')::numeric, 0),
            coalesce((v_item->>'discount')::numeric, 0),
            coalesce((v_item->>'position')::int, 0));

    v_lines := v_lines || jsonb_build_array(jsonb_build_object(
      'account_id', (v_item->>'account_id')::uuid,
      'debit', v_line_amt, 'credit', 0,
      'description', coalesce(v_item->>'description', 'Bill ' || p_number)
    ));

    if v_item ? 'inventory_item_id' and (v_item->>'inventory_item_id') is not null then
      perform apply_stock_movement(
        p_tenant_id := p_tenant_id,
        p_inventory_item_id := (v_item->>'inventory_item_id')::text,
        p_date := p_issue_date,
        p_type := 'purchase',
        p_quantity := coalesce((v_item->>'quantity')::numeric, 1),
        p_unit_cost := coalesce((v_item->>'unit_price')::numeric, 0),
        p_source := 'bill',
        p_source_id := v_bill_id::text,
        p_reference := p_number
      );
    end if;
  end loop;

  v_total := v_subtotal + v_tax_total;

  v_lines := v_lines || jsonb_build_array(jsonb_build_object(
    'account_id', v_ap_acct,
    'debit', 0, 'credit', v_total,
    'description', 'AP — ' || p_number
  ));

  if v_tax_total > 0 then
    declare
      v_tax_acct uuid;
    begin
      select id into v_tax_acct from chart_of_accounts
       where tenant_id = p_tenant_id and code = '2100' limit 1;
      v_lines := v_lines || jsonb_build_array(jsonb_build_object(
        'account_id', v_tax_acct,
        'debit', v_tax_total, 'credit', 0,
        'description', 'Sales tax recoverable — ' || p_number
      ));
    end;
  end if;

  v_journal_id := post_journal(
    p_tenant_id := p_tenant_id,
    p_entry_date := p_issue_date,
    p_lines := v_lines,
    p_memo := 'Bill ' || p_number || ' received',
    p_reference := p_number,
    p_source := 'bill',
    p_source_id := v_bill_id::text,
    p_currency := p_currency
  );

  update bills
     set subtotal = v_subtotal,
         tax_total = v_tax_total,
         total = v_total,
         journal_id = v_journal_id
   where id = v_bill_id;

  return v_bill_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."create_purchase_order"("p_tenant_id" "uuid", "p_number" "text", "p_vendor_id" "text", "p_issue_date" "date", "p_expected_date" "date" DEFAULT NULL::"date", "p_currency" "text" DEFAULT 'USD'::"text", "p_items" "jsonb" DEFAULT NULL::"jsonb", "p_notes" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_po_id      uuid;
  v_item       jsonb;
  v_subtotal   numeric(18,4) := 0;
  v_tax_total  numeric(18,4) := 0;
  v_total      numeric(18,4) := 0;
  v_line_amt   numeric(18,4);
  v_tax_rate   numeric(6,4);
begin
  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'No purchase order items provided';
  end if;

  insert into purchase_orders (tenant_id, number, vendor_id, issue_date, expected_date, currency, status, notes)
  values (p_tenant_id, p_number, p_vendor_id, p_issue_date, p_expected_date, p_currency, 'draft', p_notes)
  returning id into v_po_id;

  for v_item in select jsonb_array_elements(p_items) loop
    v_line_amt := coalesce((v_item->>'quantity')::numeric, 1) * coalesce((v_item->>'unit_price')::numeric, 0)
                  - coalesce((v_item->>'discount')::numeric, 0);
    v_subtotal := v_subtotal + v_line_amt;

    v_tax_rate := 0;
    if v_item ? 'tax_id' and (v_item->>'tax_id') is not null then
      select rate into v_tax_rate from taxes where id = (v_item->>'tax_id')::uuid;
    end if;
    v_tax_total := v_tax_total + (v_line_amt * v_tax_rate);

    insert into purchase_order_items (purchase_order_id, product_id, inventory_item_id, account_id, tax_id,
                                       description, quantity, unit_price, discount, position)
    values (v_po_id,
            nullif(v_item->>'product_id','')::text,
            nullif(v_item->>'inventory_item_id','')::text,
            (v_item->>'account_id')::uuid,
            nullif(v_item->>'tax_id','')::uuid,
            v_item->>'description',
            coalesce((v_item->>'quantity')::numeric, 1),
            coalesce((v_item->>'unit_price')::numeric, 0),
            coalesce((v_item->>'discount')::numeric, 0),
            coalesce((v_item->>'position')::int, 0));
  end loop;

  v_total := v_subtotal + v_tax_total;
  update purchase_orders set subtotal = v_subtotal, tax_total = v_tax_total, total = v_total
   where id = v_po_id;

  return v_po_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."create_receipt"("p_tenant_id" "uuid", "p_number" "text", "p_receipt_date" "date", "p_amount" numeric, "p_deposit_account_id" "uuid", "p_customer_id" "text" DEFAULT NULL::"text", "p_method" "text" DEFAULT 'cash'::"text", "p_revenue_account_id" "uuid" DEFAULT NULL::"uuid", "p_currency" "text" DEFAULT 'USD'::"text", "p_items" "jsonb" DEFAULT NULL::"jsonb", "p_notes" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_receipt_id    uuid;
  v_rev_acct      uuid := p_revenue_account_id;
  v_tax_acct      uuid;
  v_tax_total     numeric(18,4) := 0;
  v_total         numeric(18,4) := 0;
  v_item          jsonb;
  v_lines         jsonb := '[]'::jsonb;
  v_journal_id    uuid;
begin
  if p_amount <= 0 then raise exception 'Receipt amount must be positive'; end if;

  if v_rev_acct is null then
    select id into v_rev_acct from chart_of_accounts
     where tenant_id = p_tenant_id and code = '4000' limit 1;
  end if;
  if v_rev_acct is null then
    raise exception 'No Sales Revenue account found. Seed standard chart of accounts.';
  end if;

  insert into receipts (tenant_id, number, customer_id, receipt_date, kind, amount, currency, method,
                        deposit_account_id, revenue_account_id, notes)
  values (p_tenant_id, p_number, p_customer_id, p_receipt_date, 'sale', p_amount, p_currency,
          p_method::payment_method, p_deposit_account_id, v_rev_acct, p_notes)
  returning id into v_receipt_id;

  if p_items is not null and jsonb_array_length(p_items) > 0 then
    for v_item in select jsonb_array_elements(p_items) loop
      declare
        v_qty    numeric(18,4) := coalesce((v_item->>'quantity')::numeric, 1);
        v_price  numeric(18,4) := coalesce((v_item->>'unit_price')::numeric, 0);
        v_amt    numeric(18,4) := v_qty * v_price;
        v_tax_id uuid := nullif(v_item->>'tax_id','')::uuid;
        v_tax_rate numeric(6,4) := 0;
        v_item_acct uuid := (v_item->>'account_id')::uuid;
      begin
        if v_item_acct is null then v_item_acct := v_rev_acct; end if;
        if v_tax_id is not null then
          select rate into v_tax_rate from taxes where id = v_tax_id;
        end if;
        v_tax_total := v_tax_total + (v_amt * v_tax_rate);
        v_total := v_total + v_amt;

        insert into receipt_items (receipt_id, product_id, inventory_item_id, account_id, description, quantity, unit_price, tax_id)
        values (v_receipt_id,
                nullif(v_item->>'product_id','')::text,
                nullif(v_item->>'inventory_item_id','')::text,
                v_item_acct,
                v_item->>'description',
                v_qty, v_price, v_tax_id);

        if v_item ? 'inventory_item_id' and (v_item->>'inventory_item_id') is not null then
          perform apply_stock_movement(
            p_tenant_id := p_tenant_id,
            p_inventory_item_id := (v_item->>'inventory_item_id')::text,
            p_date := p_receipt_date,
            p_type := 'sale',
            p_quantity := -v_qty,
            p_unit_cost := 0,
            p_source := 'receipt',
            p_source_id := v_receipt_id::text,
            p_reference := p_number
          );
        end if;
      end;
    end loop;
  else
    v_total := p_amount;
  end if;

  v_lines := v_lines || jsonb_build_array(jsonb_build_object(
    'account_id', p_deposit_account_id, 'debit', p_amount, 'credit', 0,
    'description', 'Receipt ' || p_number
  ));
  v_lines := v_lines || jsonb_build_array(jsonb_build_object(
    'account_id', v_rev_acct, 'debit', 0, 'credit', v_total,
    'description', 'Sales — ' || p_number
  ));
  if v_tax_total > 0 then
    select id into v_tax_acct from chart_of_accounts
     where tenant_id = p_tenant_id and code = '2100' limit 1;
    v_lines := v_lines || jsonb_build_array(jsonb_build_object(
      'account_id', v_tax_acct, 'debit', 0, 'credit', v_tax_total,
      'description', 'Sales tax — ' || p_number
    ));
  end if;

  v_journal_id := post_journal(
    p_tenant_id := p_tenant_id,
    p_entry_date := p_receipt_date,
    p_lines := v_lines,
    p_memo := 'Receipt ' || p_number,
    p_reference := p_number,
    p_source := 'receipt',
    p_source_id := v_receipt_id::text,
    p_currency := p_currency
  );

  update receipts set journal_id = v_journal_id where id = v_receipt_id;
  return v_receipt_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."create_sales_order"("p_tenant_id" "uuid", "p_number" "text", "p_customer_id" "text", "p_issue_date" "date", "p_expected_date" "date" DEFAULT NULL::"date", "p_currency" "text" DEFAULT 'USD'::"text", "p_items" "jsonb" DEFAULT NULL::"jsonb", "p_notes" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_so_id      uuid;
  v_item       jsonb;
  v_subtotal   numeric(18,4) := 0;
  v_tax_total  numeric(18,4) := 0;
  v_total      numeric(18,4) := 0;
  v_line_amt   numeric(18,4);
  v_tax_rate   numeric(6,4);
begin
  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'No sales order items provided';
  end if;

  insert into sales_orders (tenant_id, number, customer_id, issue_date, expected_date, currency, status, notes)
  values (p_tenant_id, p_number, p_customer_id, p_issue_date, p_expected_date, p_currency, 'draft', p_notes)
  returning id into v_so_id;

  for v_item in select jsonb_array_elements(p_items) loop
    v_line_amt := coalesce((v_item->>'quantity')::numeric, 1) * coalesce((v_item->>'unit_price')::numeric, 0)
                  - coalesce((v_item->>'discount')::numeric, 0);
    v_subtotal := v_subtotal + v_line_amt;

    v_tax_rate := 0;
    if v_item ? 'tax_id' and (v_item->>'tax_id') is not null then
      select rate into v_tax_rate from taxes where id = (v_item->>'tax_id')::uuid;
    end if;
    v_tax_total := v_tax_total + (v_line_amt * v_tax_rate);

    insert into sales_order_items (sales_order_id, product_id, inventory_item_id, account_id, tax_id,
                                   description, quantity, unit_price, discount, position)
    values (v_so_id,
            nullif(v_item->>'product_id','')::text,
            nullif(v_item->>'inventory_item_id','')::text,
            (v_item->>'account_id')::uuid,
            nullif(v_item->>'tax_id','')::uuid,
            v_item->>'description',
            coalesce((v_item->>'quantity')::numeric, 1),
            coalesce((v_item->>'unit_price')::numeric, 0),
            coalesce((v_item->>'discount')::numeric, 0),
            coalesce((v_item->>'position')::int, 0));
  end loop;

  v_total := v_subtotal + v_tax_total;
  update sales_orders set subtotal = v_subtotal, tax_total = v_tax_total, total = v_total
   where id = v_so_id;

  return v_so_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."crm_has_tenant_access"("p_tenant_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$ SELECT platform_is_tenant_member(p_tenant_id); $$;

CREATE OR REPLACE FUNCTION "public"."current_tenant_ids"() RETURNS SETOF "uuid"
    LANGUAGE "sql" STABLE
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
  select tenant_id
  from public.tenant_memberships
  where user_id = auth.uid()
    and active = true;
$$;

CREATE OR REPLACE FUNCTION "public"."effective_filter_node"("p_node" "uuid") RETURNS "uuid"
    LANGUAGE "sql" STABLE
    AS $$
  SELECT a.id
    FROM taxonomy_nodes n
    JOIN taxonomy_nodes a ON a.tenant_id = n.tenant_id AND (n.path = a.path OR n.path LIKE a.path || '/%')
   WHERE n.id = p_node
     AND EXISTS (SELECT 1 FROM node_filters f WHERE f.node_id = a.id)
   ORDER BY a.depth DESC
   LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION "public"."erp_current_tenant_member"("p_tenant_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$ SELECT platform_is_tenant_member(p_tenant_id); $$;

CREATE OR REPLACE FUNCTION "public"."erp_next_document_number"("p_tenant_id" "uuid", "p_document_type" "text") RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
DECLARE v_prefix text; v_next bigint; v_padding integer;
BEGIN
    INSERT INTO erp_document_sequences(tenant_id, document_type, prefix) VALUES (p_tenant_id, p_document_type, UPPER(LEFT(p_document_type, 3)) || '-') ON CONFLICT (tenant_id, document_type) DO NOTHING;
    SELECT prefix, next_number, padding INTO v_prefix, v_next, v_padding FROM erp_document_sequences WHERE tenant_id = p_tenant_id AND document_type = p_document_type FOR UPDATE;
    UPDATE erp_document_sequences SET next_number = next_number + 1, updated_at = now() WHERE tenant_id = p_tenant_id AND document_type = p_document_type;
    RETURN v_prefix || LPAD(v_next::text, v_padding, '0');
END; $$;

CREATE OR REPLACE FUNCTION "public"."erp_set_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$ BEGIN NEW.updated_at = now(); RETURN NEW; END; $$;

CREATE OR REPLACE FUNCTION "public"."erp_validate_order_line_quantities"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
BEGIN
    IF NEW.quantity_reserved < NEW.quantity_allocated THEN RAISE EXCEPTION 'Allocated quantity cannot exceed reserved quantity'; END IF;
    IF NEW.quantity_allocated < NEW.quantity_picked THEN RAISE EXCEPTION 'Picked quantity cannot exceed allocated quantity'; END IF;
    IF NEW.quantity_picked < NEW.quantity_packed THEN RAISE EXCEPTION 'Packed quantity cannot exceed picked quantity'; END IF;
    IF NEW.quantity_packed < NEW.quantity_shipped THEN RAISE EXCEPTION 'Shipped quantity cannot exceed packed quantity'; END IF;
    RETURN NEW;
END; $$;

CREATE OR REPLACE FUNCTION "public"."first_party_seller"("p_tenant" "uuid") RETURNS "uuid"
    LANGUAGE "sql" STABLE
    AS $$
  SELECT id FROM sellers WHERE tenant_id = p_tenant AND seller_type = 'first_party';
$$;

CREATE OR REPLACE FUNCTION public.generate_customer_statement(p_tenant_id uuid, p_customer_id text, p_period_start date, p_period_end date)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'lms', 'public', 'pg_catalog'
AS $function$
declare
  v_id           uuid;
  v_opening      numeric(18,4) := 0;
  v_closing      numeric(18,4) := 0;
  v_payload      jsonb;
  v_ar_acct      uuid;
begin
  select id into v_ar_acct from chart_of_accounts
   where tenant_id = p_tenant_id and code = '1100' limit 1;

  select coalesce(sum(l.debit - l.credit), 0)
    into v_opening
    from journal_lines l
   where l.tenant_id = p_tenant_id
     and l.customer_id = p_customer_id
     and l.account_id = v_ar_acct
     and exists (select 1 from journal_entries e where e.id = l.journal_id and e.entry_date < p_period_start);

  select coalesce(sum(l.debit - l.credit), 0)
    into v_closing
    from journal_lines l
   where l.tenant_id = p_tenant_id
     and l.customer_id = p_customer_id
     and l.account_id = v_ar_acct
     and exists (select 1 from journal_entries e where e.id = l.journal_id and e.entry_date <= p_period_end);

  select jsonb_build_object(
    'invoices', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id::text, 'number', i.invoice_number, 'status', i.status::text,
        'total', i.total, 'amount_paid', coalesce(i.amount_paid,0),
        'issue_date', i.invoice_date
      ))
      from acct_ar_invoices i
      where i.tenant_id = p_tenant_id
        and (i.source_customer_id = p_customer_id
             or i.customer_id in (select ac.id from acct_customers ac
                                   where ac.tenant_id = p_tenant_id
                                     and ac.external_customer_id = p_customer_id))
        and i.invoice_date between p_period_start and p_period_end
    ), '[]'::jsonb),
    'payments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id, 'amount', p.amount, 'date', (p.created_at)::date,
        'method', p.metadata->>'method'
      ))
      from payment_transactions p
      where p.tenant_id = p_tenant_id
        and p.customer_id = p_customer_id
        and p.created_at::date between p_period_start and p_period_end
    ), '[]'::jsonb)
  ) into v_payload;

  insert into customer_statements (tenant_id, customer_id, statement_type, period_start, period_end,
                                    opening_balance, closing_balance, payload)
  values (p_tenant_id, p_customer_id, 'ar_aging', p_period_start, p_period_end,
          v_opening, v_closing, v_payload)
  returning id into v_id;

  return v_id;
end;
$function$;

CREATE OR REPLACE FUNCTION "public"."get_auth_user_by_email"("p_email" "text") RETURNS TABLE("id" "uuid", "email" "text", "raw_user_meta_data" "jsonb", "created_at" timestamp with time zone, "last_sign_in_at" timestamp with time zone)
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'public', 'auth'
    AS $$
  select
    u.id,
    u.email,
    u.raw_user_meta_data,
    u.created_at,
    u.last_sign_in_at
  from auth.users u
  where lower(coalesce(u.email, '')) = lower(coalesce(p_email, ''))
  limit 1;
$$;

CREATE OR REPLACE FUNCTION public.global_search(search_query text, result_limit integer DEFAULT 50, requested_tenant_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(entity_type text, entity_id text, title text, snippet text, rank real, data jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'lms', 'public', 'pg_catalog'
AS $function$
DECLARE
  q tsquery;
  effective_tenant_id uuid;
BEGIN
  IF search_query IS NULL OR trim(search_query) = '' THEN
    RETURN;
  END IF;

  q := websearch_to_tsquery('english'::regconfig, search_query);

  IF requested_tenant_id IS NOT NULL THEN
    effective_tenant_id := requested_tenant_id;
  ELSIF (SELECT auth.uid()) IS NOT NULL THEN
    SELECT tm.tenant_id INTO effective_tenant_id
    FROM public.tenant_memberships tm
    WHERE tm.user_id = (SELECT auth.uid()) AND tm.active = true
    LIMIT 1;
  END IF;

  RETURN QUERY
  WITH results(entity_type, entity_id, title, snippet, rank, data) AS (
    SELECT 'customers'::text, c.id, concat_ws(' ', c."firstName", c."lastName"),
           ts_headline('english'::regconfig, concat_ws(' ', c."firstName", c."lastName", c.email), q),
           ts_rank(c.search_vector, q),
           jsonb_build_object('id', c.id, 'email', c.email, 'firstName', c."firstName", 'lastName', c."lastName")
    FROM public.customers c
    WHERE c.search_vector @@ q
      AND (effective_tenant_id IS NULL OR c.tenant_id IS NULL OR c.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'dogs'::text, d.id, d.name,
           ts_headline('english'::regconfig, concat_ws(' ', d.name, d.breed, d."breedName", d.notes), q),
           ts_rank(d.search_vector, q),
           jsonb_build_object('id', d.id, 'name', d.name, 'breed', d.breed, 'customerId', d."customerId")
    FROM public.dogs d
    WHERE d.search_vector @@ q
      AND (effective_tenant_id IS NULL OR d.tenant_id IS NULL OR d.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'staff'::text, s.id, s.name,
           ts_headline('english'::regconfig, concat_ws(' ', s.name, s.role, s.bio), q),
           ts_rank(s.search_vector, q),
           jsonb_build_object('id', s.id, 'name', s.name, 'role', s.role, 'email', s.email)
    FROM public.staff s
    WHERE s.search_vector @@ q
      AND (effective_tenant_id IS NULL OR s.tenant_id IS NULL OR s.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'services'::text, s.id, s.title,
           ts_headline('english'::regconfig, concat_ws(' ', s.title, s.description, s.icon), q),
           ts_rank(s.search_vector, q),
           jsonb_build_object('id', s.id, 'title', s.title, 'description', s.description)
    FROM public.services s
    WHERE s.search_vector @@ q
      AND (effective_tenant_id IS NULL OR s.tenant_id IS NULL OR s.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'bookings'::text, b.id, concat_ws(' - ', b."ownerName", b."dogName", b.service),
           ts_headline('english'::regconfig, concat_ws(' ', b."ownerName", b."dogName", b.breed, b.service, b.notes, b.email, b.phone), q),
           ts_rank(b.search_vector, q),
           jsonb_build_object('id', b.id, 'ownerName', b."ownerName", 'dogName', b."dogName", 'status', b.status)
    FROM public.bookings b
    WHERE b.search_vector @@ q
      AND (effective_tenant_id IS NULL OR b.tenant_id IS NULL OR b.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'orders'::text, o.id, concat_ws(' - ', o.id, o.status),
           ts_headline('english'::regconfig, concat_ws(' ', o.id, o.status, o.email, o.notes, o."shippingAddress", o.tracking_number), q),
           ts_rank(o.search_vector, q),
           jsonb_build_object('id', o.id, 'customerId', o."customerId", 'status', o.status)
    FROM public.orders o
    WHERE o.search_vector @@ q
      AND (effective_tenant_id IS NULL OR o.tenant_id IS NULL OR o.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'order_items'::text, oi.id, oi.name,
           ts_headline('english'::regconfig, concat_ws(' ', oi.name, oi."unitPrice"), q),
           ts_rank(oi.search_vector, q),
           jsonb_build_object('id', oi.id, 'orderId', oi."orderId", 'productId', oi."productId", 'name', oi.name)
    FROM public.order_items oi
    WHERE oi.search_vector @@ q
      AND (effective_tenant_id IS NULL OR oi.tenant_id IS NULL OR oi.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'inventory_items'::text, i.id, concat_ws(' - ', i.sku, i.name),
           ts_headline('english'::regconfig, concat_ws(' ', i.sku, i.name, i.description, i.category, i.brand, i.supplier, i.location), q),
           ts_rank(i.search_vector, q),
           jsonb_build_object('id', i.id, 'sku', i.sku, 'name', i.name, 'category', i.category)
    FROM public.inventory_items i
    WHERE i.search_vector @@ q
      AND (effective_tenant_id IS NULL OR i.tenant_id IS NULL OR i.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'payments'::text, p.id, concat_ws(' - ', p.type, p.status, p.amount),
           ts_headline('english'::regconfig, concat_ws(' ', p.type, p.status, p.amount, p."stripePaymentIntentId"), q),
           ts_rank(p.search_vector, q),
           jsonb_build_object('id', p.id, 'bookingId', p."bookingId", 'customerId', p."customerId", 'status', p.status, 'amount', p.amount)
    FROM public.payments p
    WHERE p.search_vector @@ q
      AND (effective_tenant_id IS NULL OR p.tenant_id IS NULL OR p.tenant_id = effective_tenant_id)

    UNION ALL
    SELECT 'invoices'::text, i.id::text, concat_ws(' - ', i.invoice_number, i.status::text, i.total::text),
           ts_headline('english'::regconfig, concat_ws(' ', i.invoice_number, i.status::text, i.total::text, i.external_id), q),
           ts_rank(to_tsvector('english'::regconfig, concat_ws(' ', i.invoice_number, i.status::text, i.total::text, i.external_id)), q),
           jsonb_build_object('id', i.id::text, 'customerId', coalesce(i.source_customer_id, (select ac.external_customer_id from public.acct_customers ac where ac.id = i.customer_id)), 'number', i.invoice_number, 'status', i.status::text, 'total', i.total::text)
    FROM public.acct_ar_invoices i
    WHERE to_tsvector('english'::regconfig, concat_ws(' ', i.invoice_number, i.status::text, i.total::text, i.external_id)) @@ q
      AND (effective_tenant_id IS NULL OR i.tenant_id = effective_tenant_id)
  )
  SELECT r.entity_type, r.entity_id, r.title, r.snippet, r.rank, r.data
  FROM results r
  ORDER BY r.rank DESC
  LIMIT result_limit;
END;
$function$;

CREATE OR REPLACE FUNCTION "public"."is_tenant_member"("requested_tenant_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.tenant_memberships tm
    WHERE tm.tenant_id = requested_tenant_id
      AND tm.user_id = (SELECT auth.uid())
      AND tm.active = true
  );
$$;

CREATE OR REPLACE FUNCTION "public"."list_lms_role_assignments"("p_tenant_id" "uuid" DEFAULT NULL::"uuid") RETURNS TABLE("assignment_id" "uuid", "tenant_id" "uuid", "user_id" "uuid", "role" "text", "status" "text", "is_active" boolean, "assigned_at" timestamp with time zone, "expires_at" timestamp with time zone, "revoked_at" timestamp with time zone, "revoke_reason" "text", "user_email" "text")
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
  SELECT a.id          AS assignment_id,
         a.tenant_id   AS tenant_id,
         a.user_id     AS user_id,
         r.role        AS role,
         r.status      AS status,
         a.is_active   AS is_active,
         a.assigned_at AS assigned_at,
         a.expires_at AS expires_at,
         a.revoked_at AS revoked_at,
         a.revoke_reason AS revoke_reason,
         u.email       AS user_email
    FROM lms.lms_role_assignments a
    JOIN lms.lms_roles r ON r.id = a.role_id
    LEFT JOIN auth.users u ON u.id = a.user_id
   WHERE (p_tenant_id IS NULL OR a.tenant_id = p_tenant_id)
   ORDER BY a.assigned_at DESC;
$$;

CREATE OR REPLACE FUNCTION "public"."normalize_product_type"("pt" "text") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  SELECT regexp_replace(lower(replace(trim(pt), '&', 'and')), '[^a-z0-9]+', ' ', 'g')
$$;

CREATE OR REPLACE FUNCTION "public"."paths_related"("a" "text", "b" "text") RETURNS boolean
    LANGUAGE "sql" IMMUTABLE
    AS $$
  SELECT a = b OR a LIKE b || '/%' OR b LIKE a || '/%';
$$;

CREATE OR REPLACE FUNCTION "public"."platform_has_permission"("p_tenant_id" "uuid", "p_permission" "text") RETURNS boolean
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
BEGIN
    RETURN platform_is_admin() OR EXISTS (
        SELECT 1 FROM platform_module_permissions pmp
        JOIN crm_staff cs ON cs.id = pmp.staff_id
        WHERE cs.user_id = auth.uid()
          AND pmp.tenant_id = p_tenant_id
          AND pmp.module_code = (SELECT module FROM platform_permission_registry WHERE permission_code = p_permission LIMIT 1)
          AND pmp.access_level IN ('write', 'full')
    );
END;
$$;

CREATE OR REPLACE FUNCTION "public"."platform_is_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
    SELECT EXISTS (
        SELECT 1 FROM platform_admins
        WHERE user_id = auth.uid()
          AND (expires_at IS NULL OR expires_at > now())
    );
$$;

CREATE OR REPLACE FUNCTION "public"."platform_is_tenant_member"("p_tenant_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
    SELECT platform_is_admin() OR EXISTS (
        SELECT 1 FROM tenant_memberships AS tm
        WHERE tm.tenant_id = p_tenant_id
          AND tm.user_id = auth.uid()
          AND tm.active = true
          AND tm.status = 'active'
    );
$$;

CREATE OR REPLACE FUNCTION "public"."platform_touch_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END;
$$;

CREATE OR REPLACE FUNCTION "public"."platform_user_tenant_ids"() RETURNS SETOF "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
    SELECT tm.tenant_id
    FROM tenant_memberships AS tm
    WHERE tm.user_id = auth.uid()
      AND tm.active = true
      AND tm.status = 'active';
$$;

CREATE OR REPLACE FUNCTION "public"."post_journal"("p_tenant_id" "uuid", "p_entry_date" "date", "p_lines" "jsonb", "p_memo" "text" DEFAULT NULL::"text", "p_reference" "text" DEFAULT NULL::"text", "p_source" "text" DEFAULT 'manual'::"text", "p_source_id" "text" DEFAULT NULL::"text", "p_currency" "text" DEFAULT 'USD'::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_journal_id  uuid;
  v_total_debit numeric(18,4) := 0;
  v_total_credit numeric(18,4) := 0;
  v_line jsonb;
  v_account_id uuid;
  v_debit numeric(18,4);
  v_credit numeric(18,4);
begin
  if p_lines is null or jsonb_array_length(p_lines) = 0 then
    raise exception 'No journal lines provided';
  end if;
  for v_line in select jsonb_array_elements(p_lines) loop
    v_total_debit  := v_total_debit  + coalesce((v_line->>'debit')::numeric, 0);
    v_total_credit := v_total_credit + coalesce((v_line->>'credit')::numeric, 0);
  end loop;
  if v_total_debit <> v_total_credit then
    raise exception 'Journal not balanced: debits %, credits %', v_total_debit, v_total_credit;
  end if;
  insert into journal_entries (tenant_id, entry_date, memo, reference, source, source_id, currency, posted, created_by)
  values (p_tenant_id, p_entry_date, p_memo, p_reference, p_source, p_source_id, p_currency, true, auth.uid())
  returning id into v_journal_id;
  for v_line in select jsonb_array_elements(p_lines) loop
    v_account_id := (v_line->>'account_id')::uuid;
    v_debit  := coalesce((v_line->>'debit')::numeric, 0);
    v_credit := coalesce((v_line->>'credit')::numeric, 0);
    insert into journal_lines (
      journal_id, tenant_id, account_id,
      customer_id, invoice_id, payment_id, order_id, product_id, inventory_item_id,
      tax_id, description, debit, credit, fc_currency
    ) values (
      v_journal_id, p_tenant_id, v_account_id,
      nullif(v_line->>'customer_id','')::text,
      nullif(v_line->>'invoice_id','')::text,
      nullif(v_line->>'payment_id','')::text,
      nullif(v_line->>'order_id','')::text,
      nullif(v_line->>'product_id','')::text,
      nullif(v_line->>'inventory_item_id','')::text,
      nullif(v_line->>'tax_id','')::uuid,
      v_line->>'description',
      v_debit, v_credit,
      p_currency
    );
  end loop;
  return v_journal_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."product_has_live_brand"("p_product" "uuid", "p_brand" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE
    AS $$
  SELECT EXISTS (
    SELECT 1
      FROM product_nodes pn
      JOIN taxonomy_nodes pnode ON pnode.id = pn.node_id
      JOIN brand_placements bp  ON bp.brand_id = p_brand AND bp.status = 'published'
      JOIN taxonomy_nodes bn    ON bn.id = bp.node_id
      JOIN brands b             ON b.id = bp.brand_id AND b.status = 'published'
     WHERE pn.product_id = p_product AND paths_related(pnode.path, bn.path));
$$;

CREATE OR REPLACE FUNCTION "public"."recompute_category_counts"() RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  UPDATE taxonomy_nodes n
     SET product_count = COALESCE((
       SELECT count(*) FROM products p
       WHERE p.category_id = n.id AND p.status = 'live'
     ), 0);
END $$;

CREATE OR REPLACE FUNCTION "public"."register_product_attributes"("p_product" "uuid") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
DECLARE r RECORD; v_nf UUID; v_allow BOOLEAN;
BEGIN
  FOR r IN
    SELECT DISTINCT coalesce(effective_filter_node(pn.node_id), pn.node_id) AS filter_node,
                    pav.attribute_id, pav.attribute_value_id
      FROM product_nodes pn
      JOIN product_attribute_values pav ON pav.product_id = pn.product_id
     WHERE pn.product_id = p_product AND pav.attribute_value_id IS NOT NULL
  LOOP
    SELECT id, allow_new_values INTO v_nf, v_allow
      FROM node_filters WHERE node_id = r.filter_node AND attribute_id = r.attribute_id;

    IF v_nf IS NULL THEN
      INSERT INTO node_filters (node_id, attribute_id, sort_order, value_source, added_by)
      SELECT r.filter_node, r.attribute_id,
             coalesce((SELECT max(sort_order) FROM node_filters WHERE node_id = r.filter_node), 0) + 1,
             'predefined', 'cms'
      RETURNING id, allow_new_values INTO v_nf, v_allow;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM node_filter_values WHERE node_filter_id = v_nf AND attribute_value_id = r.attribute_value_id) THEN
      IF NOT v_allow THEN
        RAISE EXCEPTION 'Filter value not allowed: % is locked for this category', (SELECT name FROM attributes WHERE id = r.attribute_id);
      END IF;
      INSERT INTO node_filter_values (node_filter_id, attribute_value_id, sort_order, added_by, needs_review)
      SELECT v_nf, r.attribute_value_id,
             coalesce((SELECT max(sort_order) FROM node_filter_values WHERE node_filter_id = v_nf), 0) + 1,
             'cms', TRUE;
    END IF;
  END LOOP;
END $$;

CREATE OR REPLACE FUNCTION "public"."revalidate_brand"("p_brand" "uuid") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  UPDATE brand_placements SET status = 'unpublished'
   WHERE brand_id = p_brand AND status = 'published' AND NOT brand_supply_ok(brand_id, node_id);
  UPDATE brands SET status = 'draft'
   WHERE id = p_brand AND status = 'published' AND NOT brand_supply_ok(id, NULL);
  UPDATE products p SET status = 'draft'
   WHERE p.brand_id = p_brand AND p.status = 'published' AND NOT product_has_live_brand(p.id, p.brand_id);
END $$;

CREATE OR REPLACE FUNCTION "public"."revoke_lms_role"("p_tenant_id" "uuid", "p_user_id" "uuid", "p_role" "text", "p_revoked_by" "uuid" DEFAULT NULL::"uuid", "p_revoke_reason" "text" DEFAULT 'revoked by admin'::"text") RETURNS TABLE("assignment_id" "uuid", "role_id" "uuid", "role" "text", "revoked_at" timestamp with time zone)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
DECLARE
  v_role_id   uuid;
  v_revoked_at timestamptz := now();
BEGIN
  IF p_role NOT IN (
        'learner', 'instructor', 'support_navigator',
        'org_admin', 'platform_admin'
      ) THEN
    RAISE EXCEPTION 'invalid_lms_role: %', p_role
      USING ERRCODE = 'check_violation',
            DETAIL = 'allowed: learner, instructor, support_navigator, org_admin, platform_admin';
  END IF;

  SELECT lr.id INTO v_role_id
    FROM lms.lms_roles AS lr
   WHERE lr.tenant_id = p_tenant_id
     AND lr.user_id   = p_user_id
     AND lr.role      = p_role
     AND lr.status    = 'active'
   FOR UPDATE;

  IF v_role_id IS NULL THEN
    RETURN;
  END IF;

  UPDATE lms.lms_role_assignments AS lra
     SET is_active     = false,
         revoked_at    = v_revoked_at,
         revoked_by    = p_revoked_by,
         revoke_reason = p_revoke_reason,
         updated_at    = v_revoked_at
   WHERE lra.user_id   = p_user_id
     AND lra.tenant_id = p_tenant_id
     AND lra.role_id   = v_role_id
     AND lra.is_active = true;

  UPDATE lms.lms_roles AS lr
     SET status = 'revoked', revoked_at = v_revoked_at,
         revoke_reason = p_revoke_reason, updated_at = v_revoked_at
   WHERE lr.id = v_role_id;

  RETURN QUERY
    SELECT a.id          AS assignment_id,
           v_role_id    AS role_id,
           p_role        AS role,
           v_revoked_at AS revoked_at
      FROM lms.lms_role_assignments a
     WHERE a.user_id   = p_user_id
       AND a.tenant_id = p_tenant_id
       AND a.role_id  = v_role_id
       AND a.revoked_at = v_revoked_at
     LIMIT 1;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."rpc_get_balance_sheet"("p_tenant_id" "uuid", "p_as_of_date" "date") RETURNS TABLE("section" "text", "account_code" "text", "account_name" "text", "account_type" "text", "debit" numeric, "credit" numeric, "balance" numeric)
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    CASE coa.account_type
      WHEN 'asset' THEN 'Assets'
      WHEN 'liability' THEN 'Liabilities'
      WHEN 'equity' THEN 'Equity'
      WHEN 'contra_asset' THEN 'Assets'
      WHEN 'contra_liability' THEN 'Liabilities'
      WHEN 'contra_equity' THEN 'Equity'
      ELSE 'Other'
    END AS section,
    coa.code AS account_code,
    coa.name AS account_name,
    coa.account_type::text AS account_type,
    COALESCE(SUM(jl.debit), 0)::numeric AS debit,
    COALESCE(SUM(jl.credit), 0)::numeric AS credit,
    CASE
      WHEN coa.account_type IN ('asset','contra_liability','contra_equity') THEN
        COALESCE(SUM(jl.debit) - SUM(jl.credit), 0)::numeric
      WHEN coa.account_type IN ('liability','equity','contra_asset') THEN
        COALESCE(SUM(jl.credit) - SUM(jl.debit), 0)::numeric
      ELSE
        COALESCE(SUM(jl.debit) - SUM(jl.credit), 0)::numeric
    END AS balance
  FROM public.acct_journal_lines jl
  JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
  JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
  WHERE jl.tenant_id = p_tenant_id
    AND je.tenant_id = p_tenant_id
    AND je.status = 'posted'
    AND je.entry_date <= p_as_of_date
    AND coa.account_type IN ('asset','liability','equity','contra_asset','contra_liability','contra_equity')
  GROUP BY coa.code, coa.name, coa.account_type
  ORDER BY
    CASE coa.account_type WHEN 'asset' THEN 1 WHEN 'liability' THEN 2 WHEN 'equity' THEN 3 ELSE 9 END,
    coa.code;

  RETURN QUERY
  SELECT
    'TOTAL'::text AS section,
    ''::text AS account_code,
    CASE
      WHEN coa.account_type = 'asset' THEN 'Total Assets'
      WHEN coa.account_type = 'liability' THEN 'Total Liabilities'
      WHEN coa.account_type = 'equity' THEN 'Total Equity'
      ELSE 'Other'
    END AS account_name,
    coa.account_type::text AS account_type,
    0::numeric AS debit,
    0::numeric AS credit,
    CASE
      WHEN coa.account_type IN ('asset','contra_liability','contra_equity') THEN
        COALESCE(SUM(jl.debit) - SUM(jl.credit), 0)::numeric
      WHEN coa.account_type IN ('liability','equity','contra_asset') THEN
        COALESCE(SUM(jl.credit) - SUM(jl.debit), 0)::numeric
      ELSE 0::numeric
    END AS balance
  FROM public.acct_journal_lines jl
  JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
  JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
  WHERE jl.tenant_id = p_tenant_id
    AND je.tenant_id = p_tenant_id
    AND je.status = 'posted'
    AND je.entry_date <= p_as_of_date
    AND coa.account_type IN ('asset','liability','equity','contra_asset','contra_liability','contra_equity')
  GROUP BY coa.account_type
  ORDER BY
    CASE coa.account_type WHEN 'asset' THEN 1 WHEN 'liability' THEN 2 WHEN 'equity' THEN 3 ELSE 9 END;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."rpc_get_general_ledger"("p_tenant_id" "uuid", "p_start_date" "date", "p_end_date" "date") RETURNS TABLE("entry_no" bigint, "entry_date" "date", "posting_date" "date", "source" "text", "memo" "text", "reference" "text", "line_no" integer, "account_code" "text", "account_name" "text", "account_type" "text", "line_description" "text", "debit" numeric, "credit" numeric, "running_balance" numeric)
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
  RETURN QUERY
  WITH ordered_lines AS (
    SELECT
      je.entry_no,
      je.entry_date,
      je.posting_date,
      je.source::text AS source,
      je.memo,
      je.reference,
      jl.line_no,
      coa.code AS account_code,
      coa.name AS account_name,
      coa.account_type::text AS account_type,
      jl.description AS line_description,
      jl.debit,
      jl.credit,
      SUM(CASE
             WHEN coa.account_type IN ('asset','expense') THEN jl.debit - jl.credit
             WHEN coa.account_type IN ('liability','equity','revenue') THEN jl.credit - jl.debit
             ELSE jl.debit - jl.credit
           END)
        OVER (PARTITION BY coa.id ORDER BY je.entry_date, je.entry_no, jl.line_no) AS running_balance
    FROM public.acct_journal_lines jl
    JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
    JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
    WHERE jl.tenant_id = p_tenant_id
      AND je.tenant_id = p_tenant_id
      AND je.status = 'posted'
      AND je.entry_date BETWEEN p_start_date AND p_end_date
  )
  SELECT
    ol.entry_no,
    ol.entry_date,
    ol.posting_date,
    ol.source,
    ol.memo,
    ol.reference,
    ol.line_no,
    ol.account_code,
    ol.account_name,
    ol.account_type,
    ol.line_description,
    ol.debit,
    ol.credit,
    ol.running_balance
  FROM ordered_lines ol
  ORDER BY ol.account_code, ol.entry_date, ol.entry_no, ol.line_no;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."rpc_get_profit_and_loss"("p_tenant_id" "uuid", "p_start_date" "date", "p_end_date" "date") RETURNS TABLE("account_code" "text", "account_name" "text", "account_type" "text", "debit" numeric, "credit" numeric, "net_amount" numeric)
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    coa.code AS account_code,
    coa.name AS account_name,
    coa.account_type::text AS account_type,
    COALESCE(SUM(jl.debit), 0)::numeric AS debit,
    COALESCE(SUM(jl.credit), 0)::numeric AS credit,
    CASE
      WHEN coa.account_type = 'revenue' THEN
        COALESCE(SUM(jl.credit) - SUM(jl.debit), 0)::numeric
      WHEN coa.account_type = 'expense' THEN
        COALESCE(SUM(jl.debit) - SUM(jl.credit), 0)::numeric
      ELSE
        0::numeric
    END AS net_amount
  FROM public.acct_journal_lines jl
  JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
  JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
  WHERE jl.tenant_id = p_tenant_id
    AND je.tenant_id = p_tenant_id
    AND je.status = 'posted'
    AND je.entry_date BETWEEN p_start_date AND p_end_date
    AND coa.account_type IN ('revenue', 'expense')
  GROUP BY coa.code, coa.name, coa.account_type
  ORDER BY coa.account_type, coa.code;

  RETURN QUERY
  SELECT
    'TOTAL'::text AS account_code,
    'Net Income'::text AS account_name,
    'total'::text AS account_type,
    0::numeric AS debit,
    0::numeric AS credit,
    (
      COALESCE((SELECT SUM(jl.credit) - SUM(jl.debit) FROM public.acct_journal_lines jl
                 JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
                 JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
                 WHERE jl.tenant_id = p_tenant_id AND je.status = 'posted'
                   AND je.entry_date BETWEEN p_start_date AND p_end_date
                   AND coa.account_type = 'revenue'), 0)
      -
      COALESCE((SELECT SUM(jl.debit) - SUM(jl.credit) FROM public.acct_journal_lines jl
                 JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
                 JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
                 WHERE jl.tenant_id = p_tenant_id AND je.status = 'posted'
                   AND je.entry_date BETWEEN p_start_date AND p_end_date
                   AND coa.account_type = 'expense'), 0)
    )::numeric AS net_amount;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."rpc_get_trial_balance"("p_tenant_id" "uuid", "p_end_date" "date") RETURNS TABLE("account_code" "text", "account_name" "text", "account_type" "text", "total_debit" numeric, "total_credit" numeric, "balance" numeric)
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    coa.code AS account_code,
    coa.name AS account_name,
    coa.account_type::text AS account_type,
    COALESCE(SUM(jl.debit), 0)::numeric AS total_debit,
    COALESCE(SUM(jl.credit), 0)::numeric AS total_credit,
    CASE
      WHEN coa.account_type IN ('asset','expense') THEN
        COALESCE(SUM(jl.debit) - SUM(jl.credit), 0)::numeric
      WHEN coa.account_type IN ('liability','equity','revenue') THEN
        COALESCE(SUM(jl.credit) - SUM(jl.debit), 0)::numeric
      ELSE
        COALESCE(SUM(jl.debit) - SUM(jl.credit), 0)::numeric
    END AS balance
  FROM public.acct_journal_lines jl
  JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
  JOIN public.acct_chart_of_accounts coa ON coa.id = jl.account_id
  WHERE jl.tenant_id = p_tenant_id
    AND je.tenant_id = p_tenant_id
    AND je.status = 'posted'
    AND je.entry_date <= p_end_date
  GROUP BY coa.code, coa.name, coa.account_type
  ORDER BY coa.code;

  RETURN QUERY
  SELECT
    'TOTAL'::text AS account_code,
    'Totals (debits must equal credits)'::text AS account_name,
    'total'::text AS account_type,
    COALESCE(SUM(jl.debit), 0)::numeric AS total_debit,
    COALESCE(SUM(jl.credit), 0)::numeric AS total_credit,
    0::numeric AS balance
  FROM public.acct_journal_lines jl
  JOIN public.acct_journal_entries je ON je.id = jl.journal_entry_id
  WHERE jl.tenant_id = p_tenant_id
    AND je.tenant_id = p_tenant_id
    AND je.status = 'posted'
    AND je.entry_date <= p_end_date;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."run_payroll"("p_tenant_id" "uuid", "p_number" "text", "p_pay_period_start" "date", "p_pay_period_end" "date", "p_pay_date" "date", "p_run_items" "jsonb", "p_cash_account_id" "uuid", "p_wage_account_id" "uuid" DEFAULT NULL::"uuid", "p_tax_payable_account_id" "uuid" DEFAULT NULL::"uuid", "p_employer_tax_account_id" "uuid" DEFAULT NULL::"uuid", "p_employer_taxes" numeric DEFAULT 0) RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
declare
  v_run_id      uuid;
  v_item        jsonb;
  v_gross       numeric(18,4) := 0;
  v_tax         numeric(18,4) := 0;
  v_net         numeric(18,4) := 0;
  v_emp_taxes  numeric(18,4) := p_employer_taxes;
  v_lines       jsonb := '[]'::jsonb;
  v_journal_id  uuid;
  v_wage_acct   uuid := p_wage_account_id;
  v_tax_acct    uuid := p_tax_payable_account_id;
  v_emp_tax_acct uuid := p_employer_tax_account_id;
begin
  if p_run_items is null or jsonb_array_length(p_run_items) = 0 then
    raise exception 'No payroll run items provided';
  end if;

  if v_wage_acct is null then
    select id into v_wage_acct from chart_of_accounts
     where tenant_id = p_tenant_id and code = '5400' limit 1;
  end if;
  if v_tax_acct is null then
    select id into v_tax_acct from chart_of_accounts
     where tenant_id = p_tenant_id and code = '2200' limit 1;
  end if;
  if v_emp_tax_acct is null then
    select id into v_emp_tax_acct from chart_of_accounts
     where tenant_id = p_tenant_id and code = '5400' limit 1;  -- same wage expense for simplicity
  end if;
  if v_wage_acct is null or v_tax_acct is null then
    raise exception 'Missing wage or tax payable account. Seed standard chart of accounts.';
  end if;

  insert into payroll_runs (tenant_id, number, pay_period_start, pay_period_end, pay_date, status,
                             gross_wages, tax_withheld, net_paid, employer_taxes)
  values (p_tenant_id, p_number, p_pay_period_start, p_pay_period_end, p_pay_date, 'approved',
          0, 0, 0, p_employer_taxes)
  returning id into v_run_id;

  for v_item in select jsonb_array_elements(p_run_items) loop
    declare
      v_emp_id      uuid := (v_item->>'employee_id')::uuid;
      v_ts_id       uuid := nullif(v_item->>'timesheet_id','')::uuid;
      v_hrs_reg     numeric(18,4) := coalesce((v_item->>'hours_regular')::numeric, 0);
      v_hrs_ot      numeric(18,4) := coalesce((v_item->>'hours_overtime')::numeric, 0);
      v_gross_wages numeric(18,4) := coalesce((v_item->>'gross_wages')::numeric, 0);
      v_tax_withheld numeric(18,4) := coalesce((v_item->>'tax_withheld')::numeric, 0);
      v_net_paid    numeric(18,4) := coalesce((v_item->>'net_paid')::numeric, 0);
    begin
      v_gross := v_gross + v_gross_wages;
      v_tax := v_tax + v_tax_withheld;
      v_net := v_net + v_net_paid;

      insert into payroll_run_items (payroll_run_id, employee_id, timesheet_id,
                                       hours_regular, hours_overtime, gross_wages, tax_withheld, net_paid)
      values (v_run_id, v_emp_id, v_ts_id, v_hrs_reg, v_hrs_ot, v_gross_wages, v_tax_withheld, v_net_paid);

      if v_ts_id is not null then
        update payroll_timesheets set status = 'processed' where id = v_ts_id;
      end if;
    end;
  end loop;

  v_lines := v_lines || jsonb_build_array(jsonb_build_object(
    'account_id', v_wage_acct, 'debit', v_gross, 'credit', 0,
    'description', 'Gross wages — ' || p_number
  ));
  if v_tax > 0 then
    v_lines := v_lines || jsonb_build_array(jsonb_build_object(
      'account_id', v_tax_acct, 'debit', 0, 'credit', v_tax,
      'description', 'Tax withheld — ' || p_number
    ));
  end if;
  v_lines := v_lines || jsonb_build_array(jsonb_build_object(
    'account_id', p_cash_account_id, 'debit', 0, 'credit', v_net,
    'description', 'Net pay — ' || p_number
  ));
  if v_emp_taxes > 0 then
    v_lines := v_lines || jsonb_build_array(jsonb_build_object(
      'account_id', v_emp_tax_acct, 'debit', v_emp_taxes, 'credit', 0,
      'description', 'Employer taxes — ' || p_number
    ));
    v_lines := v_lines || jsonb_build_array(jsonb_build_object(
      'account_id', v_tax_acct, 'debit', 0, 'credit', v_emp_taxes,
      'description', 'Employer tax payable — ' || p_number
    ));
  end if;

  v_journal_id := post_journal(
    p_tenant_id := p_tenant_id,
    p_entry_date := p_pay_date,
    p_lines := v_lines,
    p_memo := 'Payroll run ' || p_number,
    p_reference := p_number,
    p_source := 'payroll',
    p_source_id := v_run_id::text
  );

  update payroll_runs
     set gross_wages = v_gross,
         tax_withheld = v_tax,
         net_paid = v_net,
         employer_taxes = v_emp_taxes,
         journal_id = v_journal_id,
         status = 'posted'
   where id = v_run_id;

  return v_run_id;
end;
$$;

CREATE OR REPLACE FUNCTION "public"."search_text"(VARIADIC "parts" "text"[]) RETURNS "text"
    LANGUAGE "sql" IMMUTABLE PARALLEL SAFE
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
  SELECT array_to_string(parts, ' ', '');
$$;

CREATE OR REPLACE FUNCTION "public"."set_product_attribute"("p_product" "uuid", "p_attribute" "text", "p_value" "text") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
DECLARE v_tenant UUID; v_attr UUID; v_val UUID;
BEGIN
  SELECT tenant_id INTO v_tenant FROM products WHERE id = p_product;
  INSERT INTO attributes (tenant_id, name, slug) VALUES (v_tenant, p_attribute, slugify(p_attribute))
    ON CONFLICT (tenant_id, slug) DO NOTHING;
  SELECT id INTO v_attr FROM attributes WHERE tenant_id = v_tenant AND slug = slugify(p_attribute);
  INSERT INTO attribute_values (attribute_id, value, slug, sort_order)
    VALUES (v_attr, p_value, slugify(p_value),
            coalesce((SELECT max(sort_order) FROM attribute_values WHERE attribute_id = v_attr), 0) + 1)
    ON CONFLICT (attribute_id, slug) DO NOTHING;
  SELECT id INTO v_val FROM attribute_values WHERE attribute_id = v_attr AND slug = slugify(p_value);
  INSERT INTO product_attribute_values (product_id, attribute_id, attribute_value_id)
    VALUES (p_product, v_attr, v_val)
    ON CONFLICT (product_id, attribute_id, attribute_value_id) WHERE attribute_value_id IS NOT NULL DO NOTHING;
END $$;

CREATE OR REPLACE FUNCTION "public"."set_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
begin new.updated_at = now(); return new; end; $$;

CREATE OR REPLACE FUNCTION "public"."slugify"("t" "text") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  SELECT trim(both '-' from regexp_replace(lower(coalesce(t, '')), '[^a-z0-9]+', '-', 'g'));
$$;

CREATE OR REPLACE FUNCTION public.take_payment(p_tenant_id uuid, p_payment_date date, p_customer_id text, p_amount numeric, p_method text, p_deposit_account_id uuid, p_invoice_ids text[] DEFAULT NULL::text[], p_currency text DEFAULT 'USD'::text, p_reference text DEFAULT NULL::text, p_notes text DEFAULT NULL::text, p_ar_account_id uuid DEFAULT NULL::uuid, p_stripe_txn_id text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'lms', 'public', 'pg_catalog'
AS $function$
declare
  v_pt_id        text;
  v_pt_linked    text;
  v_ar_acct      uuid := p_ar_account_id;
  v_remaining    numeric(18,4) := p_amount;
  v_inv          record;
  v_apply_amount numeric(18,4);
  v_je_id        uuid;
  v_new_paid     numeric(18,4);
  v_inv_id       text;
begin
  if p_amount <= 0 then
    raise exception 'Payment amount must be positive';
  end if;
  if v_ar_acct is null then
    select id into v_ar_acct from chart_of_accounts
    where tenant_id = p_tenant_id and code = '1100' limit 1;
  end if;
  if v_ar_acct is null then
    raise exception 'No Accounts Receivable account found. Provide p_ar_account_id or seed standard chart of accounts.';
  end if;
  insert into payment_transactions (
    tenant_id, customer_id, invoice_id,
    provider, provider_transaction_id, transaction_type, status,
    amount, currency, processed_at, metadata
  ) values (
    p_tenant_id, p_customer_id, null,
    case when p_method = 'stripe' then 'stripe' else 'manual' end,
    coalesce(p_stripe_txn_id, p_reference), 'payment', 'SUCCESS',
    p_amount, p_currency, now(),
    jsonb_build_object('method', p_method, 'reference', p_reference, 'notes', p_notes, 'deposit_account_id', p_deposit_account_id, 'ar_account_id', v_ar_acct)
  )
  returning id into v_pt_id;
  update payment_transactions
     set deposit_account_id = p_deposit_account_id,
         ar_account_id = v_ar_acct
   where id = v_pt_id;
  if p_invoice_ids is not null then
    foreach v_inv_id in array p_invoice_ids loop
      select id::text as id, total, amount_paid, amount_credited, deposit_paid into v_inv
        from acct_ar_invoices
       where v_inv_id ~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
         and id = v_inv_id::uuid and tenant_id = p_tenant_id;
      if not found then continue; end if;
      v_apply_amount := least(v_remaining, (v_inv.total - coalesce(v_inv.amount_paid, 0) - coalesce(v_inv.amount_credited, 0) - coalesce(v_inv.deposit_paid, 0)));
      if v_apply_amount <= 0 then continue; end if;
      v_new_paid := coalesce(v_inv.amount_paid, 0) + v_apply_amount;
      update acct_ar_invoices
         set amount_paid = v_new_paid,
             status = case when v_new_paid + coalesce(amount_credited, 0) + coalesce(deposit_paid, 0) >= total then 'paid'::acct_document_status else 'partially_paid'::acct_document_status end,
             paid_at = case when v_new_paid + coalesce(amount_credited, 0) + coalesce(deposit_paid, 0) >= total then now() else paid_at end,
             updated_at = now()
       where id = v_inv_id::uuid;
      insert into payment_transactions (tenant_id, customer_id, invoice_id, provider, transaction_type, status, amount, currency, processed_at, metadata)
      values (p_tenant_id, p_customer_id, v_inv_id,
              case when p_method = 'stripe' then 'stripe' else 'manual' end,
              'invoice_payment', 'SUCCESS',
              v_apply_amount, p_currency, now(),
              jsonb_build_object('method', p_method, 'reference', p_reference, 'parent_payment_id', v_pt_id))
      returning id into v_pt_linked;
      v_remaining := v_remaining - v_apply_amount;
      exit when v_remaining <= 0;
    end loop;
  end if;
  perform post_journal(
    p_tenant_id  := p_tenant_id,
    p_entry_date := p_payment_date,
    p_memo       := 'Payment received ' || coalesce(p_reference, '(no ref)'),
    p_reference  := p_reference,
    p_source     := 'payment',
    p_source_id  := v_pt_id,
    p_currency   := p_currency,
    p_lines      := jsonb_build_array(
      jsonb_build_object('account_id', p_deposit_account_id, 'debit', p_amount, 'credit', 0,
                         'description', 'Deposit', 'customer_id', p_customer_id),
      jsonb_build_object('account_id', v_ar_acct, 'debit', 0, 'credit', (p_amount - v_remaining),
                         'description', 'Applied to AR', 'customer_id', p_customer_id),
      case when v_remaining > 0 then
        jsonb_build_object('account_id', v_ar_acct, 'debit', 0, 'credit', v_remaining,
                           'description', 'Customer credit / on-account', 'customer_id', p_customer_id)
      else null end
    )
  );
  return v_pt_id::uuid;
end;
$function$;

CREATE OR REPLACE FUNCTION "public"."touch_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_authorization_revoke"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    PERFORM revalidate_brand(OLD.brand_id);
    RETURN OLD;
  END IF;
  IF OLD.status = 'approved' AND NEW.status <> 'approved' THEN
    PERFORM revalidate_brand(NEW.brand_id);
    UPDATE offers o SET status = 'suppressed'
      FROM product_variants v JOIN products p ON p.id = v.product_id
     WHERE o.variant_id = v.id AND o.seller_id = NEW.seller_id AND p.brand_id = NEW.brand_id AND o.status = 'active';
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_brand_after"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.slug IS DISTINCT FROM OLD.slug THEN
    INSERT INTO route_redirects (tenant_id, from_path, to_path, reason)
    SELECT NEW.tenant_id, n.path || '/' || OLD.slug, n.path || '/' || NEW.slug, 'brand renamed'
      FROM brand_placements bp JOIN taxonomy_nodes n ON n.id = bp.node_id
     WHERE bp.brand_id = NEW.id AND bp.status = 'published'
    ON CONFLICT (tenant_id, from_path) DO UPDATE SET to_path = EXCLUDED.to_path, created_at = now();
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_brand_before"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE base TEXT; n INT := 1;
BEGIN
  IF NEW.slug IS NULL OR NEW.slug = '' THEN NEW.slug := slugify(NEW.name); END IF;
  IF TG_OP = 'INSERT' OR NEW.slug IS DISTINCT FROM OLD.slug THEN
    base := NEW.slug;
    WHILE EXISTS (SELECT 1 FROM brands WHERE tenant_id = NEW.tenant_id AND slug = NEW.slug AND id <> NEW.id) LOOP
      n := n + 1; NEW.slug := base || '-' || n;
    END LOOP;
  END IF;

  IF NEW.status = 'published' AND (TG_OP = 'INSERT' OR OLD.status <> 'published') THEN
    IF coalesce(trim(NEW.description), '') = '' THEN
      RAISE EXCEPTION 'Brand "%" needs a description before it can be published', NEW.name;
    END IF;
    IF NOT brand_supply_ok(NEW.id, NULL) THEN
      RAISE EXCEPTION 'Brand "%" cannot be published: no approved purchase order and no authorized marketplace seller', NEW.name;
    END IF;
    NEW.published_at := now();
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_brand_placement_after"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF OLD.status = 'published' AND NEW.status = 'published' AND NEW.node_id <> OLD.node_id THEN
    INSERT INTO route_redirects (tenant_id, from_path, to_path, reason)
    SELECT NEW.tenant_id, o.path || '/' || b.slug, nn.path || '/' || b.slug, 'brand moved'
      FROM brands b, taxonomy_nodes o, taxonomy_nodes nn
     WHERE b.id = NEW.brand_id AND o.id = OLD.node_id AND nn.id = NEW.node_id
    ON CONFLICT (tenant_id, from_path) DO UPDATE SET to_path = EXCLUDED.to_path, created_at = now();
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_brand_placement_before"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE b brands%ROWTYPE; n taxonomy_nodes%ROWTYPE;
BEGIN
  SELECT * INTO b FROM brands WHERE id = NEW.brand_id;
  SELECT * INTO n FROM taxonomy_nodes WHERE id = NEW.node_id;
  IF b.tenant_id <> NEW.tenant_id OR n.tenant_id <> NEW.tenant_id THEN
    RAISE EXCEPTION 'Brand, category and placement must belong to the same tenant';
  END IF;

  IF NEW.status = 'published'
     AND (TG_OP = 'INSERT' OR OLD.status <> 'published' OR NEW.node_id <> OLD.node_id) THEN
    IF n.status <> 'published' THEN
      RAISE EXCEPTION 'Category "%" is not published', n.name;
    END IF;
    IF NOT brand_supply_ok(NEW.brand_id, NEW.node_id) THEN
      RAISE EXCEPTION 'Brand "%" cannot be published in "%" (%): no approved purchase order covers this category and no authorized marketplace seller is approved for it',
        b.name, n.name, n.path;
    END IF;
    NEW.published_at := now();
    NEW.unpublished_at := NULL;
  ELSIF TG_OP = 'UPDATE' AND OLD.status = 'published' AND NEW.status <> 'published' THEN
    NEW.unpublished_at := now();
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_fill_tenant"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.tenant_id IS NULL THEN
    IF TG_TABLE_NAME = 'product_variants' THEN
      SELECT tenant_id INTO NEW.tenant_id FROM products WHERE id = NEW.product_id;
    ELSIF TG_TABLE_NAME = 'brand_placements' THEN
      SELECT tenant_id INTO NEW.tenant_id FROM brands WHERE id = NEW.brand_id;
    ELSIF TG_TABLE_NAME = 'offers' THEN
      SELECT tenant_id INTO NEW.tenant_id FROM sellers WHERE id = NEW.seller_id;
    END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_goods_receipt_line"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE l purchase_order_lines%ROWTYPE; r goods_receipts%ROWTYPE; po purchase_orders%ROWTYPE;
BEGIN
  SELECT * INTO r FROM goods_receipts WHERE id = NEW.goods_receipt_id;
  SELECT * INTO l FROM purchase_order_lines WHERE id = NEW.po_line_id FOR UPDATE;
  IF l.purchase_order_id <> r.purchase_order_id THEN
    RAISE EXCEPTION 'Receipt line belongs to a different purchase order';
  END IF;
  SELECT * INTO po FROM purchase_orders WHERE id = l.purchase_order_id;
  IF po.status NOT IN ('approved','partially_received') THEN
    RAISE EXCEPTION 'PO % must be approved before receiving (status %)', po.po_number, po.status;
  END IF;
  IF l.qty_received + NEW.qty_received > l.qty_ordered THEN
    RAISE EXCEPTION 'Over-receipt on PO % line %: ordered %, already received %, receiving %',
      po.po_number, l.line_no, l.qty_ordered, l.qty_received, NEW.qty_received;
  END IF;

  UPDATE purchase_order_lines SET qty_received = qty_received + NEW.qty_received WHERE id = l.id;

  IF l.variant_id IS NOT NULL THEN
    INSERT INTO inventory_levels (location_id, variant_id, seller_id, on_hand)
    VALUES (r.location_id, l.variant_id, first_party_seller(po.tenant_id), NEW.qty_received)
    ON CONFLICT (location_id, variant_id, seller_id)
      DO UPDATE SET on_hand = inventory_levels.on_hand + EXCLUDED.on_hand;
  END IF;

  UPDATE purchase_orders
     SET status = CASE WHEN NOT EXISTS (SELECT 1 FROM purchase_order_lines
                                         WHERE purchase_order_id = po.id AND qty_received < qty_ordered)
                       THEN 'received' ELSE 'partially_received' END
   WHERE id = po.id;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_offer_before"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE s sellers%ROWTYPE; v_brand UUID; v_product UUID; v_gate TEXT;
BEGIN
  SELECT * INTO s FROM sellers WHERE id = NEW.seller_id;
  IF s.tenant_id <> NEW.tenant_id THEN RAISE EXCEPTION 'Offer tenant does not match seller tenant'; END IF;

  IF NEW.status = 'active' THEN
    IF s.status <> 'approved' THEN
      RAISE EXCEPTION 'Seller "%" is not approved (status %)', s.display_name, s.status;
    END IF;
    IF s.seller_type = 'marketplace' THEN
      SELECT p.brand_id, p.id INTO v_brand, v_product
        FROM product_variants v JOIN products p ON p.id = v.product_id WHERE v.id = NEW.variant_id;
      IF NOT EXISTS (SELECT 1 FROM seller_brand_authorizations a
                      WHERE a.seller_id = s.id AND a.brand_id = v_brand AND a.status = 'approved'
                        AND (a.valid_until IS NULL OR a.valid_until >= current_date)) THEN
        RAISE EXCEPTION 'Seller "%" is not authorized to sell this brand', s.display_name;
      END IF;
      SELECT g.name INTO v_gate
        FROM product_nodes pn
        JOIN taxonomy_nodes pnode ON pnode.id = pn.node_id
        JOIN taxonomy_nodes g ON g.tenant_id = pnode.tenant_id AND g.is_gated
                             AND (pnode.path = g.path OR pnode.path LIKE g.path || '/%')
       WHERE pn.product_id = v_product
         AND NOT EXISTS (SELECT 1 FROM seller_category_approvals ca
                          WHERE ca.seller_id = s.id AND ca.node_id = g.id AND ca.status = 'approved')
       LIMIT 1;
      IF v_gate IS NOT NULL THEN
        RAISE EXCEPTION 'Seller "%" needs category approval to sell in gated category "%"', s.display_name, v_gate;
      END IF;
    END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_po_revoke"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF OLD.status IN ('approved','partially_received','received','closed')
     AND NEW.status NOT IN ('approved','partially_received','received','closed') THEN
    PERFORM revalidate_brand(NEW.brand_id);
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_po_status"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND NEW.status = 'approved' AND OLD.status <> 'approved' AND NEW.approved_at IS NULL THEN
    NEW.approved_at := now();
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_product_after"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.slug IS DISTINCT FROM OLD.slug AND OLD.status = 'published' THEN
    INSERT INTO route_redirects (tenant_id, from_path, to_path, reason)
    VALUES (NEW.tenant_id, '/shop/product/' || OLD.slug, '/shop/product/' || NEW.slug, 'product renamed')
    ON CONFLICT (tenant_id, from_path) DO UPDATE SET to_path = EXCLUDED.to_path, created_at = now();
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_product_before"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE base TEXT; n INT := 1;
BEGIN
  IF NEW.slug IS NULL OR NEW.slug = '' THEN NEW.slug := slugify(NEW.name); END IF;
  IF TG_OP = 'INSERT' OR NEW.slug IS DISTINCT FROM OLD.slug THEN
    base := NEW.slug;
    WHILE EXISTS (SELECT 1 FROM products WHERE tenant_id = NEW.tenant_id AND slug = NEW.slug AND id <> NEW.id) LOOP
      n := n + 1; NEW.slug := base || '-' || n;
    END LOOP;
  END IF;

  IF NEW.status = 'published' THEN
    IF NEW.brand_id IS NULL THEN
      RAISE EXCEPTION 'Product "%" needs a brand before it can be published', NEW.name;
    END IF;
    IF NEW.fulfillment_type IS DISTINCT FROM 'supplier_dropship' THEN
      IF NOT product_has_live_brand(NEW.id, NEW.brand_id) THEN
        RAISE EXCEPTION 'Product "%" cannot be published: its brand is not live in any of the product''s categories', NEW.name;
      END IF;
    END IF;
    IF TG_OP = 'INSERT' OR OLD.status <> 'published' THEN NEW.published_at := now(); END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_register_attributes"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  PERFORM register_product_attributes(NEW.product_id);
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_seller_status"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE r RECORD;
BEGIN
  IF NEW.status = 'approved' AND OLD.status <> 'approved' AND NEW.approved_at IS NULL THEN
    UPDATE sellers SET approved_at = now() WHERE id = NEW.id;
  END IF;
  IF OLD.status = 'approved' AND NEW.status <> 'approved' THEN
    UPDATE offers SET status = 'suppressed' WHERE seller_id = NEW.id AND status = 'active';
    FOR r IN SELECT brand_id FROM seller_brand_authorizations WHERE seller_id = NEW.id LOOP
      PERFORM revalidate_brand(r.brand_id);
    END LOOP;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_taxonomy_node_after"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.path IS DISTINCT FROM OLD.path THEN
    DELETE FROM route_redirects WHERE tenant_id = NEW.tenant_id AND from_path = NEW.path;
    IF pg_trigger_depth() = 1 THEN
      INSERT INTO route_redirects (tenant_id, from_path, to_path, match_type, reason)
      VALUES (NEW.tenant_id, OLD.path, NEW.path, 'prefix', 'category renamed or moved')
      ON CONFLICT (tenant_id, from_path) DO UPDATE
        SET to_path = EXCLUDED.to_path, match_type = 'prefix', created_at = now();
      UPDATE route_redirects
         SET to_path = NEW.path || substr(to_path, length(OLD.path) + 1)
       WHERE tenant_id = NEW.tenant_id AND from_path <> OLD.path
         AND (to_path = OLD.path OR to_path LIKE OLD.path || '/%');
    END IF;
    UPDATE taxonomy_nodes SET updated_at = now() WHERE parent_id = NEW.id;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."trg_taxonomy_node_before"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE p taxonomy_nodes%ROWTYPE; base TEXT; n INT := 1;
BEGIN
  IF NEW.slug IS NULL OR NEW.slug = '' THEN NEW.slug := slugify(NEW.name); END IF;

  IF NEW.parent_id IS NULL THEN
    IF NEW.node_type <> 'animal' THEN
      RAISE EXCEPTION 'Only animal nodes can be top level (got % "%")', NEW.node_type, NEW.name;
    END IF;
    NEW.depth := 1;
    NEW.animal_id := NEW.id;
  ELSE
    SELECT * INTO p FROM taxonomy_nodes WHERE id = NEW.parent_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Parent node % not found', NEW.parent_id; END IF;
    IF p.tenant_id <> NEW.tenant_id THEN RAISE EXCEPTION 'Parent node belongs to another tenant'; END IF;
    IF NEW.node_type = 'animal' THEN RAISE EXCEPTION 'Animal nodes must be top level'; END IF;
    IF TG_OP = 'UPDATE' AND (p.id = NEW.id OR p.path LIKE OLD.path || '/%') THEN
      RAISE EXCEPTION 'Cannot move "%" under its own descendant', NEW.name;
    END IF;
    NEW.depth := p.depth + 1;
    NEW.animal_id := p.animal_id;
  END IF;

  IF TG_OP = 'INSERT' OR NEW.slug IS DISTINCT FROM OLD.slug OR NEW.parent_id IS DISTINCT FROM OLD.parent_id THEN
    base := NEW.slug;
    WHILE EXISTS (SELECT 1 FROM taxonomy_nodes t
                   WHERE t.tenant_id = NEW.tenant_id AND t.parent_id IS NOT DISTINCT FROM NEW.parent_id
                     AND t.slug = NEW.slug AND t.id <> NEW.id) LOOP
      n := n + 1;
      NEW.slug := base || '-' || n;
    END LOOP;
  END IF;

  NEW.path := CASE WHEN NEW.parent_id IS NULL THEN '/shop/' || NEW.slug ELSE p.path || '/' || NEW.slug END;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION "public"."upsert_portal_account_link"("p_provider" "text", "p_sub" "text", "p_email" "text", "p_type" "text", "p_entity" "uuid", "p_tenant" "uuid" DEFAULT NULL::"uuid", "p_picture" "text" DEFAULT NULL::"text", "p_name" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_catalog'
    AS $$
DECLARE
    v_link_id UUID;
BEGIN
    IF p_provider IS NULL OR p_sub IS NULL OR p_email IS NULL OR p_type IS NULL OR p_entity IS NULL THEN
        RAISE EXCEPTION 'upsert_portal_account_link: provider, sub, email, type, entity_id are all required';
    END IF;
    IF p_type NOT IN ('staff', 'customer', 'tenant_membership') THEN
        RAISE EXCEPTION 'upsert_portal_account_link: invalid entity_type %', p_type;
    END IF;

    INSERT INTO public.portal_account_links (
        provider, provider_sub, email, entity_type, entity_id, tenant_id, picture_url, display_name
    ) VALUES (
        p_provider, p_sub, LOWER(p_email), p_type, p_entity, p_tenant, p_picture, p_name
    )
    ON CONFLICT (provider, provider_sub)
    DO UPDATE SET
        email        = EXCLUDED.email,
        entity_type  = EXCLUDED.entity_type,
        entity_id    = EXCLUDED.entity_id,
        tenant_id    = COALESCE(EXCLUDED.tenant_id, portal_account_links.tenant_id),
        picture_url  = COALESCE(EXCLUDED.picture_url, portal_account_links.picture_url),
        display_name = COALESCE(EXCLUDED.display_name, portal_account_links.display_name),
        last_used_at = NOW()
    RETURNING id INTO v_link_id;

    RETURN v_link_id;
END;
$$;

CREATE OR REPLACE FUNCTION "public"."user_tenant_ids"() RETURNS SETOF "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'lms', 'public', 'pg_catalog'
    AS $$
  select tenant_id from tenant_memberships where user_id = auth.uid() and active = true
$$;

CREATE OR REPLACE FUNCTION pawzly_bump_session() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  UPDATE pawzly_chat_sessions
     SET updated_at = now(),
         last_urgency = COALESCE(NEW.urgency, last_urgency)
   WHERE id = NEW.session_id;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION enqueue_sync_job(
  p_tenant_id UUID,
  p_catalog_item_id UUID,
  p_target TEXT DEFAULT 'both',
  p_operation TEXT DEFAULT 'upsert'
) RETURNS UUID AS $$
DECLARE
  v_job_id UUID;
BEGIN
  INSERT INTO sync_jobs (tenant_id, catalog_item_id, target, operation)
  VALUES (p_tenant_id, p_catalog_item_id, p_target, p_operation)
  RETURNING id INTO v_job_id;
  RETURN v_job_id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_pending_sync_jobs(p_limit INT DEFAULT 100)
RETURNS TABLE (
  id UUID,
  tenant_id UUID,
  catalog_item_id UUID,
  target TEXT,
  operation TEXT,
  attempts INT
) AS $$
BEGIN
  RETURN QUERY
  SELECT sj.id, sj.tenant_id, sj.catalog_item_id, sj.target, sj.operation, sj.attempts
  FROM sync_jobs sj
  WHERE sj.status = 'pending'
  ORDER BY sj.created_at ASC
  LIMIT p_limit
  FOR UPDATE SKIP LOCKED;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION sku_weight_lb(w numeric, uom text) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE
    WHEN w IS NULL OR w <= 0 THEN 0
    WHEN lower(coalesce(uom, '')) IN ('lb', 'lbs') THEN w
    WHEN lower(coalesce(uom, '')) = 'oz' THEN w / 16.0
    WHEN lower(coalesce(uom, '')) = 'kg' THEN w * 2.20462
    ELSE w / 453.592
  END
$$;

CREATE OR REPLACE FUNCTION shipping_cost_for_lb(lb numeric) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT ((t.cents / 100.0) + shipping_surcharge_now())::numeric(10,2)
    FROM app_settings s,
         LATERAL jsonb_to_recordset(s.value::jsonb) AS t("maxLb" numeric, cents int)
   WHERE s.key = 'shipping.tiers'
     AND (t."maxLb" IS NULL OR coalesce(lb, 0) <= t."maxLb")
   ORDER BY t."maxLb" ASC NULLS LAST
   LIMIT 1
$$;

CREATE OR REPLACE FUNCTION shipping_apply_tiers() RETURNS integer LANGUAGE plpgsql AS $$
DECLARE
  mult numeric := coalesce((SELECT value::text::numeric FROM app_settings WHERE key = 'pricing.markup_multiplier'), 1.55);
  n integer;
BEGIN
  WITH calc AS (
    SELECT cp.id,
           shipping_cost_for_lb(sku_weight_lb(es.weight, es.weight_uom)) AS ship,
           ROUND(cp.cost_price * mult, 2) AS base
      FROM commerce_prices cp
      JOIN commerce_catalog_items ci ON ci.id = cp.catalog_item_id
      JOIN erp_product_skus es ON es.id = ci.sku_id
     WHERE cp.cost_price > 0
  )
  UPDATE commerce_prices cp
     SET shipping_cost = calc.ship,
         price = calc.base + calc.ship,
         compare_at_price = CASE WHEN cp.compare_at_price > calc.base + calc.ship THEN cp.compare_at_price ELSE NULL END
    FROM calc WHERE calc.id = cp.id;
  GET DIAGNOSTICS n = ROW_COUNT;

  UPDATE erp_product_skus es
     SET unit_price = cp.price
    FROM commerce_catalog_items ci
    JOIN commerce_prices cp ON cp.catalog_item_id = ci.id AND cp.cost_price > 0
   WHERE ci.sku_id = es.id;
  RETURN n;
END $$;

CREATE OR REPLACE FUNCTION shipping_surcharge_now() RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT COALESCE((
    SELECT CASE WHEN in_window AND cents > 0 THEN cents / 100.0 ELSE 0 END
      FROM (
        SELECT (s.value->>'cents')::numeric AS cents,
               CASE WHEN (s.value->>'from') <= (s.value->>'to')
                    THEN d BETWEEN (s.value->>'from') AND (s.value->>'to')
                    ELSE d >= (s.value->>'from') OR d <= (s.value->>'to') END AS in_window
          FROM app_settings s,
               LATERAL (SELECT to_char(now() AT TIME ZONE 'America/Chicago', 'MM-DD') AS d) x
         WHERE s.key = 'shipping.holiday_surcharge'
      ) q
  ), 0)
$$;

CREATE OR REPLACE FUNCTION public.is_consumable_type(t text) RETURNS boolean
LANGUAGE sql IMMUTABLE AS $$
  SELECT t IS NOT NULL
    AND t !~* '\m(toys?|beds?|bowls?|dishes|apparel|collars?|leads?|harness|decor|filters?|pumps?|tools|travel|crates?|cratemats|bedding|substrates?|light|poop)\M'
    AND t ~* '\m(food|treats?|supplements?|flea|tick|litter|topper|water care|vitamins?)\M'
$$;

CREATE OR REPLACE FUNCTION public.sync_catalog_item_taxonomy() RETURNS trigger AS $fn$
BEGIN
  IF TG_OP = 'DELETE' THEN
    DELETE FROM public.commerce_catalog_item_taxonomy WHERE item_id = OLD.id;
    RETURN OLD;
  END IF;
  DELETE FROM public.commerce_catalog_item_taxonomy WHERE item_id = NEW.id;
  IF NEW.active AND NEW.sellable AND NEW.ecommerce_enabled AND COALESCE(NEW.metadata->>'slug','') <> '' THEN
    INSERT INTO public.commerce_catalog_item_taxonomy (tenant_id, item_id, node_id)
    SELECT NEW.tenant_id, NEW.id, jsonb_array_elements_text(COALESCE(NEW.metadata->'taxonomy_node_ids','[]'::jsonb))
    ON CONFLICT DO NOTHING;
  END IF;
  RETURN NEW;
END
$fn$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.erp_rebuild_stock_balances(
  p_tenant uuid, p_sku uuid DEFAULT NULL, p_warehouse_id uuid DEFAULT NULL
) RETURNS integer
LANGUAGE plpgsql AS $$
DECLARE
  v_count integer;
BEGIN
  DELETE FROM public.erp_inventory_balances b
   WHERE b.tenant_id = p_tenant
     AND (p_sku IS NULL OR b.sku_id = p_sku)
     AND (p_warehouse_id IS NULL OR b.warehouse_id = p_warehouse_id);

  INSERT INTO public.erp_inventory_balances
    (id, tenant_id, sku_id, warehouse_id, location_id, inventory_status,
     on_hand, reserved, allocated, picked, packed, in_transit,
     unit_cost, bin_location, created_at, updated_at)
  SELECT gen_random_uuid(), sl.tenant_id, sl.sku_id, sl.warehouse_id,
         sl.location_id, 'available'::public.erp_inventory_status,
         sl.on_hand, sl.reserved, sl.allocated, 0, 0, 0,
         COALESCE(s.standard_cost, 0), loc.code, now(), now()
    FROM public.erp_stock_levels sl
    JOIN public.erp_product_skus s
      ON s.id = sl.sku_id AND s.tenant_id = sl.tenant_id
    LEFT JOIN public.erp_warehouse_locations loc
      ON loc.id = sl.location_id AND loc.tenant_id = sl.tenant_id
   WHERE sl.tenant_id = p_tenant
     AND sl.location_id IS NOT NULL
     AND (p_sku IS NULL OR sl.sku_id = p_sku)
     AND (p_warehouse_id IS NULL OR sl.warehouse_id = p_warehouse_id);

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION public.support_next_ticket_ref(p_tenant_id uuid)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'pg_catalog'
AS $$
DECLARE
  v_next bigint;
BEGIN
  INSERT INTO public.support_ticket_counters (tenant_id, last_ref)
  VALUES (p_tenant_id, 0)
  ON CONFLICT (tenant_id) DO NOTHING;
  UPDATE public.support_ticket_counters
     SET last_ref = last_ref + 1, updated_at = now()
   WHERE tenant_id = p_tenant_id
  RETURNING last_ref INTO v_next;
  RETURN 'SUP-' || lpad(v_next::text, 4, '0');
END
$$;

CREATE OR REPLACE FUNCTION public.support_tickets_assign_ref()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.ticket_ref IS NULL THEN
    NEW.ticket_ref := public.support_next_ticket_ref(NEW.tenant_id);
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.support_contacts_merge_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  v_target_merged uuid;
BEGIN
  IF NEW.merged_into_id IS NOT NULL THEN
    SELECT merged_into_id INTO v_target_merged
      FROM public.support_contacts WHERE id = NEW.merged_into_id;
    IF v_target_merged IS NOT NULL THEN
      RAISE EXCEPTION 'support_contacts: merge target % is itself merged (chains are not allowed)', NEW.merged_into_id;
    END IF;
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.support_tickets_merge_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  v_target_merged uuid;
BEGIN
  IF NEW.merged_into_id IS NOT NULL THEN
    SELECT merged_into_id INTO v_target_merged
      FROM public.support_tickets WHERE id = NEW.merged_into_id;
    IF v_target_merged IS NOT NULL THEN
      RAISE EXCEPTION 'support_tickets: merge target % is itself merged (chains are not allowed)', NEW.merged_into_id;
    END IF;
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.support_tickets_touch()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'UPDATE' THEN
    IF current_setting('app.support_rollup', true) IS DISTINCT FROM 'on' THEN
      NEW.row_version := OLD.row_version + 1;
    END IF;
    NEW.updated_at := now();
  END IF;
  NEW.search_vector :=
       setweight(to_tsvector('english', coalesce(NEW.ticket_ref, '')), 'A')
    || setweight(to_tsvector('english', coalesce(NEW.subject, '')), 'A')
    || setweight(to_tsvector('english', coalesce(NEW.requester_name, '') || ' ' || coalesce(NEW.requester_email, '')), 'B')
    || setweight(to_tsvector('english', coalesce(NEW.category, '')), 'C');
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.support_recount_ticket_messages(p_conversation_id uuid)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  IF p_conversation_id IS NULL THEN RETURN; END IF;
  PERFORM set_config('app.support_rollup', 'on', true);
  UPDATE public.support_tickets t
     SET message_count = (SELECT count(*) FROM public.crm_messages m WHERE m.conversation_id = p_conversation_id),
         public_reply_count = (SELECT count(*) FROM public.crm_messages m
                                WHERE m.conversation_id = p_conversation_id
                                  AND NOT (m.metadata @> '{"internal_note":true}'::jsonb))
   WHERE t.conversation_id = p_conversation_id;
END
$$;

CREATE OR REPLACE FUNCTION public.support_messages_rollup()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    PERFORM public.support_recount_ticket_messages(OLD.conversation_id);
    RETURN OLD;
  END IF;
  PERFORM public.support_recount_ticket_messages(NEW.conversation_id);
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.support_ticket_events_defaults()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.actor_type IS NULL THEN
    NEW.actor_type := CASE WHEN NEW.actor_staff_id IS NOT NULL THEN 'staff' ELSE 'system' END;
  END IF;
  IF NEW.actor_id IS NULL THEN
    NEW.actor_id := NEW.actor_staff_id;
  END IF;
  IF NEW.payload IS NULL THEN
    NEW.payload := NEW.detail;
  ELSIF NEW.detail = '{}'::jsonb THEN
    NEW.detail := NEW.payload;
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.support_ticket_events_immutable()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF current_setting('app.allow_event_mutation', true) = 'on' THEN
    RETURN COALESCE(NEW, OLD);
  END IF;
  RAISE EXCEPTION 'support_ticket_events is append-only (audit trail); mutation requires the retention path';
END
$$;

CREATE OR REPLACE FUNCTION public.support_ticket_tenant_id(p_ticket_id uuid)
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$ SELECT tenant_id FROM public.support_tickets WHERE id = p_ticket_id $$;

CREATE OR REPLACE FUNCTION public.support_grant_access(p_ticket_id uuid, p_min_level text DEFAULT 'view')
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.support_ticket_access_grants g
     WHERE g.ticket_id = p_ticket_id
       AND g.revoked_at IS NULL
       AND (p_min_level = 'view' OR g.level = 'collaborate')
       AND public.platform_is_tenant_member(g.grantee_tenant_id))
$$;

CREATE OR REPLACE FUNCTION public.dmca_takedown_log_immutable()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
  IF current_setting('app.allow_takedown_log_mutation', true) = 'on' THEN
    RETURN COALESCE(NEW, OLD);
  END IF;
  RAISE EXCEPTION 'dmca_takedown_log is append-only; mutation requires the retention path';
END
$function$;

CREATE OR REPLACE FUNCTION public.support_ticket_visibility_ok(p_ticket_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.support_tickets AS t
    WHERE t.id = p_ticket_id
      AND (
        t.visibility_level = 'standard'
        OR public.platform_is_admin()
        OR public.platform_has_permission(t.tenant_id, 'support.confidential')
        OR (
          t.visibility_level = 'restricted'
          AND t.restricted_team_id IS NOT NULL
          AND EXISTS (
            SELECT 1 FROM public.support_team_members AS tm
            JOIN public.crm_staff AS cs ON cs.id = tm.staff_id
            WHERE tm.team_id = t.restricted_team_id
              AND tm.tenant_id = t.tenant_id
              AND cs.user_id = auth.uid()
          )
        )
      )
  )
$$;

CREATE OR REPLACE FUNCTION public.telemed_audit_log_immutable()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF current_setting('app.allow_event_mutation', true) = 'on' THEN
    RETURN COALESCE(NEW, OLD);
  END IF;
  RAISE EXCEPTION 'telemed_audit_log is append-only (HIPAA-standard audit trail); mutation requires the retention path';
END
$$;

CREATE OR REPLACE FUNCTION public.outbox_emit() RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_type         text;
  v_produced_by  text;
  v_subject_type text;
  v_subject_id   text;
  v_tenant       uuid;
  v_actor        uuid;
  v_data         jsonb;
  v_event_id     uuid := gen_random_uuid();
  v_aggregate    uuid;
BEGIN
  IF TG_TABLE_NAME = 'dogs' AND TG_OP = 'INSERT' THEN
    v_type := 'm1.pet.created'; v_produced_by := 'M1'; v_subject_type := 'pet';
    v_subject_id := NEW.id;
    v_tenant := NEW.tenant_id;
    IF v_tenant IS NULL AND NEW."customerId" IS NOT NULL THEN
      SELECT c.tenant_id INTO v_tenant FROM public.customers c WHERE c.id = NEW."customerId";
    END IF;
    v_data := jsonb_build_object(
      'customer_id', NEW."customerId",
      'name', NEW.name,
      'breed_id', NEW."breedId"
    );

  ELSIF TG_TABLE_NAME = 'commerce_orders' AND TG_OP = 'INSERT' THEN
    v_type := 'm2.order.placed'; v_produced_by := 'M2'; v_subject_type := 'order';
    v_subject_id := NEW.id;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'customer_id', NEW.customer_id,
      'status', NEW.status,
      'payment_status', NEW.payment_status,
      'total_amount', NEW.total_amount
    );

  ELSIF TG_TABLE_NAME = 'commerce_payments' THEN
    IF NEW.status IS DISTINCT FROM 'succeeded' THEN RETURN NEW; END IF;
    IF TG_OP = 'UPDATE' AND OLD.status IS NOT DISTINCT FROM 'succeeded' THEN RETURN NEW; END IF;
    v_type := 'm3.payment.captured'; v_produced_by := 'M3'; v_subject_type := 'payment';
    v_subject_id := NEW.id::text;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'customer_id', NEW.customer_id,
      'amount', NEW.amount,
      'currency', NEW.currency,
      'processor_transaction_id', NEW.processor_transaction_id,
      'external_reference', NEW.external_reference
    );

  ELSIF TG_TABLE_NAME = 'crm_appointments' AND TG_OP = 'INSERT' THEN
    v_type := 'm1.appointment.created'; v_produced_by := 'M1'; v_subject_type := 'appointment';
    v_subject_id := NEW.id::text;
    v_tenant := NEW.tenant_id;
    v_actor := NEW.created_by;
    v_data := jsonb_build_object(
      'customer_id', NEW.customer_id,
      'status', NEW.status,
      'starts_at', NEW.starts_at,
      'source_channel', NEW.source_channel
    );

  ELSIF TG_TABLE_NAME = 'crm_appointments' AND TG_OP = 'UPDATE' THEN
    IF NEW.status = 'completed' AND OLD.status IS DISTINCT FROM 'completed' THEN
      v_type := 'm1.appointment.completed';
    ELSIF NEW.status = 'cancelled' AND OLD.status IS DISTINCT FROM 'cancelled' THEN
      v_type := 'm1.appointment.cancelled';
    ELSE
      RETURN NEW;
    END IF;
    v_produced_by := 'M1'; v_subject_type := 'appointment';
    v_subject_id := NEW.id::text;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'customer_id', NEW.customer_id,
      'status', NEW.status,
      'from_status', OLD.status,
      'starts_at', NEW.starts_at,
      'cancellation_reason', NEW.cancellation_reason
    );

  ELSE
    RETURN NEW;
  END IF;

  v_tenant := COALESCE(v_tenant, 'b2a3b20c-9816-5518-92db-f9395c063acd'::uuid);

  BEGIN
    v_aggregate := v_subject_id::uuid;
  EXCEPTION WHEN others THEN
    v_aggregate := (
      substr(md5(v_subject_type || ':' || v_subject_id), 1, 8) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 9, 4) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 13, 4) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 17, 4) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 21, 12)
    )::uuid;
  END;

  BEGIN
    INSERT INTO public.commerce_outbox_events
      (id, tenant_id, aggregate_type, aggregate_id, event_type, payload)
    VALUES (
      v_event_id, v_tenant, v_subject_type, v_aggregate, v_type,
      jsonb_build_object(
        'id', v_event_id,
        'type', v_type,
        'version', 1,
        'produced_by', v_produced_by,
        'produced_at', now(),
        'tenant_id', v_tenant,
        'actor_id', v_actor,
        'actor_role', 'system',
        'subject_type', v_subject_type,
        'subject_id', v_subject_id,
        'correlation_id', v_event_id,
        'causation_id', NULL,
        'schema_url', '/events/' || v_type || '.v1.json',
        'data', v_data
      )
    );
  EXCEPTION WHEN others THEN
    RAISE WARNING 'outbox_emit: % on % failed: %', v_type, TG_TABLE_NAME, SQLERRM;
  END;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.outbox_emit_lifecycle() RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_type         text;
  v_produced_by  text;
  v_subject_type text;
  v_subject_id   text;
  v_tenant       uuid;
  v_data         jsonb;
  v_event_id     uuid := gen_random_uuid();
  v_aggregate    uuid;
BEGIN
  IF TG_TABLE_NAME = 'crm_appointments' AND TG_OP = 'UPDATE' THEN
    IF NEW.status IS NOT DISTINCT FROM OLD.status THEN RETURN NEW; END IF;
    IF NEW.status = 'confirmed' AND OLD.status IS DISTINCT FROM 'confirmed' THEN
      v_type := 'm1.appointment.confirmed';
    ELSIF NEW.status IN ('completed', 'cancelled') THEN
      RETURN NEW;
    ELSE
      v_type := 'm8.status.updated';
    END IF;
    v_produced_by := CASE WHEN v_type = 'm8.status.updated' THEN 'M8' ELSE 'M1' END;
    v_subject_type := 'appointment';
    v_subject_id := NEW.id::text;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'customer_id', NEW.customer_id,
      'status', NEW.status,
      'from_status', OLD.status,
      'starts_at', NEW.starts_at
    );

  ELSIF TG_TABLE_NAME = 'commerce_orders' AND TG_OP = 'UPDATE' THEN
    IF NEW.status IS NOT DISTINCT FROM OLD.status THEN RETURN NEW; END IF;
    IF NEW.status = 'acknowledged' THEN
      v_type := 'm2.order.acknowledged';
    ELSIF NEW.status = 'shipped' THEN
      v_type := 'm2.order.shipped';
    ELSIF NEW.status = 'delivered' THEN
      v_type := 'm2.order.delivered';
    ELSIF NEW.status IN ('cancelled', 'canceled') THEN
      v_type := 'm2.order.cancelled';
    ELSE
      RETURN NEW;
    END IF;
    v_produced_by := 'M2'; v_subject_type := 'order';
    v_subject_id := NEW.id;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'customer_id', NEW.customer_id,
      'status', NEW.status,
      'from_status', OLD.status,
      'payment_status', NEW.payment_status,
      'total_amount', NEW.total_amount
    );

  ELSIF TG_TABLE_NAME = 'seller_listings' AND TG_OP = 'INSERT' THEN
    v_type := 'm2.listing.created'; v_produced_by := 'M2';
    v_subject_type := 'seller_listing';
    v_subject_id := NEW.id::text;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'seller_id', NEW.seller_id,
      'catalog_item_id', NEW.product_id,
      'status', NEW.status,
      'title', NEW.title
    );

  ELSIF TG_TABLE_NAME = 'sellers' AND TG_OP = 'UPDATE' THEN
    IF NEW.status IS NOT DISTINCT FROM OLD.status THEN RETURN NEW; END IF;
    IF NEW.status = 'approved' THEN
      v_type := 'm10.onboarding.completed';
    ELSIF NEW.status = 'rejected' THEN
      v_type := 'm10.onboarding.rejected';
    ELSIF NEW.status = 'suspended' THEN
      v_type := 'm10.seller.suspended';
    ELSE
      RETURN NEW;
    END IF;
    v_produced_by := 'M10'; v_subject_type := 'seller';
    v_subject_id := NEW.id::text;
    v_tenant := NEW.tenant_id;
    v_data := jsonb_build_object(
      'status', NEW.status,
      'from_status', OLD.status
    );

  ELSE
    RETURN NEW;
  END IF;

  v_tenant := COALESCE(v_tenant, 'b2a3b20c-9816-5518-92db-f9395c063acd'::uuid);

  BEGIN
    v_aggregate := v_subject_id::uuid;
  EXCEPTION WHEN others THEN
    v_aggregate := (
      substr(md5(v_subject_type || ':' || v_subject_id), 1, 8) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 9, 4) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 13, 4) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 17, 4) || '-' ||
      substr(md5(v_subject_type || ':' || v_subject_id), 21, 12)
    )::uuid;
  END;

  BEGIN
    INSERT INTO public.commerce_outbox_events
      (id, tenant_id, aggregate_type, aggregate_id, event_type, payload)
    VALUES (
      v_event_id, v_tenant, v_subject_type, v_aggregate, v_type,
      jsonb_build_object(
        'id', v_event_id,
        'type', v_type,
        'version', 1,
        'produced_by', v_produced_by,
        'produced_at', now(),
        'tenant_id', v_tenant,
        'actor_id', NULL,
        'actor_role', 'system',
        'subject_type', v_subject_type,
        'subject_id', v_subject_id,
        'correlation_id', v_event_id,
        'causation_id', NULL,
        'schema_url', '/events/' || v_type || '.v1.json',
        'data', v_data
      )
    );
  EXCEPTION WHEN others THEN
    RAISE WARNING 'outbox_emit_lifecycle: % on % failed: %', v_type, TG_TABLE_NAME, SQLERRM;
  END;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_my_lms_roles()
RETURNS TABLE (role text, status text)
LANGUAGE sql
SECURITY DEFINER
SET search_path = public, lms
AS $$
  SELECT r.role, r.status
  FROM lms.lms_roles r
  WHERE r.user_id = auth.uid()
    AND r.status = 'active'
$$;

CREATE OR REPLACE FUNCTION public.retention_prune_counts()
RETURNS TABLE(table_name text, rule text, prunable_rows bigint)
LANGUAGE sql STABLE AS $$
  SELECT 'public.analytics_events', 'created_at < now() - 540 days',
    (SELECT count(*) FROM public.analytics_events WHERE created_at < now() - interval '540 days')
  UNION ALL SELECT 'public.email_messages', 'SENT and createdAt < now() - 730 days',
    (SELECT count(*) FROM public.email_messages WHERE status = 'SENT' AND "createdAt" < now() - interval '730 days')
  UNION ALL SELECT 'public.email_messages', 'FAILED and createdAt < now() - 90 days',
    (SELECT count(*) FROM public.email_messages WHERE status = 'FAILED' AND "createdAt" < now() - interval '90 days')
  UNION ALL SELECT 'public.commerce_outbox_events', 'published < 90d or dead_letter < 180d',
    (SELECT count(*) FROM public.commerce_outbox_events
      WHERE (status = 'published' AND created_at < now() - interval '90 days')
         OR (status = 'dead_letter' AND created_at < now() - interval '180 days'))
  UNION ALL SELECT 'public.social_outbox_events', 'done < 90d or dead < 180d',
    (SELECT count(*) FROM public.social_outbox_events
      WHERE (status = 'done' AND created_at < now() - interval '90 days')
         OR (status = 'dead' AND created_at < now() - interval '180 days'))
  UNION ALL SELECT 'public.social_publish_attempts', 'finished_at < now() - 365 days',
    (SELECT count(*) FROM public.social_publish_attempts
      WHERE finished_at IS NOT NULL AND finished_at < now() - interval '365 days')
  UNION ALL SELECT 'public.crm_activity', 'occurred_at < now() - 365 days',
    (SELECT count(*) FROM public.crm_activity WHERE occurred_at < now() - interval '365 days')
  UNION ALL SELECT 'public.onboarding_events', 'terminal case (REJECTED/OFFBOARDED) and created_at < now() - 365 days',
    (SELECT count(*) FROM public.onboarding_events e
       JOIN public.onboarding_cases c ON c.id = e.case_id
      WHERE c.state IN ('REJECTED', 'OFFBOARDED') AND e.created_at < now() - interval '365 days')
  UNION ALL SELECT 'lms.notification_delivery_log', 'terminal status and created_at < now() - 180 days',
    (SELECT count(*) FROM lms.notification_delivery_log
      WHERE status IN ('sent', 'delivered', 'read', 'failed', 'bounced')
        AND created_at < now() - interval '180 days')
  UNION ALL SELECT 'lms.notification_queue', 'sent/failed/cancelled older than 90 days',
    (SELECT count(*) FROM lms.notification_queue
      WHERE (status = 'sent' AND sent_at < now() - interval '90 days')
         OR (status IN ('failed', 'cancelled') AND updated_at < now() - interval '90 days'))
  UNION ALL SELECT 'public.sync_jobs', 'succeeded/failed/dead and created_at < now() - 180 days',
    (SELECT count(*) FROM public.sync_jobs
      WHERE status IN ('succeeded', 'failed', 'dead') AND created_at < now() - interval '180 days');
$$;

CREATE OR REPLACE FUNCTION public.retention_prune(p_max_per_table integer DEFAULT 100000)
RETURNS TABLE(table_name text, deleted_rows bigint)
LANGUAGE plpgsql AS $$
DECLARE
  batch integer;
  n integer;
  total bigint;
BEGIN
  total := 0;
  LOOP
    DELETE FROM public.analytics_events WHERE ctid IN (
      SELECT ctid FROM public.analytics_events
       WHERE created_at < now() - interval '540 days' LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.analytics_events', total;

  total := 0;
  LOOP
    DELETE FROM public.email_messages WHERE ctid IN (
      SELECT ctid FROM public.email_messages
       WHERE (status = 'SENT' AND "createdAt" < now() - interval '730 days')
          OR (status = 'FAILED' AND "createdAt" < now() - interval '90 days')
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.email_messages', total;

  total := 0;
  LOOP
    DELETE FROM public.commerce_outbox_events WHERE ctid IN (
      SELECT ctid FROM public.commerce_outbox_events
       WHERE (status = 'published' AND created_at < now() - interval '90 days')
          OR (status = 'dead_letter' AND created_at < now() - interval '180 days')
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.commerce_outbox_events', total;

  total := 0;
  LOOP
    DELETE FROM public.social_outbox_events WHERE ctid IN (
      SELECT ctid FROM public.social_outbox_events
       WHERE (status = 'done' AND created_at < now() - interval '90 days')
          OR (status = 'dead' AND created_at < now() - interval '180 days')
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.social_outbox_events', total;

  total := 0;
  LOOP
    DELETE FROM public.social_publish_attempts WHERE ctid IN (
      SELECT ctid FROM public.social_publish_attempts
       WHERE finished_at IS NOT NULL AND finished_at < now() - interval '365 days'
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.social_publish_attempts', total;

  total := 0;
  LOOP
    DELETE FROM public.crm_activity WHERE ctid IN (
      SELECT ctid FROM public.crm_activity
       WHERE occurred_at < now() - interval '365 days' LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.crm_activity', total;

  total := 0;
  LOOP
    DELETE FROM public.onboarding_events WHERE ctid IN (
      SELECT e.ctid FROM public.onboarding_events e
       JOIN public.onboarding_cases c ON c.id = e.case_id
      WHERE c.state IN ('REJECTED', 'OFFBOARDED') AND e.created_at < now() - interval '365 days'
      LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.onboarding_events', total;

  total := 0;
  LOOP
    DELETE FROM lms.notification_delivery_log WHERE ctid IN (
      SELECT ctid FROM lms.notification_delivery_log
       WHERE status IN ('sent', 'delivered', 'read', 'failed', 'bounced')
         AND created_at < now() - interval '180 days'
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'lms.notification_delivery_log', total;

  total := 0;
  LOOP
    DELETE FROM lms.notification_queue WHERE ctid IN (
      SELECT ctid FROM lms.notification_queue
       WHERE (status = 'sent' AND sent_at < now() - interval '90 days')
          OR (status IN ('failed', 'cancelled') AND updated_at < now() - interval '90 days')
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'lms.notification_queue', total;

  total := 0;
  LOOP
    DELETE FROM public.sync_jobs WHERE ctid IN (
      SELECT ctid FROM public.sync_jobs
       WHERE status IN ('succeeded', 'failed', 'dead') AND created_at < now() - interval '180 days'
       LIMIT 10000);
    GET DIAGNOSTICS n = ROW_COUNT;
    total := total + n;
    EXIT WHEN n = 0 OR total >= p_max_per_table;
  END LOOP;
  RETURN QUERY SELECT 'public.sync_jobs', total;
END;
$$;

CREATE OR REPLACE FUNCTION public.social_claim_due_posts(p_limit integer DEFAULT 25)
RETURNS TABLE(id uuid, tenant_id uuid, seller_id uuid)
LANGUAGE sql AS $$
  WITH claimed AS (
    UPDATE public.social_posts p
       SET status = 'publishing'
     WHERE p.id IN (
       SELECT sp.id FROM public.social_posts sp
        WHERE sp.status = 'scheduled' AND sp.scheduled_at <= now()
        ORDER BY sp.scheduled_at ASC, sp.id ASC
        LIMIT p_limit
        FOR UPDATE SKIP LOCKED
     )
     RETURNING p.id, p.tenant_id, p.seller_id
  ),
  enqueued AS (
    INSERT INTO public.social_outbox_events
      (tenant_id, seller_id, aggregate_type, aggregate_id, event_type, payload)
    SELECT tenant_id, seller_id, 'post', id, 'post.publish',
           jsonb_build_object('postId', id)
      FROM claimed
    RETURNING aggregate_id
  )
  SELECT id, tenant_id, seller_id FROM claimed;
$$;

CREATE OR REPLACE FUNCTION public.social_claim_outbox_events(p_limit integer DEFAULT 25)
RETURNS TABLE(
  id uuid, tenant_id uuid, seller_id uuid, aggregate_type text,
  aggregate_id uuid, event_type text, payload jsonb, attempts integer
)
LANGUAGE sql AS $$
  UPDATE public.social_outbox_events e
     SET status = 'processing', attempts = e.attempts + 1, claimed_at = now()
   WHERE e.id IN (
     SELECT so.id FROM public.social_outbox_events so
      WHERE so.status IN ('pending', 'processing')
        AND so.next_attempt_at <= now()
        AND (so.status = 'pending'
             OR so.claimed_at IS NULL
             OR so.claimed_at < now() - interval '15 minutes')
      ORDER BY so.next_attempt_at ASC, so.id ASC
      LIMIT p_limit
      FOR UPDATE SKIP LOCKED
   )
   RETURNING e.id, e.tenant_id, e.seller_id, e.aggregate_type,
             e.aggregate_id, e.event_type, e.payload, e.attempts;
$$;

CREATE OR REPLACE FUNCTION public.m4_commitment_status_to_booking(p_status text)
RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE upper(coalesce(p_status, ''))
    WHEN 'DRAFT' THEN 'PAYMENT_PENDING'
    WHEN 'PRECHECK' THEN 'PAYMENT_PENDING'
    WHEN 'HELD' THEN 'CONFIRMED'
    WHEN 'SCHEDULED' THEN 'CONFIRMED'
    WHEN 'ASSIGNED' THEN 'CONFIRMED'
    WHEN 'WAITING_CHECKIN' THEN 'CONFIRMED'
    WHEN 'CONFIRMED' THEN 'CONFIRMED'
    WHEN 'CHECKED_IN' THEN 'CHECKED_IN'
    WHEN 'IN_SERVICE' THEN 'IN_SERVICE'
    WHEN 'READY' THEN 'READY_FOR_PICKUP'
    WHEN 'READY_FOR_PICKUP' THEN 'READY_FOR_PICKUP'
    WHEN 'COMPLETED' THEN 'Completed'
    WHEN 'CANCELLED' THEN 'CANCELLED'
    WHEN 'CANCELED' THEN 'CANCELLED'
    WHEN 'NO_SHOW' THEN 'NO_SHOW'
    WHEN 'RESCHEDULED' THEN 'CONFIRMED'
    WHEN 'HOLD' THEN 'CONFIRMED'
    WHEN 'DEPOSIT_PAID' THEN 'CONFIRMED'
    WHEN 'EXPIRED' THEN 'ABANDONED'
    WHEN 'ABANDONED' THEN 'ABANDONED'
    ELSE 'PAYMENT_PENDING'
  END
$$;

CREATE OR REPLACE FUNCTION public.m4_booking_status_to_commitment(p_status text)
RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE upper(regexp_replace(coalesce(p_status, ''), '[\s-]+', '_', 'g'))
    WHEN '' THEN 'precheck'
    WHEN 'PENDING_PAYMENT' THEN 'precheck'
    WHEN 'PAYMENT_PENDING' THEN 'precheck'
    WHEN 'PENDING' THEN 'precheck'
    WHEN 'DRAFT' THEN 'draft'
    WHEN 'PRECHECK' THEN 'precheck'
    WHEN 'REQUESTED' THEN 'precheck'
    WHEN 'HELD' THEN 'held'
    WHEN 'HOLD' THEN 'held'
    WHEN 'DEPOSIT_PAID' THEN 'held'
    WHEN 'SCHEDULED' THEN 'scheduled'
    WHEN 'ASSIGNED' THEN 'assigned'
    WHEN 'WAITING_CHECKIN' THEN 'scheduled'
    WHEN 'CONFIRMED' THEN 'confirmed'
    WHEN 'CHECKED_IN' THEN 'checked_in'
    WHEN 'CHECKEDIN' THEN 'checked_in'
    WHEN 'IN_SERVICE' THEN 'in_service'
    WHEN 'IN_PROGRESS' THEN 'in_service'
    WHEN 'READY' THEN 'ready'
    WHEN 'READY_FOR_PICKUP' THEN 'ready'
    WHEN 'COMPLETED' THEN 'completed'
    WHEN 'COMPLETED_CHECKOUT' THEN 'completed'
    WHEN 'CHECKOUT' THEN 'completed'
    WHEN 'CANCELLED' THEN 'cancelled'
    WHEN 'CANCELED' THEN 'cancelled'
    WHEN 'CANCEL' THEN 'cancelled'
    WHEN 'NO_SHOW' THEN 'no_show'
    WHEN 'MISSING' THEN 'no_show'
    WHEN 'ABANDONED' THEN 'expired'
    WHEN 'EXPIRED' THEN 'expired'
    WHEN 'RESCHEDULED' THEN 'rescheduled'
    ELSE 'scheduled'
  END
$$;

CREATE OR REPLACE FUNCTION public.m4_parse_starts_at(p_date text, p_time text)
RETURNS timestamptz LANGUAGE plpgsql STABLE AS $$
DECLARE
  m text[];
  hh int;
  mm int;
BEGIN
  IF p_date IS NULL OR btrim(p_date) = '' THEN RETURN NULL; END IF;
  m := regexp_match(coalesce(p_time, ''), '(\d{1,2}):(\d{2})\s*([AP]M)?', 'i');
  hh := 10; mm := 0;
  IF m IS NOT NULL THEN
    hh := m[1]::int; mm := m[2]::int;
    IF upper(coalesce(m[3], '')) = 'PM' AND hh <> 12 THEN hh := hh + 12; END IF;
    IF upper(coalesce(m[3], '')) = 'AM' AND hh = 12 THEN hh := 0; END IF;
  END IF;
  RETURN (btrim(p_date)::date + make_interval(hours => hh, mins => mm)) AT TIME ZONE 'America/Chicago';
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END
$$;

CREATE OR REPLACE FUNCTION public.m4_parse_money(p_text text)
RETURNS numeric LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE v text;
BEGIN
  IF p_text IS NULL THEN RETURN NULL; END IF;
  v := nullif(regexp_replace(p_text, '[^0-9.\-]', '', 'g'), '');
  IF v IS NULL THEN RETURN NULL; END IF;
  RETURN v::numeric;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END
$$;

CREATE OR REPLACE FUNCTION public.m4_commitment_status_normalize()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.status = 'deposit_paid' THEN NEW.status := 'held';
  ELSIF NEW.status = 'waiting_checkin' THEN NEW.status := 'scheduled';
  ELSIF NEW.status = 'hold' THEN NEW.status := 'held';
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.m4_commitment_relation_sync()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND OLD.assigned_groomer_id IS NOT DISTINCT FROM NEW.assigned_groomer_id THEN
    RETURN NEW;
  END IF;
  IF NEW.assigned_groomer_id IS NOT NULL THEN
    UPDATE public.commitment_relations SET ended_at = now()
      WHERE tenant_id = NEW.tenant_id AND commitment_id = NEW.id
        AND relation = 'assigned_groomer' AND ended_at IS NULL
        AND staff_id IS DISTINCT FROM NEW.assigned_groomer_id;
    INSERT INTO public.commitment_relations (tenant_id, commitment_id, relation, staff_id)
      VALUES (NEW.tenant_id, NEW.id, 'assigned_groomer', NEW.assigned_groomer_id)
      ON CONFLICT (tenant_id, commitment_id)
        WHERE relation = 'assigned_groomer' AND ended_at IS NULL
      DO NOTHING;
  ELSE
    UPDATE public.commitment_relations SET ended_at = now()
      WHERE tenant_id = NEW.tenant_id AND commitment_id = NEW.id
        AND relation = 'assigned_groomer' AND ended_at IS NULL;
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.m4_bookings_insert()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  v_tenant uuid;
  v_customer uuid;
  v_crm uuid;
  v_status text;
  v_starts timestamptz;
  v_legacy text;
  v_groomer uuid;
  v_email text;
  v_first text;
  v_last text;
  v_name text;
BEGIN
  v_legacy := COALESCE(NULLIF(NEW.id, ''), gen_random_uuid()::text);
  v_tenant := COALESCE(NEW.tenant_id, 'b2a3b20c-9816-5518-92db-f9395c063acd'::uuid);
  v_email := NULLIF(btrim(COALESCE(NEW.email, '')), '');
  v_name := btrim(COALESCE(NEW."ownerName", ''));
  v_first := NULLIF(split_part(v_name, ' ', 1), '');
  v_last := NULLIF(btrim(substr(v_name, CASE WHEN position(' ' IN v_name) > 0 THEN position(' ' IN v_name) + 1 ELSE length(v_name) + 1 END)), '');
  IF v_email IS NOT NULL THEN
    SELECT id INTO v_customer FROM public.crm_customers
    WHERE tenant_id = v_tenant AND lower(email) = lower(v_email) LIMIT 1;
  END IF;
  IF v_customer IS NULL THEN
    INSERT INTO public.crm_customers (tenant_id, first_name, last_name, email, phone, source_customer_id, lifecycle_stage)
    VALUES (v_tenant, COALESCE(v_first, 'Guest'), v_last,
            CASE WHEN v_email IS NULL THEN NULL ELSE lower(v_email) END,
            NULLIF(btrim(COALESCE(NEW.phone, '')), ''),
            NULLIF(COALESCE(NEW."customerId", ''), ''), 'new_customer')
    RETURNING id INTO v_customer;
  END IF;
  v_status := public.m4_booking_status_to_commitment(NEW.status);
  v_starts := public.m4_parse_starts_at(NEW.date, NEW.time);
  v_groomer := NULL;
  IF NEW."groomerId" ~ '^[0-9a-fA-F-]{36}$' THEN
    SELECT id INTO v_groomer FROM public.crm_staff
    WHERE id = NEW."groomerId"::uuid AND tenant_id = v_tenant;
  END IF;
  INSERT INTO public.crm_appointments
    (tenant_id, customer_id, source_appointment_id, appointment_number, starts_at,
     status, deposit_amount, subtotal, tax_total, total, amount_paid, outstanding_amount,
     currency, source_channel, booking_outcome, customer_notes, assigned_groomer_id,
     created_at, updated_at)
  VALUES (
    v_tenant, v_customer, v_legacy, 'APT-' || upper(left(v_legacy, 8)), v_starts,
    v_status,
    COALESCE(public.m4_parse_money(NEW."depositAmount"), 0),
    COALESCE(CASE WHEN NEW."subtotalCents" IS NULL THEN NULL ELSE NEW."subtotalCents" / 100.0 END, 0),
    COALESCE(CASE WHEN NEW."taxCents" IS NULL THEN NULL ELSE NEW."taxCents" / 100.0 END, 0),
    COALESCE(CASE WHEN NEW."totalCents" IS NULL THEN NULL ELSE NEW."totalCents" / 100.0 END,
             public.m4_parse_money(NEW."servicePrice"), 0),
    COALESCE(NEW."paidCents" / 100.0, 0),
    GREATEST(COALESCE(CASE WHEN NEW."totalCents" IS NULL THEN NULL ELSE NEW."totalCents" / 100.0 END,
                      public.m4_parse_money(NEW."servicePrice"), 0)
             - COALESCE(NEW."paidCents" / 100.0, 0), 0),
    'USD',
    CASE WHEN NEW."bookingType" = 'CONSULTATION' THEN 'website_consultation' ELSE 'website_booking_wizard' END,
    CASE v_status WHEN 'cancelled' THEN 'cancelled' WHEN 'expired' THEN 'lost' WHEN 'no_show' THEN 'no_response' ELSE 'booked' END,
    NULLIF(btrim(COALESCE(NEW.notes, '')), ''),
    v_groomer,
    COALESCE(NEW."createdAt", now()), now())
  RETURNING id INTO v_crm;
  INSERT INTO public.commitment_booking_fields
    (commitment_id, tenant_id, legacy_id, owner_name, dog_name, breed, service, size,
     date_text, time_text, notes, phone, email, service_price, deposit_amount, balance_due,
     stripe_checkout_session_id, stripe_payment_intent_id, payment_status, address,
     groomer_id, booking_type, consultation_reason, customer_id, dog_id, grooming_request_id,
     items_json, subtotal_cents, tax_cents, total_cents, paid_cents, pay_mode,
     weight_lbs, breed_id, birth_date, questionnaire_json, abandoned_at,
     promo_code, promo_discount_cents, points_redeemed, points_discount_cents,
     created_at, updated_at)
  VALUES (
    v_crm, v_tenant, v_legacy, NEW."ownerName", NEW."dogName", NEW.breed, NEW.service, NEW.size,
    NEW.date, NEW.time, NEW.notes, NEW.phone, NEW.email, NEW."servicePrice", NEW."depositAmount", NEW."balanceDue",
    NEW."stripeCheckoutSessionId", NEW."stripePaymentIntentId", NEW."paymentStatus", NEW.address,
    NEW."groomerId", NEW."bookingType", NEW."consultationReason", NEW."customerId", NEW."dogId", NEW."groomingRequestId",
    NEW."itemsJson", NEW."subtotalCents", NEW."taxCents", NEW."totalCents", NEW."paidCents", NEW."payMode",
    NEW."weightLbs", NEW."breedId", NEW."birthDate", NEW."questionnaireJson", NEW."abandonedAt",
    NEW."promoCode", NEW."promoDiscountCents", NEW."pointsRedeemed", NEW."pointsDiscountCents",
    COALESCE(NEW."createdAt", now()), now());
  NEW.id := v_legacy;
  NEW.tenant_id := v_tenant;
  NEW."createdAt" := COALESCE(NEW."createdAt", now());
  NEW."updatedAt" := now();
  NEW.commitment_id := v_crm;
  NEW.commitment_status := v_status;
  NEW.starts_at := v_starts;
  NEW.waiting_checkin := (v_status IN ('scheduled', 'confirmed', 'held')
    AND v_starts IS NOT NULL AND v_starts <= now());
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.m4_bookings_update()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  v_crm uuid;
  v_old record;
  v_new_status text;
  v_starts timestamptz;
  v_groomer uuid;
  v_groomer_changed boolean := false;
  v_total numeric;
  v_paid numeric;
  v_outstanding numeric;
BEGIN
  SELECT c.id INTO v_crm FROM public.crm_appointments c
  LEFT JOIN public.commitment_booking_fields s ON s.commitment_id = c.id
  WHERE s.legacy_id = OLD.id OR c.source_appointment_id = OLD.id OR c.id::text = OLD.id
  ORDER BY CASE WHEN s.legacy_id = OLD.id THEN 0 WHEN c.source_appointment_id = OLD.id THEN 1 ELSE 2 END
  LIMIT 1;
  IF v_crm IS NULL THEN
    RAISE EXCEPTION 'M4: no commitment found for booking %', OLD.id;
  END IF;
  SELECT * INTO v_old FROM public.crm_appointments WHERE id = v_crm;
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    v_new_status := public.m4_booking_status_to_commitment(NEW.status);
  ELSE
    v_new_status := v_old.status;
  END IF;
  IF NEW.date IS DISTINCT FROM OLD.date OR NEW.time IS DISTINCT FROM OLD.time THEN
    v_starts := public.m4_parse_starts_at(NEW.date, NEW.time);
  ELSE
    v_starts := v_old.starts_at;
  END IF;
  v_groomer := v_old.assigned_groomer_id;
  IF NEW."groomerId" IS DISTINCT FROM OLD."groomerId"
     AND NEW."groomerId" ~ '^[0-9a-fA-F-]{36}$' THEN
    SELECT id INTO v_groomer FROM public.crm_staff
    WHERE id = NEW."groomerId"::uuid AND tenant_id = v_old.tenant_id;
    IF v_groomer IS NOT NULL THEN v_groomer_changed := true; ELSE v_groomer := v_old.assigned_groomer_id; END IF;
  END IF;
  v_total := v_old.total;
  IF NEW."totalCents" IS DISTINCT FROM OLD."totalCents" AND NEW."totalCents" IS NOT NULL THEN
    v_total := NEW."totalCents" / 100.0;
  ELSIF NEW."servicePrice" IS DISTINCT FROM OLD."servicePrice" THEN
    v_total := public.m4_parse_money(NEW."servicePrice");
  END IF;
  v_paid := v_old.amount_paid;
  IF NEW."paidCents" IS DISTINCT FROM OLD."paidCents" AND NEW."paidCents" IS NOT NULL THEN
    v_paid := NEW."paidCents" / 100.0;
  END IF;
  v_outstanding := v_old.outstanding_amount;
  IF v_total IS NOT NULL AND v_paid IS NOT NULL
     AND (NEW."totalCents" IS DISTINCT FROM OLD."totalCents"
          OR NEW."paidCents" IS DISTINCT FROM OLD."paidCents"
          OR NEW."servicePrice" IS DISTINCT FROM OLD."servicePrice") THEN
    v_outstanding := GREATEST(v_total - v_paid, 0);
  END IF;
  UPDATE public.crm_appointments SET
    status = v_new_status,
    starts_at = v_starts,
    assigned_groomer_id = v_groomer,
    deposit_amount = CASE WHEN NEW."depositAmount" IS DISTINCT FROM OLD."depositAmount"
      THEN public.m4_parse_money(NEW."depositAmount") ELSE v_old.deposit_amount END,
    subtotal = CASE WHEN NEW."subtotalCents" IS DISTINCT FROM OLD."subtotalCents" AND NEW."subtotalCents" IS NOT NULL
      THEN NEW."subtotalCents" / 100.0 ELSE v_old.subtotal END,
    tax_total = CASE WHEN NEW."taxCents" IS DISTINCT FROM OLD."taxCents" AND NEW."taxCents" IS NOT NULL
      THEN NEW."taxCents" / 100.0 ELSE v_old.tax_total END,
    total = v_total,
    amount_paid = v_paid,
    outstanding_amount = v_outstanding,
    customer_notes = CASE WHEN NEW.notes IS DISTINCT FROM OLD.notes THEN NEW.notes ELSE v_old.customer_notes END,
    updated_at = now()
  WHERE id = v_crm;
  IF EXISTS (SELECT 1 FROM public.commitment_booking_fields WHERE commitment_id = v_crm) THEN
    UPDATE public.commitment_booking_fields SET
      owner_name = NEW."ownerName", dog_name = NEW."dogName", breed = NEW.breed,
      service = NEW.service, size = NEW.size, date_text = NEW.date, time_text = NEW.time,
      notes = NEW.notes, phone = NEW.phone, email = NEW.email,
      service_price = NEW."servicePrice", deposit_amount = NEW."depositAmount", balance_due = NEW."balanceDue",
      stripe_checkout_session_id = NEW."stripeCheckoutSessionId",
      stripe_payment_intent_id = NEW."stripePaymentIntentId", payment_status = NEW."paymentStatus",
      address = NEW.address, groomer_id = NEW."groomerId", booking_type = NEW."bookingType",
      consultation_reason = NEW."consultationReason", customer_id = NEW."customerId",
      dog_id = NEW."dogId", grooming_request_id = NEW."groomingRequestId",
      items_json = NEW."itemsJson", subtotal_cents = NEW."subtotalCents", tax_cents = NEW."taxCents",
      total_cents = NEW."totalCents", paid_cents = NEW."paidCents", pay_mode = NEW."payMode",
      weight_lbs = NEW."weightLbs", breed_id = NEW."breedId", birth_date = NEW."birthDate",
      questionnaire_json = NEW."questionnaireJson", abandoned_at = NEW."abandonedAt",
      promo_code = NEW."promoCode", promo_discount_cents = NEW."promoDiscountCents",
      points_redeemed = NEW."pointsRedeemed", points_discount_cents = NEW."pointsDiscountCents",
      updated_at = now()
    WHERE commitment_id = v_crm;
  ELSE
    INSERT INTO public.commitment_booking_fields
      (commitment_id, tenant_id, legacy_id, owner_name, dog_name, breed, service, size,
       date_text, time_text, notes, phone, email, service_price, deposit_amount, balance_due,
       stripe_checkout_session_id, stripe_payment_intent_id, payment_status, address,
       groomer_id, booking_type, consultation_reason, customer_id, dog_id, grooming_request_id,
       items_json, subtotal_cents, tax_cents, total_cents, paid_cents, pay_mode,
       weight_lbs, breed_id, birth_date, questionnaire_json, abandoned_at,
       promo_code, promo_discount_cents, points_redeemed, points_discount_cents, updated_at)
    VALUES (
      v_crm, v_old.tenant_id, OLD.id, NEW."ownerName", NEW."dogName", NEW.breed, NEW.service, NEW.size,
      NEW.date, NEW.time, NEW.notes, NEW.phone, NEW.email, NEW."servicePrice", NEW."depositAmount", NEW."balanceDue",
      NEW."stripeCheckoutSessionId", NEW."stripePaymentIntentId", NEW."paymentStatus", NEW.address,
      NEW."groomerId", NEW."bookingType", NEW."consultationReason", NEW."customerId", NEW."dogId", NEW."groomingRequestId",
      NEW."itemsJson", NEW."subtotalCents", NEW."taxCents", NEW."totalCents", NEW."paidCents", NEW."payMode",
      NEW."weightLbs", NEW."breedId", NEW."birthDate", NEW."questionnaireJson", NEW."abandonedAt",
      NEW."promoCode", NEW."promoDiscountCents", NEW."pointsRedeemed", NEW."pointsDiscountCents", now());
  END IF;
  NEW."updatedAt" := now();
  NEW.commitment_id := v_crm;
  NEW.commitment_status := v_new_status;
  NEW.starts_at := v_starts;
  NEW.waiting_checkin := (v_new_status IN ('scheduled', 'confirmed', 'held')
    AND v_starts IS NOT NULL AND v_starts <= now()
    AND (SELECT checked_in_at FROM public.crm_appointments WHERE id = v_crm) IS NULL);
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION public.m4_bookings_delete()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_crm uuid;
BEGIN
  SELECT c.id INTO v_crm FROM public.crm_appointments c
  LEFT JOIN public.commitment_booking_fields s ON s.commitment_id = c.id
  WHERE s.legacy_id = OLD.id OR c.source_appointment_id = OLD.id OR c.id::text = OLD.id
  LIMIT 1;
  IF v_crm IS NOT NULL THEN
    UPDATE public.crm_appointments SET status = 'cancelled', updated_at = now()
    WHERE id = v_crm AND status NOT IN ('cancelled', 'completed');
  END IF;
  RETURN OLD;
END
$$;

CREATE OR REPLACE FUNCTION public.ai_intent_events_no_mutation()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'ai_intent_events is append-only: % is not permitted', TG_OP;
END;
$$;

CREATE OR REPLACE FUNCTION public.fulfillment_package_lines_quantity_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  ordered_qty integer;
  packaged_qty integer;
BEGIN
  SELECT quantity INTO ordered_qty
    FROM public.commerce_order_items
   WHERE id = NEW.order_item_id
   FOR UPDATE;
  IF ordered_qty IS NULL THEN
    RAISE EXCEPTION 'fulfillment package line references unknown order item %', NEW.order_item_id;
  END IF;
  SELECT COALESCE(SUM(quantity), 0) INTO packaged_qty
    FROM public.fulfillment_package_lines
   WHERE order_item_id = NEW.order_item_id
     AND id IS DISTINCT FROM NEW.id;
  IF packaged_qty + NEW.quantity > ordered_qty THEN
    RAISE EXCEPTION 'packaged quantity % exceeds ordered quantity % for order item %',
      packaged_qty + NEW.quantity, ordered_qty, NEW.order_item_id;
  END IF;
  RETURN NEW;
END;
$$;

-- APPLY LEDGER (2026-10-30, Lane 3): all 43 types + 2 sequences live.
-- Functions: 109 of 117 live. Not created: list_lms_role_assignments,
-- get_my_lms_roles, retention_prune_counts (need the excluded lms schema);
-- shipping_cost_for_lb, shipping_surcharge_now (need app_settings — no DDL
-- in AAPawZ's repo); social_claim_due_posts (needs held column
-- social_posts.seller_id); commerce_has_tenant_access,
-- erp_current_tenant_member (Management API 429 — plain retries).

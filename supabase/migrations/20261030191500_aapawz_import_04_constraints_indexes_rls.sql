-- Constraints, triggers, indexes, RLS, policies, grants for created tables
-- Lane 3 schema import (owner order 2026-10-30 18:48 CDT): additive only.
-- Source of record: AAPawZ supabase/schema.sql + supabase/migrations.

ALTER TABLE ONLY "public"."acct_account_dimension_rules"
    ADD CONSTRAINT "acct_account_dimension_rules_account_id_dimension_id_key" UNIQUE ("account_id", "dimension_id");

ALTER TABLE ONLY "public"."acct_account_dimension_rules"
    ADD CONSTRAINT "acct_account_dimension_rules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_account_dimension_rules"
    ADD CONSTRAINT "acct_account_dimension_rules_tenant_id_account_id_fkey" FOREIGN KEY ("tenant_id", "account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_account_dimension_rules"
    ADD CONSTRAINT "acct_account_dimension_rules_tenant_id_dimension_id_fkey" FOREIGN KEY ("tenant_id", "dimension_id") REFERENCES "public"."acct_dimensions"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_account_dimension_rules"
    ADD CONSTRAINT "acct_account_dimension_rules_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_allocation_rules"
    ADD CONSTRAINT "acct_allocation_rules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_allocation_rules"
    ADD CONSTRAINT "acct_allocation_rules_allocation_id_fkey" FOREIGN KEY ("allocation_id") REFERENCES "public"."acct_allocations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_allocation_rules"
    ADD CONSTRAINT "acct_allocation_rules_destination_account_id_fkey" FOREIGN KEY ("destination_account_id") REFERENCES "public"."acct_chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_allocations"
    ADD CONSTRAINT "acct_allocations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_allocations"
    ADD CONSTRAINT "acct_allocations_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_allocations"
    ADD CONSTRAINT "acct_allocations_tenant_id_driver_dimension_id_fkey" FOREIGN KEY ("tenant_id", "driver_dimension_id") REFERENCES "public"."acct_dimensions"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_allocations"
    ADD CONSTRAINT "acct_allocations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_allocations"
    ADD CONSTRAINT "acct_allocations_tenant_id_source_account_id_fkey" FOREIGN KEY ("tenant_id", "source_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ap_approvals"
    ADD CONSTRAINT "acct_ap_approvals_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ap_approvals"
    ADD CONSTRAINT "acct_ap_approvals_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_ap_approvals"
    ADD CONSTRAINT "acct_ap_approvals_tenant_id_bill_id_fkey" FOREIGN KEY ("tenant_id", "bill_id") REFERENCES "public"."acct_ap_bills"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ap_approvals"
    ADD CONSTRAINT "acct_ap_approvals_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ap_approvals"
    ADD CONSTRAINT "acct_ap_approvals_tenant_id_purchase_order_id_fkey" FOREIGN KEY ("tenant_id", "purchase_order_id") REFERENCES "public"."acct_ap_purchase_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ap_payment_applications"
    ADD CONSTRAINT "acct_ap_payment_applications_payment_id_bill_id_key" UNIQUE ("payment_id", "bill_id");

ALTER TABLE ONLY "public"."acct_ap_payment_applications"
    ADD CONSTRAINT "acct_ap_payment_applications_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ap_payment_applications"
    ADD CONSTRAINT "acct_ap_payment_applications_bill_id_fkey" FOREIGN KEY ("bill_id") REFERENCES "public"."acct_ap_bills"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ap_payment_applications"
    ADD CONSTRAINT "acct_ap_payment_applications_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."acct_ap_payments"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ap_purchase_order_lines"
    ADD CONSTRAINT "acct_ap_purchase_order_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ap_purchase_order_lines"
    ADD CONSTRAINT "acct_ap_purchase_order_lines_purchase_order_id_line_no_key" UNIQUE ("purchase_order_id", "line_no");

ALTER TABLE ONLY "public"."acct_ap_purchase_order_lines"
    ADD CONSTRAINT "acct_ap_purchase_order_lines_expense_account_id_fkey" FOREIGN KEY ("expense_account_id") REFERENCES "public"."acct_chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ap_purchase_order_lines"
    ADD CONSTRAINT "acct_ap_purchase_order_lines_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "public"."acct_ap_purchase_orders"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_entity_id_po_number_key" UNIQUE ("entity_id", "po_number");

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ap_purchase_orders"
    ADD CONSTRAINT "acct_ap_purchase_orders_tenant_id_vendor_id_fkey" FOREIGN KEY ("tenant_id", "vendor_id") REFERENCES "public"."acct_vendors"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ar_collections_cases"
    ADD CONSTRAINT "acct_ar_collections_cases_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ar_collections_cases"
    ADD CONSTRAINT "acct_ar_collections_cases_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_ar_collections_cases"
    ADD CONSTRAINT "acct_ar_collections_cases_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."acct_customers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ar_collections_cases"
    ADD CONSTRAINT "acct_ar_collections_cases_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ar_collections_cases"
    ADD CONSTRAINT "acct_ar_collections_cases_tenant_id_invoice_id_fkey" FOREIGN KEY ("tenant_id", "invoice_id") REFERENCES "public"."acct_ar_invoices"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_tenant_id_memo_number_key" UNIQUE ("tenant_id", "memo_number");

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."acct_customers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_ar_credit_memos"
    ADD CONSTRAINT "acct_ar_credit_memos_tenant_id_posted_journal_id_fkey" FOREIGN KEY ("tenant_id", "posted_journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ar_receipt_applications"
    ADD CONSTRAINT "acct_ar_receipt_applications_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_ar_receipt_applications"
    ADD CONSTRAINT "acct_ar_receipt_applications_receipt_id_invoice_id_key" UNIQUE ("receipt_id", "invoice_id");

ALTER TABLE ONLY "public"."acct_ar_receipt_applications"
    ADD CONSTRAINT "acct_ar_receipt_applications_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "public"."acct_ar_invoices"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_ar_receipt_applications"
    ADD CONSTRAINT "acct_ar_receipt_applications_receipt_id_fkey" FOREIGN KEY ("receipt_id") REFERENCES "public"."acct_ar_receipts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_books"
    ADD CONSTRAINT "acct_asset_books_asset_id_book_id_key" UNIQUE ("asset_id", "book_id");

ALTER TABLE ONLY "public"."acct_asset_books"
    ADD CONSTRAINT "acct_asset_books_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_asset_books"
    ADD CONSTRAINT "acct_asset_books_asset_id_fkey" FOREIGN KEY ("asset_id") REFERENCES "public"."acct_fixed_assets"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_books"
    ADD CONSTRAINT "acct_asset_books_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "public"."acct_books"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_tenant_id_accumulated_depreciation_acco_fkey" FOREIGN KEY ("tenant_id", "accumulated_depreciation_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_tenant_id_asset_account_id_fkey" FOREIGN KEY ("tenant_id", "asset_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_tenant_id_depreciation_expense_account__fkey" FOREIGN KEY ("tenant_id", "depreciation_expense_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_asset_classes"
    ADD CONSTRAINT "acct_asset_classes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_depreciation_lines"
    ADD CONSTRAINT "acct_asset_depreciation_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_asset_depreciation_lines"
    ADD CONSTRAINT "acct_asset_depreciation_lines_asset_book_id_fkey" FOREIGN KEY ("asset_book_id") REFERENCES "public"."acct_asset_books"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_asset_depreciation_lines"
    ADD CONSTRAINT "acct_asset_depreciation_lines_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "public"."acct_asset_depreciation_runs"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_book_id_period_id_key" UNIQUE ("book_id", "period_id");

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_tenant_id_book_id_fkey" FOREIGN KEY ("tenant_id", "book_id") REFERENCES "public"."acct_books"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_tenant_id_journal_id_fkey" FOREIGN KEY ("tenant_id", "journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_asset_depreciation_runs"
    ADD CONSTRAINT "acct_asset_depreciation_runs_tenant_id_period_id_fkey" FOREIGN KEY ("tenant_id", "period_id") REFERENCES "public"."acct_periods"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_attachments"
    ADD CONSTRAINT "acct_attachments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_attachments"
    ADD CONSTRAINT "acct_attachments_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_attachments"
    ADD CONSTRAINT "acct_attachments_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_audit_log"
    ADD CONSTRAINT "acct_audit_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_audit_log"
    ADD CONSTRAINT "acct_audit_log_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_audit_log"
    ADD CONSTRAINT "acct_audit_log_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."acct_audit_log" ADD CONSTRAINT "acct_audit_log_actor_user_id_fk" FOREIGN KEY ("actor_user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."acct_bank_statements"
    ADD CONSTRAINT "acct_bank_statements_bank_account_id_statement_start_statem_key" UNIQUE ("bank_account_id", "statement_start", "statement_end");

ALTER TABLE ONLY "public"."acct_bank_statements"
    ADD CONSTRAINT "acct_bank_statements_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_bank_statements"
    ADD CONSTRAINT "acct_bank_statements_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_bank_statements"
    ADD CONSTRAINT "acct_bank_statements_tenant_id_bank_account_id_fkey" FOREIGN KEY ("tenant_id", "bank_account_id") REFERENCES "public"."acct_bank_accounts"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_bank_statements"
    ADD CONSTRAINT "acct_bank_statements_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_source_account_id_target_book_id_key" UNIQUE ("source_account_id", "target_book_id");

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_tenant_id_source_account_id_fkey" FOREIGN KEY ("tenant_id", "source_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_tenant_id_target_account_id_fkey" FOREIGN KEY ("tenant_id", "target_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_book_account_mappings"
    ADD CONSTRAINT "acct_book_account_mappings_tenant_id_target_book_id_fkey" FOREIGN KEY ("tenant_id", "target_book_id") REFERENCES "public"."acct_books"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_books"
    ADD CONSTRAINT "acct_books_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_books"
    ADD CONSTRAINT "acct_books_tenant_id_entity_id_code_key" UNIQUE ("tenant_id", "entity_id", "code");

ALTER TABLE ONLY "public"."acct_books"
    ADD CONSTRAINT "acct_books_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_books"
    ADD CONSTRAINT "acct_books_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_books"
    ADD CONSTRAINT "acct_books_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_books"
    ADD CONSTRAINT "acct_books_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_budget_lines"
    ADD CONSTRAINT "acct_budget_lines_budget_id_period_id_account_id_dimensions_key" UNIQUE ("budget_id", "period_id", "account_id", "dimensions");

ALTER TABLE ONLY "public"."acct_budget_lines"
    ADD CONSTRAINT "acct_budget_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_budget_lines"
    ADD CONSTRAINT "acct_budget_lines_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."acct_chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_budget_lines"
    ADD CONSTRAINT "acct_budget_lines_budget_id_fkey" FOREIGN KEY ("budget_id") REFERENCES "public"."acct_budget_versions"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_budget_lines"
    ADD CONSTRAINT "acct_budget_lines_period_id_fkey" FOREIGN KEY ("period_id") REFERENCES "public"."acct_periods"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_budget_versions"
    ADD CONSTRAINT "acct_budget_versions_entity_id_fiscal_year_scenario_version_key" UNIQUE ("entity_id", "fiscal_year", "scenario", "version_no");

ALTER TABLE ONLY "public"."acct_budget_versions"
    ADD CONSTRAINT "acct_budget_versions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_budget_versions"
    ADD CONSTRAINT "acct_budget_versions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_budget_versions"
    ADD CONSTRAINT "acct_budget_versions_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_budget_versions"
    ADD CONSTRAINT "acct_budget_versions_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_budget_versions"
    ADD CONSTRAINT "acct_budget_versions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_close_checklists"
    ADD CONSTRAINT "acct_close_checklists_period_id_task_code_key" UNIQUE ("period_id", "task_code");

ALTER TABLE ONLY "public"."acct_close_checklists"
    ADD CONSTRAINT "acct_close_checklists_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_close_checklists"
    ADD CONSTRAINT "acct_close_checklists_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_close_checklists"
    ADD CONSTRAINT "acct_close_checklists_tenant_id_period_id_fkey" FOREIGN KEY ("tenant_id", "period_id") REFERENCES "public"."acct_periods"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_consolidation_groups"
    ADD CONSTRAINT "acct_consolidation_groups_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_consolidation_groups"
    ADD CONSTRAINT "acct_consolidation_groups_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_consolidation_groups"
    ADD CONSTRAINT "acct_consolidation_groups_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_consolidation_groups"
    ADD CONSTRAINT "acct_consolidation_groups_reporting_currency_fkey" FOREIGN KEY ("reporting_currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_consolidation_groups"
    ADD CONSTRAINT "acct_consolidation_groups_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_consolidation_members"
    ADD CONSTRAINT "acct_consolidation_members_consolidation_group_id_entity_id_key" UNIQUE ("consolidation_group_id", "entity_id", "effective_from");

ALTER TABLE ONLY "public"."acct_consolidation_members"
    ADD CONSTRAINT "acct_consolidation_members_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_consolidation_members"
    ADD CONSTRAINT "acct_consolidation_members_consolidation_group_id_fkey" FOREIGN KEY ("consolidation_group_id") REFERENCES "public"."acct_consolidation_groups"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_consolidation_members"
    ADD CONSTRAINT "acct_consolidation_members_entity_id_fkey" FOREIGN KEY ("entity_id") REFERENCES "public"."acct_entities"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_consolidation_group_id_period_id_key" UNIQUE ("consolidation_group_id", "period_id");

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_reporting_currency_fkey" FOREIGN KEY ("reporting_currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_tenant_id_consolidation_group_id_fkey" FOREIGN KEY ("tenant_id", "consolidation_group_id") REFERENCES "public"."acct_consolidation_groups"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_tenant_id_journal_id_fkey" FOREIGN KEY ("tenant_id", "journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_consolidation_runs"
    ADD CONSTRAINT "acct_consolidation_runs_tenant_id_period_id_fkey" FOREIGN KEY ("tenant_id", "period_id") REFERENCES "public"."acct_periods"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_customer_statements"
    ADD CONSTRAINT "acct_customer_statements_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_customer_statements"
    ADD CONSTRAINT "acct_customer_statements_tenant_id_statement_number_key" UNIQUE ("tenant_id", "statement_number");

ALTER TABLE ONLY "public"."acct_customer_statements"
    ADD CONSTRAINT "acct_customer_statements_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_customer_statements"
    ADD CONSTRAINT "acct_customer_statements_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_dimension_values"
    ADD CONSTRAINT "acct_dimension_values_dimension_id_code_key" UNIQUE ("dimension_id", "code");

ALTER TABLE ONLY "public"."acct_dimension_values"
    ADD CONSTRAINT "acct_dimension_values_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_dimension_values"
    ADD CONSTRAINT "acct_dimension_values_parent_value_id_fkey" FOREIGN KEY ("parent_value_id") REFERENCES "public"."acct_dimension_values"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_dimension_values"
    ADD CONSTRAINT "acct_dimension_values_tenant_id_dimension_id_fkey" FOREIGN KEY ("tenant_id", "dimension_id") REFERENCES "public"."acct_dimensions"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_dimension_values"
    ADD CONSTRAINT "acct_dimension_values_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_dimensions"
    ADD CONSTRAINT "acct_dimensions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_dimensions"
    ADD CONSTRAINT "acct_dimensions_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_dimensions"
    ADD CONSTRAINT "acct_dimensions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_dimensions"
    ADD CONSTRAINT "acct_dimensions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_tenant_id_employee_number_key" UNIQUE ("tenant_id", "employee_number");

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_default_location_id_fkey" FOREIGN KEY ("default_location_id") REFERENCES "public"."crm_locations"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_employees"
    ADD CONSTRAINT "acct_employees_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_functional_currency_fkey" FOREIGN KEY ("functional_currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_parent_entity_id_fkey" FOREIGN KEY ("parent_entity_id") REFERENCES "public"."acct_entities"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_reporting_currency_fkey" FOREIGN KEY ("reporting_currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_entities"
    ADD CONSTRAINT "acct_entities_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_estimate_lines"
    ADD CONSTRAINT "acct_estimate_lines_estimate_id_line_number_key" UNIQUE ("estimate_id", "line_number");

ALTER TABLE ONLY "public"."acct_estimate_lines"
    ADD CONSTRAINT "acct_estimate_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_estimate_lines"
    ADD CONSTRAINT "acct_estimate_lines_estimate_id_fkey" FOREIGN KEY ("estimate_id") REFERENCES "public"."acct_estimates"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_estimate_lines"
    ADD CONSTRAINT "acct_estimate_lines_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_exchange_rates"
    ADD CONSTRAINT "acct_exchange_rates_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_exchange_rates"
    ADD CONSTRAINT "acct_exchange_rates_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_exchange_rates"
    ADD CONSTRAINT "acct_exchange_rates_tenant_id_rate_date_from_currency_to_cu_key" UNIQUE ("tenant_id", "rate_date", "from_currency", "to_currency", "rate_type");

ALTER TABLE ONLY "public"."acct_exchange_rates"
    ADD CONSTRAINT "acct_exchange_rates_from_currency_fkey" FOREIGN KEY ("from_currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_exchange_rates"
    ADD CONSTRAINT "acct_exchange_rates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_exchange_rates"
    ADD CONSTRAINT "acct_exchange_rates_to_currency_fkey" FOREIGN KEY ("to_currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_expense_lines"
    ADD CONSTRAINT "acct_expense_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_expense_lines"
    ADD CONSTRAINT "acct_expense_lines_expense_account_id_fkey" FOREIGN KEY ("expense_account_id") REFERENCES "public"."acct_chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_expense_lines"
    ADD CONSTRAINT "acct_expense_lines_expense_report_id_fkey" FOREIGN KEY ("expense_report_id") REFERENCES "public"."acct_expense_reports"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_entity_id_report_number_key" UNIQUE ("entity_id", "report_number");

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_expense_reports"
    ADD CONSTRAINT "acct_expense_reports_tenant_id_posted_journal_id_fkey" FOREIGN KEY ("tenant_id", "posted_journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_fixed_assets"
    ADD CONSTRAINT "acct_fixed_assets_entity_id_asset_number_key" UNIQUE ("entity_id", "asset_number");

ALTER TABLE ONLY "public"."acct_fixed_assets"
    ADD CONSTRAINT "acct_fixed_assets_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_fixed_assets"
    ADD CONSTRAINT "acct_fixed_assets_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_fixed_assets"
    ADD CONSTRAINT "acct_fixed_assets_tenant_id_asset_class_id_fkey" FOREIGN KEY ("tenant_id", "asset_class_id") REFERENCES "public"."acct_asset_classes"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_fixed_assets"
    ADD CONSTRAINT "acct_fixed_assets_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_fixed_assets"
    ADD CONSTRAINT "acct_fixed_assets_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_book_id_period_id_key" UNIQUE ("book_id", "period_id");

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_tenant_id_book_id_fkey" FOREIGN KEY ("tenant_id", "book_id") REFERENCES "public"."acct_books"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_tenant_id_journal_id_fkey" FOREIGN KEY ("tenant_id", "journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_fx_revaluation_runs"
    ADD CONSTRAINT "acct_fx_revaluation_runs_tenant_id_period_id_fkey" FOREIGN KEY ("tenant_id", "period_id") REFERENCES "public"."acct_periods"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_import_jobs"
    ADD CONSTRAINT "acct_import_jobs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_import_jobs"
    ADD CONSTRAINT "acct_import_jobs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_import_jobs"
    ADD CONSTRAINT "acct_import_jobs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_integration_idempotency"
    ADD CONSTRAINT "acct_integration_idempotency_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_integration_idempotency"
    ADD CONSTRAINT "acct_integration_idempotency_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_integration_idempotency"
    ADD CONSTRAINT "acct_integration_idempotency_tenant_id_provider_idempotency_key" UNIQUE ("tenant_id", "provider", "idempotency_key");

ALTER TABLE ONLY "public"."acct_integration_idempotency"
    ADD CONSTRAINT "acct_integration_idempotency_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_from_entity_id_to_entity_id_key" UNIQUE ("from_entity_id", "to_entity_id");

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_tenant_id_due_from_account_id_fkey" FOREIGN KEY ("tenant_id", "due_from_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_tenant_id_due_to_account_id_fkey" FOREIGN KEY ("tenant_id", "due_to_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_tenant_id_from_entity_id_fkey" FOREIGN KEY ("tenant_id", "from_entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_intercompany_partners"
    ADD CONSTRAINT "acct_intercompany_partners_tenant_id_to_entity_id_fkey" FOREIGN KEY ("tenant_id", "to_entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_tenant_id_from_entity_id_fkey" FOREIGN KEY ("tenant_id", "from_entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_tenant_id_from_journal_id_fkey" FOREIGN KEY ("tenant_id", "from_journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_tenant_id_to_entity_id_fkey" FOREIGN KEY ("tenant_id", "to_entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_intercompany_transactions"
    ADD CONSTRAINT "acct_intercompany_transactions_tenant_id_to_journal_id_fkey" FOREIGN KEY ("tenant_id", "to_journal_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_lease_payments"
    ADD CONSTRAINT "acct_lease_payments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_lease_payments"
    ADD CONSTRAINT "acct_lease_payments_journal_id_fkey" FOREIGN KEY ("journal_id") REFERENCES "public"."acct_journal_entries"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_lease_payments"
    ADD CONSTRAINT "acct_lease_payments_lease_id_fkey" FOREIGN KEY ("lease_id") REFERENCES "public"."acct_leases"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_leases"
    ADD CONSTRAINT "acct_leases_entity_id_lease_number_key" UNIQUE ("entity_id", "lease_number");

ALTER TABLE ONLY "public"."acct_leases"
    ADD CONSTRAINT "acct_leases_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_leases"
    ADD CONSTRAINT "acct_leases_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_leases"
    ADD CONSTRAINT "acct_leases_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_leases"
    ADD CONSTRAINT "acct_leases_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_leases"
    ADD CONSTRAINT "acct_leases_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_pay_periods"
    ADD CONSTRAINT "acct_pay_periods_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_pay_periods"
    ADD CONSTRAINT "acct_pay_periods_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_pay_periods"
    ADD CONSTRAINT "acct_pay_periods_tenant_id_period_start_period_end_key" UNIQUE ("tenant_id", "period_start", "period_end");

ALTER TABLE ONLY "public"."acct_pay_periods"
    ADD CONSTRAINT "acct_pay_periods_locked_by_fkey" FOREIGN KEY ("locked_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_pay_periods"
    ADD CONSTRAINT "acct_pay_periods_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payment_terms"
    ADD CONSTRAINT "acct_payment_terms_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_payment_terms"
    ADD CONSTRAINT "acct_payment_terms_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_payment_terms"
    ADD CONSTRAINT "acct_payment_terms_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_payment_terms"
    ADD CONSTRAINT "acct_payment_terms_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payouts"
    ADD CONSTRAINT "acct_payouts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_payouts"
    ADD CONSTRAINT "acct_payouts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_payouts"
    ADD CONSTRAINT "acct_payouts_tenant_id_payout_number_key" UNIQUE ("tenant_id", "payout_number");

ALTER TABLE ONLY "public"."acct_payouts"
    ADD CONSTRAINT "acct_payouts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payroll_deductions"
    ADD CONSTRAINT "acct_payroll_deductions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_payroll_deductions"
    ADD CONSTRAINT "acct_payroll_deductions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_payroll_deductions"
    ADD CONSTRAINT "acct_payroll_deductions_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."acct_employees"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payroll_deductions"
    ADD CONSTRAINT "acct_payroll_deductions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payroll_run_items"
    ADD CONSTRAINT "acct_payroll_run_items_payroll_run_id_employee_id_key" UNIQUE ("payroll_run_id", "employee_id");

ALTER TABLE ONLY "public"."acct_payroll_run_items"
    ADD CONSTRAINT "acct_payroll_run_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_payroll_run_items"
    ADD CONSTRAINT "acct_payroll_run_items_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."acct_employees"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_payroll_run_items"
    ADD CONSTRAINT "acct_payroll_run_items_payroll_run_id_fkey" FOREIGN KEY ("payroll_run_id") REFERENCES "public"."acct_payroll_runs"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_tenant_id_run_number_key" UNIQUE ("tenant_id", "run_number");

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_pay_period_id_fkey" FOREIGN KEY ("pay_period_id") REFERENCES "public"."acct_pay_periods"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_payroll_runs"
    ADD CONSTRAINT "acct_payroll_runs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payroll_tax_forms"
    ADD CONSTRAINT "acct_payroll_tax_forms_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_payroll_tax_forms"
    ADD CONSTRAINT "acct_payroll_tax_forms_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_payroll_tax_forms"
    ADD CONSTRAINT "acct_payroll_tax_forms_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."acct_employees"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_payroll_tax_forms"
    ADD CONSTRAINT "acct_payroll_tax_forms_filed_by_fkey" FOREIGN KEY ("filed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_payroll_tax_forms"
    ADD CONSTRAINT "acct_payroll_tax_forms_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_payroll_tax_forms"
    ADD CONSTRAINT "acct_payroll_tax_forms_vendor_id_fkey" FOREIGN KEY ("vendor_id") REFERENCES "public"."acct_vendors"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_reconciliation_items"
    ADD CONSTRAINT "acct_reconciliation_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_reconciliation_items"
    ADD CONSTRAINT "acct_reconciliation_items_tenant_id_bank_transaction_id_fkey" FOREIGN KEY ("tenant_id", "bank_transaction_id") REFERENCES "public"."acct_bank_transactions"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_reconciliation_items"
    ADD CONSTRAINT "acct_reconciliation_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_reconciliation_items"
    ADD CONSTRAINT "acct_reconciliation_items_tenant_id_journal_line_id_fkey" FOREIGN KEY ("tenant_id", "journal_line_id") REFERENCES "public"."acct_journal_lines"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_reconciliation_items"
    ADD CONSTRAINT "acct_reconciliation_items_tenant_id_reconciliation_id_fkey" FOREIGN KEY ("tenant_id", "reconciliation_id") REFERENCES "public"."acct_reconciliations"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_reconciliations"
    ADD CONSTRAINT "acct_reconciliations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_reconciliations"
    ADD CONSTRAINT "acct_reconciliations_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_reconciliations"
    ADD CONSTRAINT "acct_reconciliations_tenant_id_bank_account_id_fkey" FOREIGN KEY ("tenant_id", "bank_account_id") REFERENCES "public"."acct_bank_accounts"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_reconciliations"
    ADD CONSTRAINT "acct_reconciliations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_reconciliations"
    ADD CONSTRAINT "acct_reconciliations_tenant_id_period_id_fkey" FOREIGN KEY ("tenant_id", "period_id") REFERENCES "public"."acct_periods"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_recurring_invoice_lines"
    ADD CONSTRAINT "acct_recurring_invoice_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_recurring_invoice_lines"
    ADD CONSTRAINT "acct_recurring_invoice_lines_recurring_invoice_id_line_numb_key" UNIQUE ("recurring_invoice_id", "line_number");

ALTER TABLE ONLY "public"."acct_recurring_invoice_lines"
    ADD CONSTRAINT "acct_recurring_invoice_lines_recurring_invoice_id_fkey" FOREIGN KEY ("recurring_invoice_id") REFERENCES "public"."acct_recurring_invoices"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_recurring_invoice_lines"
    ADD CONSTRAINT "acct_recurring_invoice_lines_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_recurring_journals"
    ADD CONSTRAINT "acct_recurring_journals_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_recurring_journals"
    ADD CONSTRAINT "acct_recurring_journals_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_recurring_journals"
    ADD CONSTRAINT "acct_recurring_journals_tenant_id_book_id_fkey" FOREIGN KEY ("tenant_id", "book_id") REFERENCES "public"."acct_books"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_recurring_journals"
    ADD CONSTRAINT "acct_recurring_journals_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_entity_id_contract_number_key" UNIQUE ("entity_id", "contract_number");

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."acct_currencies"("code");

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."acct_customers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_revenue_contracts"
    ADD CONSTRAINT "acct_revenue_contracts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_revenue_performance_obligations"
    ADD CONSTRAINT "acct_revenue_performance_obliga_contract_id_obligation_code_key" UNIQUE ("contract_id", "obligation_code");

ALTER TABLE ONLY "public"."acct_revenue_performance_obligations"
    ADD CONSTRAINT "acct_revenue_performance_obligations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_revenue_performance_obligations"
    ADD CONSTRAINT "acct_revenue_performance_oblig_deferred_revenue_account_id_fkey" FOREIGN KEY ("deferred_revenue_account_id") REFERENCES "public"."acct_chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_revenue_performance_obligations"
    ADD CONSTRAINT "acct_revenue_performance_obligations_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "public"."acct_revenue_contracts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_revenue_performance_obligations"
    ADD CONSTRAINT "acct_revenue_performance_obligations_revenue_account_id_fkey" FOREIGN KEY ("revenue_account_id") REFERENCES "public"."acct_chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_revenue_recognition_schedules"
    ADD CONSTRAINT "acct_revenue_recognition_schedules_obligation_id_period_id_key" UNIQUE ("obligation_id", "period_id");

ALTER TABLE ONLY "public"."acct_revenue_recognition_schedules"
    ADD CONSTRAINT "acct_revenue_recognition_schedules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_revenue_recognition_schedules"
    ADD CONSTRAINT "acct_revenue_recognition_schedules_journal_id_fkey" FOREIGN KEY ("journal_id") REFERENCES "public"."acct_journal_entries"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_revenue_recognition_schedules"
    ADD CONSTRAINT "acct_revenue_recognition_schedules_obligation_id_fkey" FOREIGN KEY ("obligation_id") REFERENCES "public"."acct_revenue_performance_obligations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_revenue_recognition_schedules"
    ADD CONSTRAINT "acct_revenue_recognition_schedules_period_id_fkey" FOREIGN KEY ("period_id") REFERENCES "public"."acct_periods"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_tenant_id_jurisdiction_id_fkey" FOREIGN KEY ("tenant_id", "jurisdiction_id") REFERENCES "public"."acct_tax_jurisdictions"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_tenant_id_payable_account_id_fkey" FOREIGN KEY ("tenant_id", "payable_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_tax_codes"
    ADD CONSTRAINT "acct_tax_codes_tenant_id_receivable_account_id_fkey" FOREIGN KEY ("tenant_id", "receivable_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."acct_tax_jurisdictions"
    ADD CONSTRAINT "acct_tax_jurisdictions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_tax_jurisdictions"
    ADD CONSTRAINT "acct_tax_jurisdictions_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."acct_tax_jurisdictions"
    ADD CONSTRAINT "acct_tax_jurisdictions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_tax_jurisdictions"
    ADD CONSTRAINT "acct_tax_jurisdictions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_tenant_id_employee_id_work_date_key" UNIQUE ("tenant_id", "employee_id", "work_date");

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."acct_employees"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_pay_period_id_fkey" FOREIGN KEY ("pay_period_id") REFERENCES "public"."acct_pay_periods"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."acct_timesheets"
    ADD CONSTRAINT "acct_timesheets_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_workflow_actions"
    ADD CONSTRAINT "acct_workflow_actions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_workflow_actions"
    ADD CONSTRAINT "acct_workflow_actions_workflow_instance_id_fkey" FOREIGN KEY ("workflow_instance_id") REFERENCES "public"."acct_workflow_instances"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_workflow_instances"
    ADD CONSTRAINT "acct_workflow_instances_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_workflow_instances"
    ADD CONSTRAINT "acct_workflow_instances_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_workflow_instances"
    ADD CONSTRAINT "acct_workflow_instances_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_workflow_instances"
    ADD CONSTRAINT "acct_workflow_instances_tenant_id_workflow_id_fkey" FOREIGN KEY ("tenant_id", "workflow_id") REFERENCES "public"."acct_workflows"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."acct_workflows"
    ADD CONSTRAINT "acct_workflows_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."acct_workflows"
    ADD CONSTRAINT "acct_workflows_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."acct_workflows"
    ADD CONSTRAINT "acct_workflows_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."activity_log"
    ADD CONSTRAINT "activity_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."activity_log"
    ADD CONSTRAINT "activity_log_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public.ad_creatives
    ADD CONSTRAINT ad_creatives_status_chk
    CHECK (status IN ('pending_review', 'active', 'paused', 'archived',
                      'rejected'));

ALTER TABLE ONLY "public"."add_ons"
    ADD CONSTRAINT "add_ons_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."add_ons"
    ADD CONSTRAINT "add_ons_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public."admin_manual_overrides" ADD CONSTRAINT "admin_manual_overrides_actor_id_fk" FOREIGN KEY ("actor_id") REFERENCES auth."users"(id);

ALTER TABLE public."admin_manual_overrides" ADD CONSTRAINT "admin_manual_overrides_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."ai_ab_tests" ADD CONSTRAINT "ai_ab_tests_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."ai_agents" ADD CONSTRAINT "ai_agents_prompt_id_fk" FOREIGN KEY ("prompt_id") REFERENCES public."ai_prompts"(id);

ALTER TABLE public."ai_agents" ADD CONSTRAINT "ai_agents_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."ai_mcp_connections" ADD CONSTRAINT "ai_mcp_connections_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE ONLY "public"."analytics_events"
    ADD CONSTRAINT "analytics_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."app_password_credentials"
    ADD CONSTRAINT "app_password_credentials_email_key" UNIQUE ("email");

ALTER TABLE ONLY "public"."app_password_credentials"
    ADD CONSTRAINT "app_password_credentials_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."attribute_values"
    ADD CONSTRAINT "attribute_values_attribute_id_slug_key" UNIQUE ("attribute_id", "slug");

ALTER TABLE ONLY "public"."attribute_values"
    ADD CONSTRAINT "attribute_values_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."attribute_values"
    ADD CONSTRAINT "attribute_values_attribute_id_fkey" FOREIGN KEY ("attribute_id") REFERENCES "public"."attributes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."attributes"
    ADD CONSTRAINT "attributes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."attributes"
    ADD CONSTRAINT "attributes_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."attributes"
    ADD CONSTRAINT "attributes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."availability"
    ADD CONSTRAINT "availability_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."availability"
    ADD CONSTRAINT "availability_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."bank_accounts"
    ADD CONSTRAINT "bank_accounts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."bank_accounts"
    ADD CONSTRAINT "bank_accounts_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."bank_accounts"
    ADD CONSTRAINT "bank_accounts_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."bank_accounts"
    ADD CONSTRAINT "bank_accounts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."bank_transactions"
    ADD CONSTRAINT "bank_transactions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."bank_transactions"
    ADD CONSTRAINT "bank_transactions_bank_account_id_fkey" FOREIGN KEY ("bank_account_id") REFERENCES "public"."bank_accounts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."bank_transactions"
    ADD CONSTRAINT "bank_transactions_matched_account_id_fkey" FOREIGN KEY ("matched_account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."bank_transactions"
    ADD CONSTRAINT "bank_transactions_matched_journal_id_fkey" FOREIGN KEY ("matched_journal_id") REFERENCES "public"."journal_entries"("id");

ALTER TABLE ONLY "public"."bank_transactions"
    ADD CONSTRAINT "bank_transactions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."bill_items"
    ADD CONSTRAINT "bill_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."bill_items"
    ADD CONSTRAINT "bill_items_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."bill_items"
    ADD CONSTRAINT "bill_items_bill_id_fkey" FOREIGN KEY ("bill_id") REFERENCES "public"."bills"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."bill_items"
    ADD CONSTRAINT "bill_items_inventory_item_id_fkey" FOREIGN KEY ("inventory_item_id") REFERENCES "public"."inventory_items"("id");

ALTER TABLE ONLY "public"."bill_items"
    ADD CONSTRAINT "bill_items_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id");

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_tenant_id_number_key" UNIQUE ("tenant_id", "number");

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_ap_account_id_fkey" FOREIGN KEY ("ap_account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_journal_id_fkey" FOREIGN KEY ("journal_id") REFERENCES "public"."journal_entries"("id");

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."bills"
    ADD CONSTRAINT "bills_vendor_id_fkey" FOREIGN KEY ("vendor_id") REFERENCES "public"."customers"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."blocked_times"
    ADD CONSTRAINT "blocked_times_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."blocked_times"
    ADD CONSTRAINT "blocked_times_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."bookings"
    ADD CONSTRAINT "bookings_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."bookings"
    ADD CONSTRAINT "bookings_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."brand_placements"
    ADD CONSTRAINT "brand_placements_brand_id_node_id_key" UNIQUE ("brand_id", "node_id");

ALTER TABLE ONLY "public"."brand_placements"
    ADD CONSTRAINT "brand_placements_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."brand_placements"
    ADD CONSTRAINT "brand_placements_brand_id_fkey" FOREIGN KEY ("brand_id") REFERENCES "public"."brands"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."brand_placements"
    ADD CONSTRAINT "brand_placements_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."brand_placements"
    ADD CONSTRAINT "brand_placements_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."chart_of_accounts"
    ADD CONSTRAINT "chart_of_accounts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."chart_of_accounts"
    ADD CONSTRAINT "chart_of_accounts_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."chart_of_accounts"
    ADD CONSTRAINT "chart_of_accounts_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."chart_of_accounts"
    ADD CONSTRAINT "chart_of_accounts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."checkouts"
    ADD CONSTRAINT "checkouts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."checkouts"
    ADD CONSTRAINT "checkouts_slug_key" UNIQUE ("slug");

ALTER TABLE ONLY "public"."checkouts"
    ADD CONSTRAINT "checkouts_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."checkouts"
    ADD CONSTRAINT "checkouts_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id");

ALTER TABLE ONLY "public"."checkouts"
    ADD CONSTRAINT "checkouts_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "public"."invoices"("id");

ALTER TABLE ONLY "public"."checkouts"
    ADD CONSTRAINT "checkouts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_banners"
    ADD CONSTRAINT "cms_banners_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_banners"
    ADD CONSTRAINT "cms_banners_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."cms_banners"
    ADD CONSTRAINT "cms_banners_target_page_id_fkey" FOREIGN KEY ("target_page_id") REFERENCES "public"."cms_pages"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_banners"
    ADD CONSTRAINT "cms_banners_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_galleries"
    ADD CONSTRAINT "cms_galleries_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_galleries"
    ADD CONSTRAINT "cms_galleries_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."cms_galleries"
    ADD CONSTRAINT "cms_galleries_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."cms_galleries"
    ADD CONSTRAINT "cms_galleries_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "public"."cms_pages"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_galleries"
    ADD CONSTRAINT "cms_galleries_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_gallery_id_fkey" FOREIGN KEY ("gallery_id") REFERENCES "public"."cms_galleries"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_pet_id_fkey" FOREIGN KEY ("pet_id") REFERENCES "public"."crm_pets"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_gallery_items"
    ADD CONSTRAINT "cms_gallery_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_global_content"
    ADD CONSTRAINT "cms_global_content_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_global_content"
    ADD CONSTRAINT "cms_global_content_tenant_id_content_key_locale_key" UNIQUE ("tenant_id", "content_key", "locale");

ALTER TABLE ONLY "public"."cms_global_content"
    ADD CONSTRAINT "cms_global_content_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_navigation"
    ADD CONSTRAINT "cms_navigation_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_navigation"
    ADD CONSTRAINT "cms_navigation_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."cms_navigation"
    ADD CONSTRAINT "cms_navigation_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "public"."cms_pages"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_navigation"
    ADD CONSTRAINT "cms_navigation_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "public"."cms_navigation"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_navigation"
    ADD CONSTRAINT "cms_navigation_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_page_revisions"
    ADD CONSTRAINT "cms_page_revisions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_page_revisions"
    ADD CONSTRAINT "cms_page_revisions_tenant_id_page_id_version_key" UNIQUE ("tenant_id", "page_id", "version");

ALTER TABLE ONLY "public"."cms_page_revisions"
    ADD CONSTRAINT "cms_page_revisions_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_page_revisions"
    ADD CONSTRAINT "cms_page_revisions_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "public"."cms_pages"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_page_revisions"
    ADD CONSTRAINT "cms_page_revisions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_tenant_id_slug_locale_key" UNIQUE ("tenant_id", "slug", "locale");

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_parent_page_id_fkey" FOREIGN KEY ("parent_page_id") REFERENCES "public"."cms_pages"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_pages"
    ADD CONSTRAINT "cms_pages_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_policy_acceptances"
    ADD CONSTRAINT "cms_policy_acceptances_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_policy_acceptances"
    ADD CONSTRAINT "cms_policy_acceptances_tenant_id_page_id_page_version_custo_key" UNIQUE ("tenant_id", "page_id", "page_version", "customer_id");

ALTER TABLE ONLY "public"."cms_policy_acceptances"
    ADD CONSTRAINT "cms_policy_acceptances_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_policy_acceptances"
    ADD CONSTRAINT "cms_policy_acceptances_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "public"."cms_pages"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_policy_acceptances"
    ADD CONSTRAINT "cms_policy_acceptances_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_policy_acceptances"
    ADD CONSTRAINT "cms_policy_acceptances_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."cms_seo"
    ADD CONSTRAINT "cms_seo_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_seo"
    ADD CONSTRAINT "cms_seo_tenant_id_page_id_key" UNIQUE ("tenant_id", "page_id");

ALTER TABLE ONLY "public"."cms_seo"
    ADD CONSTRAINT "cms_seo_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "public"."cms_pages"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_seo"
    ADD CONSTRAINT "cms_seo_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_slot_items"
    ADD CONSTRAINT "cms_slot_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_slot_items"
    ADD CONSTRAINT "cms_slot_items_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."locations"("id");

ALTER TABLE ONLY "public"."cms_slot_items"
    ADD CONSTRAINT "cms_slot_items_slot_id_fkey" FOREIGN KEY ("slot_id") REFERENCES "public"."cms_slots"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_slots"
    ADD CONSTRAINT "cms_slots_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."cms_slots"
    ADD CONSTRAINT "cms_slots_tenant_id_slot_key_key" UNIQUE ("tenant_id", "slot_key");

ALTER TABLE ONLY "public"."cms_slots"
    ADD CONSTRAINT "cms_slots_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."cms_slots"
    ADD CONSTRAINT "cms_slots_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_cash_account_id_fkey" FOREIGN KEY ("tenant_id", "cash_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_cogs_account_id_fkey" FOREIGN KEY ("tenant_id", "cogs_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_inventory_account_i_fkey" FOREIGN KEY ("tenant_id", "inventory_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_payment_method_id_fkey" FOREIGN KEY ("tenant_id", "payment_method_id") REFERENCES "public"."commerce_payment_methods"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_revenue_account_id_fkey" FOREIGN KEY ("tenant_id", "revenue_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_accounting_mappings"
    ADD CONSTRAINT "commerce_accounting_mappings_tenant_id_tax_code_id_fkey" FOREIGN KEY ("tenant_id", "tax_code_id") REFERENCES "public"."acct_tax_codes"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_audit_log"
    ADD CONSTRAINT "commerce_audit_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_audit_log"
    ADD CONSTRAINT "commerce_audit_log_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_barcodes"
    ADD CONSTRAINT "commerce_barcodes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_barcodes"
    ADD CONSTRAINT "commerce_barcodes_tenant_id_barcode_key" UNIQUE ("tenant_id", "barcode");

ALTER TABLE ONLY "public"."commerce_barcodes"
    ADD CONSTRAINT "commerce_barcodes_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_barcodes"
    ADD CONSTRAINT "commerce_barcodes_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_barcodes"
    ADD CONSTRAINT "commerce_barcodes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_batch_slips"
    ADD CONSTRAINT "commerce_batch_slips_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_batch_slips"
    ADD CONSTRAINT "commerce_batch_slips_tenant_id_batch_number_key" UNIQUE ("tenant_id", "batch_number");

ALTER TABLE ONLY "public"."commerce_batch_slips"
    ADD CONSTRAINT "commerce_batch_slips_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_batch_slips"
    ADD CONSTRAINT "commerce_batch_slips_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_batch_slips"
    ADD CONSTRAINT "commerce_batch_slips_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_branches"
    ADD CONSTRAINT "commerce_branches_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_branches"
    ADD CONSTRAINT "commerce_branches_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_branches"
    ADD CONSTRAINT "commerce_branches_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_branches"
    ADD CONSTRAINT "commerce_branches_tenant_id_crm_location_id_fkey" FOREIGN KEY ("tenant_id", "crm_location_id") REFERENCES "public"."crm_locations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_branches"
    ADD CONSTRAINT "commerce_branches_tenant_id_entity_id_fkey" FOREIGN KEY ("tenant_id", "entity_id") REFERENCES "public"."acct_entities"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_branches"
    ADD CONSTRAINT "commerce_branches_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_brands"
    ADD CONSTRAINT "commerce_brands_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_brands"
    ADD CONSTRAINT "commerce_brands_slug_key" UNIQUE ("slug");

ALTER TABLE ONLY "public"."commerce_cart_lines"
    ADD CONSTRAINT "commerce_cart_lines_cart_id_line_no_key" UNIQUE ("cart_id", "line_no");

ALTER TABLE ONLY "public"."commerce_cart_lines"
    ADD CONSTRAINT "commerce_cart_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_cart_lines"
    ADD CONSTRAINT "commerce_cart_lines_cart_id_fkey" FOREIGN KEY ("cart_id") REFERENCES "public"."commerce_carts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_cart_lines"
    ADD CONSTRAINT "commerce_cart_lines_catalog_item_id_fkey" FOREIGN KEY ("catalog_item_id") REFERENCES "public"."commerce_catalog_items"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_cart_lines"
    ADD CONSTRAINT "commerce_cart_lines_sku_id_fkey" FOREIGN KEY ("sku_id") REFERENCES "public"."erp_product_skus"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_carts"
    ADD CONSTRAINT "commerce_carts_tenant_id_register_session_id_fkey" FOREIGN KEY ("tenant_id", "register_session_id") REFERENCES "public"."commerce_register_sessions"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE public."commerce_carts" ADD CONSTRAINT "commerce_carts_channel_id_fk" FOREIGN KEY ("channel_id") REFERENCES public."commerce_order_channels"(id);

ALTER TABLE ONLY "public"."commerce_cash_movements"
    ADD CONSTRAINT "commerce_cash_movements_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_cash_movements"
    ADD CONSTRAINT "commerce_cash_movements_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_cash_movements"
    ADD CONSTRAINT "commerce_cash_movements_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_cash_movements"
    ADD CONSTRAINT "commerce_cash_movements_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_cash_movements"
    ADD CONSTRAINT "commerce_cash_movements_tenant_id_register_session_id_fkey" FOREIGN KEY ("tenant_id", "register_session_id") REFERENCES "public"."commerce_register_sessions"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_catalog_category_map"
    ADD CONSTRAINT "commerce_catalog_category_map_pkey" PRIMARY KEY ("catalog_item_id", "category_id");

ALTER TABLE ONLY "public"."commerce_catalog_category_map"
    ADD CONSTRAINT "commerce_catalog_category_map_catalog_item_id_fkey" FOREIGN KEY ("catalog_item_id") REFERENCES "public"."commerce_catalog_items"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_catalog_category_map"
    ADD CONSTRAINT "commerce_catalog_category_map_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "public"."commerce_categories"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_tenant_id_sku_key" UNIQUE ("tenant_id", "sku");

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_tenant_id_service_id_fkey" FOREIGN KEY ("tenant_id", "service_id") REFERENCES "public"."crm_services"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_catalog_items"
    ADD CONSTRAINT "commerce_catalog_items_tenant_id_tax_code_id_fkey" FOREIGN KEY ("tenant_id", "tax_code_id") REFERENCES "public"."acct_tax_codes"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_categories"
    ADD CONSTRAINT "commerce_categories_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_categories"
    ADD CONSTRAINT "commerce_categories_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_categories"
    ADD CONSTRAINT "commerce_categories_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_categories"
    ADD CONSTRAINT "commerce_categories_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_categories"
    ADD CONSTRAINT "commerce_categories_tenant_id_parent_id_fkey" FOREIGN KEY ("tenant_id", "parent_id") REFERENCES "public"."commerce_categories"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_channel_events"
    ADD CONSTRAINT "commerce_channel_events_channel_id_external_event_id_key" UNIQUE ("channel_id", "external_event_id");

ALTER TABLE ONLY "public"."commerce_channel_events"
    ADD CONSTRAINT "commerce_channel_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_channel_events"
    ADD CONSTRAINT "commerce_channel_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_channel_events"
    ADD CONSTRAINT "commerce_channel_events_tenant_id_channel_id_fkey" FOREIGN KEY ("tenant_id", "channel_id") REFERENCES "public"."commerce_order_channels"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_channel_events"
    ADD CONSTRAINT "commerce_channel_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_channel_products"
    ADD CONSTRAINT "commerce_channel_products_channel_id_catalog_item_id_key" UNIQUE ("channel_id", "catalog_item_id");

ALTER TABLE ONLY "public"."commerce_channel_products"
    ADD CONSTRAINT "commerce_channel_products_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_channel_products"
    ADD CONSTRAINT "commerce_channel_products_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_channel_products"
    ADD CONSTRAINT "commerce_channel_products_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_channel_products"
    ADD CONSTRAINT "commerce_channel_products_tenant_id_channel_id_fkey" FOREIGN KEY ("tenant_id", "channel_id") REFERENCES "public"."commerce_order_channels"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_channel_products"
    ADD CONSTRAINT "commerce_channel_products_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_checkout_sessions"
    ADD CONSTRAINT "commerce_checkout_sessions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_checkout_sessions"
    ADD CONSTRAINT "commerce_checkout_sessions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_checkout_sessions"
    ADD CONSTRAINT "commerce_checkout_sessions_tenant_id_cart_id_fkey" FOREIGN KEY ("tenant_id", "cart_id") REFERENCES "public"."commerce_carts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_checkout_sessions"
    ADD CONSTRAINT "commerce_checkout_sessions_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_checkout_sessions"
    ADD CONSTRAINT "commerce_checkout_sessions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_checkout_sessions"
    ADD CONSTRAINT "commerce_checkout_sessions_tenant_id_sale_id_fkey" FOREIGN KEY ("tenant_id", "sale_id") REFERENCES "public"."commerce_sales"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_coupon_redemptions"
    ADD CONSTRAINT "commerce_coupon_redemptions_coupon_id_sale_id_key" UNIQUE ("coupon_id", "sale_id");

ALTER TABLE ONLY "public"."commerce_coupon_redemptions"
    ADD CONSTRAINT "commerce_coupon_redemptions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_coupon_redemptions"
    ADD CONSTRAINT "commerce_coupon_redemptions_coupon_id_fkey" FOREIGN KEY ("coupon_id") REFERENCES "public"."commerce_coupons"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_coupon_redemptions"
    ADD CONSTRAINT "commerce_coupon_redemptions_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_coupon_redemptions"
    ADD CONSTRAINT "commerce_coupon_redemptions_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_coupons"
    ADD CONSTRAINT "commerce_coupons_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_coupons"
    ADD CONSTRAINT "commerce_coupons_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_coupons"
    ADD CONSTRAINT "commerce_coupons_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_coupons"
    ADD CONSTRAINT "commerce_coupons_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_coupons"
    ADD CONSTRAINT "commerce_coupons_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_coupons"
    ADD CONSTRAINT "commerce_coupons_tenant_id_promotion_id_fkey" FOREIGN KEY ("tenant_id", "promotion_id") REFERENCES "public"."commerce_promotions"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_customer_accounts"
    ADD CONSTRAINT "commerce_customer_accounts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_customer_accounts"
    ADD CONSTRAINT "commerce_customer_accounts_tenant_id_customer_id_key" UNIQUE ("tenant_id", "customer_id");

ALTER TABLE ONLY "public"."commerce_customer_accounts"
    ADD CONSTRAINT "commerce_customer_accounts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_customer_accounts"
    ADD CONSTRAINT "commerce_customer_accounts_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_customer_accounts"
    ADD CONSTRAINT "commerce_customer_accounts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_customer_accounts"
    ADD CONSTRAINT "commerce_customer_accounts_tenant_id_price_list_id_fkey" FOREIGN KEY ("tenant_id", "price_list_id") REFERENCES "public"."commerce_price_lists"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE public."commerce_customer_accounts" ADD CONSTRAINT "commerce_customer_accounts_default_payment_method_id_fk" FOREIGN KEY ("default_payment_method_id") REFERENCES public."commerce_payment_methods"(id);

ALTER TABLE ONLY "public"."commerce_customer_addresses"
    ADD CONSTRAINT "commerce_customer_addresses_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_customer_addresses"
    ADD CONSTRAINT "commerce_customer_addresses_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_customer_addresses"
    ADD CONSTRAINT "commerce_customer_addresses_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_customer_addresses"
    ADD CONSTRAINT "commerce_customer_addresses_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_customer_payment_methods"
    ADD CONSTRAINT "commerce_customer_payment_met_tenant_id_provider_provider_t_key" UNIQUE ("tenant_id", "provider", "provider_token");

ALTER TABLE ONLY "public"."commerce_customer_payment_methods"
    ADD CONSTRAINT "commerce_customer_payment_methods_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_customer_payment_methods"
    ADD CONSTRAINT "commerce_customer_payment_methods_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_customer_payment_methods"
    ADD CONSTRAINT "commerce_customer_payment_methods_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_departments"
    ADD CONSTRAINT "commerce_departments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_departments"
    ADD CONSTRAINT "commerce_departments_tenant_id_branch_id_code_key" UNIQUE ("tenant_id", "branch_id", "code");

ALTER TABLE ONLY "public"."commerce_departments"
    ADD CONSTRAINT "commerce_departments_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_departments"
    ADD CONSTRAINT "commerce_departments_tenant_id_branch_id_fkey" FOREIGN KEY ("tenant_id", "branch_id") REFERENCES "public"."commerce_branches"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_departments"
    ADD CONSTRAINT "commerce_departments_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_deposit_number_key" UNIQUE ("tenant_id", "deposit_number");

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_applied_invoice_id_fkey" FOREIGN KEY ("tenant_id", "applied_invoice_id") REFERENCES "public"."acct_ar_invoices"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_payment_id_fkey" FOREIGN KEY ("tenant_id", "payment_id") REFERENCES "public"."commerce_payments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_tenant_id_service_id_fkey" FOREIGN KEY ("tenant_id", "service_id") REFERENCES "public"."crm_services"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_transferred_from_id_fkey" FOREIGN KEY ("transferred_from_id") REFERENCES "public"."commerce_deposits"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_deposits"
    ADD CONSTRAINT "commerce_deposits_transferred_to_id_fkey" FOREIGN KEY ("transferred_to_id") REFERENCES "public"."commerce_deposits"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_tenant_id_dispute_number_key" UNIQUE ("tenant_id", "dispute_number");

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_tenant_id_payment_id_fkey" FOREIGN KEY ("tenant_id", "payment_id") REFERENCES "public"."commerce_payments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_tenant_id_refund_id_fkey" FOREIGN KEY ("tenant_id", "refund_id") REFERENCES "public"."commerce_refunds"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_disputes"
    ADD CONSTRAINT "commerce_disputes_tenant_id_sale_id_fkey" FOREIGN KEY ("tenant_id", "sale_id") REFERENCES "public"."commerce_sales"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_export_jobs"
    ADD CONSTRAINT "commerce_export_jobs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_export_jobs"
    ADD CONSTRAINT "commerce_export_jobs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_export_jobs"
    ADD CONSTRAINT "commerce_export_jobs_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_export_jobs"
    ADD CONSTRAINT "commerce_export_jobs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_fulfillment_events"
    ADD CONSTRAINT "commerce_fulfillment_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_fulfillment_events"
    ADD CONSTRAINT "commerce_fulfillment_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_fulfillment_events"
    ADD CONSTRAINT "commerce_fulfillment_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_fulfillment_events"
    ADD CONSTRAINT "commerce_fulfillment_events_tenant_id_fulfillment_id_fkey" FOREIGN KEY ("tenant_id", "fulfillment_id") REFERENCES "public"."erp_fulfillment_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_fulfillment_events"
    ADD CONSTRAINT "commerce_fulfillment_events_tenant_id_order_id_fkey" FOREIGN KEY ("tenant_id", "order_id") REFERENCES "public"."erp_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_gift_card_transactions"
    ADD CONSTRAINT "commerce_gift_card_transactions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_gift_card_transactions"
    ADD CONSTRAINT "commerce_gift_card_transactions_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_card_transactions"
    ADD CONSTRAINT "commerce_gift_card_transactions_gift_card_id_fkey" FOREIGN KEY ("gift_card_id") REFERENCES "public"."commerce_gift_cards"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_gift_card_transactions"
    ADD CONSTRAINT "commerce_gift_card_transactions_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."commerce_payments"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_card_transactions"
    ADD CONSTRAINT "commerce_gift_card_transactions_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_tenant_id_card_number_key" UNIQUE ("tenant_id", "card_number");

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_converted_store_credit_id_fkey" FOREIGN KEY ("converted_store_credit_id") REFERENCES "public"."commerce_store_credits"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_holder_customer_id_fkey" FOREIGN KEY ("holder_customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_replaced_by_id_fkey" FOREIGN KEY ("replaced_by_id") REFERENCES "public"."commerce_gift_cards"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_gift_cards"
    ADD CONSTRAINT "commerce_gift_cards_tenant_id_purchaser_customer_id_fkey" FOREIGN KEY ("tenant_id", "purchaser_customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_idempotency"
    ADD CONSTRAINT "commerce_idempotency_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_idempotency"
    ADD CONSTRAINT "commerce_idempotency_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_idempotency"
    ADD CONSTRAINT "commerce_idempotency_tenant_id_idempotency_key_key" UNIQUE ("tenant_id", "idempotency_key");

ALTER TABLE ONLY "public"."commerce_idempotency"
    ADD CONSTRAINT "commerce_idempotency_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_inventory_alerts"
    ADD CONSTRAINT "commerce_inventory_alerts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_inventory_alerts"
    ADD CONSTRAINT "commerce_inventory_alerts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_inventory_alerts"
    ADD CONSTRAINT "commerce_inventory_alerts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_inventory_alerts"
    ADD CONSTRAINT "commerce_inventory_alerts_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_inventory_alerts"
    ADD CONSTRAINT "commerce_inventory_alerts_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_tenant_id_movement_id_fkey" FOREIGN KEY ("tenant_id", "movement_id") REFERENCES "public"."erp_inventory_movements"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_inventory_events"
    ADD CONSTRAINT "commerce_inventory_events_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_loyalty_accounts"
    ADD CONSTRAINT "commerce_loyalty_accounts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_loyalty_accounts"
    ADD CONSTRAINT "commerce_loyalty_accounts_tenant_id_customer_id_program_cod_key" UNIQUE ("tenant_id", "customer_id", "program_code");

ALTER TABLE ONLY "public"."commerce_loyalty_accounts"
    ADD CONSTRAINT "commerce_loyalty_accounts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_loyalty_accounts"
    ADD CONSTRAINT "commerce_loyalty_accounts_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_loyalty_accounts"
    ADD CONSTRAINT "commerce_loyalty_accounts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_loyalty_transactions"
    ADD CONSTRAINT "commerce_loyalty_transactions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_loyalty_transactions"
    ADD CONSTRAINT "commerce_loyalty_transactions_loyalty_account_id_fkey" FOREIGN KEY ("loyalty_account_id") REFERENCES "public"."commerce_loyalty_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_loyalty_transactions"
    ADD CONSTRAINT "commerce_loyalty_transactions_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_modules"
    ADD CONSTRAINT "commerce_modules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_modules"
    ADD CONSTRAINT "commerce_modules_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_modules"
    ADD CONSTRAINT "commerce_modules_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_modules"
    ADD CONSTRAINT "commerce_modules_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_order_channel_refs"
    ADD CONSTRAINT "commerce_order_channel_refs_channel_id_external_order_id_key" UNIQUE ("channel_id", "external_order_id");

ALTER TABLE ONLY "public"."commerce_order_channel_refs"
    ADD CONSTRAINT "commerce_order_channel_refs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_order_channel_refs"
    ADD CONSTRAINT "commerce_order_channel_refs_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_order_channel_refs"
    ADD CONSTRAINT "commerce_order_channel_refs_tenant_id_channel_id_fkey" FOREIGN KEY ("tenant_id", "channel_id") REFERENCES "public"."commerce_order_channels"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_order_channel_refs"
    ADD CONSTRAINT "commerce_order_channel_refs_tenant_id_erp_order_id_fkey" FOREIGN KEY ("tenant_id", "erp_order_id") REFERENCES "public"."erp_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_order_channel_refs"
    ADD CONSTRAINT "commerce_order_channel_refs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_order_channels"
    ADD CONSTRAINT "commerce_order_channels_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_order_channels"
    ADD CONSTRAINT "commerce_order_channels_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_order_channels"
    ADD CONSTRAINT "commerce_order_channels_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_order_channels"
    ADD CONSTRAINT "commerce_order_channels_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_order_events"
    ADD CONSTRAINT "commerce_order_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_order_events"
    ADD CONSTRAINT "commerce_order_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_order_events"
    ADD CONSTRAINT "commerce_order_events_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_order_events"
    ADD CONSTRAINT "commerce_order_events_tenant_id_erp_order_id_fkey" FOREIGN KEY ("tenant_id", "erp_order_id") REFERENCES "public"."erp_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_order_events"
    ADD CONSTRAINT "commerce_order_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_order_events"
    ADD CONSTRAINT "commerce_order_events_tenant_id_sale_id_fkey" FOREIGN KEY ("tenant_id", "sale_id") REFERENCES "public"."commerce_sales"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_order_items"
    ADD CONSTRAINT "commerce_order_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_orders"
    ADD CONSTRAINT "commerce_orders_pkey" PRIMARY KEY ("id");

ALTER TABLE public."commerce_orders" ADD CONSTRAINT "commerce_orders_coupon_id_fk" FOREIGN KEY ("coupon_id") REFERENCES public."commerce_coupons"(id);

ALTER TABLE ONLY "public"."commerce_outbox_events"
    ADD CONSTRAINT "commerce_outbox_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_outbox_events"
    ADD CONSTRAINT "commerce_outbox_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_outbox_events"
    ADD CONSTRAINT "commerce_outbox_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_payment_allocations"
    ADD CONSTRAINT "commerce_payment_allocations_payment_id_sale_id_key" UNIQUE ("payment_id", "sale_id");

ALTER TABLE ONLY "public"."commerce_payment_allocations"
    ADD CONSTRAINT "commerce_payment_allocations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_payment_allocations"
    ADD CONSTRAINT "commerce_payment_allocations_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."commerce_payments"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_payment_allocations"
    ADD CONSTRAINT "commerce_payment_allocations_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_payment_methods"
    ADD CONSTRAINT "commerce_payment_methods_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_payment_methods"
    ADD CONSTRAINT "commerce_payment_methods_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_payment_methods"
    ADD CONSTRAINT "commerce_payment_methods_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_payment_methods"
    ADD CONSTRAINT "commerce_payment_methods_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_payment_methods"
    ADD CONSTRAINT "commerce_payment_methods_tenant_id_gl_account_id_fkey" FOREIGN KEY ("tenant_id", "gl_account_id") REFERENCES "public"."acct_chart_of_accounts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_payment_number_key" UNIQUE ("tenant_id", "payment_number");

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_branch_id_fkey" FOREIGN KEY ("branch_id") REFERENCES "public"."commerce_branches"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_acct_receipt_id_fkey" FOREIGN KEY ("tenant_id", "acct_receipt_id") REFERENCES "public"."acct_ar_receipts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_payment_method_id_fkey" FOREIGN KEY ("tenant_id", "payment_method_id") REFERENCES "public"."commerce_payment_methods"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_payments"
    ADD CONSTRAINT "commerce_payments_tenant_id_sale_id_fkey" FOREIGN KEY ("tenant_id", "sale_id") REFERENCES "public"."commerce_sales"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_posting_events"
    ADD CONSTRAINT "commerce_posting_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_posting_events"
    ADD CONSTRAINT "commerce_posting_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_posting_events"
    ADD CONSTRAINT "commerce_posting_events_tenant_id_idempotency_key_key" UNIQUE ("tenant_id", "idempotency_key");

ALTER TABLE ONLY "public"."commerce_posting_events"
    ADD CONSTRAINT "commerce_posting_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_posting_events"
    ADD CONSTRAINT "commerce_posting_events_tenant_id_journal_batch_id_fkey" FOREIGN KEY ("tenant_id", "journal_batch_id") REFERENCES "public"."acct_journal_batches"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_posting_events"
    ADD CONSTRAINT "commerce_posting_events_tenant_id_journal_entry_id_fkey" FOREIGN KEY ("tenant_id", "journal_entry_id") REFERENCES "public"."acct_journal_entries"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_price_lists"
    ADD CONSTRAINT "commerce_price_lists_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_price_lists"
    ADD CONSTRAINT "commerce_price_lists_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_price_lists"
    ADD CONSTRAINT "commerce_price_lists_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_price_lists"
    ADD CONSTRAINT "commerce_price_lists_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_prices"
    ADD CONSTRAINT "commerce_prices_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_prices"
    ADD CONSTRAINT "commerce_prices_price_list_id_catalog_item_id_valid_from_key" UNIQUE ("price_list_id", "catalog_item_id", "valid_from");

ALTER TABLE ONLY "public"."commerce_prices"
    ADD CONSTRAINT "commerce_prices_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_prices"
    ADD CONSTRAINT "commerce_prices_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_prices"
    ADD CONSTRAINT "commerce_prices_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_prices"
    ADD CONSTRAINT "commerce_prices_tenant_id_price_list_id_fkey" FOREIGN KEY ("tenant_id", "price_list_id") REFERENCES "public"."commerce_price_lists"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_procurement_events"
    ADD CONSTRAINT "commerce_procurement_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_procurement_events"
    ADD CONSTRAINT "commerce_procurement_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_procurement_events"
    ADD CONSTRAINT "commerce_procurement_events_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_procurement_events"
    ADD CONSTRAINT "commerce_procurement_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_procurement_events"
    ADD CONSTRAINT "commerce_procurement_events_tenant_id_purchase_order_id_fkey" FOREIGN KEY ("tenant_id", "purchase_order_id") REFERENCES "public"."erp_purchase_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_product_media"
    ADD CONSTRAINT "commerce_product_media_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_product_media"
    ADD CONSTRAINT "commerce_product_media_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_product_media"
    ADD CONSTRAINT "commerce_product_media_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_product_media"
    ADD CONSTRAINT "commerce_product_media_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_product_tags"
    ADD CONSTRAINT "commerce_product_tags_catalog_item_id_tag_key" UNIQUE ("catalog_item_id", "tag");

ALTER TABLE ONLY "public"."commerce_product_tags"
    ADD CONSTRAINT "commerce_product_tags_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_product_tags"
    ADD CONSTRAINT "commerce_product_tags_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_product_tags"
    ADD CONSTRAINT "commerce_product_tags_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_product_tags"
    ADD CONSTRAINT "commerce_product_tags_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_products"
    ADD CONSTRAINT "commerce_products_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_products"
    ADD CONSTRAINT "commerce_products_slug_key" UNIQUE ("slug");

ALTER TABLE ONLY "public"."commerce_promotion_items"
    ADD CONSTRAINT "commerce_promotion_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_promotion_items"
    ADD CONSTRAINT "commerce_promotion_items_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_promotion_items"
    ADD CONSTRAINT "commerce_promotion_items_tenant_id_catalog_item_id_fkey" FOREIGN KEY ("tenant_id", "catalog_item_id") REFERENCES "public"."commerce_catalog_items"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_promotion_items"
    ADD CONSTRAINT "commerce_promotion_items_tenant_id_category_id_fkey" FOREIGN KEY ("tenant_id", "category_id") REFERENCES "public"."commerce_categories"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_promotion_items"
    ADD CONSTRAINT "commerce_promotion_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_promotion_items"
    ADD CONSTRAINT "commerce_promotion_items_tenant_id_promotion_id_fkey" FOREIGN KEY ("tenant_id", "promotion_id") REFERENCES "public"."commerce_promotions"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_promotions"
    ADD CONSTRAINT "commerce_promotions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_promotions"
    ADD CONSTRAINT "commerce_promotions_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_promotions"
    ADD CONSTRAINT "commerce_promotions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_promotions"
    ADD CONSTRAINT "commerce_promotions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."commerce_promotions" ADD CONSTRAINT "commerce_promotions_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_tenant_id_receipt_number_key" UNIQUE ("tenant_id", "receipt_number");

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_deposit_id_fkey" FOREIGN KEY ("deposit_id") REFERENCES "public"."commerce_deposits"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_gift_card_id_fkey" FOREIGN KEY ("gift_card_id") REFERENCES "public"."commerce_gift_cards"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_refund_id_fkey" FOREIGN KEY ("refund_id") REFERENCES "public"."commerce_refunds"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_receipts"
    ADD CONSTRAINT "commerce_receipts_tenant_id_sale_id_fkey" FOREIGN KEY ("tenant_id", "sale_id") REFERENCES "public"."commerce_sales"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_refund_lines"
    ADD CONSTRAINT "commerce_refund_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_refund_lines"
    ADD CONSTRAINT "commerce_refund_lines_refund_id_fkey" FOREIGN KEY ("refund_id") REFERENCES "public"."commerce_refunds"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_refund_lines"
    ADD CONSTRAINT "commerce_refund_lines_sale_line_id_fkey" FOREIGN KEY ("sale_line_id") REFERENCES "public"."commerce_sale_lines"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_refund_number_key" UNIQUE ("tenant_id", "refund_number");

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_rejected_by_fkey" FOREIGN KEY ("rejected_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_store_credit_id_fkey" FOREIGN KEY ("store_credit_id") REFERENCES "public"."commerce_store_credits"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_acct_credit_memo_id_fkey" FOREIGN KEY ("tenant_id", "acct_credit_memo_id") REFERENCES "public"."acct_ar_credit_memos"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_payment_id_fkey" FOREIGN KEY ("tenant_id", "payment_id") REFERENCES "public"."commerce_payments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_rma_id_fkey" FOREIGN KEY ("tenant_id", "rma_id") REFERENCES "public"."erp_return_authorizations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_refunds"
    ADD CONSTRAINT "commerce_refunds_tenant_id_sale_id_fkey" FOREIGN KEY ("tenant_id", "sale_id") REFERENCES "public"."commerce_sales"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_register_closures"
    ADD CONSTRAINT "commerce_register_closures_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_register_closures"
    ADD CONSTRAINT "commerce_register_closures_register_session_id_closure_date_key" UNIQUE ("register_session_id", "closure_date");

ALTER TABLE ONLY "public"."commerce_register_closures"
    ADD CONSTRAINT "commerce_register_closures_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_register_closures"
    ADD CONSTRAINT "commerce_register_closures_closed_by_fkey" FOREIGN KEY ("closed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_register_closures"
    ADD CONSTRAINT "commerce_register_closures_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_register_closures"
    ADD CONSTRAINT "commerce_register_closures_tenant_id_register_session_id_fkey" FOREIGN KEY ("tenant_id", "register_session_id") REFERENCES "public"."commerce_register_sessions"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_register_sessions"
    ADD CONSTRAINT "commerce_register_sessions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_register_sessions"
    ADD CONSTRAINT "commerce_register_sessions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_register_sessions"
    ADD CONSTRAINT "commerce_register_sessions_closed_by_fkey" FOREIGN KEY ("closed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_register_sessions"
    ADD CONSTRAINT "commerce_register_sessions_opened_by_fkey" FOREIGN KEY ("opened_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_register_sessions"
    ADD CONSTRAINT "commerce_register_sessions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_register_sessions"
    ADD CONSTRAINT "commerce_register_sessions_tenant_id_register_id_fkey" FOREIGN KEY ("tenant_id", "register_id") REFERENCES "public"."commerce_registers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_registers"
    ADD CONSTRAINT "commerce_registers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_registers"
    ADD CONSTRAINT "commerce_registers_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_registers"
    ADD CONSTRAINT "commerce_registers_tenant_id_register_number_key" UNIQUE ("tenant_id", "register_number");

ALTER TABLE ONLY "public"."commerce_registers"
    ADD CONSTRAINT "commerce_registers_tenant_id_branch_id_fkey" FOREIGN KEY ("tenant_id", "branch_id") REFERENCES "public"."commerce_branches"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_registers"
    ADD CONSTRAINT "commerce_registers_tenant_id_department_id_fkey" FOREIGN KEY ("tenant_id", "department_id") REFERENCES "public"."commerce_departments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_registers"
    ADD CONSTRAINT "commerce_registers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_return_actions"
    ADD CONSTRAINT "commerce_return_actions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_return_actions"
    ADD CONSTRAINT "commerce_return_actions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_return_actions"
    ADD CONSTRAINT "commerce_return_actions_assigned_to_fkey" FOREIGN KEY ("assigned_to") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_return_actions"
    ADD CONSTRAINT "commerce_return_actions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_return_actions"
    ADD CONSTRAINT "commerce_return_actions_tenant_id_rma_id_fkey" FOREIGN KEY ("tenant_id", "rma_id") REFERENCES "public"."erp_return_authorizations"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_return_events"
    ADD CONSTRAINT "commerce_return_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_return_events"
    ADD CONSTRAINT "commerce_return_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_return_events"
    ADD CONSTRAINT "commerce_return_events_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_return_events"
    ADD CONSTRAINT "commerce_return_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_return_events"
    ADD CONSTRAINT "commerce_return_events_tenant_id_rma_id_fkey" FOREIGN KEY ("tenant_id", "rma_id") REFERENCES "public"."erp_return_authorizations"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sale_discounts"
    ADD CONSTRAINT "commerce_sale_discounts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_sale_discounts"
    ADD CONSTRAINT "commerce_sale_discounts_coupon_id_fkey" FOREIGN KEY ("coupon_id") REFERENCES "public"."commerce_coupons"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_discounts"
    ADD CONSTRAINT "commerce_sale_discounts_promotion_id_fkey" FOREIGN KEY ("promotion_id") REFERENCES "public"."commerce_promotions"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_discounts"
    ADD CONSTRAINT "commerce_sale_discounts_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sale_discounts"
    ADD CONSTRAINT "commerce_sale_discounts_sale_line_id_fkey" FOREIGN KEY ("sale_line_id") REFERENCES "public"."commerce_sale_lines"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_sale_id_line_no_key" UNIQUE ("sale_id", "line_no");

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_catalog_item_id_fkey" FOREIGN KEY ("catalog_item_id") REFERENCES "public"."commerce_catalog_items"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_erp_order_line_id_fkey" FOREIGN KEY ("erp_order_line_id") REFERENCES "public"."erp_order_lines"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_pet_id_fkey" FOREIGN KEY ("pet_id") REFERENCES "public"."crm_pets"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_lines"
    ADD CONSTRAINT "commerce_sale_lines_sku_id_fkey" FOREIGN KEY ("sku_id") REFERENCES "public"."erp_product_skus"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sale_taxes"
    ADD CONSTRAINT "commerce_sale_taxes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_sale_taxes"
    ADD CONSTRAINT "commerce_sale_taxes_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sale_taxes"
    ADD CONSTRAINT "commerce_sale_taxes_sale_line_id_fkey" FOREIGN KEY ("sale_line_id") REFERENCES "public"."commerce_sale_lines"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sale_taxes"
    ADD CONSTRAINT "commerce_sale_taxes_tax_code_id_fkey" FOREIGN KEY ("tax_code_id") REFERENCES "public"."acct_tax_codes"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_sale_number_key" UNIQUE ("tenant_id", "sale_number");

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_acct_invoice_id_fkey" FOREIGN KEY ("tenant_id", "acct_invoice_id") REFERENCES "public"."acct_ar_invoices"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_branch_id_fkey" FOREIGN KEY ("tenant_id", "branch_id") REFERENCES "public"."commerce_branches"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_cart_id_fkey" FOREIGN KEY ("tenant_id", "cart_id") REFERENCES "public"."commerce_carts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_erp_order_id_fkey" FOREIGN KEY ("tenant_id", "erp_order_id") REFERENCES "public"."erp_orders"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_sales"
    ADD CONSTRAINT "commerce_sales_tenant_id_register_session_id_fkey" FOREIGN KEY ("tenant_id", "register_session_id") REFERENCES "public"."commerce_register_sessions"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_shipping_labels"
    ADD CONSTRAINT "commerce_shipping_labels_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_shipping_labels"
    ADD CONSTRAINT "commerce_shipping_labels_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_shipping_labels"
    ADD CONSTRAINT "commerce_shipping_labels_printed_by_fkey" FOREIGN KEY ("printed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_shipping_labels"
    ADD CONSTRAINT "commerce_shipping_labels_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_shipping_labels"
    ADD CONSTRAINT "commerce_shipping_labels_tenant_id_shipment_id_fkey" FOREIGN KEY ("tenant_id", "shipment_id") REFERENCES "public"."erp_shipments"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_store_credit_transactions"
    ADD CONSTRAINT "commerce_store_credit_transactions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_store_credit_transactions"
    ADD CONSTRAINT "commerce_store_credit_transactions_refund_id_fkey" FOREIGN KEY ("refund_id") REFERENCES "public"."commerce_refunds"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_store_credit_transactions"
    ADD CONSTRAINT "commerce_store_credit_transactions_sale_id_fkey" FOREIGN KEY ("sale_id") REFERENCES "public"."commerce_sales"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_store_credit_transactions"
    ADD CONSTRAINT "commerce_store_credit_transactions_store_credit_id_fkey" FOREIGN KEY ("store_credit_id") REFERENCES "public"."commerce_store_credits"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_store_credits"
    ADD CONSTRAINT "commerce_store_credits_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_store_credits"
    ADD CONSTRAINT "commerce_store_credits_tenant_id_credit_number_key" UNIQUE ("tenant_id", "credit_number");

ALTER TABLE ONLY "public"."commerce_store_credits"
    ADD CONSTRAINT "commerce_store_credits_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_store_credits"
    ADD CONSTRAINT "commerce_store_credits_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_store_credits"
    ADD CONSTRAINT "commerce_store_credits_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscription_events"
    ADD CONSTRAINT "commerce_subscription_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_events"
    ADD CONSTRAINT "commerce_subscription_events_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_events"
    ADD CONSTRAINT "commerce_subscription_events_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "public"."commerce_subscriptions"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscription_invoice_lines"
    ADD CONSTRAINT "commerce_subscription_invoice_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_invoice_lines"
    ADD CONSTRAINT "commerce_subscription_invoice_subscription_invoice_id_line__key" UNIQUE ("subscription_invoice_id", "line_no");

ALTER TABLE ONLY "public"."commerce_subscription_invoice_lines"
    ADD CONSTRAINT "commerce_subscription_invoice_line_subscription_invoice_id_fkey" FOREIGN KEY ("subscription_invoice_id") REFERENCES "public"."commerce_subscription_invoices"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscription_invoice_lines"
    ADD CONSTRAINT "commerce_subscription_invoice_lines_subscription_item_id_fkey" FOREIGN KEY ("subscription_item_id") REFERENCES "public"."commerce_subscription_items"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_invoices"
    ADD CONSTRAINT "commerce_subscription_invoices_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_invoices"
    ADD CONSTRAINT "commerce_subscription_invoices_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_subscription_invoices"
    ADD CONSTRAINT "commerce_subscription_invoices_tenant_id_invoice_number_key" UNIQUE ("tenant_id", "invoice_number");

ALTER TABLE ONLY "public"."commerce_subscription_invoices"
    ADD CONSTRAINT "commerce_subscription_invoices_tenant_id_acct_invoice_id_fkey" FOREIGN KEY ("tenant_id", "acct_invoice_id") REFERENCES "public"."acct_ar_invoices"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_invoices"
    ADD CONSTRAINT "commerce_subscription_invoices_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscription_invoices"
    ADD CONSTRAINT "commerce_subscription_invoices_tenant_id_subscription_id_fkey" FOREIGN KEY ("tenant_id", "subscription_id") REFERENCES "public"."commerce_subscriptions"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_subscription_items"
    ADD CONSTRAINT "commerce_subscription_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_items"
    ADD CONSTRAINT "commerce_subscription_items_catalog_item_id_fkey" FOREIGN KEY ("catalog_item_id") REFERENCES "public"."commerce_catalog_items"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_items"
    ADD CONSTRAINT "commerce_subscription_items_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_items"
    ADD CONSTRAINT "commerce_subscription_items_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "public"."commerce_subscriptions"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscription_payments"
    ADD CONSTRAINT "commerce_subscription_payment_subscription_invoice_id_payme_key" UNIQUE ("subscription_invoice_id", "payment_id");

ALTER TABLE ONLY "public"."commerce_subscription_payments"
    ADD CONSTRAINT "commerce_subscription_payments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_payments"
    ADD CONSTRAINT "commerce_subscription_payments_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."commerce_payments"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_subscription_payments"
    ADD CONSTRAINT "commerce_subscription_payments_subscription_invoice_id_fkey" FOREIGN KEY ("subscription_invoice_id") REFERENCES "public"."commerce_subscription_invoices"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_subscription_plan_items"
    ADD CONSTRAINT "commerce_subscription_plan_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_plan_items"
    ADD CONSTRAINT "commerce_subscription_plan_items_catalog_item_id_fkey" FOREIGN KEY ("catalog_item_id") REFERENCES "public"."commerce_catalog_items"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_plan_items"
    ADD CONSTRAINT "commerce_subscription_plan_items_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."commerce_subscription_plans"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscription_plan_items"
    ADD CONSTRAINT "commerce_subscription_plan_items_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscription_plans"
    ADD CONSTRAINT "commerce_subscription_plans_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscription_plans"
    ADD CONSTRAINT "commerce_subscription_plans_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."commerce_subscription_plans"
    ADD CONSTRAINT "commerce_subscription_plans_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_subscription_plans"
    ADD CONSTRAINT "commerce_subscription_plans_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_subscription_number_key" UNIQUE ("tenant_id", "subscription_number");

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_acct_contract_id_fkey" FOREIGN KEY ("tenant_id", "acct_contract_id") REFERENCES "public"."acct_revenue_contracts"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_default_payment_method_id_fkey" FOREIGN KEY ("tenant_id", "default_payment_method_id") REFERENCES "public"."commerce_payment_methods"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."commerce_subscriptions"
    ADD CONSTRAINT "commerce_subscriptions_tenant_id_plan_id_fkey" FOREIGN KEY ("tenant_id", "plan_id") REFERENCES "public"."commerce_subscription_plans"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."commerce_webhook_events"
    ADD CONSTRAINT "commerce_webhook_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."commerce_webhook_events"
    ADD CONSTRAINT "commerce_webhook_events_provider_external_event_id_key" UNIQUE ("provider", "external_event_id");

ALTER TABLE ONLY "public"."commerce_webhook_events"
    ADD CONSTRAINT "commerce_webhook_events_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."commerce_webhook_events"
    ADD CONSTRAINT "commerce_webhook_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."communications"
    ADD CONSTRAINT "communications_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."communications"
    ADD CONSTRAINT "communications_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."contact_messages"
    ADD CONSTRAINT "contact_messages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."contact_messages"
    ADD CONSTRAINT "contact_messages_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_tenant_id_lead_id_fkey" FOREIGN KEY ("tenant_id", "lead_id") REFERENCES "public"."crm_leads"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_activity"
    ADD CONSTRAINT "crm_activity_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_audit_log"
    ADD CONSTRAINT "crm_audit_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_audit_log"
    ADD CONSTRAINT "crm_audit_log_tenant_id_actor_staff_id_fkey" FOREIGN KEY ("tenant_id", "actor_staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_audit_log"
    ADD CONSTRAINT "crm_audit_log_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."crm_audit_log" ADD CONSTRAINT "crm_audit_log_actor_user_id_fk" FOREIGN KEY ("actor_user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_enrollments"
    ADD CONSTRAINT "crm_automation_enrollments_tenant_id_workflow_id_fkey" FOREIGN KEY ("tenant_id", "workflow_id") REFERENCES "public"."crm_automation_workflows"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_runs"
    ADD CONSTRAINT "crm_automation_runs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_automation_runs"
    ADD CONSTRAINT "crm_automation_runs_tenant_id_enrollment_id_fkey" FOREIGN KEY ("tenant_id", "enrollment_id") REFERENCES "public"."crm_automation_enrollments"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_runs"
    ADD CONSTRAINT "crm_automation_runs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_runs"
    ADD CONSTRAINT "crm_automation_runs_tenant_id_workflow_id_fkey" FOREIGN KEY ("tenant_id", "workflow_id") REFERENCES "public"."crm_automation_workflows"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_automation_workflows"
    ADD CONSTRAINT "crm_automation_workflows_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_automation_workflows"
    ADD CONSTRAINT "crm_automation_workflows_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_automation_workflows"
    ADD CONSTRAINT "crm_automation_workflows_tenant_id_name_key" UNIQUE ("tenant_id", "name");

ALTER TABLE ONLY "public"."crm_automation_workflows"
    ADD CONSTRAINT "crm_automation_workflows_tenant_id_created_by_fkey" FOREIGN KEY ("tenant_id", "created_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_automation_workflows"
    ADD CONSTRAINT "crm_automation_workflows_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_appointment_id_fkey" FOREIGN KEY ("appointment_id") REFERENCES "public"."crm_appointments"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_payroll_run_id_fkey" FOREIGN KEY ("payroll_run_id") REFERENCES "public"."acct_payroll_runs"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."crm_commission_plans"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_reversal_of_id_fkey" FOREIGN KEY ("reversal_of_id") REFERENCES "public"."crm_commission_entries"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."crm_commission_entries"
    ADD CONSTRAINT "crm_commission_entries_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."crm_commission_entries" ADD CONSTRAINT "crm_commission_entries_sale_id_fk" FOREIGN KEY ("sale_id") REFERENCES public."commerce_sales"(id);

ALTER TABLE ONLY "public"."crm_commission_plans"
    ADD CONSTRAINT "crm_commission_plans_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_commission_plans"
    ADD CONSTRAINT "crm_commission_plans_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_commission_plans"
    ADD CONSTRAINT "crm_commission_plans_tenant_id_name_key" UNIQUE ("tenant_id", "name");

ALTER TABLE ONLY "public"."crm_commission_plans"
    ADD CONSTRAINT "crm_commission_plans_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_commission_rules"
    ADD CONSTRAINT "crm_commission_rules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_commission_rules"
    ADD CONSTRAINT "crm_commission_rules_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_commission_rules"
    ADD CONSTRAINT "crm_commission_rules_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."crm_commission_plans"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_commission_rules"
    ADD CONSTRAINT "crm_commission_rules_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_commission_rules"
    ADD CONSTRAINT "crm_commission_rules_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_commission_tiers"
    ADD CONSTRAINT "crm_commission_tiers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_commission_tiers"
    ADD CONSTRAINT "crm_commission_tiers_tenant_id_plan_id_tier_order_key" UNIQUE ("tenant_id", "plan_id", "tier_order");

ALTER TABLE ONLY "public"."crm_commission_tiers"
    ADD CONSTRAINT "crm_commission_tiers_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."crm_commission_plans"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_commission_tiers"
    ADD CONSTRAINT "crm_commission_tiers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_communication_preferences"
    ADD CONSTRAINT "crm_communication_preferences_customer_id_channel_key" UNIQUE ("customer_id", "channel");

ALTER TABLE ONLY "public"."crm_communication_preferences"
    ADD CONSTRAINT "crm_communication_preferences_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_communication_preferences"
    ADD CONSTRAINT "crm_communication_preferences_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_communication_preferences"
    ADD CONSTRAINT "crm_communication_preferences_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_customer_behavior"
    ADD CONSTRAINT "crm_customer_behavior_pkey" PRIMARY KEY ("customer_id");

ALTER TABLE ONLY "public"."crm_customer_behavior"
    ADD CONSTRAINT "crm_customer_behavior_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_customer_behavior"
    ADD CONSTRAINT "crm_customer_behavior_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_customer_contact_methods"
    ADD CONSTRAINT "crm_customer_contact_methods_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_customer_contact_methods"
    ADD CONSTRAINT "crm_customer_contact_methods_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_customer_contact_methods"
    ADD CONSTRAINT "crm_customer_contact_methods_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_document_types"
    ADD CONSTRAINT "crm_document_types_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_document_types"
    ADD CONSTRAINT "crm_document_types_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_document_types"
    ADD CONSTRAINT "crm_document_types_tenant_id_name_key" UNIQUE ("tenant_id", "name");

ALTER TABLE ONLY "public"."crm_document_types"
    ADD CONSTRAINT "crm_document_types_cms_page_id_fkey" FOREIGN KEY ("cms_page_id") REFERENCES "public"."cms_pages"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_document_types"
    ADD CONSTRAINT "crm_document_types_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_document_versions"
    ADD CONSTRAINT "crm_document_versions_document_id_version_no_key" UNIQUE ("document_id", "version_no");

ALTER TABLE ONLY "public"."crm_document_versions"
    ADD CONSTRAINT "crm_document_versions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_document_versions"
    ADD CONSTRAINT "crm_document_versions_tenant_id_document_id_fkey" FOREIGN KEY ("tenant_id", "document_id") REFERENCES "public"."crm_documents"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_document_versions"
    ADD CONSTRAINT "crm_document_versions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_document_versions"
    ADD CONSTRAINT "crm_document_versions_tenant_id_uploaded_by_fkey" FOREIGN KEY ("tenant_id", "uploaded_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_duplicate_candidates"
    ADD CONSTRAINT "crm_duplicate_candidates_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_duplicate_candidates"
    ADD CONSTRAINT "crm_duplicate_candidates_tenant_id_entity_type_record_a_rec_key" UNIQUE ("tenant_id", "entity_type", "record_a", "record_b");

ALTER TABLE ONLY "public"."crm_duplicate_candidates"
    ADD CONSTRAINT "crm_duplicate_candidates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_duplicate_candidates"
    ADD CONSTRAINT "crm_duplicate_candidates_tenant_id_reviewed_by_fkey" FOREIGN KEY ("tenant_id", "reviewed_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_external_identities"
    ADD CONSTRAINT "crm_external_identities_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_external_identities"
    ADD CONSTRAINT "crm_external_identities_tenant_id_provider_entity_type_exte_key" UNIQUE ("tenant_id", "provider", "entity_type", "external_id");

ALTER TABLE ONLY "public"."crm_external_identities"
    ADD CONSTRAINT "crm_external_identities_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_funnel_events"
    ADD CONSTRAINT "crm_funnel_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_funnel_events"
    ADD CONSTRAINT "crm_funnel_events_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_funnel_events"
    ADD CONSTRAINT "crm_funnel_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_funnel_events"
    ADD CONSTRAINT "crm_funnel_events_tenant_id_lead_id_fkey" FOREIGN KEY ("tenant_id", "lead_id") REFERENCES "public"."crm_leads"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_holiday_blackouts"
    ADD CONSTRAINT "crm_holiday_blackouts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_holiday_blackouts"
    ADD CONSTRAINT "crm_holiday_blackouts_tenant_id_location_id_blackout_date_n_key" UNIQUE ("tenant_id", "location_id", "blackout_date", "name");

ALTER TABLE ONLY "public"."crm_holiday_blackouts"
    ADD CONSTRAINT "crm_holiday_blackouts_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_holiday_blackouts"
    ADD CONSTRAINT "crm_holiday_blackouts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_households"
    ADD CONSTRAINT "crm_households_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_households"
    ADD CONSTRAINT "crm_households_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_households"
    ADD CONSTRAINT "crm_households_primary_customer_fk" FOREIGN KEY ("tenant_id", "primary_customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_households"
    ADD CONSTRAINT "crm_households_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_idempotency_keys"
    ADD CONSTRAINT "crm_idempotency_keys_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_idempotency_keys"
    ADD CONSTRAINT "crm_idempotency_keys_tenant_id_idempotency_key_key" UNIQUE ("tenant_id", "idempotency_key");

ALTER TABLE ONLY "public"."crm_idempotency_keys"
    ADD CONSTRAINT "crm_idempotency_keys_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_lead_activities"
    ADD CONSTRAINT "crm_lead_activities_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_lead_activities"
    ADD CONSTRAINT "crm_lead_activities_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_lead_activities"
    ADD CONSTRAINT "crm_lead_activities_tenant_id_lead_id_fkey" FOREIGN KEY ("tenant_id", "lead_id") REFERENCES "public"."crm_leads"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_lead_activities"
    ADD CONSTRAINT "crm_lead_activities_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_lead_sources"
    ADD CONSTRAINT "crm_lead_sources_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_lead_sources"
    ADD CONSTRAINT "crm_lead_sources_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_lead_sources"
    ADD CONSTRAINT "crm_lead_sources_tenant_id_name_key" UNIQUE ("tenant_id", "name");

ALTER TABLE ONLY "public"."crm_lead_sources"
    ADD CONSTRAINT "crm_lead_sources_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_locations"
    ADD CONSTRAINT "crm_locations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_locations"
    ADD CONSTRAINT "crm_locations_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."crm_locations"
    ADD CONSTRAINT "crm_locations_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_locations"
    ADD CONSTRAINT "crm_locations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_merge_log"
    ADD CONSTRAINT "crm_merge_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_merge_log"
    ADD CONSTRAINT "crm_merge_log_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_merge_log"
    ADD CONSTRAINT "crm_merge_log_tenant_id_merged_by_fkey" FOREIGN KEY ("tenant_id", "merged_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_message_templates"
    ADD CONSTRAINT "crm_message_templates_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_message_templates"
    ADD CONSTRAINT "crm_message_templates_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_message_templates"
    ADD CONSTRAINT "crm_message_templates_tenant_id_name_key" UNIQUE ("tenant_id", "name");

ALTER TABLE ONLY "public"."crm_message_templates"
    ADD CONSTRAINT "crm_message_templates_tenant_id_created_by_fkey" FOREIGN KEY ("tenant_id", "created_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_message_templates"
    ADD CONSTRAINT "crm_message_templates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_needs_attention"
    ADD CONSTRAINT "crm_needs_attention_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_needs_attention"
    ADD CONSTRAINT "crm_needs_attention_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_needs_attention"
    ADD CONSTRAINT "crm_needs_attention_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_needs_attention"
    ADD CONSTRAINT "crm_needs_attention_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_needs_attention"
    ADD CONSTRAINT "crm_needs_attention_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_needs_attention"
    ADD CONSTRAINT "crm_needs_attention_tenant_id_resolved_by_fkey" FOREIGN KEY ("tenant_id", "resolved_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_operating_hours"
    ADD CONSTRAINT "crm_operating_hours_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_operating_hours"
    ADD CONSTRAINT "crm_operating_hours_tenant_id_location_id_day_of_week_key" UNIQUE ("tenant_id", "location_id", "day_of_week");

ALTER TABLE ONLY "public"."crm_operating_hours"
    ADD CONSTRAINT "crm_operating_hours_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_operating_hours"
    ADD CONSTRAINT "crm_operating_hours_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_permanent_alerts"
    ADD CONSTRAINT "crm_permanent_alerts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_permanent_alerts"
    ADD CONSTRAINT "crm_permanent_alerts_tenant_id_created_by_fkey" FOREIGN KEY ("tenant_id", "created_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_permanent_alerts"
    ADD CONSTRAINT "crm_permanent_alerts_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_permanent_alerts"
    ADD CONSTRAINT "crm_permanent_alerts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_permanent_alerts"
    ADD CONSTRAINT "crm_permanent_alerts_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_pricing_rules"
    ADD CONSTRAINT "crm_pricing_rules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_pricing_rules"
    ADD CONSTRAINT "crm_pricing_rules_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_pricing_rules"
    ADD CONSTRAINT "crm_pricing_rules_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_pricing_rules"
    ADD CONSTRAINT "crm_pricing_rules_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_appointment_id_fkey" FOREIGN KEY ("appointment_id") REFERENCES "public"."crm_appointments"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."crm_customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_pet_id_fkey" FOREIGN KEY ("pet_id") REFERENCES "public"."crm_pets"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_recommended_by_fkey" FOREIGN KEY ("recommended_by") REFERENCES "public"."crm_staff"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_product_recommendations"
    ADD CONSTRAINT "crm_product_recommendations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."crm_product_recommendations" ADD CONSTRAINT "crm_product_recommendations_catalog_item_id_fk" FOREIGN KEY ("catalog_item_id") REFERENCES public."commerce_catalog_items"(id);

ALTER TABLE ONLY "public"."crm_rebooking_recommendations"
    ADD CONSTRAINT "crm_rebooking_recommendations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_rebooking_recommendations"
    ADD CONSTRAINT "crm_rebooking_recommendations_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_rebooking_recommendations"
    ADD CONSTRAINT "crm_rebooking_recommendations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_rebooking_recommendations"
    ADD CONSTRAINT "crm_rebooking_recommendations_tenant_id_last_appointment_i_fkey" FOREIGN KEY ("tenant_id", "last_appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_rebooking_recommendations"
    ADD CONSTRAINT "crm_rebooking_recommendations_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_rebooking_recommendations"
    ADD CONSTRAINT "crm_rebooking_recommendations_tenant_id_recommended_servic_fkey" FOREIGN KEY ("tenant_id", "recommended_service_id") REFERENCES "public"."crm_services"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_search_index"
    ADD CONSTRAINT "crm_search_index_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_search_index"
    ADD CONSTRAINT "crm_search_index_tenant_id_entity_type_entity_id_key" UNIQUE ("tenant_id", "entity_type", "entity_id");

ALTER TABLE ONLY "public"."crm_search_index"
    ADD CONSTRAINT "crm_search_index_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_location_availability"
    ADD CONSTRAINT "crm_service_location_availability_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_service_location_availability"
    ADD CONSTRAINT "crm_service_location_availability_service_id_location_id_key" UNIQUE ("service_id", "location_id");

ALTER TABLE ONLY "public"."crm_service_location_availability"
    ADD CONSTRAINT "crm_service_location_availability_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_location_availability"
    ADD CONSTRAINT "crm_service_location_availability_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."crm_locations"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_location_availability"
    ADD CONSTRAINT "crm_service_location_availability_tenant_id_service_id_fkey" FOREIGN KEY ("tenant_id", "service_id") REFERENCES "public"."crm_services"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_package_items"
    ADD CONSTRAINT "crm_service_package_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_service_package_items"
    ADD CONSTRAINT "crm_service_package_items_tenant_id_package_id_service_id_key" UNIQUE ("tenant_id", "package_id", "service_id");

ALTER TABLE ONLY "public"."crm_service_package_items"
    ADD CONSTRAINT "crm_service_package_items_package_id_fkey" FOREIGN KEY ("package_id") REFERENCES "public"."crm_service_packages"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_package_items"
    ADD CONSTRAINT "crm_service_package_items_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."crm_services"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_package_items"
    ADD CONSTRAINT "crm_service_package_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_service_packages"
    ADD CONSTRAINT "crm_service_packages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_service_packages"
    ADD CONSTRAINT "crm_service_packages_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_service_packages"
    ADD CONSTRAINT "crm_service_packages_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."crm_service_packages"
    ADD CONSTRAINT "crm_service_packages_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_services"
    ADD CONSTRAINT "crm_services_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_services"
    ADD CONSTRAINT "crm_services_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."crm_services"
    ADD CONSTRAINT "crm_services_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_services"
    ADD CONSTRAINT "crm_services_parent_service_id_fkey" FOREIGN KEY ("parent_service_id") REFERENCES "public"."crm_services"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_services"
    ADD CONSTRAINT "crm_services_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_settings"
    ADD CONSTRAINT "crm_settings_pkey" PRIMARY KEY ("tenant_id");

ALTER TABLE ONLY "public"."crm_settings"
    ADD CONSTRAINT "crm_settings_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_shift_templates"
    ADD CONSTRAINT "crm_shift_templates_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_shift_templates"
    ADD CONSTRAINT "crm_shift_templates_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_shift_templates"
    ADD CONSTRAINT "crm_shift_templates_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_shift_templates"
    ADD CONSTRAINT "crm_shift_templates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff"
    ADD CONSTRAINT "crm_staff_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff"
    ADD CONSTRAINT "crm_staff_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff"
    ADD CONSTRAINT "crm_staff_tenant_id_user_id_key" UNIQUE ("tenant_id", "user_id");

ALTER TABLE ONLY "public"."crm_staff"
    ADD CONSTRAINT "crm_staff_tenant_id_default_location_id_fkey" FOREIGN KEY ("tenant_id", "default_location_id") REFERENCES "public"."crm_locations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff"
    ADD CONSTRAINT "crm_staff_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_availability"
    ADD CONSTRAINT "crm_staff_availability_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_availability"
    ADD CONSTRAINT "crm_staff_availability_tenant_id_staff_id_day_of_week_avail_key" UNIQUE ("tenant_id", "staff_id", "day_of_week", "available_from", "effective_from");

ALTER TABLE ONLY "public"."crm_staff_availability"
    ADD CONSTRAINT "crm_staff_availability_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_availability"
    ADD CONSTRAINT "crm_staff_availability_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_availability"
    ADD CONSTRAINT "crm_staff_availability_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_commission_assignments"
    ADD CONSTRAINT "crm_staff_commission_assignme_tenant_id_staff_id_plan_id_ef_key" UNIQUE ("tenant_id", "staff_id", "plan_id", "effective_from");

ALTER TABLE ONLY "public"."crm_staff_commission_assignments"
    ADD CONSTRAINT "crm_staff_commission_assignments_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_commission_assignments"
    ADD CONSTRAINT "crm_staff_commission_assignments_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."crm_commission_plans"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."crm_staff_commission_assignments"
    ADD CONSTRAINT "crm_staff_commission_assignments_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_commission_assignments"
    ADD CONSTRAINT "crm_staff_commission_assignments_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_documents"
    ADD CONSTRAINT "crm_staff_documents_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_documents"
    ADD CONSTRAINT "crm_staff_documents_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff_documents"
    ADD CONSTRAINT "crm_staff_documents_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_documents"
    ADD CONSTRAINT "crm_staff_documents_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_tenant_id_created_by_fkey" FOREIGN KEY ("tenant_id", "created_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_incident_reports"
    ADD CONSTRAINT "crm_staff_incident_reports_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_performance_notes"
    ADD CONSTRAINT "crm_staff_performance_notes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_performance_notes"
    ADD CONSTRAINT "crm_staff_performance_notes_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff_performance_notes"
    ADD CONSTRAINT "crm_staff_performance_notes_tenant_id_created_by_fkey" FOREIGN KEY ("tenant_id", "created_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_performance_notes"
    ADD CONSTRAINT "crm_staff_performance_notes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_performance_notes"
    ADD CONSTRAINT "crm_staff_performance_notes_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_no_overlap" EXCLUDE USING "gist" ("tenant_id" WITH =, "staff_id" WITH =, "tstzrange"("starts_at", "ends_at") WITH &&) WHERE (("status" = ANY (ARRAY['scheduled'::"text", 'published'::"text", 'confirmed'::"text", 'in_progress'::"text"])));

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."crm_locations"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_shift_template_id_fkey" FOREIGN KEY ("shift_template_id") REFERENCES "public"."crm_shift_templates"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_swap_approved_by_fkey" FOREIGN KEY ("swap_approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_swap_requested_by_fkey" FOREIGN KEY ("swap_requested_by") REFERENCES "public"."crm_staff"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_staff_shifts"
    ADD CONSTRAINT "crm_staff_shifts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_time_clock_entries"
    ADD CONSTRAINT "crm_staff_time_clock_entries_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_time_clock_entries"
    ADD CONSTRAINT "crm_staff_time_clock_entries_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff_time_clock_entries"
    ADD CONSTRAINT "crm_staff_time_clock_entries_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_time_clock_entries"
    ADD CONSTRAINT "crm_staff_time_clock_entries_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_training_records"
    ADD CONSTRAINT "crm_staff_training_records_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_staff_training_records"
    ADD CONSTRAINT "crm_staff_training_records_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_staff_training_records"
    ADD CONSTRAINT "crm_staff_training_records_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_staff_training_records"
    ADD CONSTRAINT "crm_staff_training_records_tenant_id_staff_id_fkey" FOREIGN KEY ("tenant_id", "staff_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_surcharges"
    ADD CONSTRAINT "crm_surcharges_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_surcharges"
    ADD CONSTRAINT "crm_surcharges_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."crm_surcharges"
    ADD CONSTRAINT "crm_surcharges_applies_to_service_id_fkey" FOREIGN KEY ("applies_to_service_id") REFERENCES "public"."crm_services"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_surcharges"
    ADD CONSTRAINT "crm_surcharges_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_time_off_requests"
    ADD CONSTRAINT "crm_time_off_requests_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_time_off_requests"
    ADD CONSTRAINT "crm_time_off_requests_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."crm_time_off_requests"
    ADD CONSTRAINT "crm_time_off_requests_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_time_off_requests"
    ADD CONSTRAINT "crm_time_off_requests_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."crm_staff"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_time_off_requests"
    ADD CONSTRAINT "crm_time_off_requests_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."crm_locations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_tenant_id_pet_id_fkey" FOREIGN KEY ("tenant_id", "pet_id") REFERENCES "public"."crm_pets"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_tenant_id_preferred_groomer_id_fkey" FOREIGN KEY ("tenant_id", "preferred_groomer_id") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."crm_waitlist"
    ADD CONSTRAINT "crm_waitlist_tenant_id_service_id_fkey" FOREIGN KEY ("tenant_id", "service_id") REFERENCES "public"."crm_services"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."currencies"
    ADD CONSTRAINT "currencies_pkey" PRIMARY KEY ("code");

ALTER TABLE public."customer_ai_disclosure_acks" ADD CONSTRAINT "customer_ai_disclosure_acks_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."customer_memberships"
    ADD CONSTRAINT "customer_memberships_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."customer_memberships"
    ADD CONSTRAINT "customer_memberships_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."customer_memberships"
    ADD CONSTRAINT "customer_memberships_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."membership_plans"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."customer_memberships"
    ADD CONSTRAINT "customer_memberships_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."customer_notifications"
    ADD CONSTRAINT "customer_notifications_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."customer_statements"
    ADD CONSTRAINT "customer_statements_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."customer_statements"
    ADD CONSTRAINT "customer_statements_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."customer_statements"
    ADD CONSTRAINT "customer_statements_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."customers"
    ADD CONSTRAINT "customers_email_key" UNIQUE ("email");

ALTER TABLE ONLY "public"."customers"
    ADD CONSTRAINT "customers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."customers"
    ADD CONSTRAINT "customers_ap_account_id_fkey" FOREIGN KEY ("ap_account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."customers"
    ADD CONSTRAINT "customers_ar_account_id_fkey" FOREIGN KEY ("ar_account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."customers"
    ADD CONSTRAINT "customers_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."customers"
    ADD CONSTRAINT "customers_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."email_messages"
    ADD CONSTRAINT "email_messages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."email_messages"
    ADD CONSTRAINT "email_messages_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public."employee_notifications" ADD CONSTRAINT "employee_notifications_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE ONLY "public"."erp_audit_log"
    ADD CONSTRAINT "erp_audit_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_audit_log"
    ADD CONSTRAINT "erp_audit_log_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_audit_log"
    ADD CONSTRAINT "erp_audit_log_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_carriers"
    ADD CONSTRAINT "erp_carriers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_carriers"
    ADD CONSTRAINT "erp_carriers_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."erp_carriers"
    ADD CONSTRAINT "erp_carriers_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_carriers"
    ADD CONSTRAINT "erp_carriers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_document_sequences"
    ADD CONSTRAINT "erp_document_sequences_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_document_sequences"
    ADD CONSTRAINT "erp_document_sequences_tenant_id_document_type_key" UNIQUE ("tenant_id", "document_type");

ALTER TABLE ONLY "public"."erp_document_sequences"
    ADD CONSTRAINT "erp_document_sequences_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_tenant_id_lot_id_fkey" FOREIGN KEY ("tenant_id", "lot_id") REFERENCES "public"."erp_inventory_lots"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_tenant_id_purchase_order_line_id_fkey" FOREIGN KEY ("tenant_id", "purchase_order_line_id") REFERENCES "public"."erp_purchase_order_lines"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_tenant_id_receipt_id_fkey" FOREIGN KEY ("tenant_id", "receipt_id") REFERENCES "public"."erp_goods_receipts"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_goods_receipt_lines"
    ADD CONSTRAINT "erp_goods_receipt_lines_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_tenant_id_receipt_number_key" UNIQUE ("tenant_id", "receipt_number");

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_received_by_fkey" FOREIGN KEY ("received_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_tenant_id_purchase_order_id_fkey" FOREIGN KEY ("tenant_id", "purchase_order_id") REFERENCES "public"."erp_purchase_orders"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_goods_receipts"
    ADD CONSTRAINT "erp_goods_receipts_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_idempotency_keys"
    ADD CONSTRAINT "erp_idempotency_keys_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_idempotency_keys"
    ADD CONSTRAINT "erp_idempotency_keys_tenant_id_idempotency_key_operation_key" UNIQUE ("tenant_id", "idempotency_key", "operation");

ALTER TABLE ONLY "public"."erp_idempotency_keys"
    ADD CONSTRAINT "erp_idempotency_keys_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_cost_layers"
    ADD CONSTRAINT "erp_inventory_cost_layers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_cost_layers"
    ADD CONSTRAINT "erp_inventory_cost_layers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_cost_layers"
    ADD CONSTRAINT "erp_inventory_cost_layers_tenant_id_lot_id_fkey" FOREIGN KEY ("tenant_id", "lot_id") REFERENCES "public"."erp_inventory_lots"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_cost_layers"
    ADD CONSTRAINT "erp_inventory_cost_layers_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_cost_layers"
    ADD CONSTRAINT "erp_inventory_cost_layers_tenant_id_source_movement_id_fkey" FOREIGN KEY ("tenant_id", "source_movement_id") REFERENCES "public"."erp_inventory_movements"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_cost_layers"
    ADD CONSTRAINT "erp_inventory_cost_layers_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_count_lines"
    ADD CONSTRAINT "erp_inventory_count_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_count_lines"
    ADD CONSTRAINT "erp_inventory_count_lines_counted_by_fkey" FOREIGN KEY ("counted_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_count_lines"
    ADD CONSTRAINT "erp_inventory_count_lines_tenant_id_count_session_id_fkey" FOREIGN KEY ("tenant_id", "count_session_id") REFERENCES "public"."erp_inventory_count_sessions"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_count_lines"
    ADD CONSTRAINT "erp_inventory_count_lines_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_count_lines"
    ADD CONSTRAINT "erp_inventory_count_lines_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_count_lines"
    ADD CONSTRAINT "erp_inventory_count_lines_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_tenant_id_count_number_key" UNIQUE ("tenant_id", "count_number");

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_count_sessions"
    ADD CONSTRAINT "erp_inventory_count_sessions_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_reservations"
    ADD CONSTRAINT "erp_inventory_reservations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_reservations"
    ADD CONSTRAINT "erp_inventory_reservations_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_reservations"
    ADD CONSTRAINT "erp_inventory_reservations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_reservations"
    ADD CONSTRAINT "erp_inventory_reservations_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_reservations"
    ADD CONSTRAINT "erp_inventory_reservations_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_reservations"
    ADD CONSTRAINT "erp_inventory_reservations_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_tenant_id_serial_number_key" UNIQUE ("tenant_id", "serial_number");

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_tenant_id_lot_id_fkey" FOREIGN KEY ("tenant_id", "lot_id") REFERENCES "public"."erp_inventory_lots"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_serial_numbers"
    ADD CONSTRAINT "erp_inventory_serial_numbers_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_transfer_lines"
    ADD CONSTRAINT "erp_inventory_transfer_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_transfer_lines"
    ADD CONSTRAINT "erp_inventory_transfer_lines_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_transfer_lines"
    ADD CONSTRAINT "erp_inventory_transfer_lines_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_transfer_lines"
    ADD CONSTRAINT "erp_inventory_transfer_lines_tenant_id_transfer_id_fkey" FOREIGN KEY ("tenant_id", "transfer_id") REFERENCES "public"."erp_inventory_transfers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_tenant_id_transfer_number_key" UNIQUE ("tenant_id", "transfer_number");

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_tenant_id_from_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "from_warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_inventory_transfers"
    ADD CONSTRAINT "erp_inventory_transfers_tenant_id_to_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "to_warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_package_items"
    ADD CONSTRAINT "erp_package_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_package_items"
    ADD CONSTRAINT "erp_package_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_package_items"
    ADD CONSTRAINT "erp_package_items_tenant_id_fulfillment_line_id_fkey" FOREIGN KEY ("tenant_id", "fulfillment_line_id") REFERENCES "public"."erp_fulfillment_lines"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_package_items"
    ADD CONSTRAINT "erp_package_items_tenant_id_package_id_fkey" FOREIGN KEY ("tenant_id", "package_id") REFERENCES "public"."erp_packages"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_package_items"
    ADD CONSTRAINT "erp_package_items_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_packages"
    ADD CONSTRAINT "erp_packages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_packages"
    ADD CONSTRAINT "erp_packages_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_packages"
    ADD CONSTRAINT "erp_packages_tenant_id_package_number_key" UNIQUE ("tenant_id", "package_number");

ALTER TABLE ONLY "public"."erp_packages"
    ADD CONSTRAINT "erp_packages_packed_by_fkey" FOREIGN KEY ("packed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_packages"
    ADD CONSTRAINT "erp_packages_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_packages"
    ADD CONSTRAINT "erp_packages_tenant_id_fulfillment_id_fkey" FOREIGN KEY ("tenant_id", "fulfillment_id") REFERENCES "public"."erp_fulfillment_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_pick_task_lines"
    ADD CONSTRAINT "erp_pick_task_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_pick_task_lines"
    ADD CONSTRAINT "erp_pick_task_lines_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_pick_task_lines"
    ADD CONSTRAINT "erp_pick_task_lines_tenant_id_fulfillment_line_id_fkey" FOREIGN KEY ("tenant_id", "fulfillment_line_id") REFERENCES "public"."erp_fulfillment_lines"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_pick_task_lines"
    ADD CONSTRAINT "erp_pick_task_lines_tenant_id_location_id_fkey" FOREIGN KEY ("tenant_id", "location_id") REFERENCES "public"."erp_warehouse_locations"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_pick_task_lines"
    ADD CONSTRAINT "erp_pick_task_lines_tenant_id_pick_task_id_fkey" FOREIGN KEY ("tenant_id", "pick_task_id") REFERENCES "public"."erp_pick_tasks"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_pick_task_lines"
    ADD CONSTRAINT "erp_pick_task_lines_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_assigned_to_fkey" FOREIGN KEY ("assigned_to") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_tenant_id_fulfillment_id_fkey" FOREIGN KEY ("tenant_id", "fulfillment_id") REFERENCES "public"."erp_fulfillment_orders"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_pick_tasks"
    ADD CONSTRAINT "erp_pick_tasks_tenant_id_wave_id_fkey" FOREIGN KEY ("tenant_id", "wave_id") REFERENCES "public"."erp_pick_waves"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_pick_waves"
    ADD CONSTRAINT "erp_pick_waves_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_pick_waves"
    ADD CONSTRAINT "erp_pick_waves_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_pick_waves"
    ADD CONSTRAINT "erp_pick_waves_tenant_id_wave_number_key" UNIQUE ("tenant_id", "wave_number");

ALTER TABLE ONLY "public"."erp_pick_waves"
    ADD CONSTRAINT "erp_pick_waves_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_pick_waves"
    ADD CONSTRAINT "erp_pick_waves_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_pick_waves"
    ADD CONSTRAINT "erp_pick_waves_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_product_barcodes"
    ADD CONSTRAINT "erp_product_barcodes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_product_barcodes"
    ADD CONSTRAINT "erp_product_barcodes_tenant_id_barcode_key" UNIQUE ("tenant_id", "barcode");

ALTER TABLE ONLY "public"."erp_product_barcodes"
    ADD CONSTRAINT "erp_product_barcodes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_barcodes"
    ADD CONSTRAINT "erp_product_barcodes_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_categories"
    ADD CONSTRAINT "erp_product_categories_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_product_categories"
    ADD CONSTRAINT "erp_product_categories_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."erp_product_categories"
    ADD CONSTRAINT "erp_product_categories_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_product_categories"
    ADD CONSTRAINT "erp_product_categories_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "public"."erp_product_categories"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_product_categories"
    ADD CONSTRAINT "erp_product_categories_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_skus"
    ADD CONSTRAINT "erp_product_skus_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_product_skus"
    ADD CONSTRAINT "erp_product_skus_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_product_skus"
    ADD CONSTRAINT "erp_product_skus_tenant_id_sku_key" UNIQUE ("tenant_id", "sku");

ALTER TABLE ONLY "public"."erp_product_skus"
    ADD CONSTRAINT "erp_product_skus_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_skus"
    ADD CONSTRAINT "erp_product_skus_tenant_id_product_id_fkey" FOREIGN KEY ("tenant_id", "product_id") REFERENCES "public"."erp_products"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_skus"
    ADD CONSTRAINT "erp_product_skus_tenant_id_variant_id_fkey" FOREIGN KEY ("tenant_id", "variant_id") REFERENCES "public"."erp_product_variants"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_variants"
    ADD CONSTRAINT "erp_product_variants_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_product_variants"
    ADD CONSTRAINT "erp_product_variants_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_product_variants"
    ADD CONSTRAINT "erp_product_variants_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_product_variants"
    ADD CONSTRAINT "erp_product_variants_tenant_id_product_id_fkey" FOREIGN KEY ("tenant_id", "product_id") REFERENCES "public"."erp_products"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_products"
    ADD CONSTRAINT "erp_products_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_products"
    ADD CONSTRAINT "erp_products_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_products"
    ADD CONSTRAINT "erp_products_tenant_id_source_product_id_key" UNIQUE ("tenant_id", "source_product_id");

ALTER TABLE ONLY "public"."erp_products"
    ADD CONSTRAINT "erp_products_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "public"."erp_product_categories"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_products"
    ADD CONSTRAINT "erp_products_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_replenishment_recommendations"
    ADD CONSTRAINT "erp_replenishment_recommendations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_replenishment_recommendations"
    ADD CONSTRAINT "erp_replenishment_recommendations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_replenishment_recommendations"
    ADD CONSTRAINT "erp_replenishment_recommendations_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_replenishment_recommendations"
    ADD CONSTRAINT "erp_replenishment_recommendations_tenant_id_vendor_id_fkey" FOREIGN KEY ("tenant_id", "vendor_id") REFERENCES "public"."erp_vendors"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_replenishment_recommendations"
    ADD CONSTRAINT "erp_replenishment_recommendations_tenant_id_warehouse_id_fkey" FOREIGN KEY ("tenant_id", "warehouse_id") REFERENCES "public"."erp_warehouses"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_return_inspections"
    ADD CONSTRAINT "erp_return_inspections_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_return_inspections"
    ADD CONSTRAINT "erp_return_inspections_inspected_by_fkey" FOREIGN KEY ("inspected_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_return_inspections"
    ADD CONSTRAINT "erp_return_inspections_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_return_inspections"
    ADD CONSTRAINT "erp_return_inspections_tenant_id_return_line_id_fkey" FOREIGN KEY ("tenant_id", "return_line_id") REFERENCES "public"."erp_return_lines"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_return_inspections"
    ADD CONSTRAINT "erp_return_inspections_tenant_id_rma_id_fkey" FOREIGN KEY ("tenant_id", "rma_id") REFERENCES "public"."erp_return_authorizations"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_return_refunds"
    ADD CONSTRAINT "erp_return_refunds_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_return_refunds"
    ADD CONSTRAINT "erp_return_refunds_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_return_refunds"
    ADD CONSTRAINT "erp_return_refunds_tenant_id_rma_id_fkey" FOREIGN KEY ("tenant_id", "rma_id") REFERENCES "public"."erp_return_authorizations"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_shipping_methods"
    ADD CONSTRAINT "erp_shipping_methods_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_shipping_methods"
    ADD CONSTRAINT "erp_shipping_methods_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."erp_shipping_methods"
    ADD CONSTRAINT "erp_shipping_methods_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_shipping_methods"
    ADD CONSTRAINT "erp_shipping_methods_tenant_id_carrier_id_fkey" FOREIGN KEY ("tenant_id", "carrier_id") REFERENCES "public"."erp_carriers"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."erp_shipping_methods"
    ADD CONSTRAINT "erp_shipping_methods_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_tracking_events"
    ADD CONSTRAINT "erp_tracking_events_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_tracking_events"
    ADD CONSTRAINT "erp_tracking_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_tracking_events"
    ADD CONSTRAINT "erp_tracking_events_tenant_id_shipment_id_fkey" FOREIGN KEY ("tenant_id", "shipment_id") REFERENCES "public"."erp_shipments"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_uom_conversions"
    ADD CONSTRAINT "erp_uom_conversions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_uom_conversions"
    ADD CONSTRAINT "erp_uom_conversions_tenant_id_sku_id_from_uom_to_uom_key" UNIQUE ("tenant_id", "sku_id", "from_uom", "to_uom");

ALTER TABLE ONLY "public"."erp_uom_conversions"
    ADD CONSTRAINT "erp_uom_conversions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_uom_conversions"
    ADD CONSTRAINT "erp_uom_conversions_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_vendor_items"
    ADD CONSTRAINT "erp_vendor_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_vendor_items"
    ADD CONSTRAINT "erp_vendor_items_vendor_id_sku_id_key" UNIQUE ("vendor_id", "sku_id");

ALTER TABLE ONLY "public"."erp_vendor_items"
    ADD CONSTRAINT "erp_vendor_items_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_vendor_items"
    ADD CONSTRAINT "erp_vendor_items_tenant_id_sku_id_fkey" FOREIGN KEY ("tenant_id", "sku_id") REFERENCES "public"."erp_product_skus"("tenant_id", "id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."erp_vendor_items"
    ADD CONSTRAINT "erp_vendor_items_tenant_id_vendor_id_fkey" FOREIGN KEY ("tenant_id", "vendor_id") REFERENCES "public"."erp_vendors"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."erp_vendors"
    ADD CONSTRAINT "erp_vendors_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."erp_vendors"
    ADD CONSTRAINT "erp_vendors_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."erp_vendors"
    ADD CONSTRAINT "erp_vendors_tenant_id_vendor_number_key" UNIQUE ("tenant_id", "vendor_number");

ALTER TABLE ONLY "public"."erp_vendors"
    ADD CONSTRAINT "erp_vendors_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."estimate_items"
    ADD CONSTRAINT "estimate_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."estimate_items"
    ADD CONSTRAINT "estimate_items_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."estimate_items"
    ADD CONSTRAINT "estimate_items_estimate_id_fkey" FOREIGN KEY ("estimate_id") REFERENCES "public"."estimates"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."estimate_items"
    ADD CONSTRAINT "estimate_items_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id");

ALTER TABLE ONLY "public"."estimates"
    ADD CONSTRAINT "estimates_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."estimates"
    ADD CONSTRAINT "estimates_tenant_id_number_key" UNIQUE ("tenant_id", "number");

ALTER TABLE ONLY "public"."estimates"
    ADD CONSTRAINT "estimates_converted_invoice_id_fkey" FOREIGN KEY ("converted_invoice_id") REFERENCES "public"."invoices"("id");

ALTER TABLE ONLY "public"."estimates"
    ADD CONSTRAINT "estimates_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."estimates"
    ADD CONSTRAINT "estimates_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."estimates"
    ADD CONSTRAINT "estimates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."faqs"
    ADD CONSTRAINT "faqs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."faqs"
    ADD CONSTRAINT "faqs_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public."faqs" ADD CONSTRAINT "faqs_node_id_fk" FOREIGN KEY ("node_id") REFERENCES public."taxonomy_nodes"(id);

ALTER TABLE ONLY "public"."gallery_photos"
    ADD CONSTRAINT "gallery_photos_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."gallery_photos"
    ADD CONSTRAINT "gallery_photos_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."goods_receipt_lines"
    ADD CONSTRAINT "goods_receipt_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."goods_receipt_lines"
    ADD CONSTRAINT "goods_receipt_lines_goods_receipt_id_fkey" FOREIGN KEY ("goods_receipt_id") REFERENCES "public"."goods_receipts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."goods_receipt_lines"
    ADD CONSTRAINT "goods_receipt_lines_po_line_id_fkey" FOREIGN KEY ("po_line_id") REFERENCES "public"."purchase_order_lines"("id");

ALTER TABLE ONLY "public"."goods_receipts"
    ADD CONSTRAINT "goods_receipts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."goods_receipts"
    ADD CONSTRAINT "goods_receipts_tenant_id_receipt_number_key" UNIQUE ("tenant_id", "receipt_number");

ALTER TABLE ONLY "public"."goods_receipts"
    ADD CONSTRAINT "goods_receipts_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."locations"("id");

ALTER TABLE ONLY "public"."goods_receipts"
    ADD CONSTRAINT "goods_receipts_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "public"."purchase_orders"("id");

ALTER TABLE ONLY "public"."goods_receipts"
    ADD CONSTRAINT "goods_receipts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."invoice_items"
    ADD CONSTRAINT "invoice_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."invoice_items"
    ADD CONSTRAINT "invoice_items_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_ar_account_id_fkey" FOREIGN KEY ("ar_account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."journal_entries"
    ADD CONSTRAINT "journal_entries_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."journal_entries"
    ADD CONSTRAINT "journal_entries_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."journal_entries"
    ADD CONSTRAINT "journal_entries_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."journal_lines"
    ADD CONSTRAINT "journal_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."journal_lines"
    ADD CONSTRAINT "journal_lines_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."journal_lines"
    ADD CONSTRAINT "journal_lines_fc_currency_fkey" FOREIGN KEY ("fc_currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."journal_lines"
    ADD CONSTRAINT "journal_lines_journal_id_fkey" FOREIGN KEY ("journal_id") REFERENCES "public"."journal_entries"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."journal_lines"
    ADD CONSTRAINT "journal_lines_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."journal_lines"
    ADD CONSTRAINT "journal_lines_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'jurisdiction_rules_jurisdiction_fk') THEN
    ALTER TABLE public.jurisdiction_rules
      ADD CONSTRAINT jurisdiction_rules_jurisdiction_fk
      FOREIGN KEY (jurisdiction) REFERENCES public.state_rules(jurisdiction);
  END IF;
END $$;

ALTER TABLE ONLY "public"."location_hour_exceptions"
    ADD CONSTRAINT "location_hour_exceptions_pkey" PRIMARY KEY ("location_id", "on_date");

ALTER TABLE ONLY "public"."location_hour_exceptions"
    ADD CONSTRAINT "location_hour_exceptions_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."locations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."location_hours"
    ADD CONSTRAINT "location_hours_pkey" PRIMARY KEY ("location_id", "day_of_week");

ALTER TABLE ONLY "public"."location_hours"
    ADD CONSTRAINT "location_hours_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "public"."locations"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."locations"
    ADD CONSTRAINT "locations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."locations"
    ADD CONSTRAINT "fk_locations_seller" FOREIGN KEY ("seller_id") REFERENCES "public"."sellers"("id");

ALTER TABLE ONLY "public"."locations"
    ADD CONSTRAINT "locations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."membership_plans"
    ADD CONSTRAINT "membership_plans_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."membership_plans"
    ADD CONSTRAINT "membership_plans_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."membership_plans"
    ADD CONSTRAINT "membership_plans_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."merchandising_modules"
    ADD CONSTRAINT "merchandising_modules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."merchandising_modules"
    ADD CONSTRAINT "merchandising_modules_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."merchandising_modules"
    ADD CONSTRAINT "merchandising_modules_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."newsletter"
    ADD CONSTRAINT "newsletter_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."newsletter"
    ADD CONSTRAINT "newsletter_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."node_associations"
    ADD CONSTRAINT "node_associations_pkey" PRIMARY KEY ("source_node_id", "target_node_id");

ALTER TABLE ONLY "public"."node_associations"
    ADD CONSTRAINT "node_associations_source_node_id_fkey" FOREIGN KEY ("source_node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."node_associations"
    ADD CONSTRAINT "node_associations_target_node_id_fkey" FOREIGN KEY ("target_node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."node_filter_values"
    ADD CONSTRAINT "node_filter_values_node_filter_id_attribute_value_id_key" UNIQUE ("node_filter_id", "attribute_value_id");

ALTER TABLE ONLY "public"."node_filter_values"
    ADD CONSTRAINT "node_filter_values_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."node_filter_values"
    ADD CONSTRAINT "node_filter_values_attribute_value_id_fkey" FOREIGN KEY ("attribute_value_id") REFERENCES "public"."attribute_values"("id");

ALTER TABLE ONLY "public"."node_filter_values"
    ADD CONSTRAINT "node_filter_values_node_filter_id_fkey" FOREIGN KEY ("node_filter_id") REFERENCES "public"."node_filters"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."node_filters"
    ADD CONSTRAINT "node_filters_node_id_attribute_id_key" UNIQUE ("node_id", "attribute_id");

ALTER TABLE ONLY "public"."node_filters"
    ADD CONSTRAINT "node_filters_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."node_filters"
    ADD CONSTRAINT "node_filters_attribute_id_fkey" FOREIGN KEY ("attribute_id") REFERENCES "public"."attributes"("id");

ALTER TABLE ONLY "public"."node_filters"
    ADD CONSTRAINT "node_filters_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."oauth_states"
    ADD CONSTRAINT "oauth_states_pkey" PRIMARY KEY ("nonce");

ALTER TABLE ONLY "public"."offers"
    ADD CONSTRAINT "offers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."offers"
    ADD CONSTRAINT "offers_seller_id_variant_id_key" UNIQUE ("seller_id", "variant_id");

ALTER TABLE ONLY "public"."offers"
    ADD CONSTRAINT "offers_seller_id_fkey" FOREIGN KEY ("seller_id") REFERENCES "public"."sellers"("id");

ALTER TABLE ONLY "public"."offers"
    ADD CONSTRAINT "offers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."offers"
    ADD CONSTRAINT "offers_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE CASCADE;

ALTER TABLE public."offers" ADD CONSTRAINT "offers_variant_id_fk" FOREIGN KEY ("variant_id") REFERENCES public."erp_product_variants"(id);

ALTER TABLE public."onboarding_cases" ADD CONSTRAINT "onboarding_cases_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."onboarding_cases" ADD CONSTRAINT "onboarding_cases_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

DO $$
BEGIN
  ALTER TABLE public.order_customers
    ADD CONSTRAINT order_customers_tenant_fk
    FOREIGN KEY (tenant_id) REFERENCES public.tenants (id);
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
  ALTER TABLE public.order_customers
    ADD CONSTRAINT order_customers_auth_user_fk
    FOREIGN KEY (auth_user_id) REFERENCES auth.users (id) ON DELETE SET NULL;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

ALTER TABLE ONLY "public"."page_components"
    ADD CONSTRAINT "page_components_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."page_components"
    ADD CONSTRAINT "page_components_tenant_id_page_type_region_component_key" UNIQUE ("tenant_id", "page_type", "region", "component");

ALTER TABLE ONLY "public"."page_components"
    ADD CONSTRAINT "page_components_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."partner_application_documents" ADD CONSTRAINT "partner_application_documents_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."partner_application_documents" ADD CONSTRAINT "partner_application_documents_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."partner_application_documents" ADD CONSTRAINT "partner_application_documents_verification_task_id_fk" FOREIGN KEY ("verification_task_id") REFERENCES public."verification_tasks"(id);

ALTER TABLE public."pawzly_ai_preferences" ADD CONSTRAINT "pawzly_ai_preferences_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."pawzly_ai_preferences" ADD CONSTRAINT "pawzly_ai_preferences_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_ar_account_id_fkey" FOREIGN KEY ("ar_account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_deposit_account_id_fkey" FOREIGN KEY ("deposit_account_id") REFERENCES "public"."chart_of_accounts"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."payroll_employees"
    ADD CONSTRAINT "payroll_employees_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."payroll_employees"
    ADD CONSTRAINT "payroll_employees_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "public"."staff"("id");

ALTER TABLE ONLY "public"."payroll_employees"
    ADD CONSTRAINT "payroll_employees_tax_payable_account_id_fkey" FOREIGN KEY ("tax_payable_account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."payroll_employees"
    ADD CONSTRAINT "payroll_employees_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."payroll_employees"
    ADD CONSTRAINT "payroll_employees_wage_account_id_fkey" FOREIGN KEY ("wage_account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."payroll_run_items"
    ADD CONSTRAINT "payroll_run_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."payroll_run_items"
    ADD CONSTRAINT "payroll_run_items_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."payroll_employees"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."payroll_run_items"
    ADD CONSTRAINT "payroll_run_items_payroll_run_id_fkey" FOREIGN KEY ("payroll_run_id") REFERENCES "public"."payroll_runs"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."payroll_run_items"
    ADD CONSTRAINT "payroll_run_items_timesheet_id_fkey" FOREIGN KEY ("timesheet_id") REFERENCES "public"."payroll_timesheets"("id");

ALTER TABLE ONLY "public"."payroll_runs"
    ADD CONSTRAINT "payroll_runs_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."payroll_runs"
    ADD CONSTRAINT "payroll_runs_tenant_id_number_key" UNIQUE ("tenant_id", "number");

ALTER TABLE ONLY "public"."payroll_runs"
    ADD CONSTRAINT "payroll_runs_journal_id_fkey" FOREIGN KEY ("journal_id") REFERENCES "public"."journal_entries"("id");

ALTER TABLE ONLY "public"."payroll_runs"
    ADD CONSTRAINT "payroll_runs_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."payroll_tax_forms"
    ADD CONSTRAINT "payroll_tax_forms_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."payroll_tax_forms"
    ADD CONSTRAINT "payroll_tax_forms_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."payroll_timesheets"
    ADD CONSTRAINT "payroll_timesheets_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."payroll_timesheets"
    ADD CONSTRAINT "payroll_timesheets_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."payroll_employees"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."payroll_timesheets"
    ADD CONSTRAINT "payroll_timesheets_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."perk_ledger"
    ADD CONSTRAINT "perk_ledger_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."perk_ledger"
    ADD CONSTRAINT "perk_ledger_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public."perk_ledger" ADD CONSTRAINT "perk_ledger_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."perk_rules"
    ADD CONSTRAINT "perk_rules_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."perk_rules"
    ADD CONSTRAINT "perk_rules_tenant_id_event_key" UNIQUE ("tenant_id", "event");

ALTER TABLE ONLY "public"."perk_rules"
    ADD CONSTRAINT "perk_rules_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."platform_admin_access_log"
    ADD CONSTRAINT "platform_admin_access_log_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_admin_access_log"
    ADD CONSTRAINT "platform_admin_access_log_actor_user_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_admin_access_log"
    ADD CONSTRAINT "platform_admin_access_log_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_backups"
    ADD CONSTRAINT "platform_backups_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_backups"
    ADD CONSTRAINT "platform_backups_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."platform_backups"
    ADD CONSTRAINT "platform_backups_requested_by_fkey" FOREIGN KEY ("requested_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."platform_backups"
    ADD CONSTRAINT "platform_backups_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_links_acct_customer_id_key" UNIQUE ("acct_customer_id");

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_links_crm_customer_id_key" UNIQUE ("crm_customer_id");

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_links_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_links_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_link_tenant_id_acct_customer_id_fkey" FOREIGN KEY ("tenant_id", "acct_customer_id") REFERENCES "public"."acct_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_links_tenant_id_crm_customer_id_fkey" FOREIGN KEY ("tenant_id", "crm_customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_customer_identity_links"
    ADD CONSTRAINT "platform_customer_identity_links_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_db_contract_metadata"
    ADD CONSTRAINT "platform_db_contract_metadata_pkey" PRIMARY KEY ("table_name");

ALTER TABLE ONLY "public"."platform_feature_tree_coverage"
    ADD CONSTRAINT "platform_feature_tree_coverage_feature_path_key" UNIQUE ("feature_path");

ALTER TABLE ONLY "public"."platform_feature_tree_coverage"
    ADD CONSTRAINT "platform_feature_tree_coverage_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_integration_health_registry"
    ADD CONSTRAINT "platform_integration_health_registry_integration_code_key" UNIQUE ("integration_code");

ALTER TABLE ONLY "public"."platform_integration_health_registry"
    ADD CONSTRAINT "platform_integration_health_registry_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_integration_health_registry"
    ADD CONSTRAINT "platform_integration_health_registry_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_quick_action_registry"
    ADD CONSTRAINT "platform_qar_action_code_uniq" UNIQUE ("action_code");

ALTER TABLE ONLY "public"."platform_quick_action_registry"
    ADD CONSTRAINT "platform_quick_action_registry_action_code_key" UNIQUE ("action_code");

ALTER TABLE ONLY "public"."platform_quick_action_registry"
    ADD CONSTRAINT "platform_quick_action_registry_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_quick_links"
    ADD CONSTRAINT "platform_quick_links_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_quick_links"
    ADD CONSTRAINT "platform_quick_links_tenant_id_label_key" UNIQUE ("tenant_id", "label");

ALTER TABLE ONLY "public"."platform_quick_links"
    ADD CONSTRAINT "platform_quick_links_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."platform_quick_links"
    ADD CONSTRAINT "platform_quick_links_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_reserved_slugs"
    ADD CONSTRAINT "platform_reserved_slugs_pkey" PRIMARY KEY ("slug");

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_acct_vendor_id_key" UNIQUE ("acct_vendor_id");

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_erp_vendor_id_key" UNIQUE ("erp_vendor_id");

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_tenant_id_acct_vendor_id_fkey" FOREIGN KEY ("tenant_id", "acct_vendor_id") REFERENCES "public"."acct_vendors"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_tenant_id_erp_vendor_id_fkey" FOREIGN KEY ("tenant_id", "erp_vendor_id") REFERENCES "public"."erp_vendors"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_vendor_identity_links"
    ADD CONSTRAINT "platform_vendor_identity_links_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."platform_workflow_transition_validation"
    ADD CONSTRAINT "platform_workflow_transition__entity_type_from_status_to_st_key" UNIQUE ("entity_type", "from_status", "to_status");

ALTER TABLE ONLY "public"."platform_workflow_transition_validation"
    ADD CONSTRAINT "platform_workflow_transition_validation_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."policies"
    ADD CONSTRAINT "policies_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."policies"
    ADD CONSTRAINT "policies_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."portal_account_links"
    ADD CONSTRAINT "portal_account_links_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."portal_account_links"
    ADD CONSTRAINT "portal_account_links_provider_sub_key" UNIQUE ("provider", "provider_sub");

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_auth_user_id_key" UNIQUE ("auth_user_id");

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_customer_id_key" UNIQUE ("customer_id");

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_auth_user_id_fkey" FOREIGN KEY ("auth_user_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."portal_customer_accounts"
    ADD CONSTRAINT "portal_customer_accounts_tenant_id_invited_by_fkey" FOREIGN KEY ("tenant_id", "invited_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_token_hash_key" UNIQUE ("token_hash");

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_tenant_id_appointment_id_fkey" FOREIGN KEY ("tenant_id", "appointment_id") REFERENCES "public"."crm_appointments"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_tenant_id_customer_id_fkey" FOREIGN KEY ("tenant_id", "customer_id") REFERENCES "public"."crm_customers"("tenant_id", "id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."portal_magic_links"
    ADD CONSTRAINT "portal_magic_links_tenant_id_requested_by_fkey" FOREIGN KEY ("tenant_id", "requested_by") REFERENCES "public"."crm_staff"("tenant_id", "id") ON DELETE SET NULL;

ALTER TABLE public."pos_stock_alerts" ADD CONSTRAINT "pos_stock_alerts_sale_line_id_fk" FOREIGN KEY ("sale_line_id") REFERENCES public."commerce_sale_lines"(id);

ALTER TABLE public."pos_stock_alerts" ADD CONSTRAINT "pos_stock_alerts_sku_id_fk" FOREIGN KEY ("sku_id") REFERENCES public."erp_product_skus"(id);

ALTER TABLE ONLY "public"."pricing_packages"
    ADD CONSTRAINT "pricing_packages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."pricing_packages"
    ADD CONSTRAINT "pricing_packages_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."product_attribute_values"
    ADD CONSTRAINT "product_attribute_values_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."product_attribute_values"
    ADD CONSTRAINT "product_attribute_values_attribute_id_fkey" FOREIGN KEY ("attribute_id") REFERENCES "public"."attributes"("id");

ALTER TABLE ONLY "public"."product_attribute_values"
    ADD CONSTRAINT "product_attribute_values_attribute_value_id_fkey" FOREIGN KEY ("attribute_value_id") REFERENCES "public"."attribute_values"("id");

ALTER TABLE ONLY "public"."product_attribute_values"
    ADD CONSTRAINT "product_attribute_values_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE public."product_attribute_values" ADD CONSTRAINT "product_attribute_values_product_id_fk" FOREIGN KEY ("product_id") REFERENCES public."erp_products"(id);

ALTER TABLE ONLY "public"."product_media"
    ADD CONSTRAINT "product_media_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."product_media"
    ADD CONSTRAINT "product_media_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."product_media"
    ADD CONSTRAINT "product_media_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."product_nodes"
    ADD CONSTRAINT "product_nodes_pkey" PRIMARY KEY ("product_id", "node_id");

ALTER TABLE ONLY "public"."product_nodes"
    ADD CONSTRAINT "product_nodes_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."product_nodes"
    ADD CONSTRAINT "product_nodes_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."product_relations"
    ADD CONSTRAINT "product_relations_pkey" PRIMARY KEY ("module_id", "product_id", "related_product_id");

ALTER TABLE ONLY "public"."product_relations"
    ADD CONSTRAINT "product_relations_module_id_fkey" FOREIGN KEY ("module_id") REFERENCES "public"."merchandising_modules"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."product_relations"
    ADD CONSTRAINT "product_relations_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."product_relations"
    ADD CONSTRAINT "product_relations_related_product_id_fkey" FOREIGN KEY ("related_product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE public."product_relations" ADD CONSTRAINT "product_relations_product_id_fk" FOREIGN KEY ("product_id") REFERENCES public."erp_products"(id);

ALTER TABLE ONLY "public"."promo_redemptions"
    ADD CONSTRAINT "promo_redemptions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."promo_redemptions"
    ADD CONSTRAINT "promo_redemptions_promo_id_fkey" FOREIGN KEY ("promo_id") REFERENCES "public"."promos"("id");

ALTER TABLE ONLY "public"."promo_redemptions"
    ADD CONSTRAINT "promo_redemptions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public."promo_redemptions" ADD CONSTRAINT "promo_redemptions_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."promos"
    ADD CONSTRAINT "promos_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."promos"
    ADD CONSTRAINT "promos_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."promos"
    ADD CONSTRAINT "promos_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."purchase_order_items"
    ADD CONSTRAINT "purchase_order_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."purchase_order_items"
    ADD CONSTRAINT "purchase_order_items_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."purchase_order_items"
    ADD CONSTRAINT "purchase_order_items_inventory_item_id_fkey" FOREIGN KEY ("inventory_item_id") REFERENCES "public"."inventory_items"("id");

ALTER TABLE ONLY "public"."purchase_order_items"
    ADD CONSTRAINT "purchase_order_items_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "public"."purchase_orders"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."purchase_order_items"
    ADD CONSTRAINT "purchase_order_items_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id");

ALTER TABLE ONLY "public"."purchase_order_lines"
    ADD CONSTRAINT "purchase_order_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."purchase_order_lines"
    ADD CONSTRAINT "purchase_order_lines_purchase_order_id_line_no_key" UNIQUE ("purchase_order_id", "line_no");

ALTER TABLE ONLY "public"."purchase_order_lines"
    ADD CONSTRAINT "purchase_order_lines_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id");

ALTER TABLE ONLY "public"."purchase_order_lines"
    ADD CONSTRAINT "purchase_order_lines_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "public"."purchase_orders"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."purchase_order_lines"
    ADD CONSTRAINT "purchase_order_lines_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id");

ALTER TABLE public."purchase_order_lines" ADD CONSTRAINT "purchase_order_lines_variant_id_fk" FOREIGN KEY ("variant_id") REFERENCES public."erp_product_variants"(id);

ALTER TABLE ONLY "public"."purchase_orders"
    ADD CONSTRAINT "purchase_orders_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."purchase_orders"
    ADD CONSTRAINT "purchase_orders_tenant_id_number_key" UNIQUE ("tenant_id", "number");

ALTER TABLE ONLY "public"."purchase_orders"
    ADD CONSTRAINT "purchase_orders_converted_bill_id_fkey" FOREIGN KEY ("converted_bill_id") REFERENCES "public"."bills"("id");

ALTER TABLE ONLY "public"."purchase_orders"
    ADD CONSTRAINT "purchase_orders_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."purchase_orders"
    ADD CONSTRAINT "purchase_orders_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."purchase_orders"
    ADD CONSTRAINT "purchase_orders_vendor_id_fkey" FOREIGN KEY ("vendor_id") REFERENCES "public"."customers"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."receipt_items"
    ADD CONSTRAINT "receipt_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."receipt_items"
    ADD CONSTRAINT "receipt_items_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."receipt_items"
    ADD CONSTRAINT "receipt_items_inventory_item_id_fkey" FOREIGN KEY ("inventory_item_id") REFERENCES "public"."inventory_items"("id");

ALTER TABLE ONLY "public"."receipt_items"
    ADD CONSTRAINT "receipt_items_receipt_id_fkey" FOREIGN KEY ("receipt_id") REFERENCES "public"."receipts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."receipt_items"
    ADD CONSTRAINT "receipt_items_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_tenant_id_number_key" UNIQUE ("tenant_id", "number");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_deposit_account_id_fkey" FOREIGN KEY ("deposit_account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_journal_id_fkey" FOREIGN KEY ("journal_id") REFERENCES "public"."journal_entries"("id");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_revenue_account_id_fkey" FOREIGN KEY ("revenue_account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."receipts"
    ADD CONSTRAINT "receipts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."reconciliations"
    ADD CONSTRAINT "reconciliations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."reconciliations"
    ADD CONSTRAINT "reconciliations_bank_account_id_fkey" FOREIGN KEY ("bank_account_id") REFERENCES "public"."bank_accounts"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."reconciliations"
    ADD CONSTRAINT "reconciliations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."recurring_invoice_items"
    ADD CONSTRAINT "recurring_invoice_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."recurring_invoice_items"
    ADD CONSTRAINT "recurring_invoice_items_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."recurring_invoice_items"
    ADD CONSTRAINT "recurring_invoice_items_recurring_id_fkey" FOREIGN KEY ("recurring_id") REFERENCES "public"."recurring_invoices"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."recurring_invoice_items"
    ADD CONSTRAINT "recurring_invoice_items_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id");

ALTER TABLE ONLY "public"."recurring_invoices"
    ADD CONSTRAINT "recurring_invoices_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."recurring_invoices"
    ADD CONSTRAINT "recurring_invoices_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."recurring_invoices"
    ADD CONSTRAINT "recurring_invoices_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."recurring_invoices"
    ADD CONSTRAINT "recurring_invoices_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."related_search_page_products"
    ADD CONSTRAINT "related_search_page_products_pkey" PRIMARY KEY ("page_id", "product_id");

ALTER TABLE ONLY "public"."related_search_page_products"
    ADD CONSTRAINT "related_search_page_products_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "public"."related_search_pages"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."related_search_page_products"
    ADD CONSTRAINT "related_search_page_products_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE public."related_search_page_products" ADD CONSTRAINT "related_search_page_products_product_id_fk" FOREIGN KEY ("product_id") REFERENCES public."erp_products"(id);

ALTER TABLE ONLY "public"."related_search_pages"
    ADD CONSTRAINT "related_search_pages_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."related_search_pages"
    ADD CONSTRAINT "related_search_pages_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."related_search_pages"
    ADD CONSTRAINT "related_search_pages_target_node_id_fkey" FOREIGN KEY ("target_node_id") REFERENCES "public"."taxonomy_nodes"("id");

ALTER TABLE ONLY "public"."related_search_pages"
    ADD CONSTRAINT "related_search_pages_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "reviews_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "reviews_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "reviews_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "reviews_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."route_redirects"
    ADD CONSTRAINT "route_redirects_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."route_redirects"
    ADD CONSTRAINT "route_redirects_tenant_id_from_path_key" UNIQUE ("tenant_id", "from_path");

ALTER TABLE ONLY "public"."route_redirects"
    ADD CONSTRAINT "route_redirects_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."sales_order_items"
    ADD CONSTRAINT "sales_order_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."sales_order_items"
    ADD CONSTRAINT "sales_order_items_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "public"."chart_of_accounts"("id");

ALTER TABLE ONLY "public"."sales_order_items"
    ADD CONSTRAINT "sales_order_items_inventory_item_id_fkey" FOREIGN KEY ("inventory_item_id") REFERENCES "public"."inventory_items"("id");

ALTER TABLE ONLY "public"."sales_order_items"
    ADD CONSTRAINT "sales_order_items_sales_order_id_fkey" FOREIGN KEY ("sales_order_id") REFERENCES "public"."sales_orders"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."sales_order_items"
    ADD CONSTRAINT "sales_order_items_tax_id_fkey" FOREIGN KEY ("tax_id") REFERENCES "public"."taxes"("id");

ALTER TABLE ONLY "public"."sales_orders"
    ADD CONSTRAINT "sales_orders_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."sales_orders"
    ADD CONSTRAINT "sales_orders_tenant_id_number_key" UNIQUE ("tenant_id", "number");

ALTER TABLE ONLY "public"."sales_orders"
    ADD CONSTRAINT "sales_orders_converted_invoice_id_fkey" FOREIGN KEY ("converted_invoice_id") REFERENCES "public"."invoices"("id");

ALTER TABLE ONLY "public"."sales_orders"
    ADD CONSTRAINT "sales_orders_currency_fkey" FOREIGN KEY ("currency") REFERENCES "public"."currencies"("code");

ALTER TABLE ONLY "public"."sales_orders"
    ADD CONSTRAINT "sales_orders_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."customers"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."sales_orders"
    ADD CONSTRAINT "sales_orders_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."seller_1099k_generations" ADD CONSTRAINT "seller_1099k_generations_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."seller_ad_campaigns" ADD CONSTRAINT "seller_ad_campaigns_listing_id_fk" FOREIGN KEY ("listing_id") REFERENCES public."seller_listings"(id);

ALTER TABLE public."seller_ad_campaigns" ADD CONSTRAINT "seller_ad_campaigns_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_advertising_enrollments" ADD CONSTRAINT "seller_advertising_enrollments_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE ONLY "public"."seller_brand_authorizations"
    ADD CONSTRAINT "seller_brand_authorizations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."seller_brand_authorizations"
    ADD CONSTRAINT "seller_brand_authorizations_seller_id_brand_id_key" UNIQUE ("seller_id", "brand_id");

ALTER TABLE ONLY "public"."seller_brand_authorizations"
    ADD CONSTRAINT "seller_brand_authorizations_brand_id_fkey" FOREIGN KEY ("brand_id") REFERENCES "public"."brands"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."seller_brand_authorizations"
    ADD CONSTRAINT "seller_brand_authorizations_seller_id_fkey" FOREIGN KEY ("seller_id") REFERENCES "public"."sellers"("id") ON DELETE CASCADE;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'seller_brand_authorizations_proof_type_check'
  ) THEN
    ALTER TABLE public.seller_brand_authorizations
      ADD CONSTRAINT seller_brand_authorizations_proof_type_check
      CHECK (proof_type IS NULL OR proof_type IN ('invoice', 'loa'));
  END IF;
END $$;

ALTER TABLE ONLY "public"."seller_category_approvals"
    ADD CONSTRAINT "seller_category_approvals_pkey" PRIMARY KEY ("seller_id", "node_id");

ALTER TABLE ONLY "public"."seller_category_approvals"
    ADD CONSTRAINT "seller_category_approvals_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."seller_category_approvals"
    ADD CONSTRAINT "seller_category_approvals_seller_id_fkey" FOREIGN KEY ("seller_id") REFERENCES "public"."sellers"("id") ON DELETE CASCADE;

ALTER TABLE public."seller_customer_messages" ADD CONSTRAINT "seller_customer_messages_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_customer_notes" ADD CONSTRAINT "seller_customer_notes_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_data_processing" ADD CONSTRAINT "seller_data_processing_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_dpa_acceptances" ADD CONSTRAINT "seller_dpa_acceptances_policy_id_fk" FOREIGN KEY ("policy_id") REFERENCES public."seller_policies"(id);

ALTER TABLE public."seller_dpa_acceptances" ADD CONSTRAINT "seller_dpa_acceptances_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_inventory_settings" ADD CONSTRAINT "seller_inventory_settings_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."seller_inventory_settings" ADD CONSTRAINT "seller_inventory_settings_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_live_promotions" ADD CONSTRAINT "seller_live_promotions_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_live_streams" ADD CONSTRAINT "seller_live_streams_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_login_activity" ADD CONSTRAINT "seller_login_activity_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_performance_alerts" ADD CONSTRAINT "seller_performance_alerts_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."seller_performance_alerts" ADD CONSTRAINT "seller_performance_alerts_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_policy_enforcement" ADD CONSTRAINT "seller_policy_enforcement_policy_id_fk" FOREIGN KEY ("policy_id") REFERENCES public."seller_policies"(id);

ALTER TABLE public."seller_policy_enforcement" ADD CONSTRAINT "seller_policy_enforcement_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."seller_policy_enforcement" ADD CONSTRAINT "seller_policy_enforcement_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_policy_enforcement" ADD CONSTRAINT "seller_policy_enforcement_violation_id_fk" FOREIGN KEY ("violation_id") REFERENCES public."seller_violations"(id);

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'srp_seller_fk') THEN
    ALTER TABLE public.seller_remediation_plans
      ADD CONSTRAINT srp_seller_fk FOREIGN KEY (seller_id) REFERENCES public.sellers(id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'srp_tenant_fk') THEN
    ALTER TABLE public.seller_remediation_plans
      ADD CONSTRAINT srp_tenant_fk FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'srp_violation_fk') THEN
    ALTER TABLE public.seller_remediation_plans
      ADD CONSTRAINT srp_violation_fk FOREIGN KEY (violation_id) REFERENCES public.seller_violations(id);
  END IF;
END $$;

ALTER TABLE public."seller_sales_rewards" ADD CONSTRAINT "seller_sales_rewards_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_social_posts" ADD CONSTRAINT "seller_social_posts_listing_id_fk" FOREIGN KEY ("listing_id") REFERENCES public."seller_listings"(id);

ALTER TABLE public."seller_social_posts" ADD CONSTRAINT "seller_social_posts_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_solution_providers" ADD CONSTRAINT "seller_solution_providers_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_stripe_accounts" ADD CONSTRAINT "seller_stripe_accounts_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."seller_stripe_accounts" ADD CONSTRAINT "seller_stripe_accounts_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_webhook_deliveries" ADD CONSTRAINT "seller_webhook_deliveries_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."seller_webhooks" ADD CONSTRAINT "seller_webhooks_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE ONLY "public"."sellers"
    ADD CONSTRAINT "sellers_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."sellers"
    ADD CONSTRAINT "sellers_tenant_id_slug_key" UNIQUE ("tenant_id", "slug");

ALTER TABLE ONLY "public"."sellers"
    ADD CONSTRAINT "sellers_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public.sellers ADD CONSTRAINT sellers_seller_type_check
  CHECK (seller_type = ANY (ARRAY[
    'first_party', 'manufacturer_brand', 'supplier', 'reseller', 'drop_shipper'
  ]));

ALTER TABLE public.sellers ADD CONSTRAINT sellers_seller_type_check
  CHECK (seller_type = ANY (ARRAY[
    'first_party', 'manufacturer_brand', 'supplier', 'reseller', 'drop_shipper',
    'individual_seller', 'business_seller'
  ]));

ALTER TABLE ONLY "public"."seo_overrides"
    ADD CONSTRAINT "seo_overrides_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."seo_overrides"
    ADD CONSTRAINT "seo_overrides_tenant_id_entity_type_entity_id_key" UNIQUE ("tenant_id", "entity_type", "entity_id");

ALTER TABLE ONLY "public"."seo_overrides"
    ADD CONSTRAINT "seo_overrides_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."seo_templates"
    ADD CONSTRAINT "seo_templates_pkey" PRIMARY KEY ("tenant_id", "page_type");

ALTER TABLE ONLY "public"."seo_templates"
    ADD CONSTRAINT "seo_templates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."service_items"
    ADD CONSTRAINT "service_items_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."service_items"
    ADD CONSTRAINT "service_items_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."service_pricing"
    ADD CONSTRAINT "service_pricing_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."service_pricing"
    ADD CONSTRAINT "service_pricing_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."services"
    ADD CONSTRAINT "services_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."services"
    ADD CONSTRAINT "services_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE public."social_data_deletion_requests" ADD CONSTRAINT "social_data_deletion_requests_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."social_data_deletion_requests" ADD CONSTRAINT "social_data_deletion_requests_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_media_assets" ADD CONSTRAINT "social_media_assets_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_oauth_states" ADD CONSTRAINT "social_oauth_states_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."social_oauth_states" ADD CONSTRAINT "social_oauth_states_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_oauth_states" ADD CONSTRAINT "social_oauth_states_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE public."social_oauth_tokens" ADD CONSTRAINT "social_oauth_tokens_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_outbox_events" ADD CONSTRAINT "social_outbox_events_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."social_outbox_events" ADD CONSTRAINT "social_outbox_events_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_post_media" ADD CONSTRAINT "social_post_media_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_post_series" ADD CONSTRAINT "social_post_series_author_id_fk" FOREIGN KEY ("author_id") REFERENCES auth."users"(id);

ALTER TABLE public."social_post_series" ADD CONSTRAINT "social_post_series_listing_id_fk" FOREIGN KEY ("listing_id") REFERENCES public."seller_listings"(id);

ALTER TABLE public."social_post_series" ADD CONSTRAINT "social_post_series_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_post_targets" ADD CONSTRAINT "social_post_targets_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_publish_attempts" ADD CONSTRAINT "social_publish_attempts_seller_id_fk" FOREIGN KEY ("seller_id") REFERENCES public."sellers"(id);

ALTER TABLE public."social_publish_attempts" ADD CONSTRAINT "social_publish_attempts_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."social_schedule_slots" ADD CONSTRAINT "social_schedule_slots_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE ONLY "public"."sources"
    ADD CONSTRAINT "sources_name_key" UNIQUE ("name");

ALTER TABLE ONLY "public"."sources"
    ADD CONSTRAINT "sources_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."staff"
    ADD CONSTRAINT "staff_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."staff"
    ADD CONSTRAINT "staff_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."stg_feed"
    ADD CONSTRAINT "stg_feed_supplier_source_product_id_source_variant_id_key" UNIQUE ("supplier", "source_product_id", "source_variant_id");

ALTER TABLE public."stripe_pending_charges" ADD CONSTRAINT "stripe_pending_charges_sale_id_fk" FOREIGN KEY ("sale_id") REFERENCES public."commerce_sales"(id);

ALTER TABLE ONLY "public"."subscription_plans"
    ADD CONSTRAINT "subscription_plans_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."subscriptions"
    ADD CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."subscriptions"
    ADD CONSTRAINT "subscriptions_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "public"."subscription_plans"("id");

ALTER TABLE public."subscriptions" ADD CONSTRAINT "subscriptions_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."supplier_category_mapping"
    ADD CONSTRAINT "supplier_category_mapping_pkey" PRIMARY KEY ("supplier", "lookup_key");

ALTER TABLE ONLY "public"."supply_service_map"
    ADD CONSTRAINT "supply_service_map_pkey" PRIMARY KEY ("node_id", "service_id");

ALTER TABLE ONLY "public"."supply_service_map"
    ADD CONSTRAINT "supply_service_map_node_id_fkey" FOREIGN KEY ("node_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."supply_service_map"
    ADD CONSTRAINT "supply_service_map_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "public"."grooming_services"("id") ON DELETE CASCADE;

ALTER TABLE public."support_automations" ADD CONSTRAINT "support_automations_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_business_hours" ADD CONSTRAINT "support_business_hours_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_contact_notes" ADD CONSTRAINT "support_contact_notes_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_contact_orgs" ADD CONSTRAINT "support_contact_orgs_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_drafts" ADD CONSTRAINT "support_drafts_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_holidays" ADD CONSTRAINT "support_holidays_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public.support_links
  ADD CONSTRAINT support_links_ticket_tenant_fk
  FOREIGN KEY (tenant_id, ticket_id)
  REFERENCES public.support_tickets (tenant_id, id) ON DELETE CASCADE;

ALTER TABLE public."support_notification_prefs" ADD CONSTRAINT "support_notification_prefs_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public.support_report_daily
  ADD CONSTRAINT support_report_daily_grain_check
  CHECK (grain IN ('total','team','category','team_category','channel'));

ALTER TABLE public.support_report_daily
  ADD CONSTRAINT support_report_daily_check
  CHECK ((grain = 'total'         AND team_id IS NULL     AND category IS NULL     AND channel IS NULL)
      OR (grain = 'team'          AND team_id IS NOT NULL AND category IS NULL     AND channel IS NULL)
      OR (grain = 'category'      AND team_id IS NULL     AND category IS NOT NULL AND channel IS NULL)
      OR (grain = 'team_category' AND team_id IS NOT NULL AND category IS NOT NULL AND channel IS NULL)
      OR (grain = 'channel'       AND team_id IS NULL     AND category IS NULL     AND channel IS NOT NULL));

ALTER TABLE public."support_report_daily" ADD CONSTRAINT "support_report_daily_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_routing_rules" ADD CONSTRAINT "support_routing_rules_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_signatures" ADD CONSTRAINT "support_signatures_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_staff_skills" ADD CONSTRAINT "support_staff_skills_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_templates" ADD CONSTRAINT "support_templates_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."support_webhook_deliveries" ADD CONSTRAINT "support_webhook_deliveries_ticket_id_fk" FOREIGN KEY ("ticket_id") REFERENCES public."support_tickets"(id);

ALTER TABLE public."sync_jobs" ADD CONSTRAINT "sync_jobs_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE ONLY "public"."tags"
    ADD CONSTRAINT "tags_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."tags"
    ADD CONSTRAINT "tags_tenant_id_name_key" UNIQUE ("tenant_id", "name");

ALTER TABLE ONLY "public"."tags"
    ADD CONSTRAINT "tags_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."taxes"
    ADD CONSTRAINT "taxes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."taxes"
    ADD CONSTRAINT "taxes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."taxonomy_nodes"
    ADD CONSTRAINT "taxonomy_nodes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."taxonomy_nodes"
    ADD CONSTRAINT "taxonomy_nodes_tenant_id_path_key" UNIQUE ("tenant_id", "path");

ALTER TABLE ONLY "public"."taxonomy_nodes"
    ADD CONSTRAINT "taxonomy_nodes_animal_id_fkey" FOREIGN KEY ("animal_id") REFERENCES "public"."taxonomy_nodes"("id");

ALTER TABLE ONLY "public"."taxonomy_nodes"
    ADD CONSTRAINT "taxonomy_nodes_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "public"."taxonomy_nodes"("id") ON DELETE RESTRICT;

ALTER TABLE ONLY "public"."taxonomy_nodes"
    ADD CONSTRAINT "taxonomy_nodes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."tenant_locations"
    ADD CONSTRAINT "tenant_locations_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."tenant_locations"
    ADD CONSTRAINT "tenant_locations_tenant_id_id_key" UNIQUE ("tenant_id", "id");

ALTER TABLE ONLY "public"."tenant_locations"
    ADD CONSTRAINT "tenant_locations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."tenant_memberships"
    ADD CONSTRAINT "tenant_memberships_pkey" PRIMARY KEY ("tenant_id", "user_id");

ALTER TABLE ONLY "public"."tenant_memberships"
    ADD CONSTRAINT "tenant_memberships_invited_by_fkey" FOREIGN KEY ("invited_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."tenant_memberships"
    ADD CONSTRAINT "tenant_memberships_mfa_reset_by_fkey" FOREIGN KEY ("mfa_reset_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;

ALTER TABLE ONLY "public"."tenant_memberships"
    ADD CONSTRAINT "tenant_memberships_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."tenant_memberships"
    ADD CONSTRAINT "tenant_memberships_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."testimonials"
    ADD CONSTRAINT "testimonials_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."testimonials"
    ADD CONSTRAINT "testimonials_tenant_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id");

ALTER TABLE ONLY "public"."transaction_tags"
    ADD CONSTRAINT "transaction_tags_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."transaction_tags"
    ADD CONSTRAINT "transaction_tags_tag_id_source_source_id_key" UNIQUE ("tag_id", "source", "source_id");

ALTER TABLE ONLY "public"."transaction_tags"
    ADD CONSTRAINT "transaction_tags_tag_id_fkey" FOREIGN KEY ("tag_id") REFERENCES "public"."tags"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."transaction_tags"
    ADD CONSTRAINT "transaction_tags_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE public."user_notifications" ADD CONSTRAINT "user_notifications_tenant_id_fk" FOREIGN KEY ("tenant_id") REFERENCES public."tenants"(id);

ALTER TABLE public."user_notifications" ADD CONSTRAINT "user_notifications_user_id_fk" FOREIGN KEY ("user_id") REFERENCES auth."users"(id);

ALTER TABLE ONLY "public"."variant_axis_values"
    ADD CONSTRAINT "variant_axis_values_pkey" PRIMARY KEY ("variant_id", "attribute_value_id");

ALTER TABLE ONLY "public"."variant_axis_values"
    ADD CONSTRAINT "variant_axis_values_attribute_value_id_fkey" FOREIGN KEY ("attribute_value_id") REFERENCES "public"."attribute_values"("id");

ALTER TABLE ONLY "public"."variant_axis_values"
    ADD CONSTRAINT "variant_axis_values_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE CASCADE;

ALTER TABLE public."variant_axis_values" ADD CONSTRAINT "variant_axis_values_variant_id_fk" FOREIGN KEY ("variant_id") REFERENCES public."erp_product_variants"(id);

ALTER TABLE ONLY "public"."vendor_invoice_lines"
    ADD CONSTRAINT "vendor_invoice_lines_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."vendor_invoice_lines"
    ADD CONSTRAINT "vendor_invoice_lines_po_line_id_fkey" FOREIGN KEY ("po_line_id") REFERENCES "public"."purchase_order_lines"("id");

ALTER TABLE ONLY "public"."vendor_invoice_lines"
    ADD CONSTRAINT "vendor_invoice_lines_vendor_invoice_id_fkey" FOREIGN KEY ("vendor_invoice_id") REFERENCES "public"."vendor_invoices"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."vendor_invoices"
    ADD CONSTRAINT "vendor_invoices_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."vendor_invoices"
    ADD CONSTRAINT "vendor_invoices_vendor_id_invoice_number_key" UNIQUE ("vendor_id", "invoice_number");

ALTER TABLE ONLY "public"."vendor_invoices"
    ADD CONSTRAINT "vendor_invoices_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "public"."purchase_orders"("id");

ALTER TABLE ONLY "public"."vendor_invoices"
    ADD CONSTRAINT "vendor_invoices_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."vendor_invoices"
    ADD CONSTRAINT "vendor_invoices_vendor_id_fkey" FOREIGN KEY ("vendor_id") REFERENCES "public"."vendors"("id");

ALTER TABLE ONLY "public"."vendors"
    ADD CONSTRAINT "vendors_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."vendors"
    ADD CONSTRAINT "vendors_tenant_id_code_key" UNIQUE ("tenant_id", "code");

ALTER TABLE ONLY "public"."vendors"
    ADD CONSTRAINT "vendors_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE CASCADE;

CREATE TRIGGER ai_intent_events_append_only
  BEFORE UPDATE OR DELETE ON public.ai_intent_events
  FOR EACH ROW EXECUTE FUNCTION public.ai_intent_events_no_mutation();

CREATE TRIGGER m4_bookings_insert_trg INSTEAD OF INSERT ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.m4_bookings_insert();

CREATE TRIGGER m4_bookings_update_trg INSTEAD OF UPDATE ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.m4_bookings_update();

CREATE TRIGGER m4_bookings_delete_trg INSTEAD OF DELETE ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.m4_bookings_delete();

CREATE TRIGGER trg_cci_taxonomy_sync
  AFTER INSERT OR UPDATE OF metadata, active, sellable, ecommerce_enabled OR DELETE
  ON public.commerce_catalog_items
  FOR EACH ROW EXECUTE FUNCTION public.sync_catalog_item_taxonomy();

CREATE TRIGGER trg_outbox_order_placed
  AFTER INSERT ON public.commerce_orders
  FOR EACH ROW EXECUTE FUNCTION public.outbox_emit();

CREATE TRIGGER trg_outbox_order_lifecycle
  AFTER UPDATE OF status ON public.commerce_orders
  FOR EACH ROW EXECUTE FUNCTION public.outbox_emit_lifecycle();

CREATE TRIGGER trg_outbox_payment_captured
  AFTER INSERT OR UPDATE OF status ON public.commerce_payments
  FOR EACH ROW EXECUTE FUNCTION public.outbox_emit();

CREATE TRIGGER trg_fulfillment_package_lines_quantity_guard
  BEFORE INSERT OR UPDATE ON public.fulfillment_package_lines
  FOR EACH ROW EXECUTE FUNCTION public.fulfillment_package_lines_quantity_guard();

CREATE TRIGGER pawzly_bump_session_trg AFTER INSERT ON pawzly_chat_messages
  FOR EACH ROW EXECUTE FUNCTION pawzly_bump_session();

CREATE TRIGGER trg_outbox_seller_lifecycle
  AFTER UPDATE OF status ON public.sellers
  FOR EACH ROW EXECUTE FUNCTION public.outbox_emit_lifecycle();

CREATE INDEX "idx_fk_pub_4076129e9ae6cce9" ON "public"."acct_account_dimension_rules" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_84c848fdc49cd123" ON "public"."acct_account_dimension_rules" USING "btree" ("tenant_id", "dimension_id");

CREATE INDEX "idx_fk_pub_97fecd3211d9247c" ON "public"."acct_account_dimension_rules" USING "btree" ("tenant_id", "account_id");

CREATE INDEX "idx_fk_pub_cbc1614f390c0907" ON "public"."acct_allocation_rules" USING "btree" ("allocation_id");

CREATE INDEX "idx_fk_pub_f258cb4a451b7b5f" ON "public"."acct_allocation_rules" USING "btree" ("destination_account_id");

CREATE INDEX "idx_fk_pub_b5de11dbbddf7ea7" ON "public"."acct_allocations" USING "btree" ("tenant_id", "driver_dimension_id");

CREATE INDEX "idx_fk_pub_d5e39edd4a1648c3" ON "public"."acct_allocations" USING "btree" ("tenant_id", "source_account_id");

CREATE INDEX "idx_fk_pub_7f04301d5a7ebc43" ON "public"."acct_ap_approvals" USING "btree" ("tenant_id", "bill_id");

CREATE INDEX "idx_fk_pub_dceaaae3efc2bcf1" ON "public"."acct_ap_approvals" USING "btree" ("tenant_id", "purchase_order_id");

CREATE INDEX "idx_fk_pub_bab21bf91a73f59c" ON "public"."acct_ap_payment_applications" USING "btree" ("bill_id");

CREATE INDEX "idx_fk_pub_7c88405308cd8a95" ON "public"."acct_ap_purchase_order_lines" USING "btree" ("expense_account_id");

CREATE INDEX "idx_fk_pub_953c2dc5cf5d6a28" ON "public"."acct_ap_purchase_orders" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_b673c6031329fc61" ON "public"."acct_ap_purchase_orders" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "idx_fk_pub_b792c16347fcd9f7" ON "public"."acct_ap_purchase_orders" USING "btree" ("tenant_id", "vendor_id");

CREATE INDEX "idx_fk_pub_06c3b1b3efd0d9c4" ON "public"."acct_ar_collections_cases" USING "btree" ("tenant_id", "invoice_id");

CREATE INDEX "idx_fk_pub_d877768fca8a70dc" ON "public"."acct_ar_collections_cases" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_35d803d5c6539b80" ON "public"."acct_ar_credit_memos" USING "btree" ("tenant_id", "posted_journal_id");

CREATE INDEX "idx_fk_pub_3c294955b2220b64" ON "public"."acct_ar_credit_memos" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_5dd70d29f2df9262" ON "public"."acct_ar_credit_memos" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_0b28cce8e36bf31d" ON "public"."acct_ar_receipt_applications" USING "btree" ("invoice_id");

CREATE INDEX "idx_fk_pub_f0e54f2e9f7483c7" ON "public"."acct_asset_books" USING "btree" ("book_id");

CREATE INDEX "idx_fk_pub_512c8306dd9cd66a" ON "public"."acct_asset_classes" USING "btree" ("tenant_id", "accumulated_depreciation_account_id");

CREATE INDEX "idx_fk_pub_a65e7a14c621dfbb" ON "public"."acct_asset_classes" USING "btree" ("tenant_id", "depreciation_expense_account_id");

CREATE INDEX "idx_fk_pub_eb87f00562cff46b" ON "public"."acct_asset_classes" USING "btree" ("tenant_id", "asset_account_id");

CREATE INDEX "idx_fk_pub_5d36021a591523a2" ON "public"."acct_asset_depreciation_lines" USING "btree" ("run_id");

CREATE INDEX "idx_fk_pub_bd79304f54129fa1" ON "public"."acct_asset_depreciation_lines" USING "btree" ("asset_book_id");

CREATE INDEX "idx_fk_pub_0ef364bcb7b34210" ON "public"."acct_asset_depreciation_runs" USING "btree" ("tenant_id", "book_id");

CREATE INDEX "idx_fk_pub_19b34d949f7322ec" ON "public"."acct_asset_depreciation_runs" USING "btree" ("tenant_id", "journal_id");

CREATE INDEX "idx_fk_pub_7f1625b1e9d41bdf" ON "public"."acct_asset_depreciation_runs" USING "btree" ("tenant_id", "period_id");

CREATE INDEX "acct_audit_record_idx" ON "public"."acct_audit_log" USING "btree" ("tenant_id", "table_name", "record_id", "event_time" DESC);

CREATE INDEX IF NOT EXISTS "idx_acct_audit_log_actor_user_id" ON public."acct_audit_log" ("actor_user_id");

CREATE INDEX "idx_fk_pub_ea406d9c96497b3c" ON "public"."acct_bank_statements" USING "btree" ("tenant_id", "bank_account_id");

CREATE INDEX "idx_fk_pub_d9b42f659c052a9f" ON "public"."acct_book_account_mappings" USING "btree" ("tenant_id", "target_account_id");

CREATE INDEX "idx_fk_pub_dad57025dd8a15e8" ON "public"."acct_book_account_mappings" USING "btree" ("tenant_id", "target_book_id");

CREATE INDEX "idx_fk_pub_f04ea0e88961b1e0" ON "public"."acct_book_account_mappings" USING "btree" ("tenant_id", "source_account_id");

CREATE UNIQUE INDEX "acct_one_primary_book_per_entity" ON "public"."acct_books" USING "btree" ("entity_id") WHERE "is_primary";

CREATE INDEX "idx_fk_pub_750f195295ecca05" ON "public"."acct_books" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_1e6f14234c8ccfce" ON "public"."acct_budget_lines" USING "btree" ("period_id");

CREATE INDEX "idx_fk_pub_ccce4c0aae73e790" ON "public"."acct_budget_lines" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_4135f070085666da" ON "public"."acct_budget_versions" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_ba37a76cc14ba9ce" ON "public"."acct_budget_versions" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "idx_fk_pub_7f944734c5c54d7a" ON "public"."acct_close_checklists" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_87652e3c9e289d96" ON "public"."acct_close_checklists" USING "btree" ("tenant_id", "period_id");

CREATE INDEX "idx_fk_pub_c81023eccb8c38ba" ON "public"."acct_consolidation_groups" USING "btree" ("reporting_currency");

CREATE INDEX "idx_fk_pub_e1f913b204c7eabc" ON "public"."acct_consolidation_members" USING "btree" ("entity_id");

CREATE INDEX "idx_fk_pub_18fb8b5ffb8c6571" ON "public"."acct_consolidation_runs" USING "btree" ("tenant_id", "consolidation_group_id");

CREATE INDEX "idx_fk_pub_4460f987efb66f54" ON "public"."acct_consolidation_runs" USING "btree" ("reporting_currency");

CREATE INDEX "idx_fk_pub_a6efa2f56cf1fe44" ON "public"."acct_consolidation_runs" USING "btree" ("tenant_id", "journal_id");

CREATE INDEX "idx_fk_pub_d3e24db29f29d64e" ON "public"."acct_consolidation_runs" USING "btree" ("tenant_id", "period_id");

CREATE INDEX "idx_fk_pub_f94ff7df47adb1ce" ON "public"."acct_customer_statements" USING "btree" ("customer_id");

CREATE INDEX "idx_fk_pub_14646dab9763384e" ON "public"."acct_dimension_values" USING "btree" ("tenant_id", "dimension_id");

CREATE INDEX "idx_fk_pub_226df13445cf2d60" ON "public"."acct_dimension_values" USING "btree" ("parent_value_id");

CREATE INDEX "idx_fk_pub_25318b72ae1d25a2" ON "public"."acct_dimension_values" USING "btree" ("tenant_id");

CREATE INDEX "idx_acct_employees_staff" ON "public"."acct_employees" USING "btree" ("staff_id") WHERE ("staff_id" IS NOT NULL);

CREATE INDEX "idx_acct_employees_tenant_status" ON "public"."acct_employees" USING "btree" ("tenant_id", "status");

CREATE INDEX "idx_fk_pub_36e717f2d245e66c" ON "public"."acct_employees" USING "btree" ("user_id");

CREATE INDEX "idx_fk_pub_91ab5461a3735900" ON "public"."acct_employees" USING "btree" ("default_location_id");

CREATE INDEX "idx_fk_pub_c5e0ec61d4e79c74" ON "public"."acct_employees" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_006ad95fffc6dbb7" ON "public"."acct_entities" USING "btree" ("reporting_currency");

CREATE INDEX "idx_fk_pub_1faa9e5f22724c72" ON "public"."acct_entities" USING "btree" ("functional_currency");

CREATE INDEX "idx_fk_pub_c7909ddfef64e04b" ON "public"."acct_entities" USING "btree" ("parent_entity_id");

CREATE INDEX "idx_fk_pub_1994919070f43929" ON "public"."acct_estimate_lines" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_2b76929eb986162b" ON "public"."acct_exchange_rates" USING "btree" ("from_currency");

CREATE INDEX "idx_fk_pub_447cdc08dd669ed0" ON "public"."acct_exchange_rates" USING "btree" ("to_currency");

CREATE INDEX "idx_fk_pub_52c9d8db1dcb28af" ON "public"."acct_expense_lines" USING "btree" ("expense_account_id");

CREATE INDEX "idx_fk_pub_dc9ed4e97c741f0c" ON "public"."acct_expense_lines" USING "btree" ("expense_report_id");

CREATE INDEX "idx_fk_pub_101c4814c642c88a" ON "public"."acct_expense_reports" USING "btree" ("tenant_id", "posted_journal_id");

CREATE INDEX "idx_fk_pub_5b47f25d46152f3f" ON "public"."acct_expense_reports" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "idx_fk_pub_64132682092a6fb2" ON "public"."acct_expense_reports" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_3148c3a508ceaa49" ON "public"."acct_fixed_assets" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "idx_fk_pub_c5b4224e7704aef2" ON "public"."acct_fixed_assets" USING "btree" ("tenant_id", "asset_class_id");

CREATE INDEX "idx_fk_pub_9fa86579cd5439f4" ON "public"."acct_fx_revaluation_runs" USING "btree" ("tenant_id", "journal_id");

CREATE INDEX "idx_fk_pub_ae51cc46caa90199" ON "public"."acct_fx_revaluation_runs" USING "btree" ("tenant_id", "book_id");

CREATE INDEX "idx_fk_pub_b376138a8e4e7b7e" ON "public"."acct_fx_revaluation_runs" USING "btree" ("tenant_id", "period_id");

CREATE INDEX "idx_fk_pub_1f9b4be215f4f1ff" ON "public"."acct_intercompany_partners" USING "btree" ("tenant_id", "due_from_account_id");

CREATE INDEX "idx_fk_pub_b4deb43d9b83c0e4" ON "public"."acct_intercompany_partners" USING "btree" ("tenant_id", "from_entity_id");

CREATE INDEX "idx_fk_pub_b50c5c41ee5b8a8e" ON "public"."acct_intercompany_partners" USING "btree" ("tenant_id", "to_entity_id");

CREATE INDEX "idx_fk_pub_bd81c16afb6c886f" ON "public"."acct_intercompany_partners" USING "btree" ("tenant_id", "due_to_account_id");

CREATE INDEX "idx_fk_pub_12e183b565166ed5" ON "public"."acct_intercompany_transactions" USING "btree" ("tenant_id", "from_journal_id");

CREATE INDEX "idx_fk_pub_80e7a2a2e9cb8d66" ON "public"."acct_intercompany_transactions" USING "btree" ("tenant_id", "to_journal_id");

CREATE INDEX "idx_fk_pub_b71c669dadbac1fa" ON "public"."acct_intercompany_transactions" USING "btree" ("tenant_id", "from_entity_id");

CREATE INDEX "idx_fk_pub_cf9ed3826c92cbf8" ON "public"."acct_intercompany_transactions" USING "btree" ("tenant_id", "to_entity_id");

CREATE INDEX "idx_fk_pub_d53f7acd7bf5699d" ON "public"."acct_intercompany_transactions" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_290689818ae6b4ff" ON "public"."acct_lease_payments" USING "btree" ("journal_id");

CREATE INDEX "idx_fk_pub_abcf660b1c14078d" ON "public"."acct_lease_payments" USING "btree" ("lease_id");

CREATE INDEX "idx_fk_pub_5ae0bf6f653ee587" ON "public"."acct_leases" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_71752078d628169b" ON "public"."acct_leases" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "idx_fk_pub_6dbe03cd0d46e225" ON "public"."acct_pay_periods" USING "btree" ("locked_by");

CREATE INDEX "idx_acct_payroll_deductions_employee" ON "public"."acct_payroll_deductions" USING "btree" ("tenant_id", "employee_id") WHERE "is_active";

CREATE INDEX "idx_fk_pub_430f7d0bb321bbdf" ON "public"."acct_payroll_deductions" USING "btree" ("employee_id");

CREATE INDEX "idx_acct_payroll_run_items_employee" ON "public"."acct_payroll_run_items" USING "btree" ("employee_id");

CREATE INDEX "idx_acct_payroll_run_items_run" ON "public"."acct_payroll_run_items" USING "btree" ("payroll_run_id");

CREATE INDEX "idx_acct_payroll_runs_period" ON "public"."acct_payroll_runs" USING "btree" ("tenant_id", "pay_period_id", "status");

CREATE INDEX "idx_fk_pub_20d3f86d48cea811" ON "public"."acct_payroll_runs" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_2d54daad86a1cbbf" ON "public"."acct_payroll_runs" USING "btree" ("approved_by");

CREATE INDEX "idx_fk_pub_545797dbd269c314" ON "public"."acct_payroll_runs" USING "btree" ("pay_period_id");

CREATE INDEX "idx_acct_payroll_tax_forms_year" ON "public"."acct_payroll_tax_forms" USING "btree" ("tenant_id", "tax_year", "form_type");

CREATE INDEX "idx_fk_pub_6033815072de94b4" ON "public"."acct_payroll_tax_forms" USING "btree" ("employee_id");

CREATE INDEX "idx_fk_pub_e951c92ea24e6fb6" ON "public"."acct_payroll_tax_forms" USING "btree" ("filed_by");

CREATE INDEX "idx_fk_pub_ecdeece89eeaccf5" ON "public"."acct_payroll_tax_forms" USING "btree" ("vendor_id");

CREATE INDEX "idx_fk_pub_6e342e673948c726" ON "public"."acct_reconciliation_items" USING "btree" ("tenant_id", "journal_line_id");

CREATE INDEX "idx_fk_pub_8f9b74879f23ed01" ON "public"."acct_reconciliation_items" USING "btree" ("tenant_id", "reconciliation_id");

CREATE INDEX "idx_fk_pub_b5c97afcce63722b" ON "public"."acct_reconciliation_items" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_e66680ac0ce625be" ON "public"."acct_reconciliation_items" USING "btree" ("tenant_id", "bank_transaction_id");

CREATE INDEX "idx_fk_pub_751152bd48d1d084" ON "public"."acct_reconciliations" USING "btree" ("tenant_id", "period_id");

CREATE INDEX "idx_fk_pub_f1098345d7e6a572" ON "public"."acct_reconciliations" USING "btree" ("tenant_id", "bank_account_id");

CREATE INDEX "idx_fk_pub_e26e177bc278b783" ON "public"."acct_recurring_invoice_lines" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_9eeb86018e3d9dce" ON "public"."acct_recurring_journals" USING "btree" ("tenant_id", "book_id");

CREATE INDEX "idx_fk_pub_11ebc0f106994dd3" ON "public"."acct_revenue_contracts" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_cd5e7833ac1e9945" ON "public"."acct_revenue_contracts" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_cf6f0b8f030b9a26" ON "public"."acct_revenue_contracts" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "idx_fk_pub_3c110eb884b5e3f1" ON "public"."acct_revenue_performance_obligations" USING "btree" ("deferred_revenue_account_id");

CREATE INDEX "idx_fk_pub_f5db954363cd0b55" ON "public"."acct_revenue_performance_obligations" USING "btree" ("revenue_account_id");

CREATE INDEX "idx_fk_pub_9852f1337c4ccb2c" ON "public"."acct_revenue_recognition_schedules" USING "btree" ("journal_id");

CREATE INDEX "idx_fk_pub_f53646bd021bd7e9" ON "public"."acct_revenue_recognition_schedules" USING "btree" ("period_id");

CREATE INDEX "idx_fk_pub_395a5c88a7fe7443" ON "public"."acct_tax_codes" USING "btree" ("tenant_id", "payable_account_id");

CREATE INDEX "idx_fk_pub_f77271edfa4a3f76" ON "public"."acct_tax_codes" USING "btree" ("tenant_id", "receivable_account_id");

CREATE INDEX "idx_fk_pub_fcde49a267f8d2b5" ON "public"."acct_tax_codes" USING "btree" ("tenant_id", "jurisdiction_id");

CREATE INDEX "idx_acct_timesheets_period" ON "public"."acct_timesheets" USING "btree" ("pay_period_id") WHERE ("pay_period_id" IS NOT NULL);

CREATE INDEX "idx_fk_pub_0f887bf509fb6d97" ON "public"."acct_timesheets" USING "btree" ("location_id");

CREATE INDEX "idx_fk_pub_a72524be55ae6ee6" ON "public"."acct_timesheets" USING "btree" ("employee_id");

CREATE INDEX "idx_fk_pub_dee1c4a74f4d0c58" ON "public"."acct_timesheets" USING "btree" ("approved_by");

CREATE INDEX "idx_fk_pub_bfebc2c2e7dd89cf" ON "public"."acct_workflow_actions" USING "btree" ("workflow_instance_id");

CREATE INDEX "idx_fk_pub_6ca69e922e3aee37" ON "public"."acct_workflow_instances" USING "btree" ("tenant_id", "workflow_id");

CREATE INDEX "activity_log_tenant_id_idx" ON "public"."activity_log" USING "btree" ("tenant_id");

CREATE UNIQUE INDEX ad_advertisers_one_system
    ON public.ad_advertisers (is_system) WHERE is_system;

CREATE INDEX IF NOT EXISTS idx_ad_analytics_campaign_id ON public.ad_analytics(campaign_id);

CREATE INDEX IF NOT EXISTS idx_ad_analytics_creative_id ON public.ad_analytics(creative_id);

CREATE INDEX IF NOT EXISTS ad_analytics_viewer_idx
  ON public.ad_analytics (campaign_id, viewer_key, created_at);

CREATE INDEX idx_ads2_campaign_categories
    ON public.ad_campaign_categories (category_id, campaign_id);

CREATE INDEX idx_ads2_groups_campaign
    ON public.ad_campaign_groups (campaign_id, status);

CREATE INDEX IF NOT EXISTS idx_ad_campaign_placements_campaign ON public.ad_campaign_placements(campaign_id);

CREATE INDEX IF NOT EXISTS idx_ad_campaign_placements_placement ON public.ad_campaign_placements(placement_id);

CREATE INDEX idx_ads2_campaign_placements
    ON public.ad_campaign_placements (placement_id, campaign_id);

CREATE INDEX IF NOT EXISTS idx_ad_campaign_splits_campaign ON public.ad_campaign_splits(campaign_id);

CREATE INDEX IF NOT EXISTS idx_ad_campaigns_organization_id ON public.ad_campaigns(organization_id);

CREATE INDEX IF NOT EXISTS idx_ad_campaigns_status ON public.ad_campaigns(status);

CREATE INDEX IF NOT EXISTS idx_ad_campaigns_tenant_id ON public.ad_campaigns(tenant_id);

CREATE INDEX idx_ads2_campaign_active
    ON public.ad_campaigns (status, starts_at, ends_at, tier_id);

CREATE INDEX idx_ads2_campaign_advertiser
    ON public.ad_campaigns (advertiser_id, created_at DESC);

CREATE INDEX idx_ads2_assets_creative
    ON public.ad_creative_assets (creative_id, kind);

CREATE INDEX IF NOT EXISTS idx_ad_creatives_campaign_id ON public.ad_creatives(campaign_id);

CREATE INDEX idx_ads2_creatives_campaign
    ON public.ad_creatives (campaign_id, status);

CREATE INDEX idx_ads2_events_campaign_time
    ON public.ad_events (campaign_id, event_time);

CREATE INDEX idx_ads2_events_time
    ON public.ad_events (event_time);

CREATE INDEX idx_ads2_events_tracking
    ON public.ad_events (tracking_id) WHERE tracking_id IS NOT NULL;

CREATE INDEX idx_ads2_variants_experiment
    ON public.ad_experiment_variants (experiment_id);

CREATE INDEX idx_ads2_experiments_campaign
    ON public.ad_experiments (campaign_id, status);

CREATE INDEX idx_ads2_frequency_lookup
    ON public.ad_frequency (ad_uid, frequency_date, campaign_id);

CREATE INDEX IF NOT EXISTS idx_ad_groups_campaign_id ON public.ad_groups(campaign_id);

CREATE INDEX IF NOT EXISTS idx_ad_inventory_forecasts_placement ON public.ad_inventory_forecasts(placement_id);

CREATE INDEX IF NOT EXISTS ad_leads_campaign_v2_idx
    ON public.ad_leads (campaign_v2_id)
    WHERE campaign_v2_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ad_markers_creative_v2_idx
    ON public.ad_markers (creative_v2_id)
    WHERE creative_v2_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ad_rebates_v2_idx
    ON public.ad_rebates (campaign_v2_id)
    WHERE campaign_v2_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ad_smart_links_v2_idx
    ON public.ad_smart_links (campaign_v2_id)
    WHERE campaign_v2_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ad_sponsor_campaigns_v2_idx
    ON public.ad_sponsor_campaigns (campaign_v2_id)
    WHERE campaign_v2_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_ad_team_members_account ON public.ad_team_members(account_id);

CREATE INDEX IF NOT EXISTS idx_ad_transactions_account ON public.ad_transactions(account_id);

CREATE INDEX IF NOT EXISTS ad_v2_campaign_billing_account_idx
  ON public.ad_v2_campaign_billing (account_id);

CREATE INDEX "add_ons_tenant_id_idx" ON "public"."add_ons" USING "btree" ("tenant_id");

CREATE INDEX admin_manual_overrides_tenant_applied_idx
  ON public.admin_manual_overrides (tenant_id, applied_at DESC);

CREATE INDEX admin_manual_overrides_tenant_type_idx
  ON public.admin_manual_overrides (tenant_id, override_type);

CREATE INDEX IF NOT EXISTS "idx_admin_manual_overrides_actor_id" ON public."admin_manual_overrides" ("actor_id");

CREATE INDEX IF NOT EXISTS "idx_admin_manual_overrides_reverts_override_id" ON public."admin_manual_overrides" ("reverts_override_id");

CREATE UNIQUE INDEX IF NOT EXISTS ai_ab_assignments_key ON public.ai_ab_assignments (test_id, subject_key);

CREATE INDEX IF NOT EXISTS ai_ab_assignments_test_idx ON public.ai_ab_assignments (tenant_id, test_id);

CREATE INDEX IF NOT EXISTS ai_ab_tests_tenant_feature_idx ON public.ai_ab_tests (tenant_id, feature, status);

CREATE INDEX IF NOT EXISTS ai_ab_tests_tenant_idx ON public.ai_ab_tests (tenant_id, status);

CREATE UNIQUE INDEX IF NOT EXISTS ai_agents_key ON public.ai_agents (key) WHERE tenant_id IS NULL;

CREATE INDEX IF NOT EXISTS ai_agents_tenant_idx ON public.ai_agents (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_ai_agents_prompt_id" ON public."ai_agents" ("prompt_id");

CREATE UNIQUE INDEX IF NOT EXISTS ai_budget_alerts_tenant_period_key
  ON public.ai_budget_alerts (tenant_id, period);

CREATE INDEX IF NOT EXISTS "idx_ai_disclosures_tenant_id" ON public."ai_disclosures" ("tenant_id");

CREATE INDEX IF NOT EXISTS ai_intent_events_tenant_id_idx
  ON public.ai_intent_events USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS ai_intent_events_actor_idx
  ON public.ai_intent_events USING btree (actor_auth_user_id);

CREATE INDEX IF NOT EXISTS ai_intent_events_purpose_idx
  ON public.ai_intent_events USING btree (purpose_code);

CREATE INDEX IF NOT EXISTS ai_intent_events_created_idx
  ON public.ai_intent_events USING btree (created_at DESC);

CREATE INDEX IF NOT EXISTS ai_mcp_connections_tenant_idx ON public.ai_mcp_connections (tenant_id);

CREATE INDEX IF NOT EXISTS ai_purposes_tenant_id_idx
  ON public.ai_purposes USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_ai_tasks_tenant_id_model_id" ON public."ai_tasks" ("tenant_id", "model_id");

CREATE INDEX IF NOT EXISTS "idx_ai_tasks_tenant_id_prompt_id" ON public."ai_tasks" ("tenant_id", "prompt_id");

CREATE INDEX "analytics_events_created_idx" ON "public"."analytics_events" USING "btree" ("created_at" DESC);

CREATE INDEX "analytics_events_name_idx" ON "public"."analytics_events" USING "btree" ("event_name");

CREATE INDEX "analytics_events_session_idx" ON "public"."analytics_events" USING "btree" ("session_id");

CREATE INDEX IF NOT EXISTS analytics_export_runs_tenant_idx
  ON public.analytics_export_runs (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS analytics_export_runs_definition_idx
  ON public.analytics_export_runs (definition_id, created_at DESC);

CREATE INDEX IF NOT EXISTS api_keys_tenant_idx ON public.api_keys (tenant_id);

CREATE INDEX "app_password_credentials_email_lower_idx" ON "public"."app_password_credentials" USING "btree" ("lower"("email"));

CREATE INDEX "availability_tenant_id_idx" ON "public"."availability" USING "btree" ("tenant_id");

CREATE INDEX "bank_accounts_tenant_idx" ON "public"."bank_accounts" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_2c019666dedd37d3" ON "public"."bank_accounts" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_462c070e176ce7da" ON "public"."bank_accounts" USING "btree" ("account_id");

CREATE INDEX "bt_bank_idx" ON "public"."bank_transactions" USING "btree" ("bank_account_id");

CREATE INDEX "bt_tenant_date_idx" ON "public"."bank_transactions" USING "btree" ("tenant_id", "date");

CREATE INDEX "idx_fk_pub_4f188d5261a6828a" ON "public"."bank_transactions" USING "btree" ("matched_account_id");

CREATE INDEX "idx_fk_pub_9ea898831ea6c708" ON "public"."bank_transactions" USING "btree" ("matched_journal_id");

CREATE INDEX "bill_items_bill_idx" ON "public"."bill_items" USING "btree" ("bill_id");

CREATE INDEX "idx_fk_pub_3a0c660081ccdecb" ON "public"."bill_items" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_44ec93863849e1df" ON "public"."bill_items" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_575394c07a91269b" ON "public"."bill_items" USING "btree" ("inventory_item_id");

CREATE INDEX "idx_fk_pub_9748ef63e579485c" ON "public"."bill_items" USING "btree" ("product_id");

CREATE INDEX "bills_tenant_idx" ON "public"."bills" USING "btree" ("tenant_id");

CREATE INDEX "bills_vendor_idx" ON "public"."bills" USING "btree" ("vendor_id");

CREATE INDEX "idx_fk_pub_3776a5b701888447" ON "public"."bills" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_80cae8885c05360a" ON "public"."bills" USING "btree" ("ap_account_id");

CREATE INDEX "idx_fk_pub_c1940613a49b51b7" ON "public"."bills" USING "btree" ("journal_id");

CREATE INDEX "blocked_times_tenant_id_idx" ON "public"."blocked_times" USING "btree" ("tenant_id");

CREATE INDEX "bookings_search_vector_gin_idx" ON "public"."bookings" USING "gin" ("search_vector");

CREATE INDEX "bookings_tenant_idx" ON "public"."bookings" USING "btree" ("tenant_id");

create unique index brand_opt_outs_one_applied_per_brand
  on public.brand_opt_outs (tenant_id, brand_id)
  where status = 'applied';

create index brand_opt_outs_brand_idx
  on public.brand_opt_outs (brand_id);

CREATE INDEX "ix_brand_placements_node" ON "public"."brand_placements" USING "btree" ("node_id", "status");

CREATE INDEX IF NOT EXISTS "idx_brand_placements_tenant_id" ON public."brand_placements" ("tenant_id");

CREATE INDEX IF NOT EXISTS breed_enrichment_cache_fetched_idx
  ON public.breed_enrichment_cache (fetched_at);

create index if not exists capabilities_case_idx
  on public.capabilities (case_id);

create index if not exists capabilities_lookup_idx
  on public.capabilities (capability, jurisdiction, status);

create index if not exists capabilities_expires_idx
  on public.capabilities (expires_at) where expires_at is not null;

CREATE UNIQUE INDEX IF NOT EXISTS catalog_bundle_components_unique_idx
  ON public.catalog_bundle_components (bundle_id, catalog_item_id);

CREATE INDEX IF NOT EXISTS catalog_bundle_components_item_idx
  ON public.catalog_bundle_components (tenant_id, catalog_item_id);

CREATE INDEX IF NOT EXISTS "idx_catalog_bundle_components_catalog_item_id" ON public."catalog_bundle_components" ("catalog_item_id");

CREATE INDEX IF NOT EXISTS "idx_catalog_bundle_components_sku_id" ON public."catalog_bundle_components" ("sku_id");

CREATE UNIQUE INDEX IF NOT EXISTS catalog_bundles_tenant_slug_key
  ON public.catalog_bundles (tenant_id, slug);

CREATE UNIQUE INDEX IF NOT EXISTS catalog_gtins_tenant_gtin_key ON public.catalog_gtins (tenant_id, gtin);

CREATE UNIQUE INDEX IF NOT EXISTS catalog_gtins_primary_per_item ON public.catalog_gtins (tenant_id, catalog_item_id) WHERE is_primary;

CREATE INDEX IF NOT EXISTS catalog_gtins_item_idx ON public.catalog_gtins (tenant_id, catalog_item_id);

CREATE INDEX IF NOT EXISTS "idx_catalog_gtins_catalog_item_id" ON public."catalog_gtins" ("catalog_item_id");

CREATE INDEX IF NOT EXISTS "idx_chargeback_details_tenant_id_ticket_id" ON public."chargeback_details" ("tenant_id", "ticket_id");

CREATE INDEX "coa_tenant_idx" ON "public"."chart_of_accounts" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_a877efadf09ae36d" ON "public"."chart_of_accounts" USING "btree" ("currency");

CREATE INDEX "checkouts_slug_idx" ON "public"."checkouts" USING "btree" ("slug");

CREATE INDEX "checkouts_tenant_idx" ON "public"."checkouts" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_4040215cce3b0c9a" ON "public"."checkouts" USING "btree" ("invoice_id");

CREATE INDEX "idx_fk_pub_4aecdf7eb3f8164f" ON "public"."checkouts" USING "btree" ("customer_id");

CREATE INDEX "idx_fk_pub_adb69883a60a4154" ON "public"."checkouts" USING "btree" ("currency");

CREATE INDEX "idx_cms_banners_active" ON "public"."cms_banners" USING "btree" ("tenant_id", "placement") WHERE "is_active";

CREATE INDEX "idx_fk_pub_b5479ab72b7d8c50" ON "public"."cms_banners" USING "btree" ("target_page_id");

CREATE INDEX "idx_fk_pub_07d8f32c885bd8d6" ON "public"."cms_galleries" USING "btree" ("page_id");

CREATE INDEX "idx_cms_gallery_items_gallery" ON "public"."cms_gallery_items" USING "btree" ("gallery_id", "sort_order");

CREATE INDEX "idx_fk_pub_50e43403e16b550a" ON "public"."cms_gallery_items" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_af8b47796de3aef1" ON "public"."cms_gallery_items" USING "btree" ("pet_id");

CREATE INDEX "idx_fk_pub_eceee62d11701e75" ON "public"."cms_gallery_items" USING "btree" ("service_id");

CREATE INDEX "idx_cms_navigation_menu" ON "public"."cms_navigation" USING "btree" ("tenant_id", "menu_key", "sort_order") WHERE "is_active";

CREATE INDEX "idx_fk_pub_97c3ea1962105144" ON "public"."cms_navigation" USING "btree" ("page_id");

CREATE INDEX "idx_fk_pub_df1a3b86834ff77d" ON "public"."cms_navigation" USING "btree" ("parent_id");

CREATE INDEX "idx_fk_pub_a5ee1b474a26e81a" ON "public"."cms_page_revisions" USING "btree" ("page_id");

CREATE INDEX "idx_fk_pub_fb9fbb2822bf8af4" ON "public"."cms_page_revisions" USING "btree" ("created_by");

CREATE INDEX "idx_cms_pages_published" ON "public"."cms_pages" USING "btree" ("tenant_id", "published_at" DESC) WHERE ("status" = 'published'::"text");

CREATE INDEX "idx_cms_pages_tenant_status" ON "public"."cms_pages" USING "btree" ("tenant_id", "status", "page_type");

CREATE INDEX "idx_fk_pub_6287c0291aba8a02" ON "public"."cms_pages" USING "btree" ("updated_by");

CREATE INDEX "idx_fk_pub_6b58a1798ba6e6da" ON "public"."cms_pages" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_d710e698cdbfb220" ON "public"."cms_pages" USING "btree" ("parent_page_id");

CREATE INDEX "idx_cms_policy_acc_customer" ON "public"."cms_policy_acceptances" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_914833e1ca16f6da" ON "public"."cms_policy_acceptances" USING "btree" ("user_id");

CREATE INDEX "idx_fk_pub_b688c951072da23b" ON "public"."cms_policy_acceptances" USING "btree" ("customer_id");

CREATE INDEX "idx_fk_pub_f5d6b15f2bd6db8f" ON "public"."cms_policy_acceptances" USING "btree" ("page_id");

CREATE INDEX "idx_fk_pub_296a612a9e73420e" ON "public"."cms_seo" USING "btree" ("page_id");

CREATE INDEX IF NOT EXISTS "idx_cms_slot_items_location_id" ON public."cms_slot_items" ("location_id");

CREATE INDEX IF NOT EXISTS "idx_cms_slot_items_slot_id" ON public."cms_slot_items" ("slot_id");

CREATE INDEX IF NOT EXISTS "idx_cms_slots_node_id" ON public."cms_slots" ("node_id");

CREATE INDEX "idx_fk_pub_38293a0e4022d36f" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "tax_code_id");

CREATE INDEX "idx_fk_pub_5f829ba30aba58f1" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX "idx_fk_pub_6e1c7e855b99608a" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "cogs_account_id");

CREATE INDEX "idx_fk_pub_7a79d0fa2ab22f8f" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "cash_account_id");

CREATE INDEX "idx_fk_pub_896238049ea15b77" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "inventory_account_id");

CREATE INDEX "idx_fk_pub_ec878c13a9368b18" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "payment_method_id");

CREATE INDEX "idx_fk_pub_fa146d5d4cb9e5d0" ON "public"."commerce_accounting_mappings" USING "btree" ("tenant_id", "revenue_account_id");

CREATE INDEX "idx_fk_pub_92717acccdd3374f" ON "public"."commerce_audit_log" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_02b7bd8d353c574b" ON "public"."commerce_barcodes" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX "idx_fk_pub_926205ec9f338b64" ON "public"."commerce_batch_slips" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_6d4203d93609d4a5" ON "public"."commerce_branches" USING "btree" ("tenant_id", "crm_location_id");

CREATE INDEX "idx_fk_pub_a96db645e9bf3d13" ON "public"."commerce_branches" USING "btree" ("tenant_id", "entity_id");

CREATE INDEX "commerce_brands_active_idx" ON "public"."commerce_brands" USING "btree" ("is_active", "sort_order");

CREATE INDEX "commerce_brands_slug_idx" ON "public"."commerce_brands" USING "btree" ("slug");

CREATE INDEX "idx_fk_pub_4f0e3abe15ef9b5d" ON "public"."commerce_cart_lines" USING "btree" ("sku_id");

CREATE INDEX "idx_fk_pub_cfa4a32ac3e345ff" ON "public"."commerce_cart_lines" USING "btree" ("catalog_item_id");

CREATE INDEX "idx_fk_pub_9f2b04387cc84e2a" ON "public"."commerce_carts" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_f01a3567b409721c" ON "public"."commerce_carts" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_f94987f823cb9623" ON "public"."commerce_carts" USING "btree" ("tenant_id", "register_session_id");

CREATE INDEX "idx_fk_pub_fabbf2e699694519" ON "public"."commerce_carts" USING "btree" ("created_by");

CREATE INDEX IF NOT EXISTS "idx_commerce_carts_channel_id" ON public."commerce_carts" ("channel_id");

CREATE INDEX "idx_fk_pub_3a42323eef66c415" ON "public"."commerce_cash_movements" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_52e66e1e3b299898" ON "public"."commerce_cash_movements" USING "btree" ("tenant_id", "register_session_id");

CREATE INDEX "idx_fk_pub_150e49511aa8a68d" ON "public"."commerce_catalog_category_map" USING "btree" ("category_id");

CREATE INDEX IF NOT EXISTS idx_ccit_tenant_node ON public.commerce_catalog_item_taxonomy (tenant_id, node_id, item_id);

CREATE INDEX "idx_fk_pub_639e302c579bf633" ON "public"."commerce_catalog_items" USING "btree" ("tenant_id", "service_id");

CREATE INDEX "idx_fk_pub_7193d52573cee67f" ON "public"."commerce_catalog_items" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_874079f4735b5eb2" ON "public"."commerce_catalog_items" USING "btree" ("tenant_id", "tax_code_id");

CREATE INDEX IF NOT EXISTS idx_cci_seller_id_expr
  ON public.commerce_catalog_items ((metadata ->> 'seller_id'));

CREATE INDEX IF NOT EXISTS idx_cci_sku_id
  ON public.commerce_catalog_items (sku_id);

CREATE INDEX IF NOT EXISTS idx_cci_metadata_gin_pathops
  ON public.commerce_catalog_items USING gin (metadata jsonb_path_ops);

CREATE INDEX IF NOT EXISTS idx_cci_slug_lookup
  ON public.commerce_catalog_items (tenant_id, (LOWER(TRIM(metadata ->> 'slug'))));

CREATE INDEX IF NOT EXISTS idx_cci_name_lookup
  ON public.commerce_catalog_items (tenant_id, (LOWER(TRIM(name))));

CREATE INDEX "idx_fk_pub_883a0815d1cf8953" ON "public"."commerce_categories" USING "btree" ("tenant_id", "parent_id");

CREATE INDEX "idx_fk_pub_dcd07c02ccd97b91" ON "public"."commerce_channel_events" USING "btree" ("tenant_id", "channel_id");

CREATE INDEX "idx_fk_pub_e0ed0473fe0c0f12" ON "public"."commerce_channel_products" USING "btree" ("tenant_id", "channel_id");

CREATE INDEX "idx_fk_pub_e41587a749260827" ON "public"."commerce_channel_products" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX "idx_fk_pub_04f7edd07e487c31" ON "public"."commerce_checkout_sessions" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_3b0d87ef5b8b5301" ON "public"."commerce_checkout_sessions" USING "btree" ("tenant_id", "sale_id");

CREATE INDEX "idx_fk_pub_55ac10879fceb2f2" ON "public"."commerce_checkout_sessions" USING "btree" ("tenant_id", "cart_id");

CREATE INDEX "idx_fk_pub_11f437d579b29135" ON "public"."commerce_coupon_redemptions" USING "btree" ("customer_id");

CREATE INDEX "idx_fk_pub_4d0491f7a0d2cf0d" ON "public"."commerce_coupon_redemptions" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_1c58a0cb20c296e9" ON "public"."commerce_coupons" USING "btree" ("tenant_id", "promotion_id");

CREATE INDEX "idx_fk_pub_344d1fb8fb656ce4" ON "public"."commerce_coupons" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_34ded676695ae009" ON "public"."commerce_customer_accounts" USING "btree" ("tenant_id", "price_list_id");

CREATE INDEX IF NOT EXISTS "idx_commerce_customer_accounts_default_payment_method_id" ON public."commerce_customer_accounts" ("default_payment_method_id");

CREATE INDEX "idx_fk_pub_8e305bb6ca80f9d2" ON "public"."commerce_customer_addresses" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_9bef4c952672e619" ON "public"."commerce_customer_payment_methods" USING "btree" ("customer_id");

CREATE UNIQUE INDEX "uq_customer_default_payment_method" ON "public"."commerce_customer_payment_methods" USING "btree" ("tenant_id", "customer_id") WHERE ("is_default" AND ("status" = 'active'::"text"));

CREATE INDEX "idx_fk_pub_122b6bdc79053da4" ON "public"."commerce_deposits" USING "btree" ("transferred_from_id");

CREATE INDEX "idx_fk_pub_13266b8fb02aeec5" ON "public"."commerce_deposits" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_133e4031cb874a85" ON "public"."commerce_deposits" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_4758c10dbab4786c" ON "public"."commerce_deposits" USING "btree" ("tenant_id", "service_id");

CREATE INDEX "idx_fk_pub_5acd63ef3d07fe3b" ON "public"."commerce_deposits" USING "btree" ("tenant_id", "applied_invoice_id");

CREATE INDEX "idx_fk_pub_671a758fe9343091" ON "public"."commerce_deposits" USING "btree" ("tenant_id", "payment_id");

CREATE INDEX "idx_fk_pub_abe5f0aa3d6d1967" ON "public"."commerce_deposits" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_b2194845caffdf29" ON "public"."commerce_deposits" USING "btree" ("transferred_to_id");

CREATE INDEX "idx_fk_pub_ec0b76c836bf7945" ON "public"."commerce_deposits" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_36265a1f05492c45" ON "public"."commerce_disputes" USING "btree" ("tenant_id", "sale_id");

CREATE INDEX "idx_fk_pub_7b50f201d339b131" ON "public"."commerce_disputes" USING "btree" ("tenant_id", "payment_id");

CREATE INDEX "idx_fk_pub_9a4a1226b78af2ef" ON "public"."commerce_disputes" USING "btree" ("tenant_id", "refund_id");

CREATE INDEX IF NOT EXISTS commerce_event_consumptions_event_idx
  ON public.commerce_event_consumptions (event_id);

CREATE INDEX IF NOT EXISTS commerce_event_consumptions_tenant_type_idx
  ON public.commerce_event_consumptions (tenant_id, consumer, created_at);

CREATE INDEX "idx_fk_pub_c0cfbfd42c04c99b" ON "public"."commerce_export_jobs" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_e830a07ca4120633" ON "public"."commerce_fulfillment_events" USING "btree" ("tenant_id", "fulfillment_id");

CREATE INDEX "idx_fk_pub_ec4fc5bb0e28c9d3" ON "public"."commerce_fulfillment_events" USING "btree" ("tenant_id", "order_id");

CREATE INDEX IF NOT EXISTS commerce_gift_card_designs_tenant_idx
  ON public.commerce_gift_card_designs (tenant_id, published, sort_order);

CREATE INDEX "idx_fk_pub_09e9b9b7156f9759" ON "public"."commerce_gift_card_transactions" USING "btree" ("payment_id");

CREATE INDEX "idx_fk_pub_13b9245766d13fa6" ON "public"."commerce_gift_card_transactions" USING "btree" ("gift_card_id");

CREATE INDEX "idx_fk_pub_59d0664444d484d0" ON "public"."commerce_gift_card_transactions" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_759a80c2e15048e1" ON "public"."commerce_gift_card_transactions" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_12ee4bf5d7bc3d0a" ON "public"."commerce_gift_cards" USING "btree" ("converted_store_credit_id");

CREATE INDEX "idx_fk_pub_74870db2ac8e12d1" ON "public"."commerce_gift_cards" USING "btree" ("holder_customer_id");

CREATE INDEX "idx_fk_pub_889469ed6717d2d1" ON "public"."commerce_gift_cards" USING "btree" ("replaced_by_id");

CREATE INDEX "idx_fk_pub_c75e547d79542586" ON "public"."commerce_gift_cards" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_e4911ffd00545fd1" ON "public"."commerce_gift_cards" USING "btree" ("tenant_id", "purchaser_customer_id");

CREATE INDEX IF NOT EXISTS commerce_gift_cards_recipient_email_idx ON public.commerce_gift_cards (tenant_id, lower(recipient_email));

CREATE INDEX IF NOT EXISTS commerce_gift_cards_purchaser_email_idx ON public.commerce_gift_cards (tenant_id, lower(purchaser_email));

CREATE INDEX IF NOT EXISTS "idx_commerce_gift_cards_design_id" ON public."commerce_gift_cards" ("design_id");

CREATE INDEX "idx_fk_pub_40cc4bb930064462" ON "public"."commerce_inventory_alerts" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_4919f404a4b115af" ON "public"."commerce_inventory_alerts" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_65d7385b4bd3feb5" ON "public"."commerce_inventory_events" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_6e8cf299547f30c2" ON "public"."commerce_inventory_events" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_b89fa6873c6ffe5a" ON "public"."commerce_inventory_events" USING "btree" ("tenant_id", "movement_id");

CREATE INDEX "idx_fk_pub_bccf9f45121affa0" ON "public"."commerce_inventory_events" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_461f91e3a6327542" ON "public"."commerce_loyalty_transactions" USING "btree" ("loyalty_account_id");

CREATE INDEX "idx_fk_pub_c3328e86f43a5738" ON "public"."commerce_loyalty_transactions" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_09aaddda1f2c0460" ON "public"."commerce_order_channel_refs" USING "btree" ("tenant_id", "channel_id");

CREATE INDEX "idx_fk_pub_62644e286284c7b3" ON "public"."commerce_order_channel_refs" USING "btree" ("tenant_id", "erp_order_id");

CREATE INDEX "idx_fk_pub_3277d48252eb489a" ON "public"."commerce_order_events" USING "btree" ("tenant_id", "erp_order_id");

CREATE INDEX "idx_fk_pub_9760ac4983ee8c9f" ON "public"."commerce_order_events" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_f3088bb1c345124a" ON "public"."commerce_order_events" USING "btree" ("tenant_id", "sale_id");

CREATE INDEX "commerce_order_items_order_id_idx" ON "public"."commerce_order_items" USING "btree" ("order_id");

CREATE INDEX IF NOT EXISTS "idx_commerce_order_items_tenant_id_order_id" ON public."commerce_order_items" ("tenant_id", "order_id");

CREATE INDEX "commerce_orders_created_at_idx" ON "public"."commerce_orders" USING "btree" ("created_at" DESC);

CREATE INDEX "commerce_orders_customer_email_idx" ON "public"."commerce_orders" USING "btree" ("customer_email");

CREATE INDEX "commerce_orders_fulfillment_status_idx" ON "public"."commerce_orders" USING "btree" ("fulfillment_status");

CREATE INDEX "commerce_orders_status_idx" ON "public"."commerce_orders" USING "btree" ("status");

CREATE INDEX IF NOT EXISTS "idx_commerce_orders_coupon_id" ON public."commerce_orders" ("coupon_id");

CREATE INDEX IF NOT EXISTS commerce_outbox_events_drain_idx
  ON public.commerce_outbox_events (status, available_at, created_at);

CREATE UNIQUE INDEX idx_outbox_effect_dedupe_key
  ON public.commerce_outbox_events ((payload->'data'->>'dedupe_key'))
  WHERE payload->'data'->>'dedupe_key' IS NOT NULL;

CREATE INDEX "idx_fk_pub_9e06d934cb239b57" ON "public"."commerce_payment_allocations" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_4b1c03b6860ebaeb" ON "public"."commerce_payment_methods" USING "btree" ("tenant_id", "gl_account_id");

CREATE INDEX "idx_commerce_payments_staff" ON "public"."commerce_payments" USING "btree" ("tenant_id", "staff_id") WHERE ("staff_id" IS NOT NULL);

CREATE INDEX "idx_fk_pub_18b07d351b8c4c2e" ON "public"."commerce_payments" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_420c6d358ded3131" ON "public"."commerce_payments" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_8678c9493b094467" ON "public"."commerce_payments" USING "btree" ("tenant_id", "payment_method_id");

CREATE INDEX "idx_fk_pub_9fc4bfea1b681b74" ON "public"."commerce_payments" USING "btree" ("branch_id");

CREATE INDEX "idx_fk_pub_a7046b694bbee175" ON "public"."commerce_payments" USING "btree" ("tenant_id", "acct_receipt_id");

CREATE INDEX "idx_fk_pub_be3131e728c0e159" ON "public"."commerce_payments" USING "btree" ("tenant_id", "sale_id");

CREATE INDEX "idx_fk_pub_f565ee191b3060c7" ON "public"."commerce_payments" USING "btree" ("location_id");

CREATE INDEX "idx_fk_pub_33dde1ff2e467676" ON "public"."commerce_posting_events" USING "btree" ("tenant_id", "journal_entry_id");

CREATE INDEX "idx_fk_pub_e08e17c324494586" ON "public"."commerce_posting_events" USING "btree" ("tenant_id", "journal_batch_id");

CREATE INDEX "idx_fk_pub_00d07f6f4c11ef00" ON "public"."commerce_prices" USING "btree" ("tenant_id", "price_list_id");

CREATE INDEX "idx_fk_pub_da02328bc1ef70bd" ON "public"."commerce_prices" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX IF NOT EXISTS idx_commerce_prices_item_list
  ON public.commerce_prices (catalog_item_id, price_list_id);

CREATE INDEX "idx_fk_pub_0dd96bc68cefbd32" ON "public"."commerce_procurement_events" USING "btree" ("tenant_id", "purchase_order_id");

CREATE INDEX "idx_fk_pub_80dbd9de3eff62d5" ON "public"."commerce_procurement_events" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_3961e948d1b9f044" ON "public"."commerce_product_media" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX "idx_fk_pub_399b18a62989b3b2" ON "public"."commerce_product_tags" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX "commerce_products_brand_idx" ON "public"."commerce_products" USING "btree" ("brand_id");

CREATE INDEX "commerce_products_featured_idx" ON "public"."commerce_products" USING "btree" ("featured");

CREATE INDEX "commerce_products_is_hidden_idx" ON "public"."commerce_products" USING "btree" ("is_hidden");

CREATE INDEX "commerce_products_visible_idx" ON "public"."commerce_products" USING "btree" ("visible");

CREATE INDEX IF NOT EXISTS "idx_commerce_products_category_id" ON public."commerce_products" ("category_id");

CREATE INDEX IF NOT EXISTS "idx_commerce_products_tenant_id_brand_id" ON public."commerce_products" ("tenant_id", "brand_id");

CREATE INDEX "idx_fk_pub_2a637ee45be808c4" ON "public"."commerce_promotion_items" USING "btree" ("tenant_id", "category_id");

CREATE INDEX "idx_fk_pub_ca195995e2f89bc3" ON "public"."commerce_promotion_items" USING "btree" ("tenant_id", "catalog_item_id");

CREATE INDEX "idx_fk_pub_cfaed1e2d9772333" ON "public"."commerce_promotion_items" USING "btree" ("tenant_id", "promotion_id");

CREATE INDEX IF NOT EXISTS commerce_promotion_targets_promotion_idx
  ON public.commerce_promotion_targets (promotion_id);

CREATE INDEX IF NOT EXISTS "idx_commerce_promotion_targets_tenant_id_promotion_id" ON public."commerce_promotion_targets" ("tenant_id", "promotion_id");

CREATE INDEX IF NOT EXISTS commerce_promotions_tenant_seller_idx
  ON public.commerce_promotions (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_commerce_promotions_seller_id" ON public."commerce_promotions" ("seller_id");

CREATE INDEX "idx_fk_pub_05dcacfa4cb97f56" ON "public"."commerce_receipts" USING "btree" ("deposit_id");

CREATE INDEX "idx_fk_pub_06f7e64d5e371487" ON "public"."commerce_receipts" USING "btree" ("refund_id");

CREATE INDEX "idx_fk_pub_156594817e83103d" ON "public"."commerce_receipts" USING "btree" ("gift_card_id");

CREATE INDEX "idx_fk_pub_b29214889c1cef46" ON "public"."commerce_receipts" USING "btree" ("tenant_id", "sale_id");

CREATE INDEX "idx_fk_pub_04ce3fa57251ea7f" ON "public"."commerce_refund_lines" USING "btree" ("sale_line_id");

CREATE INDEX "idx_fk_pub_14c9a0e1947f822d" ON "public"."commerce_refund_lines" USING "btree" ("refund_id");

CREATE INDEX "idx_fk_pub_10b4bd44b134ed04" ON "public"."commerce_refunds" USING "btree" ("tenant_id", "rma_id");

CREATE INDEX "idx_fk_pub_3ec3139e3f8e3480" ON "public"."commerce_refunds" USING "btree" ("tenant_id", "acct_credit_memo_id");

CREATE INDEX "idx_fk_pub_6f8a58ffa3775512" ON "public"."commerce_refunds" USING "btree" ("tenant_id", "payment_id");

CREATE INDEX "idx_fk_pub_9600c567a7f279a7" ON "public"."commerce_refunds" USING "btree" ("approved_by");

CREATE INDEX "idx_fk_pub_b262db7e6c42ba33" ON "public"."commerce_refunds" USING "btree" ("tenant_id", "sale_id");

CREATE INDEX "idx_fk_pub_ce5842740f1a0795" ON "public"."commerce_refunds" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_eccb48e4fc54e977" ON "public"."commerce_refunds" USING "btree" ("rejected_by");

CREATE INDEX "idx_fk_pub_f9bb723504f8b18c" ON "public"."commerce_refunds" USING "btree" ("store_credit_id");

CREATE INDEX "idx_fk_pub_53e4e0b527579ed2" ON "public"."commerce_register_closures" USING "btree" ("tenant_id", "register_session_id");

CREATE INDEX "idx_fk_pub_6a97cddfe8814463" ON "public"."commerce_register_closures" USING "btree" ("closed_by");

CREATE UNIQUE INDEX "commerce_one_open_register_session" ON "public"."commerce_register_sessions" USING "btree" ("register_id") WHERE ("status" = 'open'::"text");

CREATE INDEX "idx_fk_pub_39e331ec91db2d3f" ON "public"."commerce_register_sessions" USING "btree" ("opened_by");

CREATE INDEX "idx_fk_pub_4c3a2ad7a244adf8" ON "public"."commerce_register_sessions" USING "btree" ("tenant_id", "register_id");

CREATE INDEX "idx_fk_pub_b15a6fb5409cfdbc" ON "public"."commerce_register_sessions" USING "btree" ("closed_by");

CREATE INDEX "idx_fk_pub_9da47bc557bc7d8e" ON "public"."commerce_registers" USING "btree" ("tenant_id", "branch_id");

CREATE INDEX "idx_fk_pub_d7242f8ba0295afd" ON "public"."commerce_registers" USING "btree" ("tenant_id", "department_id");

CREATE INDEX "idx_fk_pub_440c7cdd48420979" ON "public"."commerce_return_actions" USING "btree" ("tenant_id", "rma_id");

CREATE INDEX "idx_fk_pub_618fa85ed25e3a02" ON "public"."commerce_return_actions" USING "btree" ("assigned_to");

CREATE INDEX "idx_fk_pub_6502daa7539a8b8e" ON "public"."commerce_return_events" USING "btree" ("tenant_id", "rma_id");

CREATE INDEX "idx_fk_pub_7a66a1fffbdb32e1" ON "public"."commerce_return_events" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_02e92c963c327ce8" ON "public"."commerce_sale_discounts" USING "btree" ("sale_line_id");

CREATE INDEX "idx_fk_pub_4933f7a0405d9a71" ON "public"."commerce_sale_discounts" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_533062098e568b98" ON "public"."commerce_sale_discounts" USING "btree" ("promotion_id");

CREATE INDEX "idx_fk_pub_d5ed5fee151e3fb4" ON "public"."commerce_sale_discounts" USING "btree" ("coupon_id");

CREATE INDEX "idx_fk_pub_0202d040ad661c89" ON "public"."commerce_sale_lines" USING "btree" ("erp_order_line_id");

CREATE INDEX "idx_fk_pub_4fe013979f091b04" ON "public"."commerce_sale_lines" USING "btree" ("pet_id");

CREATE INDEX "idx_fk_pub_53dab89a5bfc6f53" ON "public"."commerce_sale_lines" USING "btree" ("catalog_item_id");

CREATE INDEX "idx_fk_pub_6eb2128cfc19bdce" ON "public"."commerce_sale_lines" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_e77b48b858b392a5" ON "public"."commerce_sale_lines" USING "btree" ("sku_id");

CREATE INDEX "idx_fk_pub_23789db5a9e32506" ON "public"."commerce_sale_taxes" USING "btree" ("sale_line_id");

CREATE INDEX "idx_fk_pub_54ab8835efa1ea82" ON "public"."commerce_sale_taxes" USING "btree" ("tax_code_id");

CREATE INDEX "idx_fk_pub_f1b1f2c8b10dd610" ON "public"."commerce_sale_taxes" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_091250417502da0c" ON "public"."commerce_sales" USING "btree" ("tenant_id", "register_session_id");

CREATE INDEX "idx_fk_pub_2f188317bc48056c" ON "public"."commerce_sales" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_7c2b794db95b1a03" ON "public"."commerce_sales" USING "btree" ("tenant_id", "branch_id");

CREATE INDEX "idx_fk_pub_92f315e93610bc1b" ON "public"."commerce_sales" USING "btree" ("tenant_id", "cart_id");

CREATE INDEX "idx_fk_pub_a2bff1b0363a6092" ON "public"."commerce_sales" USING "btree" ("tenant_id", "acct_invoice_id");

CREATE INDEX "idx_fk_pub_a79c502898e7a822" ON "public"."commerce_sales" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_ce860261b729ba7e" ON "public"."commerce_sales" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_d3aef0f45194afb9" ON "public"."commerce_sales" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_e31b2e847638e66b" ON "public"."commerce_sales" USING "btree" ("tenant_id", "erp_order_id");

CREATE INDEX "idx_fk_pub_1ddf045e62509a43" ON "public"."commerce_shipping_labels" USING "btree" ("printed_by");

CREATE INDEX "idx_fk_pub_a96f379f78ea6280" ON "public"."commerce_shipping_labels" USING "btree" ("tenant_id", "shipment_id");

CREATE INDEX "idx_fk_pub_146013e79a298fa4" ON "public"."commerce_store_credit_transactions" USING "btree" ("refund_id");

CREATE INDEX "idx_fk_pub_59bf1e5c73f3dc84" ON "public"."commerce_store_credit_transactions" USING "btree" ("store_credit_id");

CREATE INDEX "idx_fk_pub_ff834057ed5a9e2a" ON "public"."commerce_store_credit_transactions" USING "btree" ("sale_id");

CREATE INDEX "idx_fk_pub_e460a83ac6852774" ON "public"."commerce_store_credits" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_19cbf43ca4241a08" ON "public"."commerce_subscription_events" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_5fab235628bf86dd" ON "public"."commerce_subscription_events" USING "btree" ("subscription_id");

CREATE INDEX "idx_fk_pub_039ff15e1ce0cf67" ON "public"."commerce_subscription_invoice_lines" USING "btree" ("subscription_item_id");

CREATE INDEX "idx_fk_pub_1068de33c5cf56ca" ON "public"."commerce_subscription_invoices" USING "btree" ("tenant_id", "acct_invoice_id");

CREATE INDEX "idx_fk_pub_ea6f8f17b62186c1" ON "public"."commerce_subscription_invoices" USING "btree" ("tenant_id", "subscription_id");

CREATE INDEX "idx_fk_pub_00ed85db6f774777" ON "public"."commerce_subscription_items" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_531f0a272553007f" ON "public"."commerce_subscription_items" USING "btree" ("subscription_id");

CREATE INDEX "idx_fk_pub_cc4e8b5b52e42835" ON "public"."commerce_subscription_items" USING "btree" ("catalog_item_id");

CREATE INDEX "idx_fk_pub_a393e8b7461039e1" ON "public"."commerce_subscription_payments" USING "btree" ("payment_id");

CREATE INDEX "idx_fk_pub_139caf965eaa578c" ON "public"."commerce_subscription_plan_items" USING "btree" ("catalog_item_id");

CREATE INDEX "idx_fk_pub_415d63890599677c" ON "public"."commerce_subscription_plan_items" USING "btree" ("plan_id");

CREATE INDEX "idx_fk_pub_b4c9bdb2916e5ad8" ON "public"."commerce_subscription_plan_items" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_0583ee008308aa95" ON "public"."commerce_subscriptions" USING "btree" ("tenant_id", "default_payment_method_id");

CREATE INDEX "idx_fk_pub_24479181e7f5db48" ON "public"."commerce_subscriptions" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_4a2799c6c3b7e6f6" ON "public"."commerce_subscriptions" USING "btree" ("tenant_id", "acct_contract_id");

CREATE INDEX "idx_fk_pub_81477bcf406de014" ON "public"."commerce_subscriptions" USING "btree" ("tenant_id", "plan_id");

CREATE INDEX "idx_fk_pub_93584d6c4f5fbd98" ON "public"."commerce_subscriptions" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX IF NOT EXISTS commerce_supplier_orders_status_idx
  ON public.commerce_supplier_orders (tenant_id, status, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_commerce_supplier_orders_supplier_id" ON public."commerce_supplier_orders" ("supplier_id");

CREATE INDEX IF NOT EXISTS "idx_commerce_supplier_orders_tenant_id_order_id" ON public."commerce_supplier_orders" ("tenant_id", "order_id");

CREATE INDEX IF NOT EXISTS commitment_booking_fields_tenant_id_idx
  ON public.commitment_booking_fields USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS commitment_booking_fields_commitment_id_idx
  ON public.commitment_booking_fields USING btree (commitment_id);

CREATE INDEX IF NOT EXISTS commitment_relations_tenant_id_idx
  ON public.commitment_relations USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS commitment_relations_commitment_id_idx
  ON public.commitment_relations USING btree (commitment_id);

CREATE INDEX IF NOT EXISTS commitment_relations_staff_id_idx
  ON public.commitment_relations USING btree (staff_id);

CREATE UNIQUE INDEX IF NOT EXISTS commitment_relations_active_assigned_idx
  ON public.commitment_relations (tenant_id, commitment_id)
  WHERE relation = 'assigned_groomer' AND ended_at IS NULL;

CREATE INDEX "communications_tenant_id_idx" ON "public"."communications" USING "btree" ("tenant_id");

CREATE INDEX "contact_messages_tenant_id_idx" ON "public"."contact_messages" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_3c3a486450a9f064" ON "public"."crm_activity" USING "btree" ("tenant_id", "lead_id");

CREATE INDEX "idx_fk_pub_8d546a3a38d820a3" ON "public"."crm_activity" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_fk_pub_95fad7f1a1c618ae" ON "public"."crm_activity" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_b15d0954732ef4e8" ON "public"."crm_activity" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_b7846788640f2dc4" ON "public"."crm_activity" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_e0f79367d31f3d84" ON "public"."crm_activity" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX IF NOT EXISTS crm_activity_prune_idx
  ON public.crm_activity (occurred_at);

CREATE INDEX "idx_fk_pub_6c52a3463a2a4664" ON "public"."crm_audit_log" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_d0280e02553ef6ed" ON "public"."crm_audit_log" USING "btree" ("tenant_id", "actor_staff_id");

CREATE INDEX IF NOT EXISTS "idx_crm_audit_log_actor_user_id" ON public."crm_audit_log" ("actor_user_id");

CREATE INDEX "idx_fk_pub_624d616dd4123705" ON "public"."crm_automation_enrollments" USING "btree" ("tenant_id", "workflow_id");

CREATE INDEX "idx_fk_pub_7865155723c36ade" ON "public"."crm_automation_enrollments" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_d97f79850b4c13d2" ON "public"."crm_automation_enrollments" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_e920bd25284c6182" ON "public"."crm_automation_enrollments" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_325cd43f5d0bc4be" ON "public"."crm_automation_runs" USING "btree" ("tenant_id", "workflow_id");

CREATE INDEX "idx_fk_pub_53a41278b82131da" ON "public"."crm_automation_runs" USING "btree" ("tenant_id", "enrollment_id");

CREATE INDEX "idx_fk_pub_f617c43f7a460567" ON "public"."crm_automation_runs" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_81665ecb7475e768" ON "public"."crm_automation_workflows" USING "btree" ("tenant_id", "created_by");

CREATE INDEX "idx_crm_commission_entries_run" ON "public"."crm_commission_entries" USING "btree" ("payroll_run_id") WHERE ("payroll_run_id" IS NOT NULL);

CREATE INDEX "idx_crm_commission_entries_staff_date" ON "public"."crm_commission_entries" USING "btree" ("tenant_id", "staff_id", "earned_on" DESC);

CREATE INDEX "idx_crm_commission_entries_status" ON "public"."crm_commission_entries" USING "btree" ("tenant_id", "status", "earned_on" DESC);

CREATE INDEX "idx_fk_pub_4fb1a5aadbd6772a" ON "public"."crm_commission_entries" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_98a19664530b7ca8" ON "public"."crm_commission_entries" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_c60dd5b98203995b" ON "public"."crm_commission_entries" USING "btree" ("reversal_of_id");

CREATE INDEX "idx_fk_pub_ce59a18684e38298" ON "public"."crm_commission_entries" USING "btree" ("appointment_id");

CREATE INDEX "idx_fk_pub_d36171fb8304b2a0" ON "public"."crm_commission_entries" USING "btree" ("plan_id");

CREATE UNIQUE INDEX IF NOT EXISTS crm_commission_entries_accrual_uniq
  ON public.crm_commission_entries (tenant_id, appointment_id, service_id, staff_id)
  WHERE entry_type = 'earned' AND status <> 'void'
    AND appointment_id IS NOT NULL AND service_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS "idx_crm_commission_entries_sale_id" ON public."crm_commission_entries" ("sale_id");

CREATE INDEX "idx_crm_commission_rules_plan" ON "public"."crm_commission_rules" USING "btree" ("tenant_id", "plan_id", "priority");

CREATE INDEX "idx_fk_pub_9822cb6936afcf42" ON "public"."crm_commission_rules" USING "btree" ("plan_id");

CREATE INDEX "idx_fk_pub_a50c3803c8c3ba11" ON "public"."crm_commission_rules" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_f5a3c6f9c1b89739" ON "public"."crm_commission_tiers" USING "btree" ("plan_id");

CREATE INDEX "idx_fk_pub_2240f275c398ac01" ON "public"."crm_communication_preferences" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_c7cdc86aa25a8a63" ON "public"."crm_communication_preferences" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_93bf89f8c7469180" ON "public"."crm_customer_behavior" USING "btree" ("tenant_id");

CREATE INDEX "crm_customer_contact_lookup_idx" ON "public"."crm_customer_contact_methods" USING "btree" ("tenant_id", "normalized_value");

CREATE INDEX "idx_fk_pub_e64bbe266e158dac" ON "public"."crm_customer_contact_methods" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_c1f9dbb2c633a83c" ON "public"."crm_document_types" USING "btree" ("cms_page_id");

CREATE INDEX "idx_fk_pub_0da40c6a02a2105a" ON "public"."crm_document_versions" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_1317477fb272fd4e" ON "public"."crm_document_versions" USING "btree" ("tenant_id", "uploaded_by");

CREATE INDEX "idx_fk_pub_fd8f0fc5c38389d7" ON "public"."crm_document_versions" USING "btree" ("tenant_id", "document_id");

CREATE INDEX "idx_fk_pub_0032ef9031fc809a" ON "public"."crm_duplicate_candidates" USING "btree" ("tenant_id", "reviewed_by");

CREATE INDEX "idx_fk_pub_4d9a0643762850ef" ON "public"."crm_funnel_events" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_58c69a81489cdaff" ON "public"."crm_funnel_events" USING "btree" ("tenant_id", "lead_id");

CREATE INDEX "idx_fk_pub_a73aae8959adb669" ON "public"."crm_funnel_events" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_crm_holiday_blackouts_date" ON "public"."crm_holiday_blackouts" USING "btree" ("tenant_id", "blackout_date");

CREATE INDEX "idx_fk_pub_24a63e28929b9691" ON "public"."crm_holiday_blackouts" USING "btree" ("location_id");

CREATE INDEX "idx_fk_pub_1d734c85b446a430" ON "public"."crm_households" USING "btree" ("tenant_id", "primary_customer_id");

CREATE INDEX "idx_fk_pub_aee7c6c8caaf2a84" ON "public"."crm_lead_activities" USING "btree" ("tenant_id", "lead_id");

CREATE INDEX "idx_fk_pub_c143844ba40237b5" ON "public"."crm_lead_activities" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_fk_pub_fa266ab7285951db" ON "public"."crm_lead_activities" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_c384df4e3d9db54d" ON "public"."crm_merge_log" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_df6127c26550f708" ON "public"."crm_merge_log" USING "btree" ("tenant_id", "merged_by");

CREATE INDEX "idx_fk_pub_8c44a1390fa5c80d" ON "public"."crm_message_templates" USING "btree" ("tenant_id", "created_by");

CREATE INDEX "idx_fk_pub_15a6ef06158e7140" ON "public"."crm_needs_attention" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_30b8089cc3c40076" ON "public"."crm_needs_attention" USING "btree" ("tenant_id", "resolved_by");

CREATE INDEX "idx_fk_pub_346a078d6dfa35a1" ON "public"."crm_needs_attention" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_9ffdc7b0f1b185a3" ON "public"."crm_needs_attention" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_ccc4c91c4a209eff" ON "public"."crm_needs_attention" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_6a90ab8f7b86f3f7" ON "public"."crm_operating_hours" USING "btree" ("location_id");

CREATE INDEX "idx_fk_pub_1556216c5553c2a5" ON "public"."crm_permanent_alerts" USING "btree" ("tenant_id", "created_by");

CREATE INDEX "idx_fk_pub_35658f7b61c97f51" ON "public"."crm_permanent_alerts" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_8c4be8f845580134" ON "public"."crm_permanent_alerts" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_fff1a7de36a2e670" ON "public"."crm_permanent_alerts" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_af167181eb5616c2" ON "public"."crm_pricing_rules" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_018b49bbb41a0d4c" ON "public"."crm_product_recommendations" USING "btree" ("customer_id");

CREATE INDEX "idx_fk_pub_093355c9af8a1974" ON "public"."crm_product_recommendations" USING "btree" ("appointment_id");

CREATE INDEX "idx_fk_pub_8548dc18ad37a06f" ON "public"."crm_product_recommendations" USING "btree" ("pet_id");

CREATE INDEX "idx_fk_pub_dce75ae17945281c" ON "public"."crm_product_recommendations" USING "btree" ("recommended_by");

CREATE INDEX IF NOT EXISTS "idx_crm_product_recommendations_catalog_item_id" ON public."crm_product_recommendations" ("catalog_item_id");

CREATE INDEX "idx_fk_pub_0d49e8d0349bd135" ON "public"."crm_rebooking_recommendations" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_3b3dc8317f3f7006" ON "public"."crm_rebooking_recommendations" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_665359f4decd5681" ON "public"."crm_rebooking_recommendations" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_6d914043c0a48185" ON "public"."crm_rebooking_recommendations" USING "btree" ("tenant_id", "last_appointment_id");

CREATE INDEX "idx_fk_pub_899c01c25a45e316" ON "public"."crm_rebooking_recommendations" USING "btree" ("tenant_id", "recommended_service_id");

CREATE INDEX "crm_search_index_fts_idx" ON "public"."crm_search_index" USING "gin" ("to_tsvector"('"simple"'::"regconfig", "search_text"));

CREATE INDEX "idx_fk_pub_2f2888b896eb76bd" ON "public"."crm_service_location_availability" USING "btree" ("tenant_id", "service_id");

CREATE INDEX "idx_fk_pub_658ca0bcaf4e0231" ON "public"."crm_service_location_availability" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_853cb646aee1be20" ON "public"."crm_service_location_availability" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_a3d04c548e421c24" ON "public"."crm_service_package_items" USING "btree" ("service_id");

CREATE INDEX "idx_fk_pub_e7ada80dded3bc2e" ON "public"."crm_service_package_items" USING "btree" ("package_id");

CREATE INDEX "idx_fk_pub_4383d065bf33dca0" ON "public"."crm_services" USING "btree" ("parent_service_id");

CREATE INDEX "idx_fk_pub_35bfb2ade95068f5" ON "public"."crm_shift_templates" USING "btree" ("location_id");

CREATE INDEX "idx_fk_pub_4604241517efbd25" ON "public"."crm_staff" USING "btree" ("tenant_id", "default_location_id");

CREATE INDEX "idx_crm_staff_availability_staff" ON "public"."crm_staff_availability" USING "btree" ("tenant_id", "staff_id", "day_of_week");

CREATE INDEX "idx_fk_pub_7aca42c530e8eed2" ON "public"."crm_staff_availability" USING "btree" ("location_id");

CREATE INDEX "idx_fk_pub_8ab049734fc3e4e3" ON "public"."crm_staff_availability" USING "btree" ("staff_id");

CREATE INDEX "idx_crm_staff_commission_active" ON "public"."crm_staff_commission_assignments" USING "btree" ("tenant_id", "staff_id") WHERE "is_active";

CREATE INDEX "idx_fk_pub_14c220f35a5e2a53" ON "public"."crm_staff_commission_assignments" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_b7a26a7fd4494ebc" ON "public"."crm_staff_commission_assignments" USING "btree" ("plan_id");

CREATE INDEX "idx_fk_pub_43419c040b1e4184" ON "public"."crm_staff_documents" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_fk_pub_2b5a4f0c4ca40969" ON "public"."crm_staff_incident_reports" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_fk_pub_39a489fe1eec0387" ON "public"."crm_staff_incident_reports" USING "btree" ("tenant_id", "created_by");

CREATE INDEX "idx_fk_pub_558bbdad6f820a2b" ON "public"."crm_staff_incident_reports" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_6f1a7686051b1802" ON "public"."crm_staff_incident_reports" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_0a0b0e9f39965bad" ON "public"."crm_staff_performance_notes" USING "btree" ("tenant_id", "created_by");

CREATE INDEX "idx_fk_pub_f6b23505c331eb91" ON "public"."crm_staff_performance_notes" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_crm_staff_shifts_date" ON "public"."crm_staff_shifts" USING "btree" ("tenant_id", "shift_date", "staff_id");

CREATE INDEX "idx_crm_staff_shifts_location" ON "public"."crm_staff_shifts" USING "btree" ("tenant_id", "location_id", "shift_date") WHERE ("status" = ANY (ARRAY['scheduled'::"text", 'published'::"text", 'confirmed'::"text"]));

CREATE INDEX "idx_crm_staff_shifts_staff_range" ON "public"."crm_staff_shifts" USING "btree" ("tenant_id", "staff_id", "starts_at" DESC);

CREATE INDEX "idx_fk_pub_175c1d8ac04726a8" ON "public"."crm_staff_shifts" USING "btree" ("shift_template_id");

CREATE INDEX "idx_fk_pub_403e8e0fba537194" ON "public"."crm_staff_shifts" USING "btree" ("swap_requested_by");

CREATE INDEX "idx_fk_pub_4975efe8a3cfcae2" ON "public"."crm_staff_shifts" USING "btree" ("swap_approved_by");

CREATE INDEX "idx_fk_pub_a2d98161b46a418b" ON "public"."crm_staff_shifts" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_a2e078928249573d" ON "public"."crm_staff_shifts" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_f624e203277b9a55" ON "public"."crm_staff_shifts" USING "btree" ("location_id");

CREATE INDEX "crm_staff_time_clock_open_idx" ON "public"."crm_staff_time_clock_entries" USING "btree" ("staff_id") WHERE ("clock_out" IS NULL);

CREATE INDEX "idx_fk_pub_5b02079e56a0ea00" ON "public"."crm_staff_time_clock_entries" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_fk_pub_b0fa137122811c15" ON "public"."crm_staff_training_records" USING "btree" ("tenant_id", "staff_id");

CREATE INDEX "idx_fk_pub_920e443f19ecf5f8" ON "public"."crm_surcharges" USING "btree" ("applies_to_service_id");

CREATE INDEX "idx_crm_time_off_range" ON "public"."crm_time_off_requests" USING "btree" ("tenant_id", "staff_id", "starts_on", "ends_on") WHERE ("status" = 'approved'::"text");

CREATE INDEX "idx_fk_pub_a31e37d78429b71a" ON "public"."crm_time_off_requests" USING "btree" ("reviewed_by");

CREATE INDEX "idx_fk_pub_c115a56317794f55" ON "public"."crm_time_off_requests" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_130628df42b34e66" ON "public"."crm_waitlist" USING "btree" ("tenant_id", "pet_id");

CREATE INDEX "idx_fk_pub_861e90e92745ba72" ON "public"."crm_waitlist" USING "btree" ("tenant_id", "preferred_groomer_id");

CREATE INDEX "idx_fk_pub_be2d05d84193d664" ON "public"."crm_waitlist" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_d14c0bc1648653e8" ON "public"."crm_waitlist" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_d453c9190c33d8fd" ON "public"."crm_waitlist" USING "btree" ("tenant_id", "service_id");

CREATE INDEX "idx_fk_pub_efbdcf028974cd48" ON "public"."crm_waitlist" USING "btree" ("tenant_id", "location_id");

CREATE UNIQUE INDEX IF NOT EXISTS customer_ai_disclosure_acks_key
  ON public.customer_ai_disclosure_acks (tenant_id, customer_id, feature) WHERE customer_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS customer_ai_disclosure_acks_tenant_idx
  ON public.customer_ai_disclosure_acks (tenant_id, acknowledged_at DESC);

CREATE INDEX IF NOT EXISTS "idx_customer_ai_disclosure_acks_user_id" ON public."customer_ai_disclosure_acks" ("user_id");

CREATE INDEX IF NOT EXISTS "idx_customer_memberships_customer_id" ON public."customer_memberships" ("customer_id");

CREATE INDEX IF NOT EXISTS "idx_customer_memberships_plan_id" ON public."customer_memberships" ("plan_id");

CREATE INDEX IF NOT EXISTS "idx_customer_memberships_tenant_id" ON public."customer_memberships" ("tenant_id");

CREATE INDEX "customer_notifications_owner_idx" ON "public"."customer_notifications" USING "btree" ("tenant_id", "customerId", "createdAt" DESC);

CREATE INDEX "customer_notifications_unread_idx" ON "public"."customer_notifications" USING "btree" ("customerId", "readAt") WHERE ("readAt" IS NULL);

CREATE INDEX "idx_fk_pub_54838b9a5069dff0" ON "public"."customer_statements" USING "btree" ("customer_id");

CREATE INDEX "statements_tenant_idx" ON "public"."customer_statements" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS customer_wishlist_items_customer_idx
  ON public.customer_wishlist_items (tenant_id, customer_id, created_at DESC);

CREATE INDEX "customers_search_vector_gin_idx" ON "public"."customers" USING "gin" ("search_vector");

CREATE INDEX "customers_tenant_idx" ON "public"."customers" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_49d56ac17ba3ddb8" ON "public"."customers" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_4b0f6a6e8fdd1f1b" ON "public"."customers" USING "btree" ("ar_account_id");

CREATE INDEX "idx_fk_pub_c416c72d5887202f" ON "public"."customers" USING "btree" ("ap_account_id");

CREATE UNIQUE INDEX "ux_customers_email" ON "public"."customers" USING "btree" ("tenant_id", "lower"("email"));

CREATE INDEX IF NOT EXISTS dropship_pipe_attempts_state_idx
  ON public.dropship_pipe_attempts (state, updated_at);

CREATE INDEX IF NOT EXISTS dropship_pipe_attempts_supplier_order_idx
  ON public.dropship_pipe_attempts (supplier_order_id);

CREATE INDEX IF NOT EXISTS dropship_pipe_mappings_cache_key_idx
  ON public.dropship_pipe_mappings (cache_key);

CREATE INDEX "email_messages_tenant_id_idx" ON "public"."email_messages" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS email_messages_prune_idx
  ON public.email_messages (status, "createdAt");

CREATE INDEX employee_notifications_staff_idx
  ON public.employee_notifications (tenant_id, staff_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_employee_notifications_staff_id" ON public."employee_notifications" ("staff_id");

CREATE INDEX "idx_fk_pub_289ce04e752f8d75" ON "public"."erp_audit_log" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_7ece7da5a5e2ee16" ON "public"."erp_audit_log" USING "btree" ("actor_id");

CREATE INDEX "idx_fk_pub_0708084aeeba457b" ON "public"."erp_goods_receipt_lines" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_2a3d02a32700d003" ON "public"."erp_goods_receipt_lines" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_2dac590aa3b3660c" ON "public"."erp_goods_receipt_lines" USING "btree" ("tenant_id", "purchase_order_line_id");

CREATE INDEX "idx_fk_pub_5f7b51201a139914" ON "public"."erp_goods_receipt_lines" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_86a147dfaaf87733" ON "public"."erp_goods_receipt_lines" USING "btree" ("tenant_id", "lot_id");

CREATE INDEX "idx_fk_pub_f95c88f1e87fbada" ON "public"."erp_goods_receipt_lines" USING "btree" ("tenant_id", "receipt_id");

CREATE INDEX "idx_fk_pub_23b10060a10e30d6" ON "public"."erp_goods_receipts" USING "btree" ("tenant_id", "purchase_order_id");

CREATE INDEX "idx_fk_pub_4942c90b03ae89c8" ON "public"."erp_goods_receipts" USING "btree" ("received_by");

CREATE INDEX "idx_fk_pub_e4cfa22554d32fab" ON "public"."erp_goods_receipts" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_2484fad18408ddee" ON "public"."erp_inventory_cost_layers" USING "btree" ("tenant_id", "lot_id");

CREATE INDEX "idx_fk_pub_31dd77d2151ef6cf" ON "public"."erp_inventory_cost_layers" USING "btree" ("tenant_id", "source_movement_id");

CREATE INDEX "idx_fk_pub_95a88e0abeabc347" ON "public"."erp_inventory_cost_layers" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_bab8658cc2fca617" ON "public"."erp_inventory_cost_layers" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_e43612e00c150ebb" ON "public"."erp_inventory_cost_layers" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_0e7c6eb5e5b93cc7" ON "public"."erp_inventory_count_lines" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_3b7feda4b92bb8cd" ON "public"."erp_inventory_count_lines" USING "btree" ("counted_by");

CREATE INDEX "idx_fk_pub_8dfb95ea764b2c2b" ON "public"."erp_inventory_count_lines" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_d0d5d5fdaaa8373e" ON "public"."erp_inventory_count_lines" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_ef63d75266a70698" ON "public"."erp_inventory_count_lines" USING "btree" ("tenant_id", "count_session_id");

CREATE INDEX "idx_fk_pub_0b8faa72249f6ca5" ON "public"."erp_inventory_count_sessions" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_300c3ff33571df3f" ON "public"."erp_inventory_count_sessions" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_a4aac9bf367d2383" ON "public"."erp_inventory_count_sessions" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_2184ca970f625842" ON "public"."erp_inventory_reservations" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_25bfda01f71430c4" ON "public"."erp_inventory_reservations" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_5e9622664613c814" ON "public"."erp_inventory_reservations" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_8a6326bee7795bd0" ON "public"."erp_inventory_reservations" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_ba8c3c28b2f353a8" ON "public"."erp_inventory_reservations" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_16519fc7cf57eaf1" ON "public"."erp_inventory_serial_numbers" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_42ca21dd6fdc7a0f" ON "public"."erp_inventory_serial_numbers" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_9beb73fc1b91f76c" ON "public"."erp_inventory_serial_numbers" USING "btree" ("tenant_id", "lot_id");

CREATE INDEX "idx_fk_pub_14527b8f268dc4a3" ON "public"."erp_inventory_transfer_lines" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_2891a4545451609d" ON "public"."erp_inventory_transfer_lines" USING "btree" ("tenant_id", "transfer_id");

CREATE INDEX "idx_fk_pub_c2d167e7ec28d72d" ON "public"."erp_inventory_transfer_lines" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_7c8fe05086dc192c" ON "public"."erp_inventory_transfers" USING "btree" ("tenant_id", "to_warehouse_id");

CREATE INDEX "idx_fk_pub_acc67f2aa7439a1b" ON "public"."erp_inventory_transfers" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_f85d56625464df87" ON "public"."erp_inventory_transfers" USING "btree" ("tenant_id", "from_warehouse_id");

CREATE INDEX "idx_fk_pub_07de033c379f0fd5" ON "public"."erp_package_items" USING "btree" ("tenant_id", "package_id");

CREATE INDEX "idx_fk_pub_1799cdef81a09116" ON "public"."erp_package_items" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_54a73b0cdbc0341c" ON "public"."erp_package_items" USING "btree" ("tenant_id", "fulfillment_line_id");

CREATE INDEX "idx_fk_pub_e5cde182e6acde35" ON "public"."erp_package_items" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_490679e07e1c3c29" ON "public"."erp_packages" USING "btree" ("tenant_id", "fulfillment_id");

CREATE INDEX "idx_fk_pub_4adcf569ed04021e" ON "public"."erp_packages" USING "btree" ("packed_by");

CREATE INDEX "idx_fk_pub_6c56f2f77118e1f2" ON "public"."erp_pick_task_lines" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_76d4845f5c7fdc8f" ON "public"."erp_pick_task_lines" USING "btree" ("tenant_id", "location_id");

CREATE INDEX "idx_fk_pub_7760d990df8d620c" ON "public"."erp_pick_task_lines" USING "btree" ("tenant_id", "pick_task_id");

CREATE INDEX "idx_fk_pub_7f42bdaea8dc9f77" ON "public"."erp_pick_task_lines" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_e126b688070670a7" ON "public"."erp_pick_task_lines" USING "btree" ("tenant_id", "fulfillment_line_id");

CREATE INDEX "idx_fk_pub_25c7fdf845303734" ON "public"."erp_pick_tasks" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_28b12c3f843a54ff" ON "public"."erp_pick_tasks" USING "btree" ("tenant_id", "fulfillment_id");

CREATE INDEX "idx_fk_pub_bb0bd8fdc9a2b94c" ON "public"."erp_pick_tasks" USING "btree" ("tenant_id", "wave_id");

CREATE INDEX "idx_fk_pub_c8cd996a320ecfaf" ON "public"."erp_pick_tasks" USING "btree" ("assigned_to");

CREATE INDEX "idx_fk_pub_8b4814aba20ee950" ON "public"."erp_pick_waves" USING "btree" ("created_by");

CREATE INDEX "idx_fk_pub_ae042d2f07dab9f3" ON "public"."erp_pick_waves" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_1e3e051553f73622" ON "public"."erp_product_barcodes" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_eaaf4b46f5b2f881" ON "public"."erp_product_categories" USING "btree" ("parent_id");

CREATE INDEX "idx_fk_pub_01bfcf007755437c" ON "public"."erp_product_skus" USING "btree" ("tenant_id", "variant_id");

CREATE INDEX "idx_fk_pub_c4f17a8c9f0574c1" ON "public"."erp_product_skus" USING "btree" ("tenant_id", "product_id");

CREATE INDEX "idx_fk_pub_f1f9d1e41530904a" ON "public"."erp_product_variants" USING "btree" ("tenant_id", "product_id");

CREATE INDEX "idx_fk_pub_4146a2f20dcf5463" ON "public"."erp_products" USING "btree" ("category_id");

CREATE INDEX IF NOT EXISTS idx_erp_products_name_trgm
  ON public.erp_products USING gin (name gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_erp_products_brand_trgm
  ON public.erp_products USING gin (brand gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_erp_products_description_trgm
  ON public.erp_products USING gin (description gin_trgm_ops);

CREATE INDEX "idx_fk_pub_6828a0bbb383a223" ON "public"."erp_replenishment_recommendations" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_7af47c31e800dcc9" ON "public"."erp_replenishment_recommendations" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_be3048abc8f17cc2" ON "public"."erp_replenishment_recommendations" USING "btree" ("tenant_id", "warehouse_id");

CREATE INDEX "idx_fk_pub_f24c3d8c8c62cdf8" ON "public"."erp_replenishment_recommendations" USING "btree" ("tenant_id", "vendor_id");

CREATE INDEX "idx_fk_pub_25713f8e1f3d24b8" ON "public"."erp_return_inspections" USING "btree" ("inspected_by");

CREATE INDEX "idx_fk_pub_b0f60c742c772914" ON "public"."erp_return_inspections" USING "btree" ("tenant_id", "rma_id");

CREATE INDEX "idx_fk_pub_bed2a0decdb8c32c" ON "public"."erp_return_inspections" USING "btree" ("tenant_id", "return_line_id");

CREATE INDEX "idx_fk_pub_dcd56d75d1af2ddf" ON "public"."erp_return_inspections" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_1280113497a54224" ON "public"."erp_return_refunds" USING "btree" ("tenant_id", "rma_id");

CREATE INDEX "idx_fk_pub_dadb9baab84f0df9" ON "public"."erp_return_refunds" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_42ce19b3ff2ab611" ON "public"."erp_shipping_methods" USING "btree" ("tenant_id", "carrier_id");

CREATE INDEX "idx_fk_pub_31a648f919210495" ON "public"."erp_tracking_events" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_56ab643aa1217ff7" ON "public"."erp_tracking_events" USING "btree" ("tenant_id", "shipment_id");

CREATE INDEX "idx_fk_pub_6060a75282eaaa5d" ON "public"."erp_vendor_items" USING "btree" ("tenant_id", "vendor_id");

CREATE INDEX "idx_fk_pub_970d8b7e3a822c7b" ON "public"."erp_vendor_items" USING "btree" ("tenant_id", "sku_id");

CREATE INDEX "idx_fk_pub_9fb4451d582dc91b" ON "public"."erp_vendor_items" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_1e49fcf0a3086c07" ON "public"."estimate_items" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_3da1f3152985f578" ON "public"."estimate_items" USING "btree" ("product_id");

CREATE INDEX "idx_fk_pub_712649c2cb5c42c8" ON "public"."estimate_items" USING "btree" ("estimate_id");

CREATE INDEX "idx_fk_pub_77055abc8846c04b" ON "public"."estimate_items" USING "btree" ("account_id");

CREATE INDEX "estimates_tenant_idx" ON "public"."estimates" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_335daf4f48eb4b27" ON "public"."estimates" USING "btree" ("converted_invoice_id");

CREATE INDEX "idx_fk_pub_7ea4c5a6f049d513" ON "public"."estimates" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_a756877b2d5035d9" ON "public"."estimates" USING "btree" ("customer_id");

CREATE INDEX "faqs_tenant_id_idx" ON "public"."faqs" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_faqs_node_id" ON public."faqs" ("node_id");

CREATE INDEX IF NOT EXISTS feedback_submissions_tenant_created_idx
  ON public.feedback_submissions (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_feedback_submissions_support_ticket_id" ON public."feedback_submissions" ("support_ticket_id");

create index if not exists fsm_child_instances_case_idx
  on public.fsm_child_instances (case_id);

create index if not exists fsm_transitions_lookup_idx
  on public.fsm_transitions (type, from_state, event);

CREATE INDEX idx_fulfillment_label_attempts_order
  ON public.fulfillment_label_attempts (tenant_id, order_id);

CREATE INDEX idx_fulfillment_label_attempts_status
  ON public.fulfillment_label_attempts (tenant_id, status);

CREATE INDEX idx_fulfillment_package_lines_package
  ON public.fulfillment_package_lines (package_id);

CREATE INDEX idx_fulfillment_package_lines_item
  ON public.fulfillment_package_lines (order_item_id);

CREATE INDEX idx_fulfillment_packages_order
  ON public.fulfillment_packages (tenant_id, order_id);

CREATE INDEX idx_fulfillment_packages_seller
  ON public.fulfillment_packages (tenant_id, seller_id, state);

CREATE INDEX idx_fulfillment_packages_seller_order
  ON public.fulfillment_packages (seller_order_id);

CREATE INDEX "gallery_photos_tenant_id_idx" ON "public"."gallery_photos" USING "btree" ("tenant_id");

CREATE UNIQUE INDEX IF NOT EXISTS gated_brands_match_key_uidx
  ON public.gated_brands (match_key);

CREATE INDEX IF NOT EXISTS "idx_goods_receipt_lines_goods_receipt_id" ON public."goods_receipt_lines" ("goods_receipt_id");

CREATE INDEX IF NOT EXISTS "idx_goods_receipt_lines_po_line_id" ON public."goods_receipt_lines" ("po_line_id");

CREATE INDEX IF NOT EXISTS "idx_goods_receipts_location_id" ON public."goods_receipts" ("location_id");

CREATE INDEX IF NOT EXISTS "idx_goods_receipts_purchase_order_id" ON public."goods_receipts" ("purchase_order_id");

CREATE INDEX IF NOT EXISTS idx_google_ga4_landing_date
  ON public.google_ga4_landing_pages (property_id, report_date);

CREATE INDEX IF NOT EXISTS idx_google_indexing_submissions_recent
  ON public.google_indexing_submissions (status, last_submitted_at);

CREATE INDEX IF NOT EXISTS idx_google_indexing_submissions_status
  ON public.google_indexing_submissions (status, last_attempt_at);

CREATE INDEX IF NOT EXISTS idx_google_merchant_runs_recent
  ON public.google_merchant_sync_runs (finished_at DESC);

CREATE INDEX IF NOT EXISTS idx_google_merchant_sync_state
  ON public.google_merchant_sync_state (state);

CREATE INDEX IF NOT EXISTS idx_google_property_runs_leg_recent
  ON public.google_property_sync_runs (leg, finished_at DESC);

CREATE INDEX IF NOT EXISTS idx_google_sc_daily_date
  ON public.google_search_console_daily (property_url, report_date);

CREATE INDEX IF NOT EXISTS identity_grants_user_active
  ON public.identity_grants USING btree (user_id) WHERE status = 'active';

CREATE INDEX "invoice_items_tenant_id_idx" ON "public"."invoice_items" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_53a9e5a7e833b053" ON "public"."invoices" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_57e8feeb38ff634c" ON "public"."invoices" USING "btree" ("ar_account_id");

CREATE INDEX "idx_fk_pub_f7ffe673b82a17f1" ON "public"."invoices" USING "btree" ("currency");

CREATE INDEX "invoices_search_vector_gin_idx" ON "public"."invoices" USING "gin" ("search_vector");

CREATE INDEX "invoices_tenant_idx" ON "public"."invoices" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_2c82a64b7498df07" ON "public"."journal_entries" USING "btree" ("currency");

CREATE INDEX "je_source_idx" ON "public"."journal_entries" USING "btree" ("source", "source_id");

CREATE INDEX "je_tenant_date_idx" ON "public"."journal_entries" USING "btree" ("tenant_id", "entry_date");

CREATE INDEX "idx_fk_pub_1718ada42a4576f4" ON "public"."journal_lines" USING "btree" ("fc_currency");

CREATE INDEX "idx_fk_pub_79ec22d19824bbfb" ON "public"."journal_lines" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_8c2b1aafa41fc3b1" ON "public"."journal_lines" USING "btree" ("tax_id");

CREATE INDEX "jl_customer_idx" ON "public"."journal_lines" USING "btree" ("customer_id");

CREATE INDEX "jl_invoice_idx" ON "public"."journal_lines" USING "btree" ("invoice_id");

CREATE INDEX "jl_journal_idx" ON "public"."journal_lines" USING "btree" ("journal_id");

CREATE INDEX "jl_order_idx" ON "public"."journal_lines" USING "btree" ("order_id");

CREATE INDEX "jl_payment_idx" ON "public"."journal_lines" USING "btree" ("payment_id");

CREATE INDEX "jl_tenant_account_idx" ON "public"."journal_lines" USING "btree" ("tenant_id", "account_id");

CREATE INDEX IF NOT EXISTS jurisdiction_rules_jurisdiction_idx
  ON public.jurisdiction_rules (jurisdiction);

CREATE INDEX "idx_fk_pub_934b38a5126902d8" ON "public"."locations" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_locations_seller_id" ON public."locations" ("seller_id");

CREATE INDEX IF NOT EXISTS marketing_suppressions_lookup_idx
  ON public.marketing_suppressions (tenant_id, channel, contact);

CREATE UNIQUE INDEX IF NOT EXISTS message_flags_one_open_per_message
  ON public.message_flags (message_id) WHERE status = 'open';

CREATE INDEX IF NOT EXISTS message_flags_tenant_status_idx
  ON public.message_flags (tenant_id, status, created_at DESC);

CREATE INDEX "newsletter_tenant_id_idx" ON "public"."newsletter" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_node_associations_target_node_id" ON public."node_associations" ("target_node_id");

CREATE INDEX IF NOT EXISTS "idx_node_filter_values_attribute_value_id" ON public."node_filter_values" ("attribute_value_id");

CREATE INDEX "ix_node_filters_node" ON "public"."node_filters" USING "btree" ("node_id", "sort_order");

CREATE INDEX IF NOT EXISTS "idx_node_filters_attribute_id" ON public."node_filters" ("attribute_id");

CREATE INDEX "oauth_states_expires_idx" ON "public"."oauth_states" USING "btree" ("expires_at");

CREATE INDEX "ix_offers_variant" ON "public"."offers" USING "btree" ("variant_id", "status");

CREATE INDEX IF NOT EXISTS "idx_offers_tenant_id" ON public."offers" ("tenant_id");

create index if not exists onboarding_cases_tenant_state_idx
  on public.onboarding_cases (tenant_id, state);

create index if not exists onboarding_cases_tenant_type_idx
  on public.onboarding_cases (tenant_id, type);

create index if not exists onboarding_cases_user_idx
  on public.onboarding_cases (user_id) where user_id is not null;

create index if not exists onboarding_cases_email_idx
  on public.onboarding_cases (tenant_id, applicant_email);

create index if not exists onboarding_cases_applicant_token_hash_idx
  on public.onboarding_cases (applicant_token_hash)
  where applicant_token_hash is not null;

create index if not exists onboarding_events_case_idx
  on public.onboarding_events (case_id, created_at);

create index if not exists onboarding_gates_case_idx
  on public.onboarding_gates (case_id);

create index if not exists onboarding_gates_status_idx
  on public.onboarding_gates (status) where status in ('pending','in_progress','pending_vendor','blocked','needs_info');

create index if not exists onboarding_gates_expires_idx
  on public.onboarding_gates (expires_at) where expires_at is not null;

CREATE INDEX IF NOT EXISTS idx_order_cases_tenant_order
  ON public.order_cases (tenant_id, order_id);

CREATE INDEX IF NOT EXISTS idx_order_cases_tenant_customer
  ON public.order_cases (tenant_id, customer_id);

CREATE UNIQUE INDEX IF NOT EXISTS order_customers_tenant_email_unique
  ON public.order_customers (tenant_id, lower(email));

CREATE INDEX IF NOT EXISTS order_customers_tenant_idx
  ON public.order_customers (tenant_id);

CREATE INDEX IF NOT EXISTS order_customers_auth_user_idx
  ON public.order_customers (auth_user_id);

CREATE INDEX IF NOT EXISTS partner_application_documents_app_idx
  ON public.partner_application_documents (application_kind, application_id, created_at);

CREATE INDEX IF NOT EXISTS partner_application_documents_tenant_idx
  ON public.partner_application_documents (tenant_id, application_kind, created_at);

CREATE INDEX IF NOT EXISTS partner_application_documents_seller_idx
  ON public.partner_application_documents (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_partner_application_documents_seller_id" ON public."partner_application_documents" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_partner_application_documents_verification_task_id" ON public."partner_application_documents" ("verification_task_id");

CREATE INDEX IF NOT EXISTS pawzly_ai_preferences_user_idx
  ON public.pawzly_ai_preferences (tenant_id, user_id);

CREATE INDEX IF NOT EXISTS "idx_pawzly_ai_preferences_user_id" ON public."pawzly_ai_preferences" ("user_id");

CREATE INDEX IF NOT EXISTS pawzly_chat_messages_session_idx ON pawzly_chat_messages (session_id, created_at);

CREATE INDEX IF NOT EXISTS pawzly_chat_sessions_user_idx ON pawzly_chat_sessions (auth_user_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS "idx_pawzly_chat_sessions_tenant_id" ON public."pawzly_chat_sessions" ("tenant_id");

CREATE INDEX "idx_fk_pub_0a1e0cf23695114b" ON "public"."payment_transactions" USING "btree" ("ar_account_id");

CREATE INDEX "idx_fk_pub_42fc63d5e72c3e89" ON "public"."payment_transactions" USING "btree" ("deposit_account_id");

CREATE INDEX "payment_transactions_booking_idx" ON "public"."payment_transactions" USING "btree" ("booking_id");

CREATE INDEX "payment_transactions_connected_account_id_idx" ON "public"."payment_transactions" USING "btree" ("connected_account_id");

CREATE INDEX "payment_transactions_created_idx" ON "public"."payment_transactions" USING "btree" ("created_at" DESC);

CREATE INDEX "payment_transactions_customer_idx" ON "public"."payment_transactions" USING "btree" ("customer_id");

CREATE INDEX "payment_transactions_invoice_idx" ON "public"."payment_transactions" USING "btree" ("invoice_id");

CREATE INDEX "payment_transactions_order_idx" ON "public"."payment_transactions" USING "btree" ("order_id");

CREATE INDEX "payment_transactions_provider_idx" ON "public"."payment_transactions" USING "btree" ("provider_transaction_id");

CREATE UNIQUE INDEX "payment_transactions_provider_tx_id_uniq" ON "public"."payment_transactions" USING "btree" ("provider_transaction_id");

CREATE INDEX "payment_transactions_search_vector_gin_idx" ON "public"."payment_transactions" USING "gin" ("search_vector");

CREATE INDEX "payment_transactions_tenant_idx" ON "public"."payment_transactions" USING "btree" ("tenant_id");

CREATE INDEX idx_paypal_webhook_events_type_received
  ON public.paypal_webhook_events (event_type, received_at);

CREATE INDEX "idx_fk_pub_4205a102126443e6" ON "public"."payroll_employees" USING "btree" ("wage_account_id");

CREATE INDEX "idx_fk_pub_80ca63fe2b3ffbca" ON "public"."payroll_employees" USING "btree" ("staff_id");

CREATE INDEX "idx_fk_pub_a1b103ecdc183303" ON "public"."payroll_employees" USING "btree" ("tax_payable_account_id");

CREATE INDEX "pe_tenant_idx" ON "public"."payroll_employees" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_1656a96ce69a7bed" ON "public"."payroll_run_items" USING "btree" ("timesheet_id");

CREATE INDEX "idx_fk_pub_323928707ed2285f" ON "public"."payroll_run_items" USING "btree" ("payroll_run_id");

CREATE INDEX "idx_fk_pub_d908a9a61178ac2e" ON "public"."payroll_run_items" USING "btree" ("employee_id");

CREATE INDEX "idx_fk_pub_367b81573be8563a" ON "public"."payroll_runs" USING "btree" ("journal_id");

CREATE INDEX "pr_tenant_idx" ON "public"."payroll_runs" USING "btree" ("tenant_id");

CREATE INDEX "ptf_tenant_idx" ON "public"."payroll_tax_forms" USING "btree" ("tenant_id");

CREATE INDEX "pt_employee_idx" ON "public"."payroll_timesheets" USING "btree" ("employee_id");

CREATE INDEX "pt_tenant_idx" ON "public"."payroll_timesheets" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS pdp_behavior_scores_item_idx
  ON public.pdp_behavior_scores (item, kind);

CREATE UNIQUE INDEX "perk_ledger_idem" ON "public"."perk_ledger" USING "btree" ("tenant_id", "source", "source_id") WHERE (("source_id" IS NOT NULL) AND ("source" <> 'manual'::"text"));

CREATE INDEX "perk_ledger_user" ON "public"."perk_ledger" USING "btree" ("tenant_id", "user_id", "created_at" DESC);

CREATE INDEX IF NOT EXISTS "idx_perk_ledger_user_id" ON public."perk_ledger" ("user_id");

CREATE INDEX platform_account_subscriptions_account_idx
  ON public.platform_account_subscriptions (tenant_id, account_user_id);

CREATE UNIQUE INDEX platform_account_subscriptions_live_uq
  ON public.platform_account_subscriptions (tenant_id, account_user_id, offer_id)
  WHERE status IN ('pending','trialing','active','past_due');

CREATE INDEX IF NOT EXISTS "idx_platform_account_subscriptions_tenant_id_offer_id" ON public."platform_account_subscriptions" ("tenant_id", "offer_id");

CREATE INDEX "idx_fk_pub_6e431a300d9b0c73" ON "public"."platform_admin_access_log" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_ed7c97d715ec1626" ON "public"."platform_admin_access_log" USING "btree" ("actor_user_id");

CREATE INDEX "idx_fk_pub_0758b92f8ced55b9" ON "public"."platform_backups" USING "btree" ("requested_by");

CREATE INDEX IF NOT EXISTS platform_capabilities_tenant_id_idx
  ON public.platform_capabilities USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS platform_capabilities_object_code_idx
  ON public.platform_capabilities USING btree (object_code);

CREATE INDEX "idx_fk_pub_70f6804165079d22" ON "public"."platform_customer_identity_links" USING "btree" ("tenant_id", "acct_customer_id");

CREATE INDEX "idx_fk_pub_bf73573f51cdd84d" ON "public"."platform_customer_identity_links" USING "btree" ("tenant_id", "crm_customer_id");

CREATE INDEX platform_feature_flags_tenant_audience_idx
  ON public.platform_feature_flags (tenant_id, audience);

CREATE INDEX "idx_fk_pub_62a630c8c517e1b3" ON "public"."platform_integration_health_registry" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS platform_lens_fields_tenant_id_idx
  ON public.platform_lens_fields USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS platform_lens_labels_tenant_id_idx
  ON public.platform_lens_labels USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS platform_lenses_tenant_id_idx
  ON public.platform_lenses USING btree (tenant_id);

CREATE INDEX IF NOT EXISTS platform_lenses_object_code_idx
  ON public.platform_lenses USING btree (object_code);

CREATE INDEX IF NOT EXISTS platform_objects_tenant_id_idx
  ON public.platform_objects USING btree (tenant_id);

CREATE INDEX "idx_fk_pub_50eee81a1e582b8f" ON "public"."platform_quick_links" USING "btree" ("created_by");

CREATE INDEX platform_subscription_offers_tenant_active_idx
  ON public.platform_subscription_offers (tenant_id, is_active);

CREATE INDEX IF NOT EXISTS platform_tools_tenant_id_idx
  ON public.platform_tools USING btree (tenant_id);

CREATE INDEX "idx_fk_pub_5c104f3090592660" ON "public"."platform_vendor_identity_links" USING "btree" ("tenant_id", "acct_vendor_id");

CREATE INDEX "idx_fk_pub_e190ae1942898798" ON "public"."platform_vendor_identity_links" USING "btree" ("tenant_id", "erp_vendor_id");

CREATE INDEX "policies_tenant_id_idx" ON "public"."policies" USING "btree" ("tenant_id");

CREATE INDEX "portal_account_links_email_lower_idx" ON "public"."portal_account_links" USING "btree" ("lower"("email"));

CREATE INDEX "portal_account_links_entity_idx" ON "public"."portal_account_links" USING "btree" ("entity_type", "entity_id");

CREATE UNIQUE INDEX "portal_account_links_provider_email_uniq" ON "public"."portal_account_links" USING "btree" ("provider", "lower"("email"));

CREATE INDEX "portal_account_links_tenant_idx" ON "public"."portal_account_links" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_135185fc7bf21fc2" ON "public"."portal_customer_accounts" USING "btree" ("tenant_id", "customer_id");

CREATE INDEX "idx_fk_pub_aa267bb005b7804a" ON "public"."portal_customer_accounts" USING "btree" ("tenant_id", "invited_by");

CREATE INDEX "idx_fk_pub_2bd8528e67d2b0b5" ON "public"."portal_magic_links" USING "btree" ("tenant_id", "requested_by");

CREATE INDEX "idx_fk_pub_2dff9d2ba5385454" ON "public"."portal_magic_links" USING "btree" ("tenant_id", "appointment_id");

CREATE INDEX "idx_fk_pub_47d1fba146ce3b65" ON "public"."portal_magic_links" USING "btree" ("tenant_id", "customer_id");

CREATE UNIQUE INDEX "portal_magic_links_open_idx" ON "public"."portal_magic_links" USING "btree" ("customer_id", "purpose") WHERE ("used_at" IS NULL);

CREATE INDEX IF NOT EXISTS "idx_portal_user_preferences_tenant_id" ON public."portal_user_preferences" ("tenant_id");

CREATE INDEX IF NOT EXISTS idx_pos_stock_alerts_tenant_created
  ON public.pos_stock_alerts (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_pos_stock_alerts_sale
  ON public.pos_stock_alerts (sale_id);

CREATE INDEX IF NOT EXISTS "idx_pos_stock_alerts_sale_line_id" ON public."pos_stock_alerts" ("sale_line_id");

CREATE INDEX IF NOT EXISTS "idx_pos_stock_alerts_sku_id" ON public."pos_stock_alerts" ("sku_id");

CREATE INDEX IF NOT EXISTS "idx_pos_stock_alerts_tenant_id_sale_id" ON public."pos_stock_alerts" ("tenant_id", "sale_id");

CREATE INDEX IF NOT EXISTS "idx_pos_stock_alerts_tenant_id_warehouse_id" ON public."pos_stock_alerts" ("tenant_id", "warehouse_id");

CREATE INDEX "pricing_packages_tenant_id_idx" ON "public"."pricing_packages" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_privacy_request_details_tenant_id_ticket_id" ON public."privacy_request_details" ("tenant_id", "ticket_id");

CREATE INDEX "ix_pav_facet" ON "public"."product_attribute_values" USING "btree" ("attribute_id", "attribute_value_id");

CREATE UNIQUE INDEX "ux_pav_enum" ON "public"."product_attribute_values" USING "btree" ("product_id", "attribute_id", "attribute_value_id") WHERE ("attribute_value_id" IS NOT NULL);

CREATE INDEX IF NOT EXISTS "idx_product_attribute_values_attribute_value_id" ON public."product_attribute_values" ("attribute_value_id");

CREATE INDEX "ix_product_nodes_node" ON "public"."product_nodes" USING "btree" ("node_id");

CREATE UNIQUE INDEX "ux_product_primary_node" ON "public"."product_nodes" USING "btree" ("product_id") WHERE "is_primary";

CREATE INDEX IF NOT EXISTS "idx_product_relations_product_id" ON public."product_relations" ("product_id");

CREATE INDEX "promo_redemptions_lookup" ON "public"."promo_redemptions" USING "btree" ("tenant_id", "promo_id", "email");

CREATE INDEX IF NOT EXISTS "idx_promo_redemptions_promo_id" ON public."promo_redemptions" ("promo_id");

CREATE INDEX IF NOT EXISTS "idx_promo_redemptions_user_id" ON public."promo_redemptions" ("user_id");

CREATE INDEX "promos_tenant_status" ON "public"."promos" USING "btree" ("tenant_id", "status");

CREATE INDEX "idx_fk_pub_29f44abfd164e208" ON "public"."purchase_order_items" USING "btree" ("inventory_item_id");

CREATE INDEX "idx_fk_pub_75b3d74546ed063b" ON "public"."purchase_order_items" USING "btree" ("product_id");

CREATE INDEX "idx_fk_pub_b6e9be2de9e58fd0" ON "public"."purchase_order_items" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_d33252ecbb6a03f5" ON "public"."purchase_order_items" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_ee595206f39e0336" ON "public"."purchase_order_items" USING "btree" ("purchase_order_id");

CREATE INDEX "ix_pol_node" ON "public"."purchase_order_lines" USING "btree" ("node_id");

CREATE INDEX IF NOT EXISTS "idx_purchase_order_lines_variant_id" ON public."purchase_order_lines" ("variant_id");

CREATE INDEX "idx_fk_pub_4fc23746223428bf" ON "public"."purchase_orders" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_96bf7bb99743bf48" ON "public"."purchase_orders" USING "btree" ("converted_bill_id");

CREATE INDEX "idx_fk_pub_b81930145ee9d0dc" ON "public"."purchase_orders" USING "btree" ("vendor_id");

CREATE INDEX "ix_po_brand_status" ON "public"."purchase_orders" USING "btree" ("brand_id", "status");

CREATE INDEX "purchase_orders_tenant_idx" ON "public"."purchase_orders" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_07deb3182b39e0b0" ON "public"."receipt_items" USING "btree" ("receipt_id");

CREATE INDEX "idx_fk_pub_3333159f75aad2e6" ON "public"."receipt_items" USING "btree" ("inventory_item_id");

CREATE INDEX "idx_fk_pub_4c959ef49321ea1e" ON "public"."receipt_items" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_668adea6a0abc73f" ON "public"."receipt_items" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_e9ca5adc6b5fabde" ON "public"."receipt_items" USING "btree" ("product_id");

CREATE INDEX "idx_fk_pub_58849b77626c7607" ON "public"."receipts" USING "btree" ("deposit_account_id");

CREATE INDEX "idx_fk_pub_86838fa13dc3fb5c" ON "public"."receipts" USING "btree" ("revenue_account_id");

CREATE INDEX "idx_fk_pub_e1ce1d0e2d69174f" ON "public"."receipts" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_f15183af8616d6df" ON "public"."receipts" USING "btree" ("journal_id");

CREATE INDEX "idx_fk_pub_fa9c133b77ef8d3a" ON "public"."receipts" USING "btree" ("customer_id");

CREATE INDEX "receipts_tenant_idx" ON "public"."receipts" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_d1d194e07cd77755" ON "public"."reconciliations" USING "btree" ("tenant_id");

CREATE INDEX "idx_fk_pub_f1729777d9b78fc4" ON "public"."reconciliations" USING "btree" ("bank_account_id");

CREATE INDEX "idx_fk_pub_714f66d630ba951d" ON "public"."recurring_invoice_items" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_c602586687205295" ON "public"."recurring_invoice_items" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_dab9ce1a2cf26949" ON "public"."recurring_invoice_items" USING "btree" ("recurring_id");

CREATE INDEX "idx_fk_pub_fbc4e1d69f745dac" ON "public"."recurring_invoice_items" USING "btree" ("product_id");

CREATE INDEX "idx_fk_pub_2d58077aed63e79c" ON "public"."recurring_invoices" USING "btree" ("currency");

CREATE INDEX "idx_fk_pub_a9184f613a7ebaf2" ON "public"."recurring_invoices" USING "btree" ("customer_id");

CREATE INDEX "recurring_tenant_idx" ON "public"."recurring_invoices" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_related_search_page_products_product_id" ON public."related_search_page_products" ("product_id");

CREATE INDEX "ix_related_target" ON "public"."related_search_pages" USING "btree" ("target_node_id");

CREATE UNIQUE INDEX "ux_related_legacy_path" ON "public"."related_search_pages" USING "btree" ("tenant_id", "legacy_path") WHERE ("legacy_path" IS NOT NULL);

CREATE INDEX IF NOT EXISTS return_policy_rules_tenant_idx
  ON public.return_policy_rules (tenant_id, scope, is_active);

CREATE UNIQUE INDEX IF NOT EXISTS return_policy_rules_one_global_idx
  ON public.return_policy_rules (tenant_id)
  WHERE scope = 'global' AND is_active AND NOT is_legal_minimum;

CREATE UNIQUE INDEX IF NOT EXISTS return_policy_rules_one_category_idx
  ON public.return_policy_rules (tenant_id, category_id)
  WHERE scope = 'category' AND category_id IS NOT NULL AND is_active AND NOT is_legal_minimum;

CREATE UNIQUE INDEX IF NOT EXISTS return_policy_rules_one_legal_minimum_idx
  ON public.return_policy_rules (tenant_id)
  WHERE is_legal_minimum AND is_active;

CREATE INDEX IF NOT EXISTS "idx_reviews_customer_id" ON public."reviews" ("customer_id");

CREATE INDEX IF NOT EXISTS "idx_reviews_tenant_id" ON public."reviews" ("tenant_id");

CREATE INDEX "idx_fk_pub_36c9f2358c6b3f5a" ON "public"."sales_order_items" USING "btree" ("product_id");

CREATE INDEX "idx_fk_pub_504fb70df66245b0" ON "public"."sales_order_items" USING "btree" ("inventory_item_id");

CREATE INDEX "idx_fk_pub_59d482d62c967887" ON "public"."sales_order_items" USING "btree" ("tax_id");

CREATE INDEX "idx_fk_pub_60c224cd67919b9f" ON "public"."sales_order_items" USING "btree" ("sales_order_id");

CREATE INDEX "idx_fk_pub_dcfa32567842492c" ON "public"."sales_order_items" USING "btree" ("account_id");

CREATE INDEX "idx_fk_pub_2e4fe2edd2f8f421" ON "public"."sales_orders" USING "btree" ("customer_id");

CREATE INDEX "idx_fk_pub_71b84318e9c6ad0f" ON "public"."sales_orders" USING "btree" ("converted_invoice_id");

CREATE INDEX "idx_fk_pub_ddd6cc966ccad208" ON "public"."sales_orders" USING "btree" ("currency");

CREATE INDEX "sales_orders_tenant_idx" ON "public"."sales_orders" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS search_events_tenant_time_idx
  ON public.search_events (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS search_events_query_idx
  ON public.search_events (tenant_id, lower(query));

CREATE UNIQUE INDEX IF NOT EXISTS seller_1099k_generations_key
  ON public.seller_1099k_generations (tenant_id, seller_id, tax_year);

CREATE INDEX IF NOT EXISTS seller_1099k_generations_year_idx
  ON public.seller_1099k_generations (tenant_id, tax_year);

CREATE INDEX IF NOT EXISTS "idx_seller_1099k_generations_seller_id" ON public."seller_1099k_generations" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_ad_campaigns_tenant_seller_idx
  ON public.seller_ad_campaigns (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_ad_campaigns_listing_id" ON public."seller_ad_campaigns" ("listing_id");

CREATE INDEX IF NOT EXISTS "idx_seller_ad_campaigns_seller_id" ON public."seller_ad_campaigns" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_advertising_enrollments_tenant_seller_idx
  ON public.seller_advertising_enrollments (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_advertising_enrollments_seller_id" ON public."seller_advertising_enrollments" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_seller_brand_authorizations_brand_id" ON public."seller_brand_authorizations" ("brand_id");

CREATE INDEX IF NOT EXISTS "idx_seller_category_approvals_node_id" ON public."seller_category_approvals" ("node_id");

create index if not exists seller_customer_messages_tenant_seller_customer_idx
  on public.seller_customer_messages (tenant_id, seller_id, customer_key, created_at desc);

CREATE INDEX IF NOT EXISTS "idx_seller_customer_messages_seller_id" ON public."seller_customer_messages" ("seller_id");

create index if not exists seller_customer_notes_tenant_seller_idx
  on public.seller_customer_notes (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_customer_notes_seller_id" ON public."seller_customer_notes" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_data_processing_tenant_seller_idx
  ON public.seller_data_processing (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_data_processing_seller_id" ON public."seller_data_processing" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_dpa_acceptances_tenant_seller_idx
  ON public.seller_dpa_acceptances (tenant_id, seller_id, signed_at DESC);

CREATE INDEX IF NOT EXISTS "idx_seller_dpa_acceptances_policy_id" ON public."seller_dpa_acceptances" ("policy_id");

CREATE INDEX IF NOT EXISTS "idx_seller_dpa_acceptances_seller_id" ON public."seller_dpa_acceptances" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_email_templates_seller_idx
  ON public.seller_email_templates (tenant_id, seller_id);

CREATE UNIQUE INDEX IF NOT EXISTS seller_inventory_settings_seller_uq
  ON public.seller_inventory_settings (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_inventory_settings_seller_id" ON public."seller_inventory_settings" ("seller_id");

CREATE INDEX seller_live_promotions_stream_idx
  ON public.seller_live_promotions (live_stream_id, sort_order);

CREATE INDEX IF NOT EXISTS "idx_seller_live_promotions_listing_id" ON public."seller_live_promotions" ("listing_id");

CREATE INDEX IF NOT EXISTS "idx_seller_live_promotions_tenant_id" ON public."seller_live_promotions" ("tenant_id");

CREATE INDEX IF NOT EXISTS seller_live_settings_tenant_idx
  ON public.seller_live_settings (tenant_id);

CREATE INDEX seller_live_streams_tenant_seller_idx
  ON public.seller_live_streams (tenant_id, seller_id, created_at DESC);

CREATE INDEX seller_live_streams_tenant_status_idx
  ON public.seller_live_streams (tenant_id, status);

CREATE INDEX IF NOT EXISTS "idx_seller_live_streams_seller_id" ON public."seller_live_streams" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_live_streams_featured_listing_id_idx
  ON public.seller_live_streams (featured_listing_id);

create index if not exists seller_login_activity_tenant_seller_created_idx
  on public.seller_login_activity (tenant_id, seller_id, created_at desc);

CREATE INDEX IF NOT EXISTS "idx_seller_login_activity_seller_id" ON public."seller_login_activity" ("seller_id");

CREATE UNIQUE INDEX IF NOT EXISTS seller_notification_preferences_seller_key
  ON public.seller_notification_preferences (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_notification_preferences_seller_id" ON public."seller_notification_preferences" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_performance_alerts_tenant_seller_idx
  ON public.seller_performance_alerts (tenant_id, seller_id, kpi_key, status);

CREATE INDEX IF NOT EXISTS "idx_seller_performance_alerts_seller_id" ON public."seller_performance_alerts" ("seller_id");

CREATE INDEX IF NOT EXISTS spe_tenant_seller_idx ON public.seller_policy_enforcement (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS spe_tenant_policy_idx ON public.seller_policy_enforcement (tenant_id, policy_id);

CREATE INDEX IF NOT EXISTS "idx_seller_policy_enforcement_policy_id" ON public."seller_policy_enforcement" ("policy_id");

CREATE INDEX IF NOT EXISTS "idx_seller_policy_enforcement_seller_id" ON public."seller_policy_enforcement" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_seller_policy_enforcement_violation_id" ON public."seller_policy_enforcement" ("violation_id");

CREATE INDEX IF NOT EXISTS seller_remediation_plans_tenant_seller_idx
  ON public.seller_remediation_plans (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS seller_remediation_plans_tenant_status_idx
  ON public.seller_remediation_plans (tenant_id, status, deadline);

CREATE INDEX IF NOT EXISTS srp_seller_idx ON public.seller_remediation_plans (seller_id);

CREATE INDEX IF NOT EXISTS srp_tenant_idx ON public.seller_remediation_plans (tenant_id);

CREATE INDEX IF NOT EXISTS srp_violation_idx ON public.seller_remediation_plans (violation_id);

CREATE INDEX IF NOT EXISTS seller_sales_rewards_tenant_seller_idx
  ON public.seller_sales_rewards (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_seller_sales_rewards_seller_id" ON public."seller_sales_rewards" ("seller_id");

CREATE UNIQUE INDEX IF NOT EXISTS seller_self_serve_profiles_seller_uidx
  ON public.seller_self_serve_profiles (seller_id);

CREATE INDEX IF NOT EXISTS seller_self_serve_profiles_user_idx
  ON public.seller_self_serve_profiles (user_id);

CREATE INDEX idx_seller_settlement_reversals_settlement
  ON public.seller_settlement_reversals (tenant_id, settlement_id);

CREATE INDEX idx_seller_settlement_reversals_order
  ON public.seller_settlement_reversals (tenant_id, order_id);

CREATE INDEX idx_seller_settlements_seller
  ON public.seller_settlements (tenant_id, seller_id, created_at DESC);

CREATE INDEX idx_seller_settlements_order
  ON public.seller_settlements (tenant_id, order_id);

CREATE INDEX idx_seller_settlements_due
  ON public.seller_settlements (tenant_id, execute_after)
  WHERE state = 'pending';

CREATE INDEX IF NOT EXISTS seller_social_posts_tenant_seller_idx
  ON public.seller_social_posts (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS seller_social_posts_listing_idx
  ON public.seller_social_posts (listing_id, created_at DESC)
  WHERE listing_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS "idx_seller_social_posts_seller_id" ON public."seller_social_posts" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_solution_providers_tenant_seller_idx
  ON public.seller_solution_providers (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_seller_solution_providers_seller_id" ON public."seller_solution_providers" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_stripe_accounts_tenant_seller_idx
  ON public.seller_stripe_accounts (tenant_id, seller_id);

CREATE INDEX IF NOT EXISTS "idx_seller_stripe_accounts_seller_id" ON public."seller_stripe_accounts" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_tax_exemptions_tenant_seller_idx
  ON public.seller_tax_exemptions (tenant_id, seller_id, status);

CREATE INDEX IF NOT EXISTS "idx_seller_tax_exemptions_seller_id" ON public."seller_tax_exemptions" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_tax_remittance_tenant_period_idx
  ON public.seller_tax_remittance_filings (tenant_id, period_end DESC);

CREATE INDEX IF NOT EXISTS seller_webhook_deliveries_tenant_seller_idx
  ON public.seller_webhook_deliveries (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS seller_webhook_deliveries_webhook_idx
  ON public.seller_webhook_deliveries (webhook_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_seller_webhook_deliveries_seller_id" ON public."seller_webhook_deliveries" ("seller_id");

CREATE INDEX IF NOT EXISTS seller_webhooks_tenant_seller_idx
  ON public.seller_webhooks (tenant_id, seller_id, created_at DESC);

CREATE INDEX IF NOT EXISTS "idx_seller_webhooks_seller_id" ON public."seller_webhooks" ("seller_id");

CREATE UNIQUE INDEX "ux_one_first_party_seller" ON "public"."sellers" USING "btree" ("tenant_id") WHERE ("seller_type" = 'first_party'::"text");

CREATE INDEX "service_items_tenant_id_idx" ON "public"."service_items" USING "btree" ("tenant_id");

CREATE INDEX "service_pricing_tenant_id_idx" ON "public"."service_pricing" USING "btree" ("tenant_id");

CREATE INDEX "services_search_vector_gin_idx" ON "public"."services" USING "gin" ("search_vector");

CREATE INDEX "services_tenant_idx" ON "public"."services" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS ship_from_addresses_scope_idx
  ON public.ship_from_addresses (tenant_id, seller_id);

CREATE UNIQUE INDEX IF NOT EXISTS ship_from_addresses_one_house_default
  ON public.ship_from_addresses (tenant_id)
  WHERE is_default AND seller_id IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS ship_from_addresses_one_seller_default
  ON public.ship_from_addresses (tenant_id, seller_id)
  WHERE is_default AND seller_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS shipping_memberships_email_idx ON shipping_memberships (lower(email));

CREATE INDEX IF NOT EXISTS shop_grid_cards_taxonomy_idx
  ON public.shop_grid_cards USING gin (taxonomy_node_ids);

CREATE INDEX IF NOT EXISTS shop_grid_cards_seller_idx
  ON public.shop_grid_cards (seller_id);

CREATE INDEX IF NOT EXISTS shop_grid_cards_price_idx
  ON public.shop_grid_cards (price);

CREATE INDEX IF NOT EXISTS site_templates_status_idx ON public.site_templates (status);

CREATE INDEX IF NOT EXISTS "idx_social_data_deletion_requests_seller_id" ON public."social_data_deletion_requests" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_data_deletion_requests_tenant_id" ON public."social_data_deletion_requests" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_social_media_assets_seller_id" ON public."social_media_assets" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_media_assets_tenant_id" ON public."social_media_assets" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_social_oauth_states_seller_id" ON public."social_oauth_states" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_oauth_states_tenant_id" ON public."social_oauth_states" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_social_oauth_states_user_id" ON public."social_oauth_states" ("user_id");

CREATE INDEX IF NOT EXISTS "idx_social_oauth_tokens_tenant_id" ON public."social_oauth_tokens" ("tenant_id");

create index if not exists social_outbox_pending_idx on public.social_outbox_events (status, next_attempt_at) where status in ('pending','processing');

CREATE INDEX IF NOT EXISTS "idx_social_outbox_events_seller_id" ON public."social_outbox_events" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_outbox_events_tenant_id" ON public."social_outbox_events" ("tenant_id");

CREATE INDEX IF NOT EXISTS social_outbox_prune_idx
  ON public.social_outbox_events (status, created_at);

CREATE INDEX IF NOT EXISTS "idx_social_post_media_media_asset_id" ON public."social_post_media" ("media_asset_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_media_tenant_id" ON public."social_post_media" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_series_author_id" ON public."social_post_series" ("author_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_series_listing_id" ON public."social_post_series" ("listing_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_series_seller_id" ON public."social_post_series" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_series_tenant_id" ON public."social_post_series" ("tenant_id");

create unique index if not exists social_post_targets_idem_idx on public.social_post_targets (idempotency_key) where idempotency_key is not null;

CREATE INDEX IF NOT EXISTS "idx_social_post_targets_seller_id" ON public."social_post_targets" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_targets_social_account_id" ON public."social_post_targets" ("social_account_id");

CREATE INDEX IF NOT EXISTS "idx_social_post_targets_tenant_id" ON public."social_post_targets" ("tenant_id");

CREATE INDEX IF NOT EXISTS "idx_social_publish_attempts_post_target_id" ON public."social_publish_attempts" ("post_target_id");

CREATE INDEX IF NOT EXISTS "idx_social_publish_attempts_seller_id" ON public."social_publish_attempts" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_publish_attempts_tenant_id" ON public."social_publish_attempts" ("tenant_id");

CREATE INDEX IF NOT EXISTS social_attempts_prune_idx
  ON public.social_publish_attempts (finished_at);

CREATE INDEX IF NOT EXISTS "idx_social_schedule_slots_seller_id" ON public."social_schedule_slots" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_social_schedule_slots_tenant_id" ON public."social_schedule_slots" ("tenant_id");

create index if not exists social_webhook_deliveries_endpoint_idx
  on public.social_webhook_deliveries (endpoint_id, created_at desc);

create index if not exists social_webhook_endpoints_tenant_idx
  on public.social_webhook_endpoints (tenant_id, status);

CREATE INDEX IF NOT EXISTS "idx_sources_tenant_id" ON public."sources" ("tenant_id");

CREATE INDEX "staff_search_vector_gin_idx" ON "public"."staff" USING "gin" ("search_vector");

CREATE INDEX "staff_tenant_idx" ON "public"."staff" USING "btree" ("tenant_id");

CREATE INDEX IF NOT EXISTS idx_stripe_pending_charges_tenant_status
  ON public.stripe_pending_charges (tenant_id, status);

CREATE UNIQUE INDEX IF NOT EXISTS uq_stripe_pending_charges_pi
  ON public.stripe_pending_charges (stripe_payment_intent_id)
  WHERE stripe_payment_intent_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS "idx_stripe_pending_charges_sale_id" ON public."stripe_pending_charges" ("sale_id");

CREATE INDEX idx_stripe_webhook_events_claim
  ON public.stripe_webhook_events (status, available_at, received_at);

CREATE INDEX idx_stripe_webhook_events_type_received
  ON public.stripe_webhook_events (event_type, received_at);

CREATE INDEX "subscriptions_email" ON "public"."subscriptions" USING "btree" ("email", "status");

CREATE INDEX IF NOT EXISTS "idx_subscriptions_plan_id" ON public."subscriptions" ("plan_id");

CREATE INDEX IF NOT EXISTS "idx_subscriptions_user_id" ON public."subscriptions" ("user_id");

CREATE INDEX IF NOT EXISTS "idx_supply_service_map_service_id" ON public."supply_service_map" ("service_id");

CREATE INDEX IF NOT EXISTS support_automations_tenant_idx
  ON public.support_automations (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_support_automations_inherits_from_id" ON public."support_automations" ("inherits_from_id");

CREATE INDEX IF NOT EXISTS support_business_hours_tenant_idx
  ON public.support_business_hours (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_support_business_hours_inherits_from_id" ON public."support_business_hours" ("inherits_from_id");

CREATE INDEX IF NOT EXISTS "idx_support_case_details_tenant_id_ticket_id" ON public."support_case_details" ("tenant_id", "ticket_id");

CREATE INDEX IF NOT EXISTS support_contact_notes_tenant_idx
  ON public.support_contact_notes (tenant_id);

CREATE INDEX IF NOT EXISTS support_contact_notes_contact_idx
  ON public.support_contact_notes (contact_id, created_at);

CREATE INDEX IF NOT EXISTS "idx_support_contact_notes_author_staff_id" ON public."support_contact_notes" ("author_staff_id");

CREATE INDEX IF NOT EXISTS support_contact_orgs_tenant_idx
  ON public.support_contact_orgs (tenant_id);

CREATE INDEX IF NOT EXISTS support_contact_orgs_contact_idx
  ON public.support_contact_orgs (contact_id);

CREATE INDEX IF NOT EXISTS support_contact_orgs_org_idx
  ON public.support_contact_orgs (organization_id);

CREATE INDEX IF NOT EXISTS support_drafts_tenant_idx
  ON public.support_drafts (tenant_id);

CREATE INDEX IF NOT EXISTS support_drafts_ticket_idx
  ON public.support_drafts (ticket_id);

CREATE INDEX IF NOT EXISTS "idx_support_drafts_staff_id" ON public."support_drafts" ("staff_id");

CREATE INDEX IF NOT EXISTS support_holidays_tenant_idx
  ON public.support_holidays (tenant_id);

CREATE INDEX IF NOT EXISTS support_holidays_hours_idx
  ON public.support_holidays (business_hours_id, holiday_date);

CREATE INDEX IF NOT EXISTS "idx_support_holidays_inherits_from_id" ON public."support_holidays" ("inherits_from_id");

CREATE INDEX IF NOT EXISTS support_jobs_sweep_idx
  ON public.support_jobs (status, next_attempt_at);

CREATE INDEX IF NOT EXISTS support_jobs_tenant_type_idx
  ON public.support_jobs (tenant_id, type);

CREATE INDEX IF NOT EXISTS support_links_ticket_idx
  ON public.support_links (ticket_id);

CREATE INDEX IF NOT EXISTS support_links_tenant_idx
  ON public.support_links (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_support_links_appointment_id" ON public."support_links" ("appointment_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_created_by_staff_id" ON public."support_links" ("created_by_staff_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_listing_id" ON public."support_links" ("listing_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_order_id" ON public."support_links" ("order_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_payment_id" ON public."support_links" ("payment_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_prescription_id" ON public."support_links" ("prescription_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_seller_id" ON public."support_links" ("seller_id");

CREATE INDEX IF NOT EXISTS "idx_support_links_tenant_id_ticket_id" ON public."support_links" ("tenant_id", "ticket_id");

CREATE INDEX IF NOT EXISTS support_notification_prefs_tenant_idx
  ON public.support_notification_prefs (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_support_notification_prefs_staff_id" ON public."support_notification_prefs" ("staff_id");

CREATE INDEX IF NOT EXISTS support_notifications_recipient_idx
  ON public.support_notifications (tenant_id, recipient_staff_id, read_at);

CREATE INDEX IF NOT EXISTS support_notifications_ticket_idx
  ON public.support_notifications (tenant_id, ticket_id);

CREATE INDEX IF NOT EXISTS "idx_support_notifications_recipient_staff_id" ON public."support_notifications" ("recipient_staff_id");

CREATE UNIQUE INDEX IF NOT EXISTS support_report_daily_grain_uidx
  ON public.support_report_daily (
    tenant_id, rollup_date, grain,
    COALESCE(team_id, '00000000-0000-0000-0000-000000000000'::uuid),
    COALESCE(category, ''));

CREATE INDEX IF NOT EXISTS support_report_daily_tenant_date_idx
  ON public.support_report_daily (tenant_id, rollup_date);

CREATE UNIQUE INDEX IF NOT EXISTS support_report_daily_grain_uidx
  ON public.support_report_daily (
    tenant_id, rollup_date, grain,
    COALESCE(team_id, '00000000-0000-0000-0000-000000000000'::uuid),
    COALESCE(category, ''),
    COALESCE(channel, ''));

CREATE INDEX IF NOT EXISTS support_report_daily_channel_idx
  ON public.support_report_daily (tenant_id, grain, channel, rollup_date);

CREATE INDEX IF NOT EXISTS "idx_support_report_daily_team_id" ON public."support_report_daily" ("team_id");

CREATE INDEX IF NOT EXISTS support_routing_rules_tenant_idx
  ON public.support_routing_rules (tenant_id, rule_order);

CREATE INDEX IF NOT EXISTS "idx_support_routing_rules_inherits_from_id" ON public."support_routing_rules" ("inherits_from_id");

CREATE INDEX IF NOT EXISTS "idx_support_routing_rules_sla_policy_id" ON public."support_routing_rules" ("sla_policy_id");

CREATE INDEX IF NOT EXISTS "idx_support_routing_rules_target_staff_id" ON public."support_routing_rules" ("target_staff_id");

CREATE INDEX IF NOT EXISTS "idx_support_routing_rules_target_team_id" ON public."support_routing_rules" ("target_team_id");

CREATE INDEX IF NOT EXISTS side_messages_conversation_idx
  ON public.support_side_conversation_messages (tenant_id, side_conversation_id, created_at);

CREATE INDEX IF NOT EXISTS "idx_support_side_conversation_messages_author_staff_id" ON public."support_side_conversation_messages" ("author_staff_id");

CREATE INDEX IF NOT EXISTS side_participants_conversation_idx
  ON public.support_side_conversation_participants (tenant_id, side_conversation_id);

CREATE UNIQUE INDEX IF NOT EXISTS side_participants_staff_uq
  ON public.support_side_conversation_participants (tenant_id, side_conversation_id, staff_id)
  WHERE staff_id IS NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS side_participants_email_uq
  ON public.support_side_conversation_participants (tenant_id, side_conversation_id, lower(email))
  WHERE email IS NOT NULL;

CREATE INDEX IF NOT EXISTS "idx_support_side_conversation_participants_added_by_staff_id" ON public."support_side_conversation_participants" ("added_by_staff_id");

CREATE INDEX IF NOT EXISTS "idx_support_side_conversation_participants_staff_id" ON public."support_side_conversation_participants" ("staff_id");

CREATE INDEX IF NOT EXISTS support_signatures_tenant_idx
  ON public.support_signatures (tenant_id);

CREATE INDEX IF NOT EXISTS support_signatures_staff_idx
  ON public.support_signatures (staff_id);

CREATE INDEX IF NOT EXISTS "idx_support_signatures_team_id" ON public."support_signatures" ("team_id");

CREATE INDEX IF NOT EXISTS support_staff_skills_tenant_idx
  ON public.support_staff_skills (tenant_id);

CREATE UNIQUE INDEX IF NOT EXISTS support_templates_scope_code_locale_uidx
  ON public.support_templates (COALESCE(tenant_id, '00000000-0000-0000-0000-000000000000'::uuid), code, locale);

CREATE INDEX IF NOT EXISTS support_templates_tenant_idx
  ON public.support_templates (tenant_id);

CREATE INDEX IF NOT EXISTS "idx_support_templates_inherits_from_id" ON public."support_templates" ("inherits_from_id");

CREATE INDEX IF NOT EXISTS support_ticket_access_grants_grantee_idx
  ON public.support_ticket_access_grants (grantee_tenant_id, revoked_at);

CREATE INDEX IF NOT EXISTS support_ticket_access_grants_ticket_idx
  ON public.support_ticket_access_grants (ticket_id);

CREATE INDEX IF NOT EXISTS "idx_support_ticket_access_grants_granted_by_staff_id" ON public."support_ticket_access_grants" ("granted_by_staff_id");

CREATE INDEX IF NOT EXISTS "idx_support_ticket_access_grants_revoked_by_staff_id" ON public."support_ticket_access_grants" ("revoked_by_staff_id");

CREATE INDEX support_time_entries_ticket_idx
  ON public.support_time_entries (tenant_id, ticket_id);

CREATE INDEX support_time_entries_staff_idx
  ON public.support_time_entries (tenant_id, staff_id);

CREATE INDEX IF NOT EXISTS support_webhook_deliveries_queue_idx
  ON public.support_webhook_deliveries (tenant_id, status, created_at);

CREATE INDEX IF NOT EXISTS support_webhook_deliveries_ticket_idx
  ON public.support_webhook_deliveries (tenant_id, ticket_id)
  WHERE ticket_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS "idx_support_webhook_deliveries_job_id" ON public."support_webhook_deliveries" ("job_id");

CREATE INDEX IF NOT EXISTS "idx_support_webhook_deliveries_tenant_id_webhook_id" ON public."support_webhook_deliveries" ("tenant_id", "webhook_id");

CREATE INDEX IF NOT EXISTS "idx_support_webhook_deliveries_ticket_id" ON public."support_webhook_deliveries" ("ticket_id");

CREATE INDEX IF NOT EXISTS support_webhooks_outbound_tenant_idx
  ON public.support_webhooks_outbound (tenant_id, is_active);

CREATE INDEX IF NOT EXISTS "idx_support_webhooks_outbound_created_by_staff_id" ON public."support_webhooks_outbound" ("created_by_staff_id");

CREATE INDEX IF NOT EXISTS idx_sync_jobs_status ON sync_jobs(status, created_at);

CREATE INDEX IF NOT EXISTS idx_sync_jobs_item ON sync_jobs(catalog_item_id);

CREATE INDEX IF NOT EXISTS idx_sync_jobs_tenant ON sync_jobs(tenant_id, status);

CREATE INDEX IF NOT EXISTS sync_jobs_due_idx
  ON public.sync_jobs (scheduled_for, created_at)
  WHERE status = 'queued';

CREATE INDEX IF NOT EXISTS sync_jobs_tenant_recent_idx
  ON public.sync_jobs (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS sync_jobs_prune_idx
  ON public.sync_jobs (status, created_at);

CREATE INDEX "tags_tenant_idx" ON "public"."tags" USING "btree" ("tenant_id");

CREATE INDEX "taxes_tenant_idx" ON "public"."taxes" USING "btree" ("tenant_id");

CREATE INDEX "ix_taxonomy_animal" ON "public"."taxonomy_nodes" USING "btree" ("animal_id");

CREATE INDEX "ix_taxonomy_parent" ON "public"."taxonomy_nodes" USING "btree" ("parent_id", "sort_order");

CREATE INDEX "ix_taxonomy_path" ON "public"."taxonomy_nodes" USING "btree" ("tenant_id", "path" "text_pattern_ops");

CREATE UNIQUE INDEX "ux_taxonomy_root_slug" ON "public"."taxonomy_nodes" USING "btree" ("tenant_id", "slug") WHERE ("parent_id" IS NULL);

CREATE UNIQUE INDEX "ux_taxonomy_sibling_slug" ON "public"."taxonomy_nodes" USING "btree" ("tenant_id", "parent_id", "slug") WHERE ("parent_id" IS NOT NULL);

CREATE INDEX idx_ads2_taxonomy_parent
    ON public.taxonomy_nodes (parent_id);

CREATE INDEX "idx_fk_pub_c6bd4072a4070743" ON "public"."tenant_memberships" USING "btree" ("mfa_reset_by");

CREATE INDEX "idx_fk_pub_e0e213bc8ecd05b1" ON "public"."tenant_memberships" USING "btree" ("invited_by");

CREATE INDEX "idx_tenant_memberships_pending_invites" ON "public"."tenant_memberships" USING "btree" ("tenant_id", "invite_expires_at") WHERE (("invite_accepted_at" IS NULL) AND ("invited_email" IS NOT NULL));

CREATE UNIQUE INDEX "idx_tenant_memberships_tenant_user" ON "public"."tenant_memberships" USING "btree" ("tenant_id", "user_id");

CREATE INDEX "tenant_memberships_tenant_idx" ON "public"."tenant_memberships" USING "btree" ("tenant_id", "active");

CREATE INDEX "tenant_memberships_user_idx" ON "public"."tenant_memberships" USING "btree" ("user_id", "active");

CREATE INDEX "testimonials_tenant_id_idx" ON "public"."testimonials" USING "btree" ("tenant_id");

CREATE INDEX "tt_tenant_source_idx" ON "public"."transaction_tags" USING "btree" ("tenant_id", "source", "source_id");

create index if not exists user_notifications_tenant_user_created_idx
  on public.user_notifications (tenant_id, user_id, created_at desc);

create index if not exists user_notifications_user_idx
  on public.user_notifications (user_id);

CREATE INDEX IF NOT EXISTS "idx_variant_axis_values_attribute_value_id" ON public."variant_axis_values" ("attribute_value_id");

CREATE INDEX IF NOT EXISTS "idx_vendor_invoice_lines_po_line_id" ON public."vendor_invoice_lines" ("po_line_id");

CREATE INDEX IF NOT EXISTS "idx_vendor_invoice_lines_vendor_invoice_id" ON public."vendor_invoice_lines" ("vendor_invoice_id");

CREATE INDEX IF NOT EXISTS "idx_vendor_invoices_purchase_order_id" ON public."vendor_invoices" ("purchase_order_id");

CREATE INDEX IF NOT EXISTS "idx_vendor_invoices_tenant_id" ON public."vendor_invoices" ("tenant_id");

ALTER TABLE "public"."acct_account_dimension_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_allocation_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_allocations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ap_approvals" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ap_payment_applications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ap_purchase_order_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ap_purchase_orders" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ar_collections_cases" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ar_credit_memos" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_ar_receipt_applications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_asset_books" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_asset_classes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_asset_depreciation_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_asset_depreciation_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_attachments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_audit_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_bank_statements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_book_account_mappings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_books" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_budget_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_budget_versions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_close_checklists" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_consolidation_groups" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_consolidation_members" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_consolidation_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_customer_statements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_dimension_values" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_dimensions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_employees" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_entities" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_estimate_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_exchange_rates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_expense_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_expense_reports" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_fixed_assets" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_fx_revaluation_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_import_jobs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_integration_idempotency" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_intercompany_partners" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_intercompany_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_lease_payments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_leases" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_pay_periods" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_payment_terms" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_payouts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_payroll_deductions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_payroll_run_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_payroll_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_payroll_tax_forms" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_reconciliation_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_reconciliations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_recurring_invoice_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_recurring_journals" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_revenue_contracts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_revenue_performance_obligations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_revenue_recognition_schedules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_tax_codes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_tax_jurisdictions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_timesheets" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_workflow_actions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_workflow_instances" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."acct_workflows" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."activity_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_account_roles" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_account_settings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_account_tiers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_account_verifications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_advertisers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_analytics" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_audiences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_automations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_budget_tiers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_categories" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_daily" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_groups" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_placements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_rates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_splits" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_targeting" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaign_templates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_campaigns" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_catalog_feeds" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_creative_assets" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_creatives" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_exchange_partners" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_experiment_variants" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_experiments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_frequency" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_frequency_caps" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_groups" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_inventory_forecasts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_leads" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_markers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_marketplace_listings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_notifications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_payment_methods" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_placements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_programmatic_deals" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_rate_card" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_rate_card_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_rate_cards" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_rebates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_smart_links" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_sponsor_campaigns" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_team_members" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_tiers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ad_v2_campaign_billing" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."add_ons" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."admin_manual_overrides" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_ab_assignments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_ab_tests" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_agents" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_budget_alerts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_disclosures" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_intent_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_mcp_connections" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_purposes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."ai_tasks" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."analytics_export_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."api_keys" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."app_password_credentials" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."availability" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."bank_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."bank_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."bill_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."bills" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."blocked_times" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."bookings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."brand_opt_outs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."breed_enrichment_cache" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."capabilities" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."catalog_bundle_components" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."catalog_bundles" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."catalog_gtins" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."chart_of_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."checkouts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_banners" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_galleries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_gallery_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_global_content" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_navigation" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_page_revisions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_pages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_policy_acceptances" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."cms_seo" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_accounting_mappings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_audit_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_barcodes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_batch_slips" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_branches" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_cart_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_carts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_cash_movements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_catalog_category_map" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_catalog_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_categories" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_channel_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_channel_products" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_checkout_sessions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_coupon_redemptions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_coupons" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_customer_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_customer_addresses" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_customer_payment_methods" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_departments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_deposits" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_disputes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_event_consumptions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_export_jobs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_fulfillment_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_gift_card_designs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_gift_card_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_gift_cards" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_idempotency" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_inventory_alerts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_inventory_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_loyalty_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_loyalty_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_modules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_order_channel_refs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_order_channels" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_order_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_outbox_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_payment_allocations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_payment_methods" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_payments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_posting_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_price_lists" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_prices" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_procurement_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_product_media" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_product_tags" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_promotion_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_promotions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_receipts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_refund_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_refunds" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_register_closures" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_register_sessions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_registers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_return_actions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_return_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_sale_discounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_sale_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_sale_taxes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_sales" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_shipping_labels" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_store_credit_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_store_credits" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_invoice_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_invoices" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_payments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_plan_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscription_plans" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_subscriptions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_supplier_orders" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_suppliers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commerce_webhook_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commitment_booking_fields" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."commitment_relations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."communications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."contact_messages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_activity" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_audit_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_automation_enrollments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_automation_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_automation_workflows" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_commission_entries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_commission_plans" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_commission_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_commission_tiers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_communication_preferences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_customer_behavior" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_customer_contact_methods" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_document_types" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_document_versions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_duplicate_candidates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_external_identities" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_funnel_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_holiday_blackouts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_households" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_idempotency_keys" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_lead_activities" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_lead_sources" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_locations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_merge_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_message_templates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_needs_attention" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_operating_hours" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_permanent_alerts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_pricing_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_product_recommendations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_rebooking_recommendations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_search_index" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_service_location_availability" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_service_package_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_service_packages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_services" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_settings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_shift_templates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_availability" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_commission_assignments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_documents" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_incident_reports" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_performance_notes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_shifts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_time_clock_entries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_staff_training_records" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_surcharges" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_time_off_requests" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."crm_waitlist" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."currencies" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."customer_ai_disclosure_acks" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."customer_notifications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."customer_statements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."customers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."dropship_pipe_attempts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."dropship_pipe_mappings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."email_messages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."employee_notifications" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_audit_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_carriers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_document_sequences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_goods_receipt_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_goods_receipts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_idempotency_keys" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_cost_layers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_count_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_count_sessions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_reservations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_serial_numbers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_transfer_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_inventory_transfers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_package_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_packages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_pick_task_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_pick_tasks" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_pick_waves" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_product_barcodes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_product_categories" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_product_skus" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_product_variants" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_products" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_replenishment_recommendations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_return_inspections" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_return_refunds" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_shipping_methods" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_tracking_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_uom_conversions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_vendor_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."erp_vendors" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."estimate_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."estimates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."faqs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."feedback_submissions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."fsm_child_instances" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."fsm_transitions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."fulfillment_label_attempts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."fulfillment_package_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."fulfillment_packages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."gallery_photos" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."gated_brands" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."geo_zip_cache" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_ga4_daily" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_ga4_landing_pages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_indexing_submissions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_merchant_sync_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_merchant_sync_state" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_property_sync_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_search_console_daily" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."google_search_console_sitemaps" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."identity_grants" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."invoice_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."invoices" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."journal_entries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."journal_lines" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."jurisdiction_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."locations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."message_flags" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."newsletter" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."oauth_states" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."onboarding_cases" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."onboarding_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."onboarding_gates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."order_customers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."partner_application_documents" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."pawzly_ai_preferences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."pawzly_chat_messages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."pawzly_chat_sessions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."payment_transactions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."paypal_webhook_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."payroll_employees" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."payroll_run_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."payroll_runs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."payroll_tax_forms" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."payroll_timesheets" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."pdp_behavior_scores" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."perk_ledger" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."perk_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_account_subscriptions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_admin_access_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_backups" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_capabilities" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_customer_identity_links" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_db_contract_metadata" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_feature_flags" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_feature_tree_coverage" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_integration_health_registry" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_lens_fields" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_lens_labels" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_lenses" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_objects" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_quick_action_registry" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_quick_links" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_reserved_slugs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_subscription_offers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_tools" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_vendor_identity_links" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."platform_workflow_transition_validation" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."policies" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."portal_account_links" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."portal_customer_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."portal_magic_links" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."portal_user_preferences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."pos_stock_alerts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."pricing_packages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."purchase_order_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."purchase_orders" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."receipt_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."receipts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."reconciliations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."recurring_invoice_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."recurring_invoices" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."return_policy_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."sales_order_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."sales_orders" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."search_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_1099k_generations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_ad_campaigns" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_advertising_enrollments" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_customer_messages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_customer_notes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_data_processing" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_dpa_acceptances" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_email_templates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_inventory_settings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_live_promotions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_live_settings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_live_streams" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_login_activity" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_notification_preferences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_performance_alerts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_policy_enforcement" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_remediation_plans" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_sales_rewards" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_self_serve_profiles" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_settlement_reversals" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_settlements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_social_posts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_solution_providers" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_stripe_accounts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_tax_exemptions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_tax_remittance_filings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_webhook_deliveries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."seller_webhooks" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."service_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."service_pricing" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."services" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."shipping_memberships" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."shop_grid_cards" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."site_templates" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_data_deletion_requests" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_media_assets" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_oauth_states" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_oauth_tokens" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_outbox_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_platform_apps" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_platform_capabilities" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_post_media" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_post_series" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_post_targets" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_publish_attempts" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_schedule_slots" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_webhook_deliveries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."social_webhook_endpoints" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."staff" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."state_rules" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."stripe_webhook_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_contact_notes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_contact_orgs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_jobs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_permissions" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_report_daily" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_side_conversation_messages" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_side_conversation_participants" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_ticket_access_grants" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_time_entries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_webhook_deliveries" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."support_webhooks_outbound" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."sync_jobs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."tags" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."taxes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."tenant_locations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."tenant_memberships" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."tenant_wordpress_connections" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."testimonials" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."transaction_tags" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."user_notifications" ENABLE ROW LEVEL SECURITY;

CREATE POLICY "acct_account_dimension_rules_delete" ON "public"."acct_account_dimension_rules" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_account_dimension_rules_insert" ON "public"."acct_account_dimension_rules" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_account_dimension_rules_select" ON "public"."acct_account_dimension_rules" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_account_dimension_rules_update" ON "public"."acct_account_dimension_rules" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_alr_mutate" ON "public"."acct_allocation_rules" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_allocations" "a"
  WHERE (("a"."id" = "acct_allocation_rules"."allocation_id") AND "public"."platform_is_tenant_member"("a"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_allocations" "a"
  WHERE (("a"."id" = "acct_allocation_rules"."allocation_id") AND "public"."platform_is_tenant_member"("a"."tenant_id")))));

CREATE POLICY "acct_alr_select" ON "public"."acct_allocation_rules" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_allocations" "a"
  WHERE (("a"."id" = "acct_allocation_rules"."allocation_id") AND "public"."platform_is_tenant_member"("a"."tenant_id")))));

CREATE POLICY "acct_allocations_delete" ON "public"."acct_allocations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_allocations_insert" ON "public"."acct_allocations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_allocations_select" ON "public"."acct_allocations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_allocations_update" ON "public"."acct_allocations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_approvals_delete" ON "public"."acct_ap_approvals" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_approvals_insert" ON "public"."acct_ap_approvals" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_approvals_select" ON "public"."acct_ap_approvals" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_approvals_update" ON "public"."acct_ap_approvals" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_appa_mutate" ON "public"."acct_ap_payment_applications" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_ap_payments" "p"
  WHERE (("p"."id" = "acct_ap_payment_applications"."payment_id") AND "public"."platform_is_tenant_member"("p"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_ap_payments" "p"
  WHERE (("p"."id" = "acct_ap_payment_applications"."payment_id") AND "public"."platform_is_tenant_member"("p"."tenant_id")))));

CREATE POLICY "acct_appa_select" ON "public"."acct_ap_payment_applications" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_ap_payments" "p"
  WHERE (("p"."id" = "acct_ap_payment_applications"."payment_id") AND "public"."platform_is_tenant_member"("p"."tenant_id")))));

CREATE POLICY "acct_apol_mutate" ON "public"."acct_ap_purchase_order_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_ap_purchase_orders" "po"
  WHERE (("po"."id" = "acct_ap_purchase_order_lines"."purchase_order_id") AND "public"."platform_is_tenant_member"("po"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_ap_purchase_orders" "po"
  WHERE (("po"."id" = "acct_ap_purchase_order_lines"."purchase_order_id") AND "public"."platform_is_tenant_member"("po"."tenant_id")))));

CREATE POLICY "acct_apol_select" ON "public"."acct_ap_purchase_order_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_ap_purchase_orders" "po"
  WHERE (("po"."id" = "acct_ap_purchase_order_lines"."purchase_order_id") AND "public"."platform_is_tenant_member"("po"."tenant_id")))));

CREATE POLICY "acct_ap_purchase_orders_delete" ON "public"."acct_ap_purchase_orders" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_purchase_orders_insert" ON "public"."acct_ap_purchase_orders" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_purchase_orders_select" ON "public"."acct_ap_purchase_orders" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ap_purchase_orders_update" ON "public"."acct_ap_purchase_orders" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_collections_cases_delete" ON "public"."acct_ar_collections_cases" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_collections_cases_insert" ON "public"."acct_ar_collections_cases" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_collections_cases_select" ON "public"."acct_ar_collections_cases" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_collections_cases_update" ON "public"."acct_ar_collections_cases" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_credit_memos_delete" ON "public"."acct_ar_credit_memos" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_credit_memos_insert" ON "public"."acct_ar_credit_memos" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_credit_memos_select" ON "public"."acct_ar_credit_memos" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ar_credit_memos_update" ON "public"."acct_ar_credit_memos" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_arra_mutate" ON "public"."acct_ar_receipt_applications" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_ar_receipts" "r"
  WHERE (("r"."id" = "acct_ar_receipt_applications"."receipt_id") AND "public"."platform_is_tenant_member"("r"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_ar_receipts" "r"
  WHERE (("r"."id" = "acct_ar_receipt_applications"."receipt_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "acct_arra_select" ON "public"."acct_ar_receipt_applications" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_ar_receipts" "r"
  WHERE (("r"."id" = "acct_ar_receipt_applications"."receipt_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "acct_ab_mutate" ON "public"."acct_asset_books" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_fixed_assets" "fa"
  WHERE (("fa"."id" = "acct_asset_books"."asset_id") AND "public"."platform_is_tenant_member"("fa"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_fixed_assets" "fa"
  WHERE (("fa"."id" = "acct_asset_books"."asset_id") AND "public"."platform_is_tenant_member"("fa"."tenant_id")))));

CREATE POLICY "acct_ab_select" ON "public"."acct_asset_books" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_fixed_assets" "fa"
  WHERE (("fa"."id" = "acct_asset_books"."asset_id") AND "public"."platform_is_tenant_member"("fa"."tenant_id")))));

CREATE POLICY "acct_asset_classes_delete" ON "public"."acct_asset_classes" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_asset_classes_insert" ON "public"."acct_asset_classes" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_asset_classes_select" ON "public"."acct_asset_classes" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_asset_classes_update" ON "public"."acct_asset_classes" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_adl_mutate" ON "public"."acct_asset_depreciation_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_asset_depreciation_runs" "r"
  WHERE (("r"."id" = "acct_asset_depreciation_lines"."run_id") AND "public"."platform_is_tenant_member"("r"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_asset_depreciation_runs" "r"
  WHERE (("r"."id" = "acct_asset_depreciation_lines"."run_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "acct_adl_select" ON "public"."acct_asset_depreciation_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_asset_depreciation_runs" "r"
  WHERE (("r"."id" = "acct_asset_depreciation_lines"."run_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "acct_asset_depreciation_runs_delete" ON "public"."acct_asset_depreciation_runs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_asset_depreciation_runs_insert" ON "public"."acct_asset_depreciation_runs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_asset_depreciation_runs_select" ON "public"."acct_asset_depreciation_runs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_asset_depreciation_runs_update" ON "public"."acct_asset_depreciation_runs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_attachments_delete" ON "public"."acct_attachments" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_attachments_insert" ON "public"."acct_attachments" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_attachments_select" ON "public"."acct_attachments" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_attachments_update" ON "public"."acct_attachments" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_audit_log_delete" ON "public"."acct_audit_log" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_audit_log_insert" ON "public"."acct_audit_log" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_audit_log_select" ON "public"."acct_audit_log" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_audit_log_update" ON "public"."acct_audit_log" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_bank_statements_delete" ON "public"."acct_bank_statements" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_bank_statements_insert" ON "public"."acct_bank_statements" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_bank_statements_select" ON "public"."acct_bank_statements" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_bank_statements_update" ON "public"."acct_bank_statements" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_book_account_mappings_delete" ON "public"."acct_book_account_mappings" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_book_account_mappings_insert" ON "public"."acct_book_account_mappings" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_book_account_mappings_select" ON "public"."acct_book_account_mappings" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_book_account_mappings_update" ON "public"."acct_book_account_mappings" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_books_delete" ON "public"."acct_books" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_books_insert" ON "public"."acct_books" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_books_select" ON "public"."acct_books" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_books_update" ON "public"."acct_books" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_bl_mutate" ON "public"."acct_budget_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_budget_versions" "bv"
  WHERE (("bv"."id" = "acct_budget_lines"."budget_id") AND "public"."platform_is_tenant_member"("bv"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_budget_versions" "bv"
  WHERE (("bv"."id" = "acct_budget_lines"."budget_id") AND "public"."platform_is_tenant_member"("bv"."tenant_id")))));

CREATE POLICY "acct_bl_select" ON "public"."acct_budget_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_budget_versions" "bv"
  WHERE (("bv"."id" = "acct_budget_lines"."budget_id") AND "public"."platform_is_tenant_member"("bv"."tenant_id")))));

CREATE POLICY "acct_budget_versions_delete" ON "public"."acct_budget_versions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_budget_versions_insert" ON "public"."acct_budget_versions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_budget_versions_select" ON "public"."acct_budget_versions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_budget_versions_update" ON "public"."acct_budget_versions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_close_checklists_delete" ON "public"."acct_close_checklists" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_close_checklists_insert" ON "public"."acct_close_checklists" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_close_checklists_select" ON "public"."acct_close_checklists" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_close_checklists_update" ON "public"."acct_close_checklists" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_groups_delete" ON "public"."acct_consolidation_groups" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_groups_insert" ON "public"."acct_consolidation_groups" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_groups_select" ON "public"."acct_consolidation_groups" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_groups_update" ON "public"."acct_consolidation_groups" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_cm_mutate" ON "public"."acct_consolidation_members" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_consolidation_groups" "g"
  WHERE (("g"."id" = "acct_consolidation_members"."consolidation_group_id") AND "public"."platform_is_tenant_member"("g"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_consolidation_groups" "g"
  WHERE (("g"."id" = "acct_consolidation_members"."consolidation_group_id") AND "public"."platform_is_tenant_member"("g"."tenant_id")))));

CREATE POLICY "acct_cm_select" ON "public"."acct_consolidation_members" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_consolidation_groups" "g"
  WHERE (("g"."id" = "acct_consolidation_members"."consolidation_group_id") AND "public"."platform_is_tenant_member"("g"."tenant_id")))));

CREATE POLICY "acct_consolidation_runs_delete" ON "public"."acct_consolidation_runs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_runs_insert" ON "public"."acct_consolidation_runs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_runs_select" ON "public"."acct_consolidation_runs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_consolidation_runs_update" ON "public"."acct_consolidation_runs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_customer_statements_delete" ON "public"."acct_customer_statements" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_customer_statements_insert" ON "public"."acct_customer_statements" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_customer_statements_select" ON "public"."acct_customer_statements" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_customer_statements_update" ON "public"."acct_customer_statements" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimension_values_delete" ON "public"."acct_dimension_values" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimension_values_insert" ON "public"."acct_dimension_values" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimension_values_select" ON "public"."acct_dimension_values" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimension_values_update" ON "public"."acct_dimension_values" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimensions_delete" ON "public"."acct_dimensions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimensions_insert" ON "public"."acct_dimensions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimensions_select" ON "public"."acct_dimensions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_dimensions_update" ON "public"."acct_dimensions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_employees_delete" ON "public"."acct_employees" FOR DELETE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_employees_insert" ON "public"."acct_employees" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_employees_select" ON "public"."acct_employees" FOR SELECT USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.read'::"text") OR ("user_id" = "auth"."uid"())));

CREATE POLICY "acct_employees_update" ON "public"."acct_employees" FOR UPDATE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text"))) WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_entities_delete" ON "public"."acct_entities" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_entities_insert" ON "public"."acct_entities" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_entities_select" ON "public"."acct_entities" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_entities_update" ON "public"."acct_entities" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_estl_mutate" ON "public"."acct_estimate_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_estimates" "e"
  WHERE (("e"."id" = "acct_estimate_lines"."estimate_id") AND "public"."platform_is_tenant_member"("e"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_estimates" "e"
  WHERE (("e"."id" = "acct_estimate_lines"."estimate_id") AND "public"."platform_is_tenant_member"("e"."tenant_id")))));

CREATE POLICY "acct_estl_select" ON "public"."acct_estimate_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_estimates" "e"
  WHERE (("e"."id" = "acct_estimate_lines"."estimate_id") AND "public"."platform_is_tenant_member"("e"."tenant_id")))));

CREATE POLICY "acct_exchange_rates_delete" ON "public"."acct_exchange_rates" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_exchange_rates_insert" ON "public"."acct_exchange_rates" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_exchange_rates_select" ON "public"."acct_exchange_rates" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_exchange_rates_update" ON "public"."acct_exchange_rates" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_el_mutate" ON "public"."acct_expense_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_expense_reports" "er"
  WHERE (("er"."id" = "acct_expense_lines"."expense_report_id") AND "public"."platform_is_tenant_member"("er"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_expense_reports" "er"
  WHERE (("er"."id" = "acct_expense_lines"."expense_report_id") AND "public"."platform_is_tenant_member"("er"."tenant_id")))));

CREATE POLICY "acct_el_select" ON "public"."acct_expense_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_expense_reports" "er"
  WHERE (("er"."id" = "acct_expense_lines"."expense_report_id") AND "public"."platform_is_tenant_member"("er"."tenant_id")))));

CREATE POLICY "acct_expense_reports_delete" ON "public"."acct_expense_reports" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_expense_reports_insert" ON "public"."acct_expense_reports" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_expense_reports_select" ON "public"."acct_expense_reports" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_expense_reports_update" ON "public"."acct_expense_reports" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fixed_assets_delete" ON "public"."acct_fixed_assets" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fixed_assets_insert" ON "public"."acct_fixed_assets" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fixed_assets_select" ON "public"."acct_fixed_assets" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fixed_assets_update" ON "public"."acct_fixed_assets" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fx_revaluation_runs_delete" ON "public"."acct_fx_revaluation_runs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fx_revaluation_runs_insert" ON "public"."acct_fx_revaluation_runs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fx_revaluation_runs_select" ON "public"."acct_fx_revaluation_runs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_fx_revaluation_runs_update" ON "public"."acct_fx_revaluation_runs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_import_jobs_delete" ON "public"."acct_import_jobs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_import_jobs_insert" ON "public"."acct_import_jobs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_import_jobs_select" ON "public"."acct_import_jobs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_import_jobs_update" ON "public"."acct_import_jobs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_integration_idempotency_delete" ON "public"."acct_integration_idempotency" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_integration_idempotency_insert" ON "public"."acct_integration_idempotency" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_integration_idempotency_select" ON "public"."acct_integration_idempotency" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_integration_idempotency_update" ON "public"."acct_integration_idempotency" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_partners_delete" ON "public"."acct_intercompany_partners" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_partners_insert" ON "public"."acct_intercompany_partners" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_partners_select" ON "public"."acct_intercompany_partners" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_partners_update" ON "public"."acct_intercompany_partners" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_transactions_delete" ON "public"."acct_intercompany_transactions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_transactions_insert" ON "public"."acct_intercompany_transactions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_transactions_select" ON "public"."acct_intercompany_transactions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_intercompany_transactions_update" ON "public"."acct_intercompany_transactions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_lp_mutate" ON "public"."acct_lease_payments" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_leases" "l"
  WHERE (("l"."id" = "acct_lease_payments"."lease_id") AND "public"."platform_is_tenant_member"("l"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_leases" "l"
  WHERE (("l"."id" = "acct_lease_payments"."lease_id") AND "public"."platform_is_tenant_member"("l"."tenant_id")))));

CREATE POLICY "acct_lp_select" ON "public"."acct_lease_payments" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_leases" "l"
  WHERE (("l"."id" = "acct_lease_payments"."lease_id") AND "public"."platform_is_tenant_member"("l"."tenant_id")))));

CREATE POLICY "acct_leases_delete" ON "public"."acct_leases" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_leases_insert" ON "public"."acct_leases" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_leases_select" ON "public"."acct_leases" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_leases_update" ON "public"."acct_leases" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_pay_periods_delete" ON "public"."acct_pay_periods" FOR DELETE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_pay_periods_insert" ON "public"."acct_pay_periods" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_pay_periods_select" ON "public"."acct_pay_periods" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_pay_periods_update" ON "public"."acct_pay_periods" FOR UPDATE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text"))) WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payment_terms_delete" ON "public"."acct_payment_terms" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payment_terms_insert" ON "public"."acct_payment_terms" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payment_terms_select" ON "public"."acct_payment_terms" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payment_terms_update" ON "public"."acct_payment_terms" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payouts_delete" ON "public"."acct_payouts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payouts_insert" ON "public"."acct_payouts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payouts_select" ON "public"."acct_payouts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payouts_update" ON "public"."acct_payouts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_payroll_deductions_delete" ON "public"."acct_payroll_deductions" FOR DELETE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_deductions_insert" ON "public"."acct_payroll_deductions" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_deductions_select" ON "public"."acct_payroll_deductions" FOR SELECT USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.read'::"text") OR (EXISTS ( SELECT 1
   FROM "public"."acct_employees" "e"
  WHERE (("e"."id" = "acct_payroll_deductions"."employee_id") AND ("e"."user_id" = "auth"."uid"()))))));

CREATE POLICY "acct_payroll_deductions_update" ON "public"."acct_payroll_deductions" FOR UPDATE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text"))) WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_pri_mutate" ON "public"."acct_payroll_run_items" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_payroll_runs" "r"
  WHERE (("r"."id" = "acct_payroll_run_items"."payroll_run_id") AND "public"."platform_is_tenant_member"("r"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_payroll_runs" "r"
  WHERE (("r"."id" = "acct_payroll_run_items"."payroll_run_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "acct_pri_select" ON "public"."acct_payroll_run_items" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_payroll_runs" "r"
  WHERE (("r"."id" = "acct_payroll_run_items"."payroll_run_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "acct_payroll_runs_delete" ON "public"."acct_payroll_runs" FOR DELETE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_runs_insert" ON "public"."acct_payroll_runs" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_runs_select" ON "public"."acct_payroll_runs" FOR SELECT USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.read'::"text")));

CREATE POLICY "acct_payroll_runs_update" ON "public"."acct_payroll_runs" FOR UPDATE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text"))) WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_tax_forms_delete" ON "public"."acct_payroll_tax_forms" FOR DELETE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_tax_forms_insert" ON "public"."acct_payroll_tax_forms" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_payroll_tax_forms_select" ON "public"."acct_payroll_tax_forms" FOR SELECT USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.read'::"text") OR (EXISTS ( SELECT 1
   FROM "public"."acct_employees" "e"
  WHERE (("e"."id" = "acct_payroll_tax_forms"."employee_id") AND ("e"."user_id" = "auth"."uid"()))))));

CREATE POLICY "acct_payroll_tax_forms_update" ON "public"."acct_payroll_tax_forms" FOR UPDATE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text"))) WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_reconciliation_items_delete" ON "public"."acct_reconciliation_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliation_items_insert" ON "public"."acct_reconciliation_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliation_items_select" ON "public"."acct_reconciliation_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliation_items_update" ON "public"."acct_reconciliation_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliations_delete" ON "public"."acct_reconciliations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliations_insert" ON "public"."acct_reconciliations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliations_select" ON "public"."acct_reconciliations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_reconciliations_update" ON "public"."acct_reconciliations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_ril_mutate" ON "public"."acct_recurring_invoice_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_recurring_invoices" "ri"
  WHERE (("ri"."id" = "acct_recurring_invoice_lines"."recurring_invoice_id") AND "public"."platform_is_tenant_member"("ri"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_recurring_invoices" "ri"
  WHERE (("ri"."id" = "acct_recurring_invoice_lines"."recurring_invoice_id") AND "public"."platform_is_tenant_member"("ri"."tenant_id")))));

CREATE POLICY "acct_ril_select" ON "public"."acct_recurring_invoice_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_recurring_invoices" "ri"
  WHERE (("ri"."id" = "acct_recurring_invoice_lines"."recurring_invoice_id") AND "public"."platform_is_tenant_member"("ri"."tenant_id")))));

CREATE POLICY "acct_recurring_journals_delete" ON "public"."acct_recurring_journals" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_recurring_journals_insert" ON "public"."acct_recurring_journals" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_recurring_journals_select" ON "public"."acct_recurring_journals" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_recurring_journals_update" ON "public"."acct_recurring_journals" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_revenue_contracts_delete" ON "public"."acct_revenue_contracts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_revenue_contracts_insert" ON "public"."acct_revenue_contracts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_revenue_contracts_select" ON "public"."acct_revenue_contracts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_revenue_contracts_update" ON "public"."acct_revenue_contracts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_rpo_mutate" ON "public"."acct_revenue_performance_obligations" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_revenue_contracts" "c"
  WHERE (("c"."id" = "acct_revenue_performance_obligations"."contract_id") AND "public"."platform_is_tenant_member"("c"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_revenue_contracts" "c"
  WHERE (("c"."id" = "acct_revenue_performance_obligations"."contract_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "acct_rpo_select" ON "public"."acct_revenue_performance_obligations" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_revenue_contracts" "c"
  WHERE (("c"."id" = "acct_revenue_performance_obligations"."contract_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "acct_rrs_mutate" ON "public"."acct_revenue_recognition_schedules" USING ((EXISTS ( SELECT 1
   FROM ("public"."acct_revenue_performance_obligations" "o"
     JOIN "public"."acct_revenue_contracts" "c" ON (("c"."id" = "o"."contract_id")))
  WHERE (("o"."id" = "acct_revenue_recognition_schedules"."obligation_id") AND "public"."platform_is_tenant_member"("c"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ("public"."acct_revenue_performance_obligations" "o"
     JOIN "public"."acct_revenue_contracts" "c" ON (("c"."id" = "o"."contract_id")))
  WHERE (("o"."id" = "acct_revenue_recognition_schedules"."obligation_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "acct_rrs_select" ON "public"."acct_revenue_recognition_schedules" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM ("public"."acct_revenue_performance_obligations" "o"
     JOIN "public"."acct_revenue_contracts" "c" ON (("c"."id" = "o"."contract_id")))
  WHERE (("o"."id" = "acct_revenue_recognition_schedules"."obligation_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "acct_tax_codes_delete" ON "public"."acct_tax_codes" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_codes_insert" ON "public"."acct_tax_codes" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_codes_select" ON "public"."acct_tax_codes" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_codes_update" ON "public"."acct_tax_codes" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_jurisdictions_delete" ON "public"."acct_tax_jurisdictions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_jurisdictions_insert" ON "public"."acct_tax_jurisdictions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_jurisdictions_select" ON "public"."acct_tax_jurisdictions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_tax_jurisdictions_update" ON "public"."acct_tax_jurisdictions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_timesheets_delete" ON "public"."acct_timesheets" FOR DELETE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_timesheets_insert" ON "public"."acct_timesheets" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_timesheets_select" ON "public"."acct_timesheets" FOR SELECT USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.read'::"text") OR (EXISTS ( SELECT 1
   FROM "public"."acct_employees" "e"
  WHERE (("e"."id" = "acct_timesheets"."employee_id") AND ("e"."user_id" = "auth"."uid"()))))));

CREATE POLICY "acct_timesheets_update" ON "public"."acct_timesheets" FOR UPDATE USING (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text"))) WITH CHECK (("public"."platform_is_admin"() OR "public"."platform_has_permission"("tenant_id", 'payroll.write'::"text")));

CREATE POLICY "acct_wfa_mutate" ON "public"."acct_workflow_actions" USING ((EXISTS ( SELECT 1
   FROM "public"."acct_workflow_instances" "wi"
  WHERE (("wi"."id" = "acct_workflow_actions"."workflow_instance_id") AND "public"."platform_is_tenant_member"("wi"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."acct_workflow_instances" "wi"
  WHERE (("wi"."id" = "acct_workflow_actions"."workflow_instance_id") AND "public"."platform_is_tenant_member"("wi"."tenant_id")))));

CREATE POLICY "acct_wfa_select" ON "public"."acct_workflow_actions" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."acct_workflow_instances" "wi"
  WHERE (("wi"."id" = "acct_workflow_actions"."workflow_instance_id") AND "public"."platform_is_tenant_member"("wi"."tenant_id")))));

CREATE POLICY "acct_workflow_instances_delete" ON "public"."acct_workflow_instances" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflow_instances_insert" ON "public"."acct_workflow_instances" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflow_instances_select" ON "public"."acct_workflow_instances" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflow_instances_update" ON "public"."acct_workflow_instances" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflows_delete" ON "public"."acct_workflows" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflows_insert" ON "public"."acct_workflows" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflows_select" ON "public"."acct_workflows" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "acct_workflows_update" ON "public"."acct_workflows" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_isolation" ON "public"."activity_log" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."add_ons" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY ai_ab_assignments_select ON public.ai_ab_assignments FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_assignments_insert ON public.ai_ab_assignments FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_assignments_update ON public.ai_ab_assignments FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_assignments_delete ON public.ai_ab_assignments FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_tests_select ON public.ai_ab_tests FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_tests_insert ON public.ai_ab_tests FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_tests_update ON public.ai_ab_tests FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_ab_tests_delete ON public.ai_ab_tests FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_agents_select ON public.ai_agents FOR SELECT USING (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_agents_insert ON public.ai_agents FOR INSERT WITH CHECK (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_agents_update ON public.ai_agents FOR UPDATE USING (tenant_id IS NULL OR platform_is_tenant_member(tenant_id)) WITH CHECK (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_agents_delete ON public.ai_agents FOR DELETE USING (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_budget_alerts_select ON public.ai_budget_alerts FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_budget_alerts_insert ON public.ai_budget_alerts FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_budget_alerts_update ON public.ai_budget_alerts FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_budget_alerts_delete ON public.ai_budget_alerts FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY ai_mcp_connections_select ON public.ai_mcp_connections FOR SELECT USING (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_mcp_connections_insert ON public.ai_mcp_connections FOR INSERT WITH CHECK (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_mcp_connections_update ON public.ai_mcp_connections FOR UPDATE USING (tenant_id IS NULL OR platform_is_tenant_member(tenant_id)) WITH CHECK (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY ai_mcp_connections_delete ON public.ai_mcp_connections FOR DELETE USING (tenant_id IS NULL OR platform_is_tenant_member(tenant_id));

CREATE POLICY analytics_export_runs_select ON public.analytics_export_runs FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY analytics_export_runs_insert ON public.analytics_export_runs FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY analytics_export_runs_update ON public.analytics_export_runs FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY analytics_export_runs_delete ON public.analytics_export_runs FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "tenant_isolation" ON "public"."availability" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."bank_accounts" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."bank_transactions" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."bill_items" USING ((EXISTS ( SELECT 1
   FROM "public"."bills" "b"
  WHERE (("b"."id" = "bill_items"."bill_id") AND ("b"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."bills" "b"
  WHERE (("b"."id" = "bill_items"."bill_id") AND ("b"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."bills" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."blocked_times" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_bookings_policy" ON "public"."bookings" USING ((("tenant_id" IS NULL) OR ("tenant_id" = '00000000-0000-0000-0000-000000000001'::"uuid") OR "public"."is_tenant_member"("tenant_id"))) WITH CHECK ((("tenant_id" IS NULL) OR ("tenant_id" = '00000000-0000-0000-0000-000000000001'::"uuid") OR "public"."is_tenant_member"("tenant_id")));

CREATE POLICY catalog_bundle_components_select ON public.catalog_bundle_components
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundle_components_insert ON public.catalog_bundle_components
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundle_components_update ON public.catalog_bundle_components
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundle_components_delete ON public.catalog_bundle_components
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundles_select ON public.catalog_bundles
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundles_insert ON public.catalog_bundles
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundles_update ON public.catalog_bundles
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_bundles_delete ON public.catalog_bundles
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_gtins_select ON public.catalog_gtins FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_gtins_insert ON public.catalog_gtins FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_gtins_update ON public.catalog_gtins FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY catalog_gtins_delete ON public.catalog_gtins FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY chargeback_details_select ON public.chargeback_details
  FOR SELECT TO public USING (
    public.platform_is_tenant_member(tenant_id)
    OR public.support_grant_access(ticket_id, 'view')
    OR public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY chargeback_details_insert ON public.chargeback_details
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
  );

CREATE POLICY chargeback_details_update ON public.chargeback_details
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY chargeback_details_delete ON public.chargeback_details
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY chargeback_details_select ON public.chargeback_details
  FOR SELECT TO public USING (
    (public.platform_is_tenant_member(tenant_id)
      OR public.support_grant_access(ticket_id, 'view')
      OR public.platform_has_permission(tenant_id, 'support.privacy'))
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY chargeback_details_insert ON public.chargeback_details
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY chargeback_details_update ON public.chargeback_details
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY chargeback_details_delete ON public.chargeback_details
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY "tenant_isolation" ON "public"."chart_of_accounts" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."checkouts" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "cms_banners_delete" ON "public"."cms_banners" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_banners_insert" ON "public"."cms_banners" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_banners_public_read" ON "public"."cms_banners" FOR SELECT USING (("is_active" AND (("starts_at" IS NULL) OR ("starts_at" <= "now"())) AND (("ends_at" IS NULL) OR ("ends_at" > "now"()))));

CREATE POLICY "cms_banners_select" ON "public"."cms_banners" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_banners_update" ON "public"."cms_banners" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_galleries_delete" ON "public"."cms_galleries" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_galleries_insert" ON "public"."cms_galleries" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_galleries_public_read" ON "public"."cms_galleries" FOR SELECT USING ("is_published");

CREATE POLICY "cms_galleries_select" ON "public"."cms_galleries" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_galleries_update" ON "public"."cms_galleries" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_gallery_items_delete" ON "public"."cms_gallery_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_gallery_items_insert" ON "public"."cms_gallery_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_gallery_items_public_read" ON "public"."cms_gallery_items" FOR SELECT USING (("is_published" AND "consent_on_file"));

CREATE POLICY "cms_gallery_items_select" ON "public"."cms_gallery_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_gallery_items_update" ON "public"."cms_gallery_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_global_content_delete" ON "public"."cms_global_content" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_global_content_insert" ON "public"."cms_global_content" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_global_content_public_read" ON "public"."cms_global_content" FOR SELECT USING ((("content_group" <> 'legal'::"text") OR true));

CREATE POLICY "cms_global_content_select" ON "public"."cms_global_content" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_global_content_update" ON "public"."cms_global_content" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_navigation_delete" ON "public"."cms_navigation" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_navigation_insert" ON "public"."cms_navigation" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_navigation_public_read" ON "public"."cms_navigation" FOR SELECT USING (("is_active" AND ("visibility" = 'public'::"text")));

CREATE POLICY "cms_navigation_select" ON "public"."cms_navigation" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_navigation_update" ON "public"."cms_navigation" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_page_revisions_delete" ON "public"."cms_page_revisions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_page_revisions_insert" ON "public"."cms_page_revisions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_page_revisions_select" ON "public"."cms_page_revisions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_page_revisions_update" ON "public"."cms_page_revisions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_pages_delete" ON "public"."cms_pages" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_pages_insert" ON "public"."cms_pages" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_pages_public_read" ON "public"."cms_pages" FOR SELECT USING (("status" = 'published'::"text"));

CREATE POLICY "cms_pages_select" ON "public"."cms_pages" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_pages_update" ON "public"."cms_pages" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_policy_acceptances_delete" ON "public"."cms_policy_acceptances" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_policy_acceptances_insert" ON "public"."cms_policy_acceptances" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_policy_acceptances_select" ON "public"."cms_policy_acceptances" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_policy_acceptances_update" ON "public"."cms_policy_acceptances" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_seo_delete" ON "public"."cms_seo" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_seo_insert" ON "public"."cms_seo" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_seo_select" ON "public"."cms_seo" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "cms_seo_update" ON "public"."cms_seo" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_accounting_mappings_delete" ON "public"."commerce_accounting_mappings" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_accounting_mappings_insert" ON "public"."commerce_accounting_mappings" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_accounting_mappings_select" ON "public"."commerce_accounting_mappings" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_accounting_mappings_update" ON "public"."commerce_accounting_mappings" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_audit_log_delete" ON "public"."commerce_audit_log" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_audit_log_insert" ON "public"."commerce_audit_log" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_audit_log_select" ON "public"."commerce_audit_log" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_audit_log_update" ON "public"."commerce_audit_log" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_barcodes_delete" ON "public"."commerce_barcodes" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_barcodes_insert" ON "public"."commerce_barcodes" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_barcodes_select" ON "public"."commerce_barcodes" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_barcodes_update" ON "public"."commerce_barcodes" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_batch_slips_delete" ON "public"."commerce_batch_slips" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_batch_slips_insert" ON "public"."commerce_batch_slips" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_batch_slips_select" ON "public"."commerce_batch_slips" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_batch_slips_update" ON "public"."commerce_batch_slips" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_branches_delete" ON "public"."commerce_branches" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_branches_insert" ON "public"."commerce_branches" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_branches_select" ON "public"."commerce_branches" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_branches_update" ON "public"."commerce_branches" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_cl_mutate" ON "public"."commerce_cart_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_carts" "c"
  WHERE (("c"."id" = "commerce_cart_lines"."cart_id") AND "public"."platform_is_tenant_member"("c"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_carts" "c"
  WHERE (("c"."id" = "commerce_cart_lines"."cart_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "commerce_cl_select" ON "public"."commerce_cart_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_carts" "c"
  WHERE (("c"."id" = "commerce_cart_lines"."cart_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "commerce_carts_delete" ON "public"."commerce_carts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_carts_insert" ON "public"."commerce_carts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_carts_select" ON "public"."commerce_carts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_carts_update" ON "public"."commerce_carts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_cash_movements_delete" ON "public"."commerce_cash_movements" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_cash_movements_insert" ON "public"."commerce_cash_movements" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_cash_movements_select" ON "public"."commerce_cash_movements" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_cash_movements_update" ON "public"."commerce_cash_movements" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_ccm_mutate" ON "public"."commerce_catalog_category_map" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_catalog_items" "ci"
  WHERE (("ci"."id" = "commerce_catalog_category_map"."catalog_item_id") AND "public"."platform_is_tenant_member"("ci"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_catalog_items" "ci"
  WHERE (("ci"."id" = "commerce_catalog_category_map"."catalog_item_id") AND "public"."platform_is_tenant_member"("ci"."tenant_id")))));

CREATE POLICY "commerce_ccm_select" ON "public"."commerce_catalog_category_map" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_catalog_items" "ci"
  WHERE (("ci"."id" = "commerce_catalog_category_map"."catalog_item_id") AND "public"."platform_is_tenant_member"("ci"."tenant_id")))));

CREATE POLICY "commerce_catalog_items_delete" ON "public"."commerce_catalog_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_catalog_items_insert" ON "public"."commerce_catalog_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_catalog_items_select" ON "public"."commerce_catalog_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_catalog_items_update" ON "public"."commerce_catalog_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_categories_delete" ON "public"."commerce_categories" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_categories_insert" ON "public"."commerce_categories" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_categories_select" ON "public"."commerce_categories" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_categories_update" ON "public"."commerce_categories" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_events_delete" ON "public"."commerce_channel_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_events_insert" ON "public"."commerce_channel_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_events_select" ON "public"."commerce_channel_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_events_update" ON "public"."commerce_channel_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_products_delete" ON "public"."commerce_channel_products" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_products_insert" ON "public"."commerce_channel_products" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_products_select" ON "public"."commerce_channel_products" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_channel_products_update" ON "public"."commerce_channel_products" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_checkout_sessions_delete" ON "public"."commerce_checkout_sessions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_checkout_sessions_insert" ON "public"."commerce_checkout_sessions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_checkout_sessions_select" ON "public"."commerce_checkout_sessions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_checkout_sessions_update" ON "public"."commerce_checkout_sessions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_cr_mutate" ON "public"."commerce_coupon_redemptions" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_coupons" "c"
  WHERE (("c"."id" = "commerce_coupon_redemptions"."coupon_id") AND "public"."platform_is_tenant_member"("c"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_coupons" "c"
  WHERE (("c"."id" = "commerce_coupon_redemptions"."coupon_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "commerce_cr_select" ON "public"."commerce_coupon_redemptions" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_coupons" "c"
  WHERE (("c"."id" = "commerce_coupon_redemptions"."coupon_id") AND "public"."platform_is_tenant_member"("c"."tenant_id")))));

CREATE POLICY "commerce_coupons_delete" ON "public"."commerce_coupons" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_coupons_insert" ON "public"."commerce_coupons" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_coupons_select" ON "public"."commerce_coupons" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_coupons_update" ON "public"."commerce_coupons" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_accounts_delete" ON "public"."commerce_customer_accounts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_accounts_insert" ON "public"."commerce_customer_accounts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_accounts_select" ON "public"."commerce_customer_accounts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_accounts_update" ON "public"."commerce_customer_accounts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_addresses_delete" ON "public"."commerce_customer_addresses" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_addresses_insert" ON "public"."commerce_customer_addresses" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_addresses_select" ON "public"."commerce_customer_addresses" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_addresses_update" ON "public"."commerce_customer_addresses" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_payment_methods_delete" ON "public"."commerce_customer_payment_methods" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_payment_methods_insert" ON "public"."commerce_customer_payment_methods" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_payment_methods_select" ON "public"."commerce_customer_payment_methods" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_customer_payment_methods_update" ON "public"."commerce_customer_payment_methods" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_departments_delete" ON "public"."commerce_departments" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_departments_insert" ON "public"."commerce_departments" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_departments_select" ON "public"."commerce_departments" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_departments_update" ON "public"."commerce_departments" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_deposits_delete" ON "public"."commerce_deposits" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_deposits_insert" ON "public"."commerce_deposits" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_deposits_select" ON "public"."commerce_deposits" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_deposits_update" ON "public"."commerce_deposits" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_disputes_delete" ON "public"."commerce_disputes" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_disputes_insert" ON "public"."commerce_disputes" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_disputes_select" ON "public"."commerce_disputes" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_disputes_update" ON "public"."commerce_disputes" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY commerce_event_consumptions_select ON public.commerce_event_consumptions
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY commerce_event_consumptions_insert ON public.commerce_event_consumptions
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY commerce_event_consumptions_update ON public.commerce_event_consumptions
  FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY commerce_event_consumptions_delete ON public.commerce_event_consumptions
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "commerce_export_jobs_delete" ON "public"."commerce_export_jobs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_export_jobs_insert" ON "public"."commerce_export_jobs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_export_jobs_select" ON "public"."commerce_export_jobs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_export_jobs_update" ON "public"."commerce_export_jobs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_fulfillment_events_delete" ON "public"."commerce_fulfillment_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_fulfillment_events_insert" ON "public"."commerce_fulfillment_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_fulfillment_events_select" ON "public"."commerce_fulfillment_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_fulfillment_events_update" ON "public"."commerce_fulfillment_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_gct_mutate" ON "public"."commerce_gift_card_transactions" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_gift_cards" "gc"
  WHERE (("gc"."id" = "commerce_gift_card_transactions"."gift_card_id") AND "public"."platform_is_tenant_member"("gc"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_gift_cards" "gc"
  WHERE (("gc"."id" = "commerce_gift_card_transactions"."gift_card_id") AND "public"."platform_is_tenant_member"("gc"."tenant_id")))));

CREATE POLICY "commerce_gct_select" ON "public"."commerce_gift_card_transactions" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_gift_cards" "gc"
  WHERE (("gc"."id" = "commerce_gift_card_transactions"."gift_card_id") AND "public"."platform_is_tenant_member"("gc"."tenant_id")))));

CREATE POLICY "commerce_gift_cards_delete" ON "public"."commerce_gift_cards" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_gift_cards_insert" ON "public"."commerce_gift_cards" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_gift_cards_select" ON "public"."commerce_gift_cards" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_gift_cards_update" ON "public"."commerce_gift_cards" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_idempotency_delete" ON "public"."commerce_idempotency" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_idempotency_insert" ON "public"."commerce_idempotency" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_idempotency_select" ON "public"."commerce_idempotency" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_idempotency_update" ON "public"."commerce_idempotency" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_alerts_delete" ON "public"."commerce_inventory_alerts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_alerts_insert" ON "public"."commerce_inventory_alerts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_alerts_select" ON "public"."commerce_inventory_alerts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_alerts_update" ON "public"."commerce_inventory_alerts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_events_delete" ON "public"."commerce_inventory_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_events_insert" ON "public"."commerce_inventory_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_events_select" ON "public"."commerce_inventory_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_inventory_events_update" ON "public"."commerce_inventory_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_loyalty_accounts_delete" ON "public"."commerce_loyalty_accounts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_loyalty_accounts_insert" ON "public"."commerce_loyalty_accounts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_loyalty_accounts_select" ON "public"."commerce_loyalty_accounts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_loyalty_accounts_update" ON "public"."commerce_loyalty_accounts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_lt_mutate" ON "public"."commerce_loyalty_transactions" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_loyalty_accounts" "la"
  WHERE (("la"."id" = "commerce_loyalty_transactions"."loyalty_account_id") AND "public"."platform_is_tenant_member"("la"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_loyalty_accounts" "la"
  WHERE (("la"."id" = "commerce_loyalty_transactions"."loyalty_account_id") AND "public"."platform_is_tenant_member"("la"."tenant_id")))));

CREATE POLICY "commerce_lt_select" ON "public"."commerce_loyalty_transactions" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_loyalty_accounts" "la"
  WHERE (("la"."id" = "commerce_loyalty_transactions"."loyalty_account_id") AND "public"."platform_is_tenant_member"("la"."tenant_id")))));

CREATE POLICY "commerce_modules_delete" ON "public"."commerce_modules" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_modules_insert" ON "public"."commerce_modules" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_modules_select" ON "public"."commerce_modules" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_modules_update" ON "public"."commerce_modules" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channel_refs_delete" ON "public"."commerce_order_channel_refs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channel_refs_insert" ON "public"."commerce_order_channel_refs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channel_refs_select" ON "public"."commerce_order_channel_refs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channel_refs_update" ON "public"."commerce_order_channel_refs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channels_delete" ON "public"."commerce_order_channels" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channels_insert" ON "public"."commerce_order_channels" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channels_select" ON "public"."commerce_order_channels" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_channels_update" ON "public"."commerce_order_channels" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_events_delete" ON "public"."commerce_order_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_events_insert" ON "public"."commerce_order_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_events_select" ON "public"."commerce_order_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_order_events_update" ON "public"."commerce_order_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_outbox_events_delete" ON "public"."commerce_outbox_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_outbox_events_insert" ON "public"."commerce_outbox_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_outbox_events_select" ON "public"."commerce_outbox_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_outbox_events_update" ON "public"."commerce_outbox_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_pa_mutate" ON "public"."commerce_payment_allocations" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_payments" "p"
  WHERE (("p"."id" = "commerce_payment_allocations"."payment_id") AND "public"."platform_is_tenant_member"("p"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_payments" "p"
  WHERE (("p"."id" = "commerce_payment_allocations"."payment_id") AND "public"."platform_is_tenant_member"("p"."tenant_id")))));

CREATE POLICY "commerce_pa_select" ON "public"."commerce_payment_allocations" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_payments" "p"
  WHERE (("p"."id" = "commerce_payment_allocations"."payment_id") AND "public"."platform_is_tenant_member"("p"."tenant_id")))));

CREATE POLICY "commerce_payment_methods_delete" ON "public"."commerce_payment_methods" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payment_methods_insert" ON "public"."commerce_payment_methods" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payment_methods_select" ON "public"."commerce_payment_methods" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payment_methods_update" ON "public"."commerce_payment_methods" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payments_delete" ON "public"."commerce_payments" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payments_insert" ON "public"."commerce_payments" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payments_select" ON "public"."commerce_payments" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_payments_update" ON "public"."commerce_payments" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_posting_events_delete" ON "public"."commerce_posting_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_posting_events_insert" ON "public"."commerce_posting_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_posting_events_select" ON "public"."commerce_posting_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_posting_events_update" ON "public"."commerce_posting_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_price_lists_delete" ON "public"."commerce_price_lists" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_price_lists_insert" ON "public"."commerce_price_lists" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_price_lists_select" ON "public"."commerce_price_lists" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_price_lists_update" ON "public"."commerce_price_lists" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_prices_delete" ON "public"."commerce_prices" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_prices_insert" ON "public"."commerce_prices" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_prices_select" ON "public"."commerce_prices" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_prices_update" ON "public"."commerce_prices" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_procurement_events_delete" ON "public"."commerce_procurement_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_procurement_events_insert" ON "public"."commerce_procurement_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_procurement_events_select" ON "public"."commerce_procurement_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_procurement_events_update" ON "public"."commerce_procurement_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_media_delete" ON "public"."commerce_product_media" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_media_insert" ON "public"."commerce_product_media" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_media_select" ON "public"."commerce_product_media" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_media_update" ON "public"."commerce_product_media" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_tags_delete" ON "public"."commerce_product_tags" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_tags_insert" ON "public"."commerce_product_tags" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_tags_select" ON "public"."commerce_product_tags" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_product_tags_update" ON "public"."commerce_product_tags" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotion_items_delete" ON "public"."commerce_promotion_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotion_items_insert" ON "public"."commerce_promotion_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotion_items_select" ON "public"."commerce_promotion_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotion_items_update" ON "public"."commerce_promotion_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotions_delete" ON "public"."commerce_promotions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotions_insert" ON "public"."commerce_promotions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotions_select" ON "public"."commerce_promotions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_promotions_update" ON "public"."commerce_promotions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_receipts_delete" ON "public"."commerce_receipts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_receipts_insert" ON "public"."commerce_receipts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_receipts_select" ON "public"."commerce_receipts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_receipts_update" ON "public"."commerce_receipts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_rl_mutate" ON "public"."commerce_refund_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_refunds" "r"
  WHERE (("r"."id" = "commerce_refund_lines"."refund_id") AND "public"."platform_is_tenant_member"("r"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_refunds" "r"
  WHERE (("r"."id" = "commerce_refund_lines"."refund_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "commerce_rl_select" ON "public"."commerce_refund_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_refunds" "r"
  WHERE (("r"."id" = "commerce_refund_lines"."refund_id") AND "public"."platform_is_tenant_member"("r"."tenant_id")))));

CREATE POLICY "commerce_refunds_delete" ON "public"."commerce_refunds" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_refunds_insert" ON "public"."commerce_refunds" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_refunds_select" ON "public"."commerce_refunds" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_refunds_update" ON "public"."commerce_refunds" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_closures_delete" ON "public"."commerce_register_closures" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_closures_insert" ON "public"."commerce_register_closures" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_closures_select" ON "public"."commerce_register_closures" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_closures_update" ON "public"."commerce_register_closures" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_sessions_delete" ON "public"."commerce_register_sessions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_sessions_insert" ON "public"."commerce_register_sessions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_sessions_select" ON "public"."commerce_register_sessions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_register_sessions_update" ON "public"."commerce_register_sessions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_registers_delete" ON "public"."commerce_registers" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_registers_insert" ON "public"."commerce_registers" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_registers_select" ON "public"."commerce_registers" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_registers_update" ON "public"."commerce_registers" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_actions_delete" ON "public"."commerce_return_actions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_actions_insert" ON "public"."commerce_return_actions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_actions_select" ON "public"."commerce_return_actions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_actions_update" ON "public"."commerce_return_actions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_events_delete" ON "public"."commerce_return_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_events_insert" ON "public"."commerce_return_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_events_select" ON "public"."commerce_return_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_return_events_update" ON "public"."commerce_return_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_sd_mutate" ON "public"."commerce_sale_discounts" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_discounts"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_discounts"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sd_select" ON "public"."commerce_sale_discounts" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_discounts"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sl_mutate" ON "public"."commerce_sale_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_lines"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_lines"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sl_select" ON "public"."commerce_sale_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_lines"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_st_mutate" ON "public"."commerce_sale_taxes" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_taxes"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_taxes"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_st_select" ON "public"."commerce_sale_taxes" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_sales" "s"
  WHERE (("s"."id" = "commerce_sale_taxes"."sale_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sales_delete" ON "public"."commerce_sales" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_sales_insert" ON "public"."commerce_sales" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_sales_select" ON "public"."commerce_sales" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_sales_update" ON "public"."commerce_sales" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_shipping_labels_delete" ON "public"."commerce_shipping_labels" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_shipping_labels_insert" ON "public"."commerce_shipping_labels" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_shipping_labels_select" ON "public"."commerce_shipping_labels" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_shipping_labels_update" ON "public"."commerce_shipping_labels" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_sct_mutate" ON "public"."commerce_store_credit_transactions" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_store_credits" "sc"
  WHERE (("sc"."id" = "commerce_store_credit_transactions"."store_credit_id") AND "public"."platform_is_tenant_member"("sc"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_store_credits" "sc"
  WHERE (("sc"."id" = "commerce_store_credit_transactions"."store_credit_id") AND "public"."platform_is_tenant_member"("sc"."tenant_id")))));

CREATE POLICY "commerce_sct_select" ON "public"."commerce_store_credit_transactions" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_store_credits" "sc"
  WHERE (("sc"."id" = "commerce_store_credit_transactions"."store_credit_id") AND "public"."platform_is_tenant_member"("sc"."tenant_id")))));

CREATE POLICY "commerce_store_credits_delete" ON "public"."commerce_store_credits" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_store_credits_insert" ON "public"."commerce_store_credits" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_store_credits_select" ON "public"."commerce_store_credits" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_store_credits_update" ON "public"."commerce_store_credits" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_se_mutate" ON "public"."commerce_subscription_events" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscriptions" "s"
  WHERE (("s"."id" = "commerce_subscription_events"."subscription_id") AND "public"."platform_is_tenant_member"("s"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscriptions" "s"
  WHERE (("s"."id" = "commerce_subscription_events"."subscription_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_se_select" ON "public"."commerce_subscription_events" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscriptions" "s"
  WHERE (("s"."id" = "commerce_subscription_events"."subscription_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sil_mutate" ON "public"."commerce_subscription_invoice_lines" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_invoices" "si"
  WHERE (("si"."id" = "commerce_subscription_invoice_lines"."subscription_invoice_id") AND "public"."platform_is_tenant_member"("si"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_invoices" "si"
  WHERE (("si"."id" = "commerce_subscription_invoice_lines"."subscription_invoice_id") AND "public"."platform_is_tenant_member"("si"."tenant_id")))));

CREATE POLICY "commerce_sil_select" ON "public"."commerce_subscription_invoice_lines" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_invoices" "si"
  WHERE (("si"."id" = "commerce_subscription_invoice_lines"."subscription_invoice_id") AND "public"."platform_is_tenant_member"("si"."tenant_id")))));

CREATE POLICY "commerce_subscription_invoices_delete" ON "public"."commerce_subscription_invoices" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscription_invoices_insert" ON "public"."commerce_subscription_invoices" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscription_invoices_select" ON "public"."commerce_subscription_invoices" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscription_invoices_update" ON "public"."commerce_subscription_invoices" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_sui_mutate" ON "public"."commerce_subscription_items" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscriptions" "s"
  WHERE (("s"."id" = "commerce_subscription_items"."subscription_id") AND "public"."platform_is_tenant_member"("s"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscriptions" "s"
  WHERE (("s"."id" = "commerce_subscription_items"."subscription_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sui_select" ON "public"."commerce_subscription_items" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscriptions" "s"
  WHERE (("s"."id" = "commerce_subscription_items"."subscription_id") AND "public"."platform_is_tenant_member"("s"."tenant_id")))));

CREATE POLICY "commerce_sp_mutate" ON "public"."commerce_subscription_payments" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_invoices" "si"
  WHERE (("si"."id" = "commerce_subscription_payments"."subscription_invoice_id") AND "public"."platform_is_tenant_member"("si"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_invoices" "si"
  WHERE (("si"."id" = "commerce_subscription_payments"."subscription_invoice_id") AND "public"."platform_is_tenant_member"("si"."tenant_id")))));

CREATE POLICY "commerce_sp_select" ON "public"."commerce_subscription_payments" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_invoices" "si"
  WHERE (("si"."id" = "commerce_subscription_payments"."subscription_invoice_id") AND "public"."platform_is_tenant_member"("si"."tenant_id")))));

CREATE POLICY "commerce_spi_mutate" ON "public"."commerce_subscription_plan_items" USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_plans" "p"
  WHERE (("p"."id" = "commerce_subscription_plan_items"."plan_id") AND "public"."platform_is_tenant_member"("p"."tenant_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_plans" "p"
  WHERE (("p"."id" = "commerce_subscription_plan_items"."plan_id") AND "public"."platform_is_tenant_member"("p"."tenant_id")))));

CREATE POLICY "commerce_spi_select" ON "public"."commerce_subscription_plan_items" FOR SELECT USING ((EXISTS ( SELECT 1
   FROM "public"."commerce_subscription_plans" "p"
  WHERE (("p"."id" = "commerce_subscription_plan_items"."plan_id") AND "public"."platform_is_tenant_member"("p"."tenant_id")))));

CREATE POLICY "commerce_subscription_plans_delete" ON "public"."commerce_subscription_plans" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscription_plans_insert" ON "public"."commerce_subscription_plans" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscription_plans_select" ON "public"."commerce_subscription_plans" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscription_plans_update" ON "public"."commerce_subscription_plans" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscriptions_delete" ON "public"."commerce_subscriptions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscriptions_insert" ON "public"."commerce_subscriptions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscriptions_select" ON "public"."commerce_subscriptions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_subscriptions_update" ON "public"."commerce_subscriptions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_webhook_events_delete" ON "public"."commerce_webhook_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_webhook_events_insert" ON "public"."commerce_webhook_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_webhook_events_select" ON "public"."commerce_webhook_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "commerce_webhook_events_update" ON "public"."commerce_webhook_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_isolation" ON "public"."communications" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."contact_messages" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "crm_activity_delete" ON "public"."crm_activity" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_activity_insert" ON "public"."crm_activity" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_activity_select" ON "public"."crm_activity" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_activity_update" ON "public"."crm_activity" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_audit_log_delete" ON "public"."crm_audit_log" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_audit_log_insert" ON "public"."crm_audit_log" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_audit_log_select" ON "public"."crm_audit_log" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_audit_log_update" ON "public"."crm_audit_log" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_enrollments_delete" ON "public"."crm_automation_enrollments" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_enrollments_insert" ON "public"."crm_automation_enrollments" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_enrollments_select" ON "public"."crm_automation_enrollments" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_enrollments_update" ON "public"."crm_automation_enrollments" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_runs_delete" ON "public"."crm_automation_runs" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_runs_insert" ON "public"."crm_automation_runs" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_runs_select" ON "public"."crm_automation_runs" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_runs_update" ON "public"."crm_automation_runs" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_workflows_delete" ON "public"."crm_automation_workflows" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_workflows_insert" ON "public"."crm_automation_workflows" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_workflows_select" ON "public"."crm_automation_workflows" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_automation_workflows_update" ON "public"."crm_automation_workflows" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_entries_delete" ON "public"."crm_commission_entries" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_entries_insert" ON "public"."crm_commission_entries" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_entries_select" ON "public"."crm_commission_entries" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_entries_update" ON "public"."crm_commission_entries" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_plans_delete" ON "public"."crm_commission_plans" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_plans_insert" ON "public"."crm_commission_plans" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_plans_select" ON "public"."crm_commission_plans" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_plans_update" ON "public"."crm_commission_plans" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_rules_delete" ON "public"."crm_commission_rules" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_rules_insert" ON "public"."crm_commission_rules" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_rules_select" ON "public"."crm_commission_rules" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_rules_update" ON "public"."crm_commission_rules" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_tiers_delete" ON "public"."crm_commission_tiers" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_tiers_insert" ON "public"."crm_commission_tiers" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_tiers_select" ON "public"."crm_commission_tiers" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_commission_tiers_update" ON "public"."crm_commission_tiers" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_communication_preferences_delete" ON "public"."crm_communication_preferences" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_communication_preferences_insert" ON "public"."crm_communication_preferences" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_communication_preferences_select" ON "public"."crm_communication_preferences" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_communication_preferences_update" ON "public"."crm_communication_preferences" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_behavior_delete" ON "public"."crm_customer_behavior" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_behavior_insert" ON "public"."crm_customer_behavior" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_behavior_select" ON "public"."crm_customer_behavior" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_behavior_update" ON "public"."crm_customer_behavior" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_contact_methods_delete" ON "public"."crm_customer_contact_methods" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_contact_methods_insert" ON "public"."crm_customer_contact_methods" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_contact_methods_select" ON "public"."crm_customer_contact_methods" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_customer_contact_methods_update" ON "public"."crm_customer_contact_methods" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_types_delete" ON "public"."crm_document_types" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_types_insert" ON "public"."crm_document_types" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_types_select" ON "public"."crm_document_types" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_types_update" ON "public"."crm_document_types" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_versions_delete" ON "public"."crm_document_versions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_versions_insert" ON "public"."crm_document_versions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_versions_select" ON "public"."crm_document_versions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_document_versions_update" ON "public"."crm_document_versions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_duplicate_candidates_delete" ON "public"."crm_duplicate_candidates" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_duplicate_candidates_insert" ON "public"."crm_duplicate_candidates" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_duplicate_candidates_select" ON "public"."crm_duplicate_candidates" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_duplicate_candidates_update" ON "public"."crm_duplicate_candidates" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_external_identities_delete" ON "public"."crm_external_identities" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_external_identities_insert" ON "public"."crm_external_identities" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_external_identities_select" ON "public"."crm_external_identities" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_external_identities_update" ON "public"."crm_external_identities" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_funnel_events_delete" ON "public"."crm_funnel_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_funnel_events_insert" ON "public"."crm_funnel_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_funnel_events_select" ON "public"."crm_funnel_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_funnel_events_update" ON "public"."crm_funnel_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_holiday_blackouts_delete" ON "public"."crm_holiday_blackouts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_holiday_blackouts_insert" ON "public"."crm_holiday_blackouts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_holiday_blackouts_select" ON "public"."crm_holiday_blackouts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_holiday_blackouts_update" ON "public"."crm_holiday_blackouts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_households_delete" ON "public"."crm_households" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_households_insert" ON "public"."crm_households" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_households_select" ON "public"."crm_households" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_households_update" ON "public"."crm_households" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_idempotency_keys_delete" ON "public"."crm_idempotency_keys" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_idempotency_keys_insert" ON "public"."crm_idempotency_keys" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_idempotency_keys_select" ON "public"."crm_idempotency_keys" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_idempotency_keys_update" ON "public"."crm_idempotency_keys" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_activities_delete" ON "public"."crm_lead_activities" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_activities_insert" ON "public"."crm_lead_activities" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_activities_select" ON "public"."crm_lead_activities" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_activities_update" ON "public"."crm_lead_activities" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_sources_delete" ON "public"."crm_lead_sources" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_sources_insert" ON "public"."crm_lead_sources" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_sources_select" ON "public"."crm_lead_sources" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_lead_sources_update" ON "public"."crm_lead_sources" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_locations_delete" ON "public"."crm_locations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_locations_insert" ON "public"."crm_locations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_locations_select" ON "public"."crm_locations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_locations_update" ON "public"."crm_locations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_merge_log_delete" ON "public"."crm_merge_log" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_merge_log_insert" ON "public"."crm_merge_log" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_merge_log_select" ON "public"."crm_merge_log" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_merge_log_update" ON "public"."crm_merge_log" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_message_templates_delete" ON "public"."crm_message_templates" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_message_templates_insert" ON "public"."crm_message_templates" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_message_templates_select" ON "public"."crm_message_templates" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_message_templates_update" ON "public"."crm_message_templates" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_needs_attention_delete" ON "public"."crm_needs_attention" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_needs_attention_insert" ON "public"."crm_needs_attention" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_needs_attention_select" ON "public"."crm_needs_attention" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_needs_attention_update" ON "public"."crm_needs_attention" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_operating_hours_delete" ON "public"."crm_operating_hours" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_operating_hours_insert" ON "public"."crm_operating_hours" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_operating_hours_select" ON "public"."crm_operating_hours" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_operating_hours_update" ON "public"."crm_operating_hours" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_permanent_alerts_delete" ON "public"."crm_permanent_alerts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_permanent_alerts_insert" ON "public"."crm_permanent_alerts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_permanent_alerts_select" ON "public"."crm_permanent_alerts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_permanent_alerts_update" ON "public"."crm_permanent_alerts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_pricing_rules_delete" ON "public"."crm_pricing_rules" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_pricing_rules_insert" ON "public"."crm_pricing_rules" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_pricing_rules_select" ON "public"."crm_pricing_rules" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_pricing_rules_update" ON "public"."crm_pricing_rules" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_product_recommendations_delete" ON "public"."crm_product_recommendations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_product_recommendations_insert" ON "public"."crm_product_recommendations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_product_recommendations_select" ON "public"."crm_product_recommendations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_product_recommendations_update" ON "public"."crm_product_recommendations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_rebooking_recommendations_delete" ON "public"."crm_rebooking_recommendations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_rebooking_recommendations_insert" ON "public"."crm_rebooking_recommendations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_rebooking_recommendations_select" ON "public"."crm_rebooking_recommendations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_rebooking_recommendations_update" ON "public"."crm_rebooking_recommendations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_search_index_delete" ON "public"."crm_search_index" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_search_index_insert" ON "public"."crm_search_index" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_search_index_select" ON "public"."crm_search_index" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_search_index_update" ON "public"."crm_search_index" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_location_availability_delete" ON "public"."crm_service_location_availability" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_location_availability_insert" ON "public"."crm_service_location_availability" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_location_availability_select" ON "public"."crm_service_location_availability" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_location_availability_update" ON "public"."crm_service_location_availability" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_package_items_delete" ON "public"."crm_service_package_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_package_items_insert" ON "public"."crm_service_package_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_package_items_select" ON "public"."crm_service_package_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_package_items_update" ON "public"."crm_service_package_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_packages_delete" ON "public"."crm_service_packages" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_packages_insert" ON "public"."crm_service_packages" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_packages_select" ON "public"."crm_service_packages" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_service_packages_update" ON "public"."crm_service_packages" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_services_delete" ON "public"."crm_services" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_services_insert" ON "public"."crm_services" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_services_select" ON "public"."crm_services" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_services_update" ON "public"."crm_services" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_settings_delete" ON "public"."crm_settings" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_settings_insert" ON "public"."crm_settings" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_settings_select" ON "public"."crm_settings" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_settings_update" ON "public"."crm_settings" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_shift_templates_delete" ON "public"."crm_shift_templates" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_shift_templates_insert" ON "public"."crm_shift_templates" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_shift_templates_select" ON "public"."crm_shift_templates" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_shift_templates_update" ON "public"."crm_shift_templates" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_delete" ON "public"."crm_staff" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_insert" ON "public"."crm_staff" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_select" ON "public"."crm_staff" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_update" ON "public"."crm_staff" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_availability_delete" ON "public"."crm_staff_availability" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_availability_insert" ON "public"."crm_staff_availability" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_availability_select" ON "public"."crm_staff_availability" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_availability_update" ON "public"."crm_staff_availability" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_commission_assignments_delete" ON "public"."crm_staff_commission_assignments" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_commission_assignments_insert" ON "public"."crm_staff_commission_assignments" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_commission_assignments_select" ON "public"."crm_staff_commission_assignments" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_commission_assignments_update" ON "public"."crm_staff_commission_assignments" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_documents_delete" ON "public"."crm_staff_documents" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_documents_insert" ON "public"."crm_staff_documents" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_documents_select" ON "public"."crm_staff_documents" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_documents_update" ON "public"."crm_staff_documents" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_incident_reports_delete" ON "public"."crm_staff_incident_reports" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_incident_reports_insert" ON "public"."crm_staff_incident_reports" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_incident_reports_select" ON "public"."crm_staff_incident_reports" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_incident_reports_update" ON "public"."crm_staff_incident_reports" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_performance_notes_delete" ON "public"."crm_staff_performance_notes" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_performance_notes_insert" ON "public"."crm_staff_performance_notes" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_performance_notes_select" ON "public"."crm_staff_performance_notes" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_performance_notes_update" ON "public"."crm_staff_performance_notes" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_shifts_delete" ON "public"."crm_staff_shifts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_shifts_insert" ON "public"."crm_staff_shifts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_shifts_select" ON "public"."crm_staff_shifts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_shifts_update" ON "public"."crm_staff_shifts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_time_clock_entries_delete" ON "public"."crm_staff_time_clock_entries" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_time_clock_entries_insert" ON "public"."crm_staff_time_clock_entries" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_time_clock_entries_select" ON "public"."crm_staff_time_clock_entries" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_time_clock_entries_update" ON "public"."crm_staff_time_clock_entries" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_training_records_delete" ON "public"."crm_staff_training_records" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_training_records_insert" ON "public"."crm_staff_training_records" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_training_records_select" ON "public"."crm_staff_training_records" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_staff_training_records_update" ON "public"."crm_staff_training_records" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_surcharges_delete" ON "public"."crm_surcharges" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_surcharges_insert" ON "public"."crm_surcharges" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_surcharges_select" ON "public"."crm_surcharges" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_surcharges_update" ON "public"."crm_surcharges" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_time_off_requests_delete" ON "public"."crm_time_off_requests" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_time_off_requests_insert" ON "public"."crm_time_off_requests" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_time_off_requests_select" ON "public"."crm_time_off_requests" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_time_off_requests_update" ON "public"."crm_time_off_requests" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_waitlist_delete" ON "public"."crm_waitlist" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_waitlist_insert" ON "public"."crm_waitlist" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_waitlist_select" ON "public"."crm_waitlist" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "crm_waitlist_update" ON "public"."crm_waitlist" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "currencies_admin_all" ON "public"."currencies" TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."tenant_memberships" "tm"
  WHERE (("tm"."user_id" = "auth"."uid"()) AND ("tm"."role" = ANY (ARRAY['owner'::"text", 'admin'::"text", 'superadmin'::"text", 'platform_admin'::"text"])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."tenant_memberships" "tm"
  WHERE (("tm"."user_id" = "auth"."uid"()) AND ("tm"."role" = ANY (ARRAY['owner'::"text", 'admin'::"text", 'superadmin'::"text", 'platform_admin'::"text"]))))));

CREATE POLICY "currencies_read_all" ON "public"."currencies" FOR SELECT TO "authenticated", "anon" USING (true);

CREATE POLICY customer_ai_disclosure_acks_select ON public.customer_ai_disclosure_acks FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY customer_ai_disclosure_acks_insert ON public.customer_ai_disclosure_acks FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY customer_ai_disclosure_acks_update ON public.customer_ai_disclosure_acks FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY customer_ai_disclosure_acks_delete ON public.customer_ai_disclosure_acks FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "customers read own notifications" ON "public"."customer_notifications" FOR SELECT USING (("customerId" IN ( SELECT "c"."id"
   FROM "public"."customers" "c"
  WHERE (("lower"("c"."email") = "lower"(("auth"."jwt"() ->> 'email'::"text"))) OR ("c"."userId" = ("auth"."jwt"() ->> 'sub'::"text"))))));

CREATE POLICY "tenant_isolation" ON "public"."customer_statements" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_customers_policy" ON "public"."customers" USING ((("tenant_id" IS NULL) OR ("tenant_id" = '00000000-0000-0000-0000-000000000001'::"uuid") OR "public"."is_tenant_member"("tenant_id"))) WITH CHECK ((("tenant_id" IS NULL) OR ("tenant_id" = '00000000-0000-0000-0000-000000000001'::"uuid") OR "public"."is_tenant_member"("tenant_id")));

CREATE POLICY dmca_designated_agent_select ON public.dmca_designated_agent
  FOR SELECT TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.dmca')
  );

CREATE POLICY dmca_designated_agent_insert ON public.dmca_designated_agent
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.dmca')
  );

CREATE POLICY dmca_designated_agent_update ON public.dmca_designated_agent
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.dmca')
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.dmca')
  );

CREATE POLICY dmca_designated_agent_delete ON public.dmca_designated_agent
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.dmca')
  );

CREATE POLICY "tenant_isolation" ON "public"."email_messages" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY employee_notifications_select ON public.employee_notifications
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY employee_notifications_insert ON public.employee_notifications
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY employee_notifications_update ON public.employee_notifications
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY employee_notifications_delete ON public.employee_notifications
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "erp_audit_log_delete" ON "public"."erp_audit_log" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_audit_log_insert" ON "public"."erp_audit_log" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_audit_log_select" ON "public"."erp_audit_log" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_audit_log_update" ON "public"."erp_audit_log" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_carriers_delete" ON "public"."erp_carriers" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_carriers_insert" ON "public"."erp_carriers" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_carriers_select" ON "public"."erp_carriers" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_carriers_update" ON "public"."erp_carriers" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_document_sequences_delete" ON "public"."erp_document_sequences" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_document_sequences_insert" ON "public"."erp_document_sequences" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_document_sequences_select" ON "public"."erp_document_sequences" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_document_sequences_update" ON "public"."erp_document_sequences" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipt_lines_delete" ON "public"."erp_goods_receipt_lines" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipt_lines_insert" ON "public"."erp_goods_receipt_lines" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipt_lines_select" ON "public"."erp_goods_receipt_lines" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipt_lines_update" ON "public"."erp_goods_receipt_lines" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipts_delete" ON "public"."erp_goods_receipts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipts_insert" ON "public"."erp_goods_receipts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipts_select" ON "public"."erp_goods_receipts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_goods_receipts_update" ON "public"."erp_goods_receipts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_idempotency_keys_delete" ON "public"."erp_idempotency_keys" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_idempotency_keys_insert" ON "public"."erp_idempotency_keys" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_idempotency_keys_select" ON "public"."erp_idempotency_keys" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_idempotency_keys_update" ON "public"."erp_idempotency_keys" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_cost_layers_delete" ON "public"."erp_inventory_cost_layers" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_cost_layers_insert" ON "public"."erp_inventory_cost_layers" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_cost_layers_select" ON "public"."erp_inventory_cost_layers" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_cost_layers_update" ON "public"."erp_inventory_cost_layers" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_lines_delete" ON "public"."erp_inventory_count_lines" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_lines_insert" ON "public"."erp_inventory_count_lines" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_lines_select" ON "public"."erp_inventory_count_lines" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_lines_update" ON "public"."erp_inventory_count_lines" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_sessions_delete" ON "public"."erp_inventory_count_sessions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_sessions_insert" ON "public"."erp_inventory_count_sessions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_sessions_select" ON "public"."erp_inventory_count_sessions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_count_sessions_update" ON "public"."erp_inventory_count_sessions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_reservations_delete" ON "public"."erp_inventory_reservations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_reservations_insert" ON "public"."erp_inventory_reservations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_reservations_select" ON "public"."erp_inventory_reservations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_reservations_update" ON "public"."erp_inventory_reservations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_serial_numbers_delete" ON "public"."erp_inventory_serial_numbers" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_serial_numbers_insert" ON "public"."erp_inventory_serial_numbers" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_serial_numbers_select" ON "public"."erp_inventory_serial_numbers" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_serial_numbers_update" ON "public"."erp_inventory_serial_numbers" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfer_lines_delete" ON "public"."erp_inventory_transfer_lines" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfer_lines_insert" ON "public"."erp_inventory_transfer_lines" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfer_lines_select" ON "public"."erp_inventory_transfer_lines" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfer_lines_update" ON "public"."erp_inventory_transfer_lines" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfers_delete" ON "public"."erp_inventory_transfers" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfers_insert" ON "public"."erp_inventory_transfers" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfers_select" ON "public"."erp_inventory_transfers" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_inventory_transfers_update" ON "public"."erp_inventory_transfers" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_package_items_delete" ON "public"."erp_package_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_package_items_insert" ON "public"."erp_package_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_package_items_select" ON "public"."erp_package_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_package_items_update" ON "public"."erp_package_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_packages_delete" ON "public"."erp_packages" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_packages_insert" ON "public"."erp_packages" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_packages_select" ON "public"."erp_packages" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_packages_update" ON "public"."erp_packages" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_task_lines_delete" ON "public"."erp_pick_task_lines" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_task_lines_insert" ON "public"."erp_pick_task_lines" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_task_lines_select" ON "public"."erp_pick_task_lines" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_task_lines_update" ON "public"."erp_pick_task_lines" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_tasks_delete" ON "public"."erp_pick_tasks" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_tasks_insert" ON "public"."erp_pick_tasks" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_tasks_select" ON "public"."erp_pick_tasks" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_tasks_update" ON "public"."erp_pick_tasks" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_waves_delete" ON "public"."erp_pick_waves" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_waves_insert" ON "public"."erp_pick_waves" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_waves_select" ON "public"."erp_pick_waves" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_pick_waves_update" ON "public"."erp_pick_waves" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_barcodes_delete" ON "public"."erp_product_barcodes" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_barcodes_insert" ON "public"."erp_product_barcodes" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_barcodes_select" ON "public"."erp_product_barcodes" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_barcodes_update" ON "public"."erp_product_barcodes" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_categories_delete" ON "public"."erp_product_categories" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_categories_insert" ON "public"."erp_product_categories" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_categories_select" ON "public"."erp_product_categories" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_categories_update" ON "public"."erp_product_categories" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_skus_delete" ON "public"."erp_product_skus" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_skus_insert" ON "public"."erp_product_skus" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_skus_select" ON "public"."erp_product_skus" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_skus_update" ON "public"."erp_product_skus" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_variants_delete" ON "public"."erp_product_variants" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_variants_insert" ON "public"."erp_product_variants" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_variants_select" ON "public"."erp_product_variants" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_product_variants_update" ON "public"."erp_product_variants" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_products_delete" ON "public"."erp_products" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_products_insert" ON "public"."erp_products" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_products_select" ON "public"."erp_products" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_products_update" ON "public"."erp_products" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_replenishment_recommendations_delete" ON "public"."erp_replenishment_recommendations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_replenishment_recommendations_insert" ON "public"."erp_replenishment_recommendations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_replenishment_recommendations_select" ON "public"."erp_replenishment_recommendations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_replenishment_recommendations_update" ON "public"."erp_replenishment_recommendations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_inspections_delete" ON "public"."erp_return_inspections" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_inspections_insert" ON "public"."erp_return_inspections" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_inspections_select" ON "public"."erp_return_inspections" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_inspections_update" ON "public"."erp_return_inspections" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_refunds_delete" ON "public"."erp_return_refunds" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_refunds_insert" ON "public"."erp_return_refunds" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_refunds_select" ON "public"."erp_return_refunds" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_return_refunds_update" ON "public"."erp_return_refunds" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_shipping_methods_delete" ON "public"."erp_shipping_methods" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_shipping_methods_insert" ON "public"."erp_shipping_methods" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_shipping_methods_select" ON "public"."erp_shipping_methods" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_shipping_methods_update" ON "public"."erp_shipping_methods" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_tracking_events_delete" ON "public"."erp_tracking_events" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_tracking_events_insert" ON "public"."erp_tracking_events" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_tracking_events_select" ON "public"."erp_tracking_events" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_tracking_events_update" ON "public"."erp_tracking_events" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_uom_conversions_delete" ON "public"."erp_uom_conversions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_uom_conversions_insert" ON "public"."erp_uom_conversions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_uom_conversions_select" ON "public"."erp_uom_conversions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_uom_conversions_update" ON "public"."erp_uom_conversions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendor_items_delete" ON "public"."erp_vendor_items" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendor_items_insert" ON "public"."erp_vendor_items" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendor_items_select" ON "public"."erp_vendor_items" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendor_items_update" ON "public"."erp_vendor_items" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendors_delete" ON "public"."erp_vendors" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendors_insert" ON "public"."erp_vendors" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendors_select" ON "public"."erp_vendors" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "erp_vendors_update" ON "public"."erp_vendors" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_isolation" ON "public"."estimate_items" USING ((EXISTS ( SELECT 1
   FROM "public"."estimates" "e"
  WHERE (("e"."id" = "estimate_items"."estimate_id") AND ("e"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."estimates" "e"
  WHERE (("e"."id" = "estimate_items"."estimate_id") AND ("e"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."estimates" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."faqs" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY feedback_submissions_select ON public.feedback_submissions
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY feedback_submissions_insert ON public.feedback_submissions
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY feedback_submissions_update ON public.feedback_submissions
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY feedback_submissions_delete ON public.feedback_submissions
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "tenant_isolation" ON "public"."gallery_photos" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."invoice_items" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "invoices_delete" ON "public"."invoices" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "invoices_insert" ON "public"."invoices" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "invoices_select" ON "public"."invoices" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "invoices_update" ON "public"."invoices" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_isolation" ON "public"."journal_entries" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."journal_lines" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "locations_delete" ON "public"."locations" FOR DELETE USING ("public"."is_tenant_member"("tenant_id"));

CREATE POLICY "locations_insert" ON "public"."locations" FOR INSERT WITH CHECK ("public"."is_tenant_member"("tenant_id"));

CREATE POLICY "locations_select" ON "public"."locations" FOR SELECT USING ("public"."is_tenant_member"("tenant_id"));

CREATE POLICY "locations_update" ON "public"."locations" FOR UPDATE USING ("public"."is_tenant_member"("tenant_id")) WITH CHECK ("public"."is_tenant_member"("tenant_id"));

CREATE POLICY message_flags_select ON public.message_flags FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY message_flags_insert ON public.message_flags FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY message_flags_update ON public.message_flags FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY message_flags_delete ON public.message_flags FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "tenant_isolation" ON "public"."newsletter" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "oauth_states_admin_only" ON "public"."oauth_states" USING ((EXISTS ( SELECT 1
   FROM "public"."platform_admins"
  WHERE (("platform_admins"."user_id" = "auth"."uid"()) AND (("platform_admins"."expires_at" IS NULL) OR ("platform_admins"."expires_at" > "now"()))))));

CREATE POLICY pawzly_ai_preferences_select ON public.pawzly_ai_preferences
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY pawzly_ai_preferences_insert ON public.pawzly_ai_preferences
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY pawzly_ai_preferences_update ON public.pawzly_ai_preferences
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY pawzly_ai_preferences_delete ON public.pawzly_ai_preferences
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY pawzly_messages_owner_select ON public.pawzly_chat_messages
  FOR SELECT USING (EXISTS (
    SELECT 1 FROM public.pawzly_chat_sessions s
     WHERE s.id = session_id AND s.auth_user_id = (auth.uid())::text));

CREATE POLICY pawzly_messages_owner_insert ON public.pawzly_chat_messages
  FOR INSERT WITH CHECK (EXISTS (
    SELECT 1 FROM public.pawzly_chat_sessions s
     WHERE s.id = session_id AND s.auth_user_id = (auth.uid())::text));

CREATE POLICY pawzly_messages_owner_update ON public.pawzly_chat_messages
  FOR UPDATE USING (EXISTS (
    SELECT 1 FROM public.pawzly_chat_sessions s
     WHERE s.id = session_id AND s.auth_user_id = (auth.uid())::text))
  WITH CHECK (EXISTS (
    SELECT 1 FROM public.pawzly_chat_sessions s
     WHERE s.id = session_id AND s.auth_user_id = (auth.uid())::text));

CREATE POLICY pawzly_messages_owner_delete ON public.pawzly_chat_messages
  FOR DELETE USING (EXISTS (
    SELECT 1 FROM public.pawzly_chat_sessions s
     WHERE s.id = session_id AND s.auth_user_id = (auth.uid())::text));

CREATE POLICY pawzly_sessions_owner_select ON public.pawzly_chat_sessions
  FOR SELECT USING (auth_user_id = (auth.uid())::text);

CREATE POLICY pawzly_sessions_owner_insert ON public.pawzly_chat_sessions
  FOR INSERT WITH CHECK (auth_user_id = (auth.uid())::text);

CREATE POLICY pawzly_sessions_owner_update ON public.pawzly_chat_sessions
  FOR UPDATE USING (auth_user_id = (auth.uid())::text)
  WITH CHECK (auth_user_id = (auth.uid())::text);

CREATE POLICY pawzly_sessions_owner_delete ON public.pawzly_chat_sessions
  FOR DELETE USING (auth_user_id = (auth.uid())::text);

CREATE POLICY "payment_transactions_delete" ON "public"."payment_transactions" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "payment_transactions_insert" ON "public"."payment_transactions" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "payment_transactions_select" ON "public"."payment_transactions" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "payment_transactions_update" ON "public"."payment_transactions" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_isolation" ON "public"."payroll_employees" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."payroll_run_items" USING ((EXISTS ( SELECT 1
   FROM "public"."payroll_runs" "pr"
  WHERE (("pr"."id" = "payroll_run_items"."payroll_run_id") AND ("pr"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."payroll_runs" "pr"
  WHERE (("pr"."id" = "payroll_run_items"."payroll_run_id") AND ("pr"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."payroll_runs" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."payroll_tax_forms" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."payroll_timesheets" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "platform_admin_access_log_delete" ON "public"."platform_admin_access_log" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_admin_access_log_insert" ON "public"."platform_admin_access_log" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_admin_access_log_select" ON "public"."platform_admin_access_log" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_admin_access_log_update" ON "public"."platform_admin_access_log" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_backups_delete" ON "public"."platform_backups" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_backups_insert" ON "public"."platform_backups" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_backups_select" ON "public"."platform_backups" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_backups_update" ON "public"."platform_backups" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_customer_identity_links_delete" ON "public"."platform_customer_identity_links" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_customer_identity_links_insert" ON "public"."platform_customer_identity_links" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_customer_identity_links_select" ON "public"."platform_customer_identity_links" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_customer_identity_links_update" ON "public"."platform_customer_identity_links" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "global_read" ON "public"."platform_db_contract_metadata" FOR SELECT USING (true);

CREATE POLICY "global_write" ON "public"."platform_db_contract_metadata" USING ("public"."platform_is_admin"()) WITH CHECK ("public"."platform_is_admin"());

CREATE POLICY "global_read" ON "public"."platform_feature_tree_coverage" FOR SELECT USING (true);

CREATE POLICY "global_write" ON "public"."platform_feature_tree_coverage" USING ("public"."platform_is_admin"()) WITH CHECK ("public"."platform_is_admin"());

CREATE POLICY "global_read" ON "public"."platform_integration_health_registry" FOR SELECT USING (true);

CREATE POLICY "global_write" ON "public"."platform_integration_health_registry" USING ("public"."platform_is_admin"()) WITH CHECK ("public"."platform_is_admin"());

CREATE POLICY "global_read" ON "public"."platform_quick_action_registry" FOR SELECT USING (true);

CREATE POLICY "global_write" ON "public"."platform_quick_action_registry" USING ("public"."platform_is_admin"()) WITH CHECK ("public"."platform_is_admin"());

CREATE POLICY "platform_quick_links_delete" ON "public"."platform_quick_links" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_quick_links_insert" ON "public"."platform_quick_links" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_quick_links_select" ON "public"."platform_quick_links" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_quick_links_update" ON "public"."platform_quick_links" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "global_read" ON "public"."platform_reserved_slugs" FOR SELECT USING (true);

CREATE POLICY "global_write" ON "public"."platform_reserved_slugs" USING ("public"."platform_is_admin"()) WITH CHECK ("public"."platform_is_admin"());

CREATE POLICY "platform_vendor_identity_links_delete" ON "public"."platform_vendor_identity_links" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_vendor_identity_links_insert" ON "public"."platform_vendor_identity_links" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_vendor_identity_links_select" ON "public"."platform_vendor_identity_links" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "platform_vendor_identity_links_update" ON "public"."platform_vendor_identity_links" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "global_read" ON "public"."platform_workflow_transition_validation" FOR SELECT USING (true);

CREATE POLICY "global_write" ON "public"."platform_workflow_transition_validation" USING ("public"."platform_is_admin"()) WITH CHECK ("public"."platform_is_admin"());

CREATE POLICY "tenant_isolation" ON "public"."policies" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "portal_customer_accounts_delete" ON "public"."portal_customer_accounts" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_customer_accounts_insert" ON "public"."portal_customer_accounts" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_customer_accounts_select" ON "public"."portal_customer_accounts" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_customer_accounts_update" ON "public"."portal_customer_accounts" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_magic_links_delete" ON "public"."portal_magic_links" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_magic_links_insert" ON "public"."portal_magic_links" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_magic_links_select" ON "public"."portal_magic_links" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "portal_magic_links_update" ON "public"."portal_magic_links" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

create policy portal_user_preferences_self_select
  on public.portal_user_preferences
  for select to authenticated
  using (user_id = auth.uid());

create policy portal_user_preferences_self_insert
  on public.portal_user_preferences
  for insert to authenticated
  with check (user_id = auth.uid());

create policy portal_user_preferences_self_update
  on public.portal_user_preferences
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy portal_user_preferences_self_delete
  on public.portal_user_preferences
  for delete to authenticated
  using (user_id = auth.uid());

CREATE POLICY "tenant_isolation" ON "public"."pricing_packages" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY privacy_request_details_select ON public.privacy_request_details
  FOR SELECT TO public USING (
    public.platform_is_tenant_member(tenant_id)
    OR public.support_grant_access(ticket_id, 'view')
    OR public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY privacy_request_details_insert ON public.privacy_request_details
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY privacy_request_details_update ON public.privacy_request_details
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY privacy_request_details_delete ON public.privacy_request_details
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY privacy_request_details_select ON public.privacy_request_details
  FOR SELECT TO public USING (
    (public.platform_is_tenant_member(tenant_id)
      OR public.support_grant_access(ticket_id, 'view')
      OR public.platform_has_permission(tenant_id, 'support.privacy'))
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY privacy_request_details_insert ON public.privacy_request_details
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY privacy_request_details_update ON public.privacy_request_details
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY privacy_request_details_delete ON public.privacy_request_details
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY "tenant_isolation" ON "public"."purchase_order_items" USING ((EXISTS ( SELECT 1
   FROM "public"."purchase_orders" "p"
  WHERE (("p"."id" = "purchase_order_items"."purchase_order_id") AND ("p"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."purchase_orders" "p"
  WHERE (("p"."id" = "purchase_order_items"."purchase_order_id") AND ("p"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."purchase_orders" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."receipt_items" USING ((EXISTS ( SELECT 1
   FROM "public"."receipts" "r"
  WHERE (("r"."id" = "receipt_items"."receipt_id") AND ("r"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."receipts" "r"
  WHERE (("r"."id" = "receipt_items"."receipt_id") AND ("r"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."receipts" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."reconciliations" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."recurring_invoice_items" USING ((EXISTS ( SELECT 1
   FROM "public"."recurring_invoices" "r"
  WHERE (("r"."id" = "recurring_invoice_items"."recurring_id") AND ("r"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."recurring_invoices" "r"
  WHERE (("r"."id" = "recurring_invoice_items"."recurring_id") AND ("r"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."recurring_invoices" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY return_policy_rules_select ON public.return_policy_rules
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY return_policy_rules_insert ON public.return_policy_rules
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY return_policy_rules_update ON public.return_policy_rules
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY return_policy_rules_delete ON public.return_policy_rules
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "tenant_isolation" ON "public"."sales_order_items" USING ((EXISTS ( SELECT 1
   FROM "public"."sales_orders" "s"
  WHERE (("s"."id" = "sales_order_items"."sales_order_id") AND ("s"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."sales_orders" "s"
  WHERE (("s"."id" = "sales_order_items"."sales_order_id") AND ("s"."tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))))));

CREATE POLICY "tenant_isolation" ON "public"."sales_orders" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY search_events_select ON public.search_events FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY search_events_insert ON public.search_events FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY search_events_update ON public.search_events FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY search_events_delete ON public.search_events FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_1099k_generations_select ON public.seller_1099k_generations FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_1099k_generations_insert ON public.seller_1099k_generations FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_1099k_generations_update ON public.seller_1099k_generations FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_1099k_generations_delete ON public.seller_1099k_generations FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_notification_preferences_select ON public.seller_notification_preferences
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_notification_preferences_insert ON public.seller_notification_preferences
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_notification_preferences_update ON public.seller_notification_preferences
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_notification_preferences_delete ON public.seller_notification_preferences
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_exemptions_select ON public.seller_tax_exemptions
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_exemptions_insert ON public.seller_tax_exemptions
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_exemptions_update ON public.seller_tax_exemptions
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_exemptions_delete ON public.seller_tax_exemptions
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_remittance_select ON public.seller_tax_remittance_filings
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_remittance_insert ON public.seller_tax_remittance_filings
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_remittance_update ON public.seller_tax_remittance_filings
  FOR UPDATE USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY seller_tax_remittance_delete ON public.seller_tax_remittance_filings
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "tenant_isolation" ON "public"."service_items" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."service_pricing" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "services_delete" ON "public"."services" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "services_insert" ON "public"."services" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "services_select" ON "public"."services" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "services_update" ON "public"."services" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "staff_delete" ON "public"."staff" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "staff_insert" ON "public"."staff" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "staff_select" ON "public"."staff" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "staff_update" ON "public"."staff" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY support_case_details_select ON public.support_case_details
  FOR SELECT TO public USING (
    public.platform_has_permission(tenant_id, 'support.privacy')
    OR public.support_grant_access(ticket_id, 'view')
  );

CREATE POLICY support_case_details_insert ON public.support_case_details
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY support_case_details_update ON public.support_case_details
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY support_case_details_delete ON public.support_case_details
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
  );

CREATE POLICY support_case_details_select ON public.support_case_details
  FOR SELECT TO public USING (
    (public.platform_has_permission(tenant_id, 'support.privacy')
      OR public.support_grant_access(ticket_id, 'view'))
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_case_details_insert ON public.support_case_details
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_case_details_update ON public.support_case_details
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_case_details_delete ON public.support_case_details
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.platform_has_permission(tenant_id, 'support.privacy')
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_contact_notes_select ON public.support_contact_notes
  FOR SELECT TO public USING (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_notes.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_notes_insert ON public.support_contact_notes
  FOR INSERT TO public WITH CHECK (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_notes.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_notes_update ON public.support_contact_notes
  FOR UPDATE TO public USING (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_notes.contact_id AND public.platform_is_tenant_member(c.tenant_id)))
  WITH CHECK (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_notes.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_notes_delete ON public.support_contact_notes
  FOR DELETE TO public USING (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_notes.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_orgs_select ON public.support_contact_orgs
  FOR SELECT TO public USING (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_orgs.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_orgs_insert ON public.support_contact_orgs
  FOR INSERT TO public WITH CHECK (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_orgs.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_orgs_update ON public.support_contact_orgs
  FOR UPDATE TO public USING (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_orgs.contact_id AND public.platform_is_tenant_member(c.tenant_id)))
  WITH CHECK (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_orgs.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_contact_orgs_delete ON public.support_contact_orgs
  FOR DELETE TO public USING (EXISTS (SELECT 1 FROM public.support_contacts c WHERE c.id = support_contact_orgs.contact_id AND public.platform_is_tenant_member(c.tenant_id)));

CREATE POLICY support_jobs_select ON public.support_jobs
  FOR SELECT TO public USING (
    public.platform_is_tenant_member(tenant_id)
    OR (tenant_id IS NULL AND public.platform_is_admin())
  );

CREATE POLICY support_jobs_insert ON public.support_jobs
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    OR (tenant_id IS NULL AND public.platform_is_admin())
  );

CREATE POLICY support_jobs_update ON public.support_jobs
  FOR UPDATE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    OR (tenant_id IS NULL AND public.platform_is_admin())
  ) WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    OR (tenant_id IS NULL AND public.platform_is_admin())
  );

CREATE POLICY support_jobs_delete ON public.support_jobs
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    OR (tenant_id IS NULL AND public.platform_is_admin())
  );

CREATE POLICY support_links_insert ON public.support_links
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_tenant_id(ticket_id) = tenant_id
  );

CREATE POLICY support_links_update ON public.support_links
  FOR UPDATE TO public
  USING (public.platform_is_tenant_member(tenant_id))
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_tenant_id(ticket_id) = tenant_id
  );

CREATE POLICY support_links_select ON public.support_links
  FOR SELECT TO public USING (
    (public.platform_is_tenant_member(tenant_id) OR public.support_grant_access(ticket_id, 'view'))
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_links_insert ON public.support_links
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_tenant_id(ticket_id) = tenant_id
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_links_update ON public.support_links
  FOR UPDATE TO public
  USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_visibility_ok(ticket_id)
  )
  WITH CHECK (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_tenant_id(ticket_id) = tenant_id
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_links_delete ON public.support_links
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(tenant_id)
    AND public.support_ticket_visibility_ok(ticket_id)
  );

CREATE POLICY support_notifications_select ON public.support_notifications
  FOR SELECT TO public USING (
    (public.support_grant_access(ticket_id, 'view') OR public.platform_is_tenant_member(tenant_id))
    AND (ticket_id IS NULL OR public.support_ticket_visibility_ok(ticket_id))
  );

CREATE POLICY support_permissions_select ON public.support_permissions
  FOR SELECT TO public USING (true);

CREATE POLICY support_permissions_insert ON public.support_permissions
  FOR INSERT TO public WITH CHECK (public.platform_is_admin());

CREATE POLICY support_permissions_update ON public.support_permissions
  FOR UPDATE TO public USING (public.platform_is_admin()) WITH CHECK (public.platform_is_admin());

CREATE POLICY support_permissions_delete ON public.support_permissions
  FOR DELETE TO public USING (public.platform_is_admin());

CREATE POLICY support_report_daily_select ON public.support_report_daily
  FOR SELECT TO public USING (public.platform_is_tenant_member(tenant_id));

CREATE POLICY support_report_daily_insert ON public.support_report_daily
  FOR INSERT TO public WITH CHECK (public.platform_is_tenant_member(tenant_id));

CREATE POLICY support_report_daily_update ON public.support_report_daily
  FOR UPDATE TO public USING (public.platform_is_tenant_member(tenant_id))
  WITH CHECK (public.platform_is_tenant_member(tenant_id));

CREATE POLICY support_report_daily_delete ON public.support_report_daily
  FOR DELETE TO public USING (public.platform_is_tenant_member(tenant_id));

CREATE POLICY side_messages_select ON public.support_side_conversation_messages
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY side_messages_insert ON public.support_side_conversation_messages
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY side_messages_update ON public.support_side_conversation_messages
  FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY side_messages_delete ON public.support_side_conversation_messages
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY side_participants_select ON public.support_side_conversation_participants
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY side_participants_insert ON public.support_side_conversation_participants
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY side_participants_update ON public.support_side_conversation_participants
  FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY side_participants_delete ON public.support_side_conversation_participants
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY support_ticket_access_grants_select ON public.support_ticket_access_grants
  FOR SELECT TO public USING (
    public.platform_is_tenant_member(grantee_tenant_id)
    OR public.platform_is_tenant_member(public.support_ticket_tenant_id(ticket_id))
  );

CREATE POLICY support_ticket_access_grants_insert ON public.support_ticket_access_grants
  FOR INSERT TO public WITH CHECK (
    public.platform_is_tenant_member(public.support_ticket_tenant_id(ticket_id))
  );

CREATE POLICY support_ticket_access_grants_update ON public.support_ticket_access_grants
  FOR UPDATE TO public USING (
    public.platform_is_tenant_member(public.support_ticket_tenant_id(ticket_id))
  ) WITH CHECK (
    public.platform_is_tenant_member(public.support_ticket_tenant_id(ticket_id))
  );

CREATE POLICY support_ticket_access_grants_delete ON public.support_ticket_access_grants
  FOR DELETE TO public USING (
    public.platform_is_tenant_member(public.support_ticket_tenant_id(ticket_id))
  );

CREATE POLICY support_time_entries_select ON public.support_time_entries
  FOR SELECT
  USING ((support_grant_access(ticket_id, 'view'::text)
          OR platform_is_tenant_member(tenant_id))
         AND support_ticket_visibility_ok(ticket_id));

CREATE POLICY support_time_entries_insert ON public.support_time_entries
  FOR INSERT
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY support_time_entries_update ON public.support_time_entries
  FOR UPDATE
  USING (platform_is_tenant_member(tenant_id))
  WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY support_time_entries_delete ON public.support_time_entries
  FOR DELETE
  USING (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhook_deliveries_select ON public.support_webhook_deliveries
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhook_deliveries_insert ON public.support_webhook_deliveries
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhook_deliveries_update ON public.support_webhook_deliveries
  FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhook_deliveries_delete ON public.support_webhook_deliveries
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhooks_outbound_select ON public.support_webhooks_outbound
  FOR SELECT USING (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhooks_outbound_insert ON public.support_webhooks_outbound
  FOR INSERT WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhooks_outbound_update ON public.support_webhooks_outbound
  FOR UPDATE USING (platform_is_tenant_member(tenant_id)) WITH CHECK (platform_is_tenant_member(tenant_id));

CREATE POLICY support_webhooks_outbound_delete ON public.support_webhooks_outbound
  FOR DELETE USING (platform_is_tenant_member(tenant_id));

CREATE POLICY "tenant_isolation" ON "public"."tags" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."taxes" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_locations_delete" ON "public"."tenant_locations" FOR DELETE USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_locations_insert" ON "public"."tenant_locations" FOR INSERT WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_locations_select" ON "public"."tenant_locations" FOR SELECT USING ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_locations_update" ON "public"."tenant_locations" FOR UPDATE USING ("public"."platform_is_tenant_member"("tenant_id")) WITH CHECK ("public"."platform_is_tenant_member"("tenant_id"));

CREATE POLICY "tenant_memberships_delete" ON "public"."tenant_memberships" FOR DELETE USING (("public"."platform_is_admin"() OR (EXISTS ( SELECT 1
   FROM "public"."tenant_memberships" "tm"
  WHERE (("tm"."user_id" = "auth"."uid"()) AND ("tm"."tenant_id" = "tenant_memberships"."tenant_id") AND ("tm"."role" = ANY (ARRAY['super_admin'::"text", 'owner'::"text", 'admin'::"text"])) AND ("tm"."active" = true) AND ("tm"."status" = 'active'::"text"))))));

CREATE POLICY "tenant_memberships_insert" ON "public"."tenant_memberships" FOR INSERT WITH CHECK (("public"."platform_is_admin"() OR (EXISTS ( SELECT 1
   FROM "public"."tenant_memberships" "tm"
  WHERE (("tm"."user_id" = "auth"."uid"()) AND ("tm"."tenant_id" = "tenant_memberships"."tenant_id") AND ("tm"."role" = ANY (ARRAY['super_admin'::"text", 'owner'::"text", 'admin'::"text"])) AND ("tm"."active" = true) AND ("tm"."status" = 'active'::"text"))))));

CREATE POLICY "tenant_memberships_select" ON "public"."tenant_memberships" FOR SELECT USING (("public"."platform_is_tenant_member"("tenant_id") OR "public"."platform_is_admin"()));

CREATE POLICY "tenant_memberships_update" ON "public"."tenant_memberships" FOR UPDATE USING (("public"."platform_is_admin"() OR (EXISTS ( SELECT 1
   FROM "public"."tenant_memberships" "tm"
  WHERE (("tm"."user_id" = "auth"."uid"()) AND ("tm"."tenant_id" = "tenant_memberships"."tenant_id") AND ("tm"."role" = ANY (ARRAY['super_admin'::"text", 'owner'::"text", 'admin'::"text"])) AND ("tm"."active" = true) AND ("tm"."status" = 'active'::"text")))))) WITH CHECK (("public"."platform_is_admin"() OR (EXISTS ( SELECT 1
   FROM "public"."tenant_memberships" "tm"
  WHERE (("tm"."user_id" = "auth"."uid"()) AND ("tm"."tenant_id" = "tenant_memberships"."tenant_id") AND ("tm"."role" = ANY (ARRAY['super_admin'::"text", 'owner'::"text", 'admin'::"text"])) AND ("tm"."active" = true) AND ("tm"."status" = 'active'::"text"))))));

CREATE POLICY "tenant_isolation" ON "public"."testimonials" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

CREATE POLICY "tenant_isolation" ON "public"."transaction_tags" USING (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids"))) WITH CHECK (("tenant_id" IN ( SELECT "public"."current_tenant_ids"() AS "current_tenant_ids")));

GRANT ALL ON TABLE "public"."acct_account_dimension_rules" TO "anon";

GRANT ALL ON TABLE "public"."acct_account_dimension_rules" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_account_dimension_rules" TO "service_role";

GRANT ALL ON TABLE "public"."acct_allocation_rules" TO "anon";

GRANT ALL ON TABLE "public"."acct_allocation_rules" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_allocation_rules" TO "service_role";

GRANT ALL ON TABLE "public"."acct_allocations" TO "anon";

GRANT ALL ON TABLE "public"."acct_allocations" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_allocations" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ap_approvals" TO "anon";

GRANT ALL ON TABLE "public"."acct_ap_approvals" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ap_approvals" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ap_payment_applications" TO "anon";

GRANT ALL ON TABLE "public"."acct_ap_payment_applications" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ap_payment_applications" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ap_purchase_order_lines" TO "anon";

GRANT ALL ON TABLE "public"."acct_ap_purchase_order_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ap_purchase_order_lines" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ap_purchase_orders" TO "anon";

GRANT ALL ON TABLE "public"."acct_ap_purchase_orders" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ap_purchase_orders" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ar_collections_cases" TO "anon";

GRANT ALL ON TABLE "public"."acct_ar_collections_cases" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ar_collections_cases" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ar_credit_memos" TO "anon";

GRANT ALL ON TABLE "public"."acct_ar_credit_memos" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ar_credit_memos" TO "service_role";

GRANT ALL ON TABLE "public"."acct_ar_receipt_applications" TO "anon";

GRANT ALL ON TABLE "public"."acct_ar_receipt_applications" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_ar_receipt_applications" TO "service_role";

GRANT ALL ON TABLE "public"."acct_asset_books" TO "anon";

GRANT ALL ON TABLE "public"."acct_asset_books" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_asset_books" TO "service_role";

GRANT ALL ON TABLE "public"."acct_asset_classes" TO "anon";

GRANT ALL ON TABLE "public"."acct_asset_classes" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_asset_classes" TO "service_role";

GRANT ALL ON TABLE "public"."acct_asset_depreciation_lines" TO "anon";

GRANT ALL ON TABLE "public"."acct_asset_depreciation_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_asset_depreciation_lines" TO "service_role";

GRANT ALL ON TABLE "public"."acct_asset_depreciation_runs" TO "anon";

GRANT ALL ON TABLE "public"."acct_asset_depreciation_runs" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_asset_depreciation_runs" TO "service_role";

GRANT ALL ON TABLE "public"."acct_attachments" TO "anon";

GRANT ALL ON TABLE "public"."acct_attachments" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_attachments" TO "service_role";

GRANT ALL ON TABLE "public"."acct_audit_log" TO "anon";

GRANT ALL ON TABLE "public"."acct_audit_log" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_audit_log" TO "service_role";

GRANT ALL ON TABLE "public"."acct_bank_statements" TO "anon";

GRANT ALL ON TABLE "public"."acct_bank_statements" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_bank_statements" TO "service_role";

GRANT ALL ON TABLE "public"."acct_book_account_mappings" TO "anon";

GRANT ALL ON TABLE "public"."acct_book_account_mappings" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_book_account_mappings" TO "service_role";

GRANT ALL ON TABLE "public"."acct_books" TO "anon";

GRANT ALL ON TABLE "public"."acct_books" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_books" TO "service_role";

GRANT ALL ON TABLE "public"."acct_budget_lines" TO "anon";

GRANT ALL ON TABLE "public"."acct_budget_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_budget_lines" TO "service_role";

GRANT ALL ON TABLE "public"."acct_budget_versions" TO "anon";

GRANT ALL ON TABLE "public"."acct_budget_versions" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_budget_versions" TO "service_role";

GRANT ALL ON TABLE "public"."acct_close_checklists" TO "anon";

GRANT ALL ON TABLE "public"."acct_close_checklists" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_close_checklists" TO "service_role";

GRANT ALL ON TABLE "public"."acct_consolidation_groups" TO "anon";

GRANT ALL ON TABLE "public"."acct_consolidation_groups" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_consolidation_groups" TO "service_role";

GRANT ALL ON TABLE "public"."acct_consolidation_members" TO "anon";

GRANT ALL ON TABLE "public"."acct_consolidation_members" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_consolidation_members" TO "service_role";

GRANT ALL ON TABLE "public"."acct_consolidation_runs" TO "anon";

GRANT ALL ON TABLE "public"."acct_consolidation_runs" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_consolidation_runs" TO "service_role";

GRANT ALL ON TABLE "public"."acct_customer_statements" TO "anon";

GRANT ALL ON TABLE "public"."acct_customer_statements" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_customer_statements" TO "service_role";

GRANT ALL ON TABLE "public"."acct_dimension_values" TO "anon";

GRANT ALL ON TABLE "public"."acct_dimension_values" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_dimension_values" TO "service_role";

GRANT ALL ON TABLE "public"."acct_dimensions" TO "anon";

GRANT ALL ON TABLE "public"."acct_dimensions" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_dimensions" TO "service_role";

GRANT ALL ON TABLE "public"."acct_employees" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_employees" TO "service_role";

GRANT ALL ON TABLE "public"."acct_entities" TO "anon";

GRANT ALL ON TABLE "public"."acct_entities" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_entities" TO "service_role";

GRANT ALL ON TABLE "public"."acct_estimate_lines" TO "anon";

GRANT ALL ON TABLE "public"."acct_estimate_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_estimate_lines" TO "service_role";

GRANT ALL ON TABLE "public"."acct_exchange_rates" TO "anon";

GRANT ALL ON TABLE "public"."acct_exchange_rates" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_exchange_rates" TO "service_role";

GRANT ALL ON TABLE "public"."acct_expense_lines" TO "anon";

GRANT ALL ON TABLE "public"."acct_expense_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_expense_lines" TO "service_role";

GRANT ALL ON TABLE "public"."acct_expense_reports" TO "anon";

GRANT ALL ON TABLE "public"."acct_expense_reports" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_expense_reports" TO "service_role";

GRANT ALL ON TABLE "public"."acct_fixed_assets" TO "anon";

GRANT ALL ON TABLE "public"."acct_fixed_assets" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_fixed_assets" TO "service_role";

GRANT ALL ON TABLE "public"."acct_fx_revaluation_runs" TO "anon";

GRANT ALL ON TABLE "public"."acct_fx_revaluation_runs" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_fx_revaluation_runs" TO "service_role";

GRANT ALL ON TABLE "public"."acct_import_jobs" TO "anon";

GRANT ALL ON TABLE "public"."acct_import_jobs" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_import_jobs" TO "service_role";

GRANT ALL ON TABLE "public"."acct_integration_idempotency" TO "anon";

GRANT ALL ON TABLE "public"."acct_integration_idempotency" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_integration_idempotency" TO "service_role";

GRANT ALL ON TABLE "public"."acct_intercompany_partners" TO "anon";

GRANT ALL ON TABLE "public"."acct_intercompany_partners" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_intercompany_partners" TO "service_role";

GRANT ALL ON TABLE "public"."acct_intercompany_transactions" TO "anon";

GRANT ALL ON TABLE "public"."acct_intercompany_transactions" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_intercompany_transactions" TO "service_role";

GRANT ALL ON TABLE "public"."acct_lease_payments" TO "anon";

GRANT ALL ON TABLE "public"."acct_lease_payments" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_lease_payments" TO "service_role";

GRANT ALL ON TABLE "public"."acct_leases" TO "anon";

GRANT ALL ON TABLE "public"."acct_leases" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_leases" TO "service_role";

GRANT ALL ON TABLE "public"."acct_pay_periods" TO "anon";

GRANT ALL ON TABLE "public"."acct_pay_periods" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_pay_periods" TO "service_role";

GRANT ALL ON TABLE "public"."acct_payment_terms" TO "anon";

GRANT ALL ON TABLE "public"."acct_payment_terms" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_payment_terms" TO "service_role";

GRANT ALL ON TABLE "public"."acct_payouts" TO "anon";

GRANT ALL ON TABLE "public"."acct_payouts" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_payouts" TO "service_role";

GRANT ALL ON TABLE "public"."acct_payroll_deductions" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_payroll_deductions" TO "service_role";

GRANT ALL ON TABLE "public"."acct_payroll_run_items" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_payroll_run_items" TO "service_role";

GRANT ALL ON TABLE "public"."acct_payroll_runs" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_payroll_runs" TO "service_role";

GRANT ALL ON TABLE "public"."acct_payroll_tax_forms" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_payroll_tax_forms" TO "service_role";

GRANT ALL ON TABLE "public"."acct_reconciliation_items" TO "anon";

GRANT ALL ON TABLE "public"."acct_reconciliation_items" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_reconciliation_items" TO "service_role";

GRANT ALL ON TABLE "public"."acct_reconciliations" TO "anon";

GRANT ALL ON TABLE "public"."acct_reconciliations" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_reconciliations" TO "service_role";

GRANT ALL ON TABLE "public"."acct_recurring_invoice_lines" TO "anon";

GRANT ALL ON TABLE "public"."acct_recurring_invoice_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_recurring_invoice_lines" TO "service_role";

GRANT ALL ON TABLE "public"."acct_recurring_journals" TO "anon";

GRANT ALL ON TABLE "public"."acct_recurring_journals" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_recurring_journals" TO "service_role";

GRANT ALL ON TABLE "public"."acct_revenue_contracts" TO "anon";

GRANT ALL ON TABLE "public"."acct_revenue_contracts" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_revenue_contracts" TO "service_role";

GRANT ALL ON TABLE "public"."acct_revenue_performance_obligations" TO "anon";

GRANT ALL ON TABLE "public"."acct_revenue_performance_obligations" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_revenue_performance_obligations" TO "service_role";

GRANT ALL ON TABLE "public"."acct_revenue_recognition_schedules" TO "anon";

GRANT ALL ON TABLE "public"."acct_revenue_recognition_schedules" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_revenue_recognition_schedules" TO "service_role";

GRANT ALL ON TABLE "public"."acct_tax_codes" TO "anon";

GRANT ALL ON TABLE "public"."acct_tax_codes" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_tax_codes" TO "service_role";

GRANT ALL ON TABLE "public"."acct_tax_jurisdictions" TO "anon";

GRANT ALL ON TABLE "public"."acct_tax_jurisdictions" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_tax_jurisdictions" TO "service_role";

GRANT ALL ON TABLE "public"."acct_timesheets" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_timesheets" TO "service_role";

GRANT ALL ON TABLE "public"."acct_workflow_actions" TO "anon";

GRANT ALL ON TABLE "public"."acct_workflow_actions" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_workflow_actions" TO "service_role";

GRANT ALL ON TABLE "public"."acct_workflow_instances" TO "anon";

GRANT ALL ON TABLE "public"."acct_workflow_instances" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_workflow_instances" TO "service_role";

GRANT ALL ON TABLE "public"."acct_workflows" TO "anon";

GRANT ALL ON TABLE "public"."acct_workflows" TO "authenticated";

GRANT ALL ON TABLE "public"."acct_workflows" TO "service_role";

GRANT ALL ON TABLE "public"."activity_log" TO "anon";

GRANT ALL ON TABLE "public"."activity_log" TO "authenticated";

GRANT ALL ON TABLE "public"."activity_log" TO "service_role";

GRANT ALL ON TABLE "public"."add_ons" TO "anon";

GRANT ALL ON TABLE "public"."add_ons" TO "authenticated";

GRANT ALL ON TABLE "public"."add_ons" TO "service_role";

GRANT ALL ON TABLE "public"."analytics_events" TO "service_role";

GRANT ALL ON TABLE "public"."app_password_credentials" TO "service_role";

GRANT ALL ON TABLE "public"."attribute_values" TO "anon";

GRANT ALL ON TABLE "public"."attribute_values" TO "authenticated";

GRANT ALL ON TABLE "public"."attribute_values" TO "service_role";

GRANT ALL ON TABLE "public"."attributes" TO "anon";

GRANT ALL ON TABLE "public"."attributes" TO "authenticated";

GRANT ALL ON TABLE "public"."attributes" TO "service_role";

GRANT ALL ON TABLE "public"."availability" TO "anon";

GRANT ALL ON TABLE "public"."availability" TO "authenticated";

GRANT ALL ON TABLE "public"."availability" TO "service_role";

GRANT ALL ON TABLE "public"."bank_accounts" TO "anon";

GRANT ALL ON TABLE "public"."bank_accounts" TO "authenticated";

GRANT ALL ON TABLE "public"."bank_accounts" TO "service_role";

GRANT ALL ON TABLE "public"."bank_transactions" TO "anon";

GRANT ALL ON TABLE "public"."bank_transactions" TO "authenticated";

GRANT ALL ON TABLE "public"."bank_transactions" TO "service_role";

GRANT ALL ON TABLE "public"."bill_items" TO "anon";

GRANT ALL ON TABLE "public"."bill_items" TO "authenticated";

GRANT ALL ON TABLE "public"."bill_items" TO "service_role";

GRANT ALL ON TABLE "public"."bills" TO "anon";

GRANT ALL ON TABLE "public"."bills" TO "authenticated";

GRANT ALL ON TABLE "public"."bills" TO "service_role";

GRANT ALL ON TABLE "public"."blocked_times" TO "anon";

GRANT ALL ON TABLE "public"."blocked_times" TO "authenticated";

GRANT ALL ON TABLE "public"."blocked_times" TO "service_role";

GRANT ALL ON TABLE "public"."bookings" TO "anon";

GRANT ALL ON TABLE "public"."bookings" TO "authenticated";

GRANT ALL ON TABLE "public"."bookings" TO "service_role";

GRANT SELECT, INSERT, UPDATE, DELETE ON public.bookings TO service_role;

GRANT ALL ON TABLE "public"."brand_placements" TO "anon";

GRANT ALL ON TABLE "public"."brand_placements" TO "authenticated";

GRANT ALL ON TABLE "public"."brand_placements" TO "service_role";

GRANT ALL ON TABLE "public"."chart_of_accounts" TO "anon";

GRANT ALL ON TABLE "public"."chart_of_accounts" TO "authenticated";

GRANT ALL ON TABLE "public"."chart_of_accounts" TO "service_role";

GRANT ALL ON TABLE "public"."checkouts" TO "anon";

GRANT ALL ON TABLE "public"."checkouts" TO "authenticated";

GRANT ALL ON TABLE "public"."checkouts" TO "service_role";

GRANT ALL ON TABLE "public"."cms_banners" TO "anon";

GRANT ALL ON TABLE "public"."cms_banners" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_banners" TO "service_role";

GRANT ALL ON TABLE "public"."cms_galleries" TO "anon";

GRANT ALL ON TABLE "public"."cms_galleries" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_galleries" TO "service_role";

GRANT ALL ON TABLE "public"."cms_gallery_items" TO "anon";

GRANT ALL ON TABLE "public"."cms_gallery_items" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_gallery_items" TO "service_role";

GRANT ALL ON TABLE "public"."cms_global_content" TO "anon";

GRANT ALL ON TABLE "public"."cms_global_content" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_global_content" TO "service_role";

GRANT ALL ON TABLE "public"."cms_navigation" TO "anon";

GRANT ALL ON TABLE "public"."cms_navigation" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_navigation" TO "service_role";

GRANT ALL ON TABLE "public"."cms_page_revisions" TO "anon";

GRANT ALL ON TABLE "public"."cms_page_revisions" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_page_revisions" TO "service_role";

GRANT ALL ON TABLE "public"."cms_pages" TO "anon";

GRANT ALL ON TABLE "public"."cms_pages" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_pages" TO "service_role";

GRANT ALL ON TABLE "public"."cms_policy_acceptances" TO "anon";

GRANT ALL ON TABLE "public"."cms_policy_acceptances" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_policy_acceptances" TO "service_role";

GRANT ALL ON TABLE "public"."cms_seo" TO "anon";

GRANT ALL ON TABLE "public"."cms_seo" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_seo" TO "service_role";

GRANT ALL ON TABLE "public"."cms_slot_items" TO "anon";

GRANT ALL ON TABLE "public"."cms_slot_items" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_slot_items" TO "service_role";

GRANT ALL ON TABLE "public"."cms_slots" TO "anon";

GRANT ALL ON TABLE "public"."cms_slots" TO "authenticated";

GRANT ALL ON TABLE "public"."cms_slots" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_accounting_mappings" TO "anon";

GRANT ALL ON TABLE "public"."commerce_accounting_mappings" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_accounting_mappings" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_audit_log" TO "anon";

GRANT ALL ON TABLE "public"."commerce_audit_log" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_audit_log" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_barcodes" TO "anon";

GRANT ALL ON TABLE "public"."commerce_barcodes" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_barcodes" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_batch_slips" TO "anon";

GRANT ALL ON TABLE "public"."commerce_batch_slips" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_batch_slips" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_branches" TO "anon";

GRANT ALL ON TABLE "public"."commerce_branches" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_branches" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_brands" TO "anon";

GRANT ALL ON TABLE "public"."commerce_brands" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_brands" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_cart_lines" TO "anon";

GRANT ALL ON TABLE "public"."commerce_cart_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_cart_lines" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_carts" TO "anon";

GRANT ALL ON TABLE "public"."commerce_carts" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_carts" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_cash_movements" TO "anon";

GRANT ALL ON TABLE "public"."commerce_cash_movements" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_cash_movements" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_catalog_category_map" TO "anon";

GRANT ALL ON TABLE "public"."commerce_catalog_category_map" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_catalog_category_map" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_catalog_items" TO "anon";

GRANT ALL ON TABLE "public"."commerce_catalog_items" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_catalog_items" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_categories" TO "anon";

GRANT ALL ON TABLE "public"."commerce_categories" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_categories" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_channel_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_channel_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_channel_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_channel_products" TO "anon";

GRANT ALL ON TABLE "public"."commerce_channel_products" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_channel_products" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_checkout_sessions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_checkout_sessions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_checkout_sessions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_coupon_redemptions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_coupon_redemptions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_coupon_redemptions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_coupons" TO "anon";

GRANT ALL ON TABLE "public"."commerce_coupons" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_coupons" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_customer_accounts" TO "anon";

GRANT ALL ON TABLE "public"."commerce_customer_accounts" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_customer_accounts" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_customer_addresses" TO "anon";

GRANT ALL ON TABLE "public"."commerce_customer_addresses" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_customer_addresses" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_customer_payment_methods" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_customer_payment_methods" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_departments" TO "anon";

GRANT ALL ON TABLE "public"."commerce_departments" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_departments" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_deposits" TO "anon";

GRANT ALL ON TABLE "public"."commerce_deposits" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_deposits" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_disputes" TO "anon";

GRANT ALL ON TABLE "public"."commerce_disputes" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_disputes" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_export_jobs" TO "anon";

GRANT ALL ON TABLE "public"."commerce_export_jobs" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_export_jobs" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_fulfillment_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_fulfillment_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_fulfillment_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_gift_card_transactions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_gift_card_transactions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_gift_card_transactions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_gift_cards" TO "anon";

GRANT ALL ON TABLE "public"."commerce_gift_cards" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_gift_cards" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_idempotency" TO "anon";

GRANT ALL ON TABLE "public"."commerce_idempotency" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_idempotency" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_inventory_alerts" TO "anon";

GRANT ALL ON TABLE "public"."commerce_inventory_alerts" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_inventory_alerts" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_inventory_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_inventory_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_inventory_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_loyalty_accounts" TO "anon";

GRANT ALL ON TABLE "public"."commerce_loyalty_accounts" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_loyalty_accounts" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_loyalty_transactions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_loyalty_transactions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_loyalty_transactions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_modules" TO "anon";

GRANT ALL ON TABLE "public"."commerce_modules" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_modules" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_order_channel_refs" TO "anon";

GRANT ALL ON TABLE "public"."commerce_order_channel_refs" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_order_channel_refs" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_order_channels" TO "anon";

GRANT ALL ON TABLE "public"."commerce_order_channels" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_order_channels" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_order_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_order_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_order_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_order_items" TO "anon";

GRANT ALL ON TABLE "public"."commerce_order_items" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_order_items" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_orders" TO "anon";

GRANT ALL ON TABLE "public"."commerce_orders" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_orders" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_outbox_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_outbox_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_outbox_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_payment_allocations" TO "anon";

GRANT ALL ON TABLE "public"."commerce_payment_allocations" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_payment_allocations" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_payment_methods" TO "anon";

GRANT ALL ON TABLE "public"."commerce_payment_methods" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_payment_methods" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_payments" TO "anon";

GRANT ALL ON TABLE "public"."commerce_payments" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_payments" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_posting_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_posting_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_posting_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_price_lists" TO "anon";

GRANT ALL ON TABLE "public"."commerce_price_lists" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_price_lists" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_prices" TO "anon";

GRANT ALL ON TABLE "public"."commerce_prices" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_prices" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_procurement_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_procurement_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_procurement_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_product_media" TO "anon";

GRANT ALL ON TABLE "public"."commerce_product_media" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_product_media" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_product_tags" TO "anon";

GRANT ALL ON TABLE "public"."commerce_product_tags" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_product_tags" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_products" TO "anon";

GRANT ALL ON TABLE "public"."commerce_products" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_products" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_promotion_items" TO "anon";

GRANT ALL ON TABLE "public"."commerce_promotion_items" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_promotion_items" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_promotions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_promotions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_promotions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_receipts" TO "anon";

GRANT ALL ON TABLE "public"."commerce_receipts" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_receipts" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_refund_lines" TO "anon";

GRANT ALL ON TABLE "public"."commerce_refund_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_refund_lines" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_refunds" TO "anon";

GRANT ALL ON TABLE "public"."commerce_refunds" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_refunds" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_register_closures" TO "anon";

GRANT ALL ON TABLE "public"."commerce_register_closures" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_register_closures" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_register_sessions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_register_sessions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_register_sessions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_registers" TO "anon";

GRANT ALL ON TABLE "public"."commerce_registers" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_registers" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_return_actions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_return_actions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_return_actions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_return_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_return_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_return_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_sale_discounts" TO "anon";

GRANT ALL ON TABLE "public"."commerce_sale_discounts" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_sale_discounts" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_sale_lines" TO "anon";

GRANT ALL ON TABLE "public"."commerce_sale_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_sale_lines" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_sale_taxes" TO "anon";

GRANT ALL ON TABLE "public"."commerce_sale_taxes" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_sale_taxes" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_sales" TO "anon";

GRANT ALL ON TABLE "public"."commerce_sales" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_sales" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_shipping_labels" TO "anon";

GRANT ALL ON TABLE "public"."commerce_shipping_labels" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_shipping_labels" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_store_credit_transactions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_store_credit_transactions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_store_credit_transactions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_store_credits" TO "anon";

GRANT ALL ON TABLE "public"."commerce_store_credits" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_store_credits" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_events" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_invoice_lines" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_invoice_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_invoice_lines" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_invoices" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_invoices" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_invoices" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_items" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_items" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_items" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_payments" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_payments" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_payments" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_plan_items" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_plan_items" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_plan_items" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscription_plans" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscription_plans" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscription_plans" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_subscriptions" TO "anon";

GRANT ALL ON TABLE "public"."commerce_subscriptions" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_subscriptions" TO "service_role";

GRANT ALL ON TABLE "public"."commerce_webhook_events" TO "anon";

GRANT ALL ON TABLE "public"."commerce_webhook_events" TO "authenticated";

GRANT ALL ON TABLE "public"."commerce_webhook_events" TO "service_role";

GRANT SELECT, INSERT, UPDATE, DELETE ON public.commitment_booking_fields TO service_role;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.commitment_relations TO service_role;

GRANT ALL ON TABLE "public"."communications" TO "anon";

GRANT ALL ON TABLE "public"."communications" TO "authenticated";

GRANT ALL ON TABLE "public"."communications" TO "service_role";

GRANT ALL ON TABLE "public"."contact_messages" TO "anon";

GRANT ALL ON TABLE "public"."contact_messages" TO "authenticated";

GRANT ALL ON TABLE "public"."contact_messages" TO "service_role";

GRANT ALL ON TABLE "public"."crm_activity" TO "anon";

GRANT ALL ON TABLE "public"."crm_activity" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_activity" TO "service_role";

GRANT ALL ON TABLE "public"."crm_audit_log" TO "anon";

GRANT ALL ON TABLE "public"."crm_audit_log" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_audit_log" TO "service_role";

GRANT ALL ON TABLE "public"."crm_automation_enrollments" TO "anon";

GRANT ALL ON TABLE "public"."crm_automation_enrollments" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_automation_enrollments" TO "service_role";

GRANT ALL ON TABLE "public"."crm_automation_runs" TO "anon";

GRANT ALL ON TABLE "public"."crm_automation_runs" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_automation_runs" TO "service_role";

GRANT ALL ON TABLE "public"."crm_automation_workflows" TO "anon";

GRANT ALL ON TABLE "public"."crm_automation_workflows" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_automation_workflows" TO "service_role";

GRANT ALL ON TABLE "public"."crm_commission_entries" TO "anon";

GRANT ALL ON TABLE "public"."crm_commission_entries" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_commission_entries" TO "service_role";

GRANT ALL ON TABLE "public"."crm_commission_plans" TO "anon";

GRANT ALL ON TABLE "public"."crm_commission_plans" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_commission_plans" TO "service_role";

GRANT ALL ON TABLE "public"."crm_commission_rules" TO "anon";

GRANT ALL ON TABLE "public"."crm_commission_rules" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_commission_rules" TO "service_role";

GRANT ALL ON TABLE "public"."crm_commission_tiers" TO "anon";

GRANT ALL ON TABLE "public"."crm_commission_tiers" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_commission_tiers" TO "service_role";

GRANT ALL ON TABLE "public"."crm_communication_preferences" TO "anon";

GRANT ALL ON TABLE "public"."crm_communication_preferences" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_communication_preferences" TO "service_role";

GRANT ALL ON TABLE "public"."crm_customer_behavior" TO "anon";

GRANT ALL ON TABLE "public"."crm_customer_behavior" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_customer_behavior" TO "service_role";

GRANT ALL ON TABLE "public"."crm_customer_contact_methods" TO "anon";

GRANT ALL ON TABLE "public"."crm_customer_contact_methods" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_customer_contact_methods" TO "service_role";

GRANT ALL ON TABLE "public"."crm_document_types" TO "anon";

GRANT ALL ON TABLE "public"."crm_document_types" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_document_types" TO "service_role";

GRANT ALL ON TABLE "public"."crm_document_versions" TO "anon";

GRANT ALL ON TABLE "public"."crm_document_versions" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_document_versions" TO "service_role";

GRANT ALL ON TABLE "public"."crm_duplicate_candidates" TO "anon";

GRANT ALL ON TABLE "public"."crm_duplicate_candidates" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_duplicate_candidates" TO "service_role";

GRANT ALL ON TABLE "public"."crm_external_identities" TO "anon";

GRANT ALL ON TABLE "public"."crm_external_identities" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_external_identities" TO "service_role";

GRANT ALL ON TABLE "public"."crm_funnel_events" TO "anon";

GRANT ALL ON TABLE "public"."crm_funnel_events" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_funnel_events" TO "service_role";

GRANT ALL ON TABLE "public"."crm_holiday_blackouts" TO "anon";

GRANT ALL ON TABLE "public"."crm_holiday_blackouts" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_holiday_blackouts" TO "service_role";

GRANT ALL ON TABLE "public"."crm_households" TO "anon";

GRANT ALL ON TABLE "public"."crm_households" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_households" TO "service_role";

GRANT ALL ON TABLE "public"."crm_idempotency_keys" TO "anon";

GRANT ALL ON TABLE "public"."crm_idempotency_keys" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_idempotency_keys" TO "service_role";

GRANT ALL ON TABLE "public"."crm_lead_activities" TO "anon";

GRANT ALL ON TABLE "public"."crm_lead_activities" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_lead_activities" TO "service_role";

GRANT ALL ON TABLE "public"."crm_lead_sources" TO "anon";

GRANT ALL ON TABLE "public"."crm_lead_sources" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_lead_sources" TO "service_role";

GRANT ALL ON TABLE "public"."crm_locations" TO "anon";

GRANT ALL ON TABLE "public"."crm_locations" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_locations" TO "service_role";

GRANT ALL ON TABLE "public"."crm_merge_log" TO "anon";

GRANT ALL ON TABLE "public"."crm_merge_log" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_merge_log" TO "service_role";

GRANT ALL ON TABLE "public"."crm_message_templates" TO "anon";

GRANT ALL ON TABLE "public"."crm_message_templates" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_message_templates" TO "service_role";

GRANT ALL ON TABLE "public"."crm_needs_attention" TO "anon";

GRANT ALL ON TABLE "public"."crm_needs_attention" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_needs_attention" TO "service_role";

GRANT ALL ON TABLE "public"."crm_operating_hours" TO "anon";

GRANT ALL ON TABLE "public"."crm_operating_hours" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_operating_hours" TO "service_role";

GRANT ALL ON TABLE "public"."crm_permanent_alerts" TO "anon";

GRANT ALL ON TABLE "public"."crm_permanent_alerts" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_permanent_alerts" TO "service_role";

GRANT ALL ON TABLE "public"."crm_pricing_rules" TO "anon";

GRANT ALL ON TABLE "public"."crm_pricing_rules" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_pricing_rules" TO "service_role";

GRANT ALL ON TABLE "public"."crm_product_recommendations" TO "anon";

GRANT ALL ON TABLE "public"."crm_product_recommendations" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_product_recommendations" TO "service_role";

GRANT ALL ON TABLE "public"."crm_rebooking_recommendations" TO "anon";

GRANT ALL ON TABLE "public"."crm_rebooking_recommendations" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_rebooking_recommendations" TO "service_role";

GRANT ALL ON TABLE "public"."crm_search_index" TO "anon";

GRANT ALL ON TABLE "public"."crm_search_index" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_search_index" TO "service_role";

GRANT ALL ON TABLE "public"."crm_service_location_availability" TO "anon";

GRANT ALL ON TABLE "public"."crm_service_location_availability" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_service_location_availability" TO "service_role";

GRANT ALL ON TABLE "public"."crm_service_package_items" TO "anon";

GRANT ALL ON TABLE "public"."crm_service_package_items" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_service_package_items" TO "service_role";

GRANT ALL ON TABLE "public"."crm_service_packages" TO "anon";

GRANT ALL ON TABLE "public"."crm_service_packages" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_service_packages" TO "service_role";

GRANT ALL ON TABLE "public"."crm_services" TO "anon";

GRANT ALL ON TABLE "public"."crm_services" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_services" TO "service_role";

GRANT ALL ON TABLE "public"."crm_settings" TO "anon";

GRANT ALL ON TABLE "public"."crm_settings" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_settings" TO "service_role";

GRANT ALL ON TABLE "public"."crm_shift_templates" TO "anon";

GRANT ALL ON TABLE "public"."crm_shift_templates" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_shift_templates" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_availability" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_availability" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_availability" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_commission_assignments" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_commission_assignments" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_commission_assignments" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_documents" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_documents" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_documents" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_incident_reports" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_incident_reports" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_incident_reports" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_performance_notes" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_performance_notes" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_performance_notes" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_shifts" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_shifts" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_shifts" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_time_clock_entries" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_time_clock_entries" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_time_clock_entries" TO "service_role";

GRANT ALL ON TABLE "public"."crm_staff_training_records" TO "anon";

GRANT ALL ON TABLE "public"."crm_staff_training_records" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_staff_training_records" TO "service_role";

GRANT ALL ON TABLE "public"."crm_surcharges" TO "anon";

GRANT ALL ON TABLE "public"."crm_surcharges" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_surcharges" TO "service_role";

GRANT ALL ON TABLE "public"."crm_time_off_requests" TO "anon";

GRANT ALL ON TABLE "public"."crm_time_off_requests" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_time_off_requests" TO "service_role";

GRANT ALL ON TABLE "public"."crm_waitlist" TO "anon";

GRANT ALL ON TABLE "public"."crm_waitlist" TO "authenticated";

GRANT ALL ON TABLE "public"."crm_waitlist" TO "service_role";

GRANT ALL ON TABLE "public"."currencies" TO "anon";

GRANT ALL ON TABLE "public"."currencies" TO "authenticated";

GRANT ALL ON TABLE "public"."currencies" TO "service_role";

GRANT ALL ON TABLE "public"."customer_memberships" TO "anon";

GRANT ALL ON TABLE "public"."customer_memberships" TO "authenticated";

GRANT ALL ON TABLE "public"."customer_memberships" TO "service_role";

GRANT ALL ON TABLE "public"."customer_notifications" TO "anon";

GRANT ALL ON TABLE "public"."customer_notifications" TO "authenticated";

GRANT ALL ON TABLE "public"."customer_notifications" TO "service_role";

GRANT ALL ON TABLE "public"."customer_statements" TO "anon";

GRANT ALL ON TABLE "public"."customer_statements" TO "authenticated";

GRANT ALL ON TABLE "public"."customer_statements" TO "service_role";

GRANT ALL ON TABLE "public"."customers" TO "anon";

GRANT ALL ON TABLE "public"."customers" TO "authenticated";

GRANT ALL ON TABLE "public"."customers" TO "service_role";

GRANT ALL ON TABLE "public"."email_messages" TO "anon";

GRANT ALL ON TABLE "public"."email_messages" TO "authenticated";

GRANT ALL ON TABLE "public"."email_messages" TO "service_role";

GRANT SELECT, INSERT, UPDATE, DELETE ON public.employee_notifications TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.employee_notifications TO service_role;

GRANT ALL ON TABLE "public"."erp_audit_log" TO "anon";

GRANT ALL ON TABLE "public"."erp_audit_log" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_audit_log" TO "service_role";

GRANT ALL ON TABLE "public"."erp_carriers" TO "anon";

GRANT ALL ON TABLE "public"."erp_carriers" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_carriers" TO "service_role";

GRANT ALL ON TABLE "public"."erp_document_sequences" TO "anon";

GRANT ALL ON TABLE "public"."erp_document_sequences" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_document_sequences" TO "service_role";

GRANT ALL ON TABLE "public"."erp_goods_receipt_lines" TO "anon";

GRANT ALL ON TABLE "public"."erp_goods_receipt_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_goods_receipt_lines" TO "service_role";

GRANT ALL ON TABLE "public"."erp_goods_receipts" TO "anon";

GRANT ALL ON TABLE "public"."erp_goods_receipts" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_goods_receipts" TO "service_role";

GRANT ALL ON TABLE "public"."erp_idempotency_keys" TO "anon";

GRANT ALL ON TABLE "public"."erp_idempotency_keys" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_idempotency_keys" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_cost_layers" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_cost_layers" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_cost_layers" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_count_lines" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_count_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_count_lines" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_count_sessions" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_count_sessions" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_count_sessions" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_reservations" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_reservations" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_reservations" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_serial_numbers" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_serial_numbers" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_serial_numbers" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_transfer_lines" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_transfer_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_transfer_lines" TO "service_role";

GRANT ALL ON TABLE "public"."erp_inventory_transfers" TO "anon";

GRANT ALL ON TABLE "public"."erp_inventory_transfers" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_inventory_transfers" TO "service_role";

GRANT ALL ON TABLE "public"."erp_package_items" TO "anon";

GRANT ALL ON TABLE "public"."erp_package_items" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_package_items" TO "service_role";

GRANT ALL ON TABLE "public"."erp_packages" TO "anon";

GRANT ALL ON TABLE "public"."erp_packages" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_packages" TO "service_role";

GRANT ALL ON TABLE "public"."erp_pick_task_lines" TO "anon";

GRANT ALL ON TABLE "public"."erp_pick_task_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_pick_task_lines" TO "service_role";

GRANT ALL ON TABLE "public"."erp_pick_tasks" TO "anon";

GRANT ALL ON TABLE "public"."erp_pick_tasks" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_pick_tasks" TO "service_role";

GRANT ALL ON TABLE "public"."erp_pick_waves" TO "anon";

GRANT ALL ON TABLE "public"."erp_pick_waves" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_pick_waves" TO "service_role";

GRANT ALL ON TABLE "public"."erp_product_barcodes" TO "anon";

GRANT ALL ON TABLE "public"."erp_product_barcodes" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_product_barcodes" TO "service_role";

GRANT ALL ON TABLE "public"."erp_product_categories" TO "anon";

GRANT ALL ON TABLE "public"."erp_product_categories" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_product_categories" TO "service_role";

GRANT ALL ON TABLE "public"."erp_product_skus" TO "anon";

GRANT ALL ON TABLE "public"."erp_product_skus" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_product_skus" TO "service_role";

GRANT ALL ON TABLE "public"."erp_product_variants" TO "anon";

GRANT ALL ON TABLE "public"."erp_product_variants" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_product_variants" TO "service_role";

GRANT ALL ON TABLE "public"."erp_products" TO "anon";

GRANT ALL ON TABLE "public"."erp_products" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_products" TO "service_role";

GRANT ALL ON TABLE "public"."erp_replenishment_recommendations" TO "anon";

GRANT ALL ON TABLE "public"."erp_replenishment_recommendations" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_replenishment_recommendations" TO "service_role";

GRANT ALL ON TABLE "public"."erp_return_inspections" TO "anon";

GRANT ALL ON TABLE "public"."erp_return_inspections" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_return_inspections" TO "service_role";

GRANT ALL ON TABLE "public"."erp_return_refunds" TO "anon";

GRANT ALL ON TABLE "public"."erp_return_refunds" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_return_refunds" TO "service_role";

GRANT ALL ON TABLE "public"."erp_shipping_methods" TO "anon";

GRANT ALL ON TABLE "public"."erp_shipping_methods" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_shipping_methods" TO "service_role";

GRANT ALL ON TABLE "public"."erp_tracking_events" TO "anon";

GRANT ALL ON TABLE "public"."erp_tracking_events" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_tracking_events" TO "service_role";

GRANT ALL ON TABLE "public"."erp_uom_conversions" TO "anon";

GRANT ALL ON TABLE "public"."erp_uom_conversions" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_uom_conversions" TO "service_role";

GRANT ALL ON TABLE "public"."erp_vendor_items" TO "anon";

GRANT ALL ON TABLE "public"."erp_vendor_items" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_vendor_items" TO "service_role";

GRANT ALL ON TABLE "public"."erp_vendors" TO "anon";

GRANT ALL ON TABLE "public"."erp_vendors" TO "authenticated";

GRANT ALL ON TABLE "public"."erp_vendors" TO "service_role";

GRANT ALL ON TABLE "public"."estimate_items" TO "anon";

GRANT ALL ON TABLE "public"."estimate_items" TO "authenticated";

GRANT ALL ON TABLE "public"."estimate_items" TO "service_role";

GRANT ALL ON TABLE "public"."estimates" TO "anon";

GRANT ALL ON TABLE "public"."estimates" TO "authenticated";

GRANT ALL ON TABLE "public"."estimates" TO "service_role";

GRANT ALL ON TABLE "public"."faqs" TO "anon";

GRANT ALL ON TABLE "public"."faqs" TO "authenticated";

GRANT ALL ON TABLE "public"."faqs" TO "service_role";

GRANT ALL ON TABLE "public"."gallery_photos" TO "anon";

GRANT ALL ON TABLE "public"."gallery_photos" TO "authenticated";

GRANT ALL ON TABLE "public"."gallery_photos" TO "service_role";

GRANT ALL ON TABLE "public"."goods_receipt_lines" TO "anon";

GRANT ALL ON TABLE "public"."goods_receipt_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."goods_receipt_lines" TO "service_role";

GRANT ALL ON TABLE "public"."goods_receipts" TO "anon";

GRANT ALL ON TABLE "public"."goods_receipts" TO "authenticated";

GRANT ALL ON TABLE "public"."goods_receipts" TO "service_role";

GRANT ALL ON TABLE "public"."invoice_items" TO "anon";

GRANT ALL ON TABLE "public"."invoice_items" TO "authenticated";

GRANT ALL ON TABLE "public"."invoice_items" TO "service_role";

GRANT ALL ON TABLE "public"."invoices" TO "anon";

GRANT ALL ON TABLE "public"."invoices" TO "authenticated";

GRANT ALL ON TABLE "public"."invoices" TO "service_role";

GRANT ALL ON TABLE "public"."journal_entries" TO "anon";

GRANT ALL ON TABLE "public"."journal_entries" TO "authenticated";

GRANT ALL ON TABLE "public"."journal_entries" TO "service_role";

GRANT ALL ON TABLE "public"."journal_lines" TO "anon";

GRANT ALL ON TABLE "public"."journal_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."journal_lines" TO "service_role";

GRANT ALL ON TABLE "public"."location_hour_exceptions" TO "anon";

GRANT ALL ON TABLE "public"."location_hour_exceptions" TO "authenticated";

GRANT ALL ON TABLE "public"."location_hour_exceptions" TO "service_role";

GRANT ALL ON TABLE "public"."location_hours" TO "anon";

GRANT ALL ON TABLE "public"."location_hours" TO "authenticated";

GRANT ALL ON TABLE "public"."location_hours" TO "service_role";

GRANT ALL ON TABLE "public"."locations" TO "anon";

GRANT ALL ON TABLE "public"."locations" TO "authenticated";

GRANT ALL ON TABLE "public"."locations" TO "service_role";

GRANT ALL ON TABLE "public"."membership_plans" TO "anon";

GRANT ALL ON TABLE "public"."membership_plans" TO "authenticated";

GRANT ALL ON TABLE "public"."membership_plans" TO "service_role";

GRANT ALL ON TABLE "public"."merchandising_modules" TO "anon";

GRANT ALL ON TABLE "public"."merchandising_modules" TO "authenticated";

GRANT ALL ON TABLE "public"."merchandising_modules" TO "service_role";

GRANT ALL ON TABLE "public"."newsletter" TO "anon";

GRANT ALL ON TABLE "public"."newsletter" TO "authenticated";

GRANT ALL ON TABLE "public"."newsletter" TO "service_role";

GRANT ALL ON TABLE "public"."node_associations" TO "anon";

GRANT ALL ON TABLE "public"."node_associations" TO "authenticated";

GRANT ALL ON TABLE "public"."node_associations" TO "service_role";

GRANT ALL ON TABLE "public"."node_filter_values" TO "anon";

GRANT ALL ON TABLE "public"."node_filter_values" TO "authenticated";

GRANT ALL ON TABLE "public"."node_filter_values" TO "service_role";

GRANT ALL ON TABLE "public"."node_filters" TO "anon";

GRANT ALL ON TABLE "public"."node_filters" TO "authenticated";

GRANT ALL ON TABLE "public"."node_filters" TO "service_role";

GRANT ALL ON TABLE "public"."oauth_states" TO "service_role";

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."oauth_states" TO "authenticated";

GRANT SELECT ON TABLE "public"."oauth_states" TO "anon";

GRANT ALL ON TABLE "public"."offers" TO "anon";

GRANT ALL ON TABLE "public"."offers" TO "authenticated";

GRANT ALL ON TABLE "public"."offers" TO "service_role";

GRANT ALL ON TABLE "public"."page_components" TO "anon";

GRANT ALL ON TABLE "public"."page_components" TO "authenticated";

GRANT ALL ON TABLE "public"."page_components" TO "service_role";

GRANT SELECT, INSERT, UPDATE, DELETE ON public.pawzly_chat_messages TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.pawzly_chat_sessions TO authenticated;

GRANT ALL ON TABLE "public"."payment_transactions" TO "anon";

GRANT ALL ON TABLE "public"."payment_transactions" TO "authenticated";

GRANT ALL ON TABLE "public"."payment_transactions" TO "service_role";

GRANT ALL ON TABLE "public"."payroll_employees" TO "anon";

GRANT ALL ON TABLE "public"."payroll_employees" TO "authenticated";

GRANT ALL ON TABLE "public"."payroll_employees" TO "service_role";

GRANT ALL ON TABLE "public"."payroll_run_items" TO "anon";

GRANT ALL ON TABLE "public"."payroll_run_items" TO "authenticated";

GRANT ALL ON TABLE "public"."payroll_run_items" TO "service_role";

GRANT ALL ON TABLE "public"."payroll_runs" TO "anon";

GRANT ALL ON TABLE "public"."payroll_runs" TO "authenticated";

GRANT ALL ON TABLE "public"."payroll_runs" TO "service_role";

GRANT ALL ON TABLE "public"."payroll_tax_forms" TO "anon";

GRANT ALL ON TABLE "public"."payroll_tax_forms" TO "authenticated";

GRANT ALL ON TABLE "public"."payroll_tax_forms" TO "service_role";

GRANT ALL ON TABLE "public"."payroll_timesheets" TO "anon";

GRANT ALL ON TABLE "public"."payroll_timesheets" TO "authenticated";

GRANT ALL ON TABLE "public"."payroll_timesheets" TO "service_role";

GRANT ALL ON TABLE "public"."perk_ledger" TO "anon";

GRANT ALL ON TABLE "public"."perk_ledger" TO "authenticated";

GRANT ALL ON TABLE "public"."perk_ledger" TO "service_role";

GRANT ALL ON TABLE "public"."perk_rules" TO "anon";

GRANT ALL ON TABLE "public"."perk_rules" TO "authenticated";

GRANT ALL ON TABLE "public"."perk_rules" TO "service_role";

GRANT ALL ON TABLE "public"."platform_admin_access_log" TO "anon";

GRANT ALL ON TABLE "public"."platform_admin_access_log" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_admin_access_log" TO "service_role";

GRANT ALL ON TABLE "public"."platform_backups" TO "anon";

GRANT ALL ON TABLE "public"."platform_backups" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_backups" TO "service_role";

GRANT ALL ON TABLE "public"."platform_customer_identity_links" TO "anon";

GRANT ALL ON TABLE "public"."platform_customer_identity_links" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_customer_identity_links" TO "service_role";

GRANT ALL ON TABLE "public"."platform_db_contract_metadata" TO "anon";

GRANT ALL ON TABLE "public"."platform_db_contract_metadata" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_db_contract_metadata" TO "service_role";

GRANT ALL ON TABLE "public"."platform_feature_tree_coverage" TO "anon";

GRANT ALL ON TABLE "public"."platform_feature_tree_coverage" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_feature_tree_coverage" TO "service_role";

GRANT ALL ON TABLE "public"."platform_integration_health_registry" TO "anon";

GRANT ALL ON TABLE "public"."platform_integration_health_registry" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_integration_health_registry" TO "service_role";

GRANT ALL ON TABLE "public"."platform_quick_action_registry" TO "anon";

GRANT ALL ON TABLE "public"."platform_quick_action_registry" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_quick_action_registry" TO "service_role";

GRANT SELECT ON public.platform_quick_action_registry TO anon, authenticated, service_role;

GRANT ALL ON TABLE "public"."platform_quick_links" TO "anon";

GRANT ALL ON TABLE "public"."platform_quick_links" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_quick_links" TO "service_role";

GRANT ALL ON TABLE "public"."platform_reserved_slugs" TO "anon";

GRANT ALL ON TABLE "public"."platform_reserved_slugs" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_reserved_slugs" TO "service_role";

GRANT ALL ON TABLE "public"."platform_vendor_identity_links" TO "anon";

GRANT ALL ON TABLE "public"."platform_vendor_identity_links" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_vendor_identity_links" TO "service_role";

GRANT ALL ON TABLE "public"."platform_workflow_transition_validation" TO "anon";

GRANT ALL ON TABLE "public"."platform_workflow_transition_validation" TO "authenticated";

GRANT ALL ON TABLE "public"."platform_workflow_transition_validation" TO "service_role";

GRANT ALL ON TABLE "public"."policies" TO "anon";

GRANT ALL ON TABLE "public"."policies" TO "authenticated";

GRANT ALL ON TABLE "public"."policies" TO "service_role";

GRANT SELECT ON public.policy_settings TO anon, authenticated;

GRANT ALL ON TABLE "public"."portal_account_links" TO "anon";

GRANT ALL ON TABLE "public"."portal_account_links" TO "authenticated";

GRANT ALL ON TABLE "public"."portal_account_links" TO "service_role";

GRANT ALL ON TABLE "public"."portal_customer_accounts" TO "anon";

GRANT ALL ON TABLE "public"."portal_customer_accounts" TO "authenticated";

GRANT ALL ON TABLE "public"."portal_customer_accounts" TO "service_role";

GRANT ALL ON TABLE "public"."portal_magic_links" TO "anon";

GRANT ALL ON TABLE "public"."portal_magic_links" TO "authenticated";

GRANT ALL ON TABLE "public"."portal_magic_links" TO "service_role";

GRANT ALL ON TABLE "public"."pricing_packages" TO "anon";

GRANT ALL ON TABLE "public"."pricing_packages" TO "authenticated";

GRANT ALL ON TABLE "public"."pricing_packages" TO "service_role";

GRANT ALL ON TABLE "public"."product_attribute_values" TO "anon";

GRANT ALL ON TABLE "public"."product_attribute_values" TO "authenticated";

GRANT ALL ON TABLE "public"."product_attribute_values" TO "service_role";

GRANT ALL ON TABLE "public"."product_media" TO "anon";

GRANT ALL ON TABLE "public"."product_media" TO "authenticated";

GRANT ALL ON TABLE "public"."product_media" TO "service_role";

GRANT ALL ON TABLE "public"."product_nodes" TO "anon";

GRANT ALL ON TABLE "public"."product_nodes" TO "authenticated";

GRANT ALL ON TABLE "public"."product_nodes" TO "service_role";

GRANT ALL ON TABLE "public"."product_relations" TO "anon";

GRANT ALL ON TABLE "public"."product_relations" TO "authenticated";

GRANT ALL ON TABLE "public"."product_relations" TO "service_role";

GRANT ALL ON TABLE "public"."promo_redemptions" TO "anon";

GRANT ALL ON TABLE "public"."promo_redemptions" TO "authenticated";

GRANT ALL ON TABLE "public"."promo_redemptions" TO "service_role";

GRANT ALL ON TABLE "public"."promos" TO "anon";

GRANT ALL ON TABLE "public"."promos" TO "authenticated";

GRANT ALL ON TABLE "public"."promos" TO "service_role";

GRANT ALL ON TABLE "public"."purchase_order_items" TO "anon";

GRANT ALL ON TABLE "public"."purchase_order_items" TO "authenticated";

GRANT ALL ON TABLE "public"."purchase_order_items" TO "service_role";

GRANT ALL ON TABLE "public"."purchase_order_lines" TO "anon";

GRANT ALL ON TABLE "public"."purchase_order_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."purchase_order_lines" TO "service_role";

GRANT ALL ON TABLE "public"."purchase_orders" TO "anon";

GRANT ALL ON TABLE "public"."purchase_orders" TO "authenticated";

GRANT ALL ON TABLE "public"."purchase_orders" TO "service_role";

GRANT ALL ON TABLE "public"."receipt_items" TO "anon";

GRANT ALL ON TABLE "public"."receipt_items" TO "authenticated";

GRANT ALL ON TABLE "public"."receipt_items" TO "service_role";

GRANT ALL ON TABLE "public"."receipts" TO "anon";

GRANT ALL ON TABLE "public"."receipts" TO "authenticated";

GRANT ALL ON TABLE "public"."receipts" TO "service_role";

GRANT ALL ON TABLE "public"."reconciliations" TO "anon";

GRANT ALL ON TABLE "public"."reconciliations" TO "authenticated";

GRANT ALL ON TABLE "public"."reconciliations" TO "service_role";

GRANT ALL ON TABLE "public"."recurring_invoice_items" TO "anon";

GRANT ALL ON TABLE "public"."recurring_invoice_items" TO "authenticated";

GRANT ALL ON TABLE "public"."recurring_invoice_items" TO "service_role";

GRANT ALL ON TABLE "public"."recurring_invoices" TO "anon";

GRANT ALL ON TABLE "public"."recurring_invoices" TO "authenticated";

GRANT ALL ON TABLE "public"."recurring_invoices" TO "service_role";

GRANT ALL ON TABLE "public"."related_search_page_products" TO "anon";

GRANT ALL ON TABLE "public"."related_search_page_products" TO "authenticated";

GRANT ALL ON TABLE "public"."related_search_page_products" TO "service_role";

GRANT ALL ON TABLE "public"."related_search_pages" TO "anon";

GRANT ALL ON TABLE "public"."related_search_pages" TO "authenticated";

GRANT ALL ON TABLE "public"."related_search_pages" TO "service_role";

GRANT ALL ON TABLE "public"."reviews" TO "anon";

GRANT ALL ON TABLE "public"."reviews" TO "authenticated";

GRANT ALL ON TABLE "public"."reviews" TO "service_role";

GRANT ALL ON TABLE "public"."route_redirects" TO "anon";

GRANT ALL ON TABLE "public"."route_redirects" TO "authenticated";

GRANT ALL ON TABLE "public"."route_redirects" TO "service_role";

GRANT ALL ON TABLE "public"."sales_order_items" TO "anon";

GRANT ALL ON TABLE "public"."sales_order_items" TO "authenticated";

GRANT ALL ON TABLE "public"."sales_order_items" TO "service_role";

GRANT ALL ON TABLE "public"."sales_orders" TO "anon";

GRANT ALL ON TABLE "public"."sales_orders" TO "authenticated";

GRANT ALL ON TABLE "public"."sales_orders" TO "service_role";

GRANT ALL ON TABLE "public"."seller_brand_authorizations" TO "anon";

GRANT ALL ON TABLE "public"."seller_brand_authorizations" TO "authenticated";

GRANT ALL ON TABLE "public"."seller_brand_authorizations" TO "service_role";

GRANT ALL ON TABLE "public"."seller_category_approvals" TO "anon";

GRANT ALL ON TABLE "public"."seller_category_approvals" TO "authenticated";

GRANT ALL ON TABLE "public"."seller_category_approvals" TO "service_role";

GRANT SELECT, INSERT, UPDATE, DELETE ON public.seller_notification_preferences TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.seller_notification_preferences TO service_role;

GRANT ALL ON TABLE "public"."sellers" TO "anon";

GRANT ALL ON TABLE "public"."sellers" TO "authenticated";

GRANT ALL ON TABLE "public"."sellers" TO "service_role";

GRANT ALL ON TABLE "public"."seo_overrides" TO "anon";

GRANT ALL ON TABLE "public"."seo_overrides" TO "authenticated";

GRANT ALL ON TABLE "public"."seo_overrides" TO "service_role";

GRANT ALL ON TABLE "public"."seo_templates" TO "anon";

GRANT ALL ON TABLE "public"."seo_templates" TO "authenticated";

GRANT ALL ON TABLE "public"."seo_templates" TO "service_role";

GRANT ALL ON TABLE "public"."service_items" TO "anon";

GRANT ALL ON TABLE "public"."service_items" TO "authenticated";

GRANT ALL ON TABLE "public"."service_items" TO "service_role";

GRANT ALL ON TABLE "public"."service_pricing" TO "anon";

GRANT ALL ON TABLE "public"."service_pricing" TO "authenticated";

GRANT ALL ON TABLE "public"."service_pricing" TO "service_role";

GRANT ALL ON TABLE "public"."services" TO "anon";

GRANT ALL ON TABLE "public"."services" TO "authenticated";

GRANT ALL ON TABLE "public"."services" TO "service_role";

GRANT ALL ON TABLE "public"."sources" TO "anon";

GRANT ALL ON TABLE "public"."sources" TO "authenticated";

GRANT ALL ON TABLE "public"."sources" TO "service_role";

GRANT ALL ON TABLE "public"."staff" TO "anon";

GRANT ALL ON TABLE "public"."staff" TO "authenticated";

GRANT ALL ON TABLE "public"."staff" TO "service_role";

GRANT ALL ON TABLE "public"."stg_feed" TO "anon";

GRANT ALL ON TABLE "public"."stg_feed" TO "authenticated";

GRANT ALL ON TABLE "public"."stg_feed" TO "service_role";

GRANT ALL ON TABLE "public"."subscription_plans" TO "anon";

GRANT ALL ON TABLE "public"."subscription_plans" TO "authenticated";

GRANT ALL ON TABLE "public"."subscription_plans" TO "service_role";

GRANT ALL ON TABLE "public"."subscriptions" TO "anon";

GRANT ALL ON TABLE "public"."subscriptions" TO "authenticated";

GRANT ALL ON TABLE "public"."subscriptions" TO "service_role";

GRANT ALL ON TABLE "public"."supplier_category_mapping" TO "anon";

GRANT ALL ON TABLE "public"."supplier_category_mapping" TO "authenticated";

GRANT ALL ON TABLE "public"."supplier_category_mapping" TO "service_role";

GRANT ALL ON TABLE "public"."supply_service_map" TO "anon";

GRANT ALL ON TABLE "public"."supply_service_map" TO "authenticated";

GRANT ALL ON TABLE "public"."supply_service_map" TO "service_role";

GRANT ALL ON TABLE "public"."tags" TO "anon";

GRANT ALL ON TABLE "public"."tags" TO "authenticated";

GRANT ALL ON TABLE "public"."tags" TO "service_role";

GRANT ALL ON TABLE "public"."taxes" TO "anon";

GRANT ALL ON TABLE "public"."taxes" TO "authenticated";

GRANT ALL ON TABLE "public"."taxes" TO "service_role";

GRANT ALL ON TABLE "public"."taxonomy_nodes" TO "anon";

GRANT ALL ON TABLE "public"."taxonomy_nodes" TO "authenticated";

GRANT ALL ON TABLE "public"."taxonomy_nodes" TO "service_role";

GRANT ALL ON TABLE "public"."tenant_locations" TO "anon";

GRANT ALL ON TABLE "public"."tenant_locations" TO "authenticated";

GRANT ALL ON TABLE "public"."tenant_locations" TO "service_role";

GRANT ALL ON TABLE "public"."tenant_memberships" TO "anon";

GRANT ALL ON TABLE "public"."tenant_memberships" TO "authenticated";

GRANT ALL ON TABLE "public"."tenant_memberships" TO "service_role";

GRANT ALL ON TABLE "public"."testimonials" TO "anon";

GRANT ALL ON TABLE "public"."testimonials" TO "authenticated";

GRANT ALL ON TABLE "public"."testimonials" TO "service_role";

GRANT ALL ON TABLE "public"."transaction_tags" TO "anon";

GRANT ALL ON TABLE "public"."transaction_tags" TO "authenticated";

GRANT ALL ON TABLE "public"."transaction_tags" TO "service_role";

GRANT ALL ON TABLE "public"."variant_axis_values" TO "anon";

GRANT ALL ON TABLE "public"."variant_axis_values" TO "authenticated";

GRANT ALL ON TABLE "public"."variant_axis_values" TO "service_role";

GRANT ALL ON TABLE "public"."vendor_invoice_lines" TO "anon";

GRANT ALL ON TABLE "public"."vendor_invoice_lines" TO "authenticated";

GRANT ALL ON TABLE "public"."vendor_invoice_lines" TO "service_role";

GRANT ALL ON TABLE "public"."vendor_invoices" TO "anon";

GRANT ALL ON TABLE "public"."vendor_invoices" TO "authenticated";

GRANT ALL ON TABLE "public"."vendor_invoices" TO "service_role";

GRANT ALL ON TABLE "public"."vendors" TO "anon";

GRANT ALL ON TABLE "public"."vendors" TO "authenticated";

GRANT ALL ON TABLE "public"."vendors" TO "service_role";

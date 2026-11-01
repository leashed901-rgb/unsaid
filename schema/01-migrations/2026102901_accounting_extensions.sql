-- Accounting extensions for Unsaid: refunds, disputes, gift cards / store credit,
-- estimates, recurring invoices, tax rates + filings, refund policy.
-- The acct_* core (chart of accounts, journals, AR, AP, banking) already exists.

create table if not exists public.acct_refunds (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  entity_id uuid,
  refund_number text not null,
  customer_id uuid,
  invoice_id uuid,
  receipt_id uuid,
  order_ref text,
  refund_type text not null default 'refund', -- refund | adjustment | chargeback_reversal
  reason text,
  amount numeric not null default 0,
  currency char(3) not null default 'USD',
  status text not null default 'requested', -- requested | approved | rejected | issued | voided
  payment_method text,
  processor text,
  processor_refund_id text,
  requested_by uuid,
  approved_by uuid,
  approved_at timestamptz,
  issued_at timestamptz,
  posted_journal_id uuid,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists idx_acct_refunds_tenant_status on public.acct_refunds (tenant_id, status);

create table if not exists public.acct_disputes (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  entity_id uuid,
  dispute_number text not null,
  customer_id uuid,
  invoice_id uuid,
  order_ref text,
  processor text not null default 'stripe',
  processor_dispute_id text,
  kind text not null default 'chargeback', -- chargeback | inquiry
  reason text,
  amount numeric not null default 0,
  currency char(3) not null default 'USD',
  status text not null default 'open', -- open | evidence_submitted | won | lost | accepted
  evidence_due_at date,
  evidence_notes text,
  posted_journal_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists idx_acct_disputes_tenant_status on public.acct_disputes (tenant_id, status);

create table if not exists public.acct_refund_policies (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null unique,
  window_days integer not null default 30,
  restocking_fee_percent numeric not null default 0,
  require_approval_above numeric not null default 100,
  auto_approve_below numeric not null default 25,
  notes text,
  updated_at timestamptz not null default now()
);

create table if not exists public.acct_gift_cards (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  entity_id uuid,
  code text not null,
  kind text not null default 'gift_card', -- gift_card | store_credit
  status text not null default 'active', -- active | redeemed | deactivated | expired | voided
  initial_amount numeric not null default 0,
  balance numeric not null default 0,
  currency char(3) not null default 'USD',
  customer_id uuid,
  issued_to_email text,
  issued_reason text,
  expires_at date,
  posted_journal_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, code)
);

create table if not exists public.acct_gift_card_transactions (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  gift_card_id uuid not null references public.acct_gift_cards(id),
  txn_type text not null, -- issue | add_value | redeem | transfer_in | transfer_out | convert | expire | void | reactivate
  amount numeric not null default 0,
  balance_after numeric not null default 0,
  reference text,
  notes text,
  posted_journal_id uuid,
  created_at timestamptz not null default now()
);
create index if not exists idx_gct_card on public.acct_gift_card_transactions (gift_card_id, created_at);

create table if not exists public.acct_estimates (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  entity_id uuid,
  customer_id uuid,
  estimate_number text not null,
  estimate_date date not null default current_date,
  expiry_date date,
  currency char(3) not null default 'USD',
  subtotal numeric not null default 0,
  tax_total numeric not null default 0,
  discount_total numeric not null default 0,
  total numeric not null default 0,
  status text not null default 'draft', -- draft | sent | accepted | declined | converted | expired
  terms text,
  notes text,
  converted_invoice_id uuid,
  lines jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.acct_recurring_invoices (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  entity_id uuid,
  customer_id uuid,
  template_number text not null,
  name text not null,
  frequency text not null default 'monthly', -- weekly | monthly | quarterly | yearly
  next_run_date date not null,
  end_date date,
  currency char(3) not null default 'USD',
  subtotal numeric not null default 0,
  tax_total numeric not null default 0,
  total numeric not null default 0,
  status text not null default 'active', -- active | paused | ended
  last_invoice_id uuid,
  last_run_at timestamptz,
  run_count integer not null default 0,
  lines jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.acct_tax_rates (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  name text not null,
  jurisdiction text,
  rate_percent numeric not null default 0,
  gl_account_id uuid,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.acct_tax_filings (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  tax_rate_id uuid references public.acct_tax_rates(id),
  period_label text not null,
  period_start date not null,
  period_end date not null,
  taxable_sales numeric not null default 0,
  tax_collected numeric not null default 0,
  tax_remitted numeric not null default 0,
  status text not null default 'draft', -- draft | filed | paid
  filed_at timestamptz,
  confirmation_ref text,
  created_at timestamptz not null default now()
);

alter table public.acct_refunds enable row level security;
alter table public.acct_disputes enable row level security;
alter table public.acct_refund_policies enable row level security;
alter table public.acct_gift_cards enable row level security;
alter table public.acct_gift_card_transactions enable row level security;
alter table public.acct_estimates enable row level security;
alter table public.acct_recurring_invoices enable row level security;
alter table public.acct_tax_rates enable row level security;
alter table public.acct_tax_filings enable row level security;

do $$
declare t text;
begin
  foreach t in array array['acct_refunds','acct_disputes','acct_refund_policies','acct_gift_cards','acct_gift_card_transactions','acct_estimates','acct_recurring_invoices','acct_tax_rates','acct_tax_filings']
  loop
    execute format('drop policy if exists %I on public.%I', 'acct_service_all', t);
    execute format('create policy %I on public.%I for all to service_role using (true) with check (true)', 'acct_service_all', t);
  end loop;
end $$;

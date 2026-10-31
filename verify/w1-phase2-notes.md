# W1 phase-2 notes (separate phase after the clean audit pass)

## Orders first-ship — status for the 23:00 CDT check-in (L2 only, no browser)
- Flyout Orders & tracking: src/components/account-flyout.tsx links "Orders & tracking" to /account; sign-in inside the flyout POSTs /api/auth/login and claims the guest cart via /api/cart/claim.
- Tracking: src/components/track-order-form.tsx POSTs /api/track-order; route src/app/api/track-order/route.ts exists.
- Admin Orders backing: /admin/orders = A (route+tables), /admin/orders/[id] = S, /admin/orders/new = S, /admin/orders/reports = S, /admin/orders/[id]/packing-slip = S, /admin/fulfillment = A, /admin/order-details = C, /admin/returns = C, /admin/shipping = S.
- Orders page shared code references acct_payroll_employees and tenant_stripe_accounts (both absent live before this phase — now created, see below) and rpc_get_* balance-sheet/ledger/P&L/trial-balance names (RPCs, not verified as live functions in this pass).
- Local user-journey steps (parent walk, screenshots owed): bun run dev, sign in as the W1 test user (below), open http://localhost:3000/admin/orders, exercise filters/search, open an order, print a packing slip, open http://localhost:3000/track-order and submit a reference + email, open the account flyout and follow Orders & tracking to /account. Nothing here is called done until those screenshots exist.

## No-DDL pulls applied live (additive, zero rows)
- Migration: supabase/migrations/20261031050000_w1_noddl_pull.sql (committed on branch 10/31/2026).
- Tables created live, each verified 0 rows after apply: organizations, portal_action_permissions, tenant_stripe_accounts, acct_tax_rules, acct_payroll_employees, app_settings, customer_return_requests, product_taxonomy_nodes.
- Source: AAPAWZ live information_schema (columns, types, defaults, PKs, simple FKs only; composite portal FKs omitted with a comment in the migration). No AAPAWZ rows were read or copied.
- Tables with no in-scope leaf stay UNBUILT (all other AAPAWZ tables without Unsaid DDL, including all seller/affiliate/appointment/learn/old-ads tables).

## PAYLOAD WINS — violation flag (no build, no delete by W1)
- website_banners and website_popups exist as Supabase DDL in this branch (supabase/migrations/20261030233000_website_banners_popups.sql, base commit 7c19deb) and were present in the W1 live census at 02:56 UTC 2026-10-31.
- At the 22:5x CDT 2026-10-30 re-check, information_schema shows NO website_* tables live. W1 did not drop them.
- Per the governing rule, popup/banner fields belong in Payload, never in a new Supabase table. These two tables are therefore flagged as violations of that rule. W1 does not rebuild them in Supabase and does not delete anything; their disposition (Payload move) belongs to the shop/W4 owners.

## Shop-agent boundary (audit-only for W1)
- Shop agent owns: mega menu, category pages + sidebar, shop banners, cookie notice, sitemap. W1 touched none of those files.
- Shop leaves audited (static, L2): mega menu in site-shell.tsx, shop [...slug] route, collections/relationships [slug] routes, shop-bands API + lib, sitemap.xml route + sitemap-source, cookie-notice component, footer (26 entries). HTTP status for shop leaves was not checked (no live browser) — shop-agent territory for any gap found there.
- Render-list distinction applied: no component was deleted by W1; the only render-list items in W1 scope are none (W1 added tables + reports only).

## W1 test user (login rule)
- Auth user created via the service role, email w1-test@unsaidmemories.test, email confirmed, with a portal_users row (role admin, portal admin, active).
- The password was generated transiently and was NOT stored in any file or report, per the secrets rule. Before the parent browser walks, reset the password for this account via the Supabase Auth dashboard (or create a fresh login for it there). No real user, client, or owner account was used or touched.

## Testing note
- Phase-2 change is SQL-only (one migration) plus verify/ notes. The migration was applied live and verified (8 tables exist, 0 rows each) — that is the DB proof for this change. No app code was changed, so there is no dev-server regression surface from W1 in this phase; bun run dev + browser walks + screenshots remain owed by the parent for every leaf.

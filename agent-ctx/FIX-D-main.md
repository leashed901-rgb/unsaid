# FIX-D — Delete POS entirely

Task ID: **FIX-D**
Agent: main
Scope: delete every point-of-sale code path (the user said "there is no point
of sale") and patch the files that still referenced POS.

## What was already done before FIX-D

Commit `65b9d17 Narrow DawgNavSection: remove pets/appointments/grooming-records/pos`
already deleted the canonical POS files (verified via
`git log --diff-filter=D`):

- `src/app/(portals)/admin/pos/page.tsx`
- `src/app/(portals)/admin/pos/display/page.tsx`
- `src/app/api/admin/pos/route.ts`
- `src/app/api/admin/pos/receipt/route.ts`
- `src/app/api/admin/pos/receipt/print/route.ts`
- `src/lib/enterprise/pos.ts`
- `src/lib/enterprise/register-pin.ts`
- `src/lib/card-payments.ts`
- `src/app/api/admin/card-payments/route.ts`

The `enterprise/pos`, `/api/admin/pos`, and `card-payments` import paths no
longer resolve to anything — every grep for them now returns zero matches
inside `src/` (excluding documentation strings in
`src/lib/library/generated-content-help.ts` that name Stripe's
`card_payments` capability, which is the Stripe API term, not our POS card
feature).

`src/lib/email/templates/index.ts` had no `register_session_receipt` entry
to remove (already gone).
`src/app/(portals)/admin/accounting/page.tsx` had no `{ href: '/admin/pos' }`
door entry (already gone).

## Files edited by FIX-D

### Frontend

- `src/app/(portals)/admin/subscriptions/page.tsx`
  - Replaced the historical comment about "the old POS catalog endpoint was
    removed" — fetch was already on `/api/admin/subscriptions/offers`; only
    the comment referenced POS.

- `src/app/(portals)/admin/ai-ops/operator/page.tsx`
  - Deleted the "Register responses" section + the `register_responses`
    field on the `Overview` type (POS register-open event responses).
  - Deleted the `ChangeCalculator` component (cash register change calc).
  - Removed `BellRing` and `Calculator` icon imports.
  - Removed "calculate change" from the page-header blurb and the
    "register-open event responses" line from the page-header bullet list.

- `src/components/pawz/Modals/QuickActionModals.tsx`
  - Removed the entire "Charge a card" mode (which hit
    `/api/admin/card-payments` — the deleted route): the mode toggle, the
    options-loading effect, all six card handlers
    (`postCardPayment`, `cardBasePayload`, `validCardAmount`,
    `startModalKeyed`, `onModalKeyedConfirmed`, `startModalLink`,
    `sendModalLinkEmail`, `checkModalLink`, `chargeModalOnFile`), the card
    options state, and the entire `{payMode === 'card' && ...}` JSX block
    (typed card / payment link / card on file UI).
  - Removed the `StripeCardForm` import and the `CreditCard`, `Link2`,
    `Copy`, `Mail` lucide imports (now unused in the file).
  - The payment modal is now manual-tender only, with an updated banner
    that no longer references "switch to Charge a card above".

- `src/components/pawz/StripeCardForm.tsx` — **DELETED** (only consumer
  was QuickActionModals; staff-keyed card entry at the POS counter).

- `src/components/pawz/_shared/ModuleNav.tsx`
  - Renamed the `POS:` group (which only contained `subscriptions`) to
    `BILLING:` — no POS section in the module nav anymore.

- `src/config/quickActionRegistry.ts`
  - Removed the entire "Register POS shortcuts" block:
    `reg-print-receipts`, `reg-refunds`, `reg-credits`, `reg-discounts`,
    `reg-gift-card`, `reg-coupons` (all `subCategory: 'Register'`).
  - No `cust-checkout` entry with `targetPath: '/admin/pos'` existed —
    verified by grep, returns zero matches.

### Backend

- `src/app/api/admin/ai-ops/operator/actions/route.ts`
  - Removed the `calculate_change` action and its handler
    (the `recordChangeCalculation` import and the `calculateChange` import
    from `operator-core`).
  - Updated the route-header comment to drop the calculate_change blurb.
  - The only action left is `create_category`.

- `src/app/api/admin/dashboard/widgets/route.ts`
  - Removed the entire `pos_stock_alerts` query block (the oversold-today
    alert that read rows written by the deleted `completePosSale`).

- `src/app/api/admin/finance/actions/route.ts`
  - Removed the `register_open`, `register_close`, `register_x_report`,
    `register_z_report` cases — the cash drawer session lifecycle.
    `register_credits` and `register_refunds` cases were KEPT (those are
    "batch register in a ledger" — accounting, not POS).

### Lib

- `src/lib/ai-ops/operator.ts`
  - Removed the `recordChangeCalculation` exported function.
  - Removed `registerResponses` from `getOperatorOverview`'s
    `Promise.all` tuple, the `function = 'register_response'` SELECT
    query, and the `register_responses` field on the returned overview.
  - Rewrote the file-header doctrine quote to drop "if a register opens
    sends notification to user, email a receipt" and changed the
    "DIRECTED ACTIONS" bullet list to drop "calculate change
    (operator-core, exact cents)".

- `src/lib/ai-ops/operator-core.ts`
  - Deleted the entire "Register change math" section: `DENOMINATIONS`,
    `ChangeResult`, and `calculateChange`.
  - Removed the comment reference to "the register response (operator.ts
    respondToRegisterOpen)" — the function it referenced did not exist
    anymore (was already deleted in an earlier commit).
  - Updated the file-header doctrine quote to drop "or to calculate
    change".

- `src/lib/ai-ops/functions.ts`
  - Removed `register_assist` from the `directed_action` function's
    `subjects` list.
  - Updated the blurb to drop "calculate change for the register".

- `src/lib/tax/headline-rate.ts`
  - Reworded three comments that referenced "the register" / "the POS" →
    "the checkout" / "the storefront" (the goods-rate description, the
    services-rate description, and the zero-target behavior note).

- `src/lib/enterprise/promotions.ts`
  - Reworded three comments that referenced the register / POS /
    completePosSale → checkout / checkout pre-check / checkout.

- `src/lib/capabilities/roles.ts`
  - Removed the `pos: ["order.settle"]` entry from the team-role module →
    capability map.

- `src/lib/admin/actions.ts`
  - Removed `fin_register_open`, `fin_register_close`,
    `fin_register_x_report`, `fin_register_z_report` from the
    `AdminActionType` union.

- `src/hooks/admin/useActions.ts`
  - Removed the four unused register hooks (`useOpenRegister`,
    `useCloseRegister`, `useRegisterXReport`, `useRegisterZReport`) and
    their comment header. Verified by grep — no consumer in `src/`
    imports these hooks.

- `src/lib/library/reading.ts`
  - Removed "POS" from the operations-domain description in `DOCS_DOMAINS`.

- `src/lib/stripe-connect-payloads.ts`
  - Updated a comment that referenced `src/lib/card-payments.ts` (deleted)
    → "the booking/checkout charge paths".

- `src/lib/tenant-charge-routing.ts`
  - Rewrote the file-header comment to drop the "POS card payments" and
    "POS counter payments in src/lib/card-payments.ts" references.

## Grep verification

After all edits:

```
grep -r 'enterprise/pos' src/            → no matches
grep -r '/api/admin/pos' src/             → no matches
grep -r '/admin/pos' src/                 → no matches
grep -r 'completePosSale' src/            → no matches
grep -r 'pos_stock_alerts' src/           → no matches
grep -r 'register_assist' src/            → no matches (in code; one
                                              stale docs entry remains in
                                              generated-content-help.ts
                                              about Stripe onboarding)
grep -r 'register_session_receipt' src/   → no matches
grep -r 'respondToRegisterOpen' src/      → no matches
grep -r 'commerce_register_sessions' src/ → no matches
```

## Lint

`bun run lint` reports 50 errors / 115 warnings — all PRE-EXISTING on
`origin/main` (verified by `git stash` + lint on the clean baseline).
None were introduced by FIX-D. The errors are `react-hooks/rules-of-hooks`
warnings on the lowercase `*Hook` factory helpers in
`src/hooks/admin/useActions.ts` (untouched by FIX-D beyond removing four
dead register hooks).

## Committing

`git add`-ed ONLY the 20 files above (plus the deleted `StripeCardForm.tsx`).
The working tree contained unrelated uncommitted edits from another agent's
in-progress appointment/pet-template removal (automation-executor.ts,
email.ts, email/templates/{appointments,reminders}.ts, pawzly/*, pets/*,
shop/sitemap-source.ts) — those are left unstaged for that agent's commit.

# 04 — The launch checklist: go / no-go, in order

Work top to bottom. Every line is checkable — it either happened
or it didn't. **Owner** = Almeta. **Helper** = the technical
helper. If any line in a **STOP** section fails, the answer is
no-go until it's fixed; the store stays in test mode meanwhile,
which costs nothing.

The summary version lives in [README.md](README.md); the detail
behind each line lives in docs 01–03 and
[`../getting-your-own-keys.md`](../getting-your-own-keys.md).

---

## Phase 1 — The platform (Helper, Owner's card)

- [ ] **Vercel is on the Pro plan** (doc 01 — a selling store may
      not run on the free Hobby plan). Check: Vercel → team
      Settings → Billing shows Pro.
- [ ] The helper has their **own Vercel login** (invited as a
      member), not the owner's password.
- [ ] **STOP — check the domain records are ready to change.** Whoever
      holds the registrar login for unsaidmemories.com is available
      for Phase 4. (Losing an afternoon to a forgotten registrar
      password is the classic launch delay; solve it first.)

## Phase 2 — Keys in (Owner + Helper together)

Work through [doc 02](02-integrations-and-keys.md) card by card on
**Integrations → Connections & Keys**:

- [ ] **Stripe:** Almeta's own Stripe account is fully activated
      (Stripe has finished its business questions and payouts are
      enabled — check the Stripe dashboard for any banner asking
      for information; payouts stay paused until it's cleared).
- [ ] **Printful:** signed in at Printful, **a store exists** in
      that account, and its name/ID are visible. *(The production
      lesson: a key from an account with no store authenticates
      and still fails every order — doc 02.)*
- [ ] Every supplier Almeta will actually sell through on day one
      (Printful / Gelato / Prodigi) has its account created and
      its key ready to paste. Suppliers she won't use yet
      (Gooten, Teemill, SpreadConnect) stay empty — and **no
      published product may be routed to them** (doc 03, Known
      limits 1).
- [ ] Pollinations key ready (if she wants AI artwork in the
      studio on day one — optional).
- [ ] GA4 and/or PostHog IDs ready (optional, free, five minutes).
- [ ] Each saved key shows **Saved** with the correct last four
      characters on its card. Write down *which* keys were entered
      (names only, never values) in a note kept with her business
      papers.

## Phase 3 — Stripe live mode (Helper) — STOP section

Test mode is pretend money. Live mode is the real thing. The store
currently runs test keys with a **test webhook already registered
and proven** (payments flipped real test orders to "paid" and
created their fulfillment paperwork during the build). Repeat the
same shape with live keys:

1. [ ] In Stripe, switch the dashboard toggle to **Live mode**.
2. [ ] **Developers → API keys**: copy the **live** Secret key and
       Publishable key (they start `sk_live_` / `pk_live_` — if a
       key starts `sk_test_`, stop: wrong mode).
3. [ ] Set both in **Vercel's environment** for Production
       (`STRIPE_SECRET_KEY`, `STRIPE_PUBLISHABLE_KEY` — doc 01;
       remember checkout reads the environment, not only the
       Connections page), and paste them on the Connections page
       too so the page tells the truth.
4. [ ] **Developers → Webhooks → Add endpoint**: the address is
       the store's live address + `/api/webhooks/stripe` (after
       Phase 4, that's
       `https://unsaidmemories.com/api/webhooks/stripe`; before the
       domain attaches, the current vercel.app address works).
       Choose the events **payment_intent.succeeded** and
       **payment_intent.payment_failed** — the two the store
       listens for.
5. [ ] Open the new endpoint → reveal its **Signing secret**
       (`whsec_…`) → set it as `STRIPE_WEBHOOK_SECRET` in Vercel's
       environment **and** on the Connections page.
6. [ ] **Redeploy** the project (environment changes only take
       effect in a fresh deployment — doc 01).
7. [ ] **STOP — prove it before continuing:** Stripe's webhook page
       lets you **Send test webhook** → choose
       `payment_intent.succeeded` is *not* sufficient on its own
       (a test ping has no real order attached; the store will
       answer that it can't find the order — that refusal is
       actually correct behaviour). The real proof is Phase 5's
       order: it must flip to **paid** by itself within seconds.
       The webhook endpoint's delivery log in Stripe should show
       successful (2xx) responses for that order's event.

## Phase 4 — The domain (Helper + Owner's registrar login)

Follow doc 01's domain steps exactly:

- [ ] `unsaidmemories.com` and `www.unsaidmemories.com` added in
      Vercel → project → Settings → Domains.
- [ ] The DNS records **Vercel's screen displays** are entered at
      the registrar, copied character for character from that
      screen.
- [ ] Both domains show **Valid** in Vercel, and
      `https://unsaidmemories.com` loads the store in a private
      window **with the padlock**.
- [ ] The app-address environment values (`NEXT_PUBLIC_APP_URL`,
      `NEXT_PUBLIC_SITE_URL`) name the real domain, and the
      project is redeployed after the change.
- [ ] If the Stripe webhook was registered on the vercel.app
      address in Phase 3, add a second endpoint on the real
      domain now (same events), set its signing secret the same
      way, and disable the old endpoint once the new one proves
      out in Phase 5. (Two endpoints may run at once briefly; the
      store safely ignores a message it has already handled.)

## Phase 5 — The first real order (Owner + Helper) — STOP section

One real order, all the way around the circle, with a real card
(buy the cheapest live product; refund it at the end — the refund
is part of the test).

1. [ ] On the live store, buy the product as a customer would,
       creating a customer account on the way.
2. [ ] Within a minute: the order shows **paid** in the admin —
       and it has a twin in **Orders**, fulfillment drafts, and
       (if designed) the design attached. *(If it stays
       "pending payment": STOP — the webhook is not landing. Doc
       03's lifecycle, step 2, is the trace.)*
3. [ ] The money shows in the **Stripe** dashboard as a live
       payment (not test).
4. [ ] **Push** the order from the Orders module. The result names
       the supplier and a real order number — for Printful, the
       draft is visible in Printful's own dashboard; **confirm**
       it there-from-the-admin as the deliberate second step.
       *(If the push refuses by name: read the reason — it names
       the exact cause, e.g. a design without a print file. Fix
       that, push again. A refusal is the system working.)*
5. [ ] The customer's account (sign in as the buyer) shows the
       order and its status.
6. [ ] **Refund** the order from the admin. Check: the refund
       shows in Stripe, and the refund's journal entry exists in
       **Accounting** (the RFD-numbered pattern proven in the
       build). If the refund is $100 or more it will wait for an
       approver — that, too, is the system working (doc 03).
7. [ ] Cancel the factory order at the supplier if it went past
       draft, so nothing physical is produced for a test.

**Passing Phase 5 is the real go-live moment.** Everything after
is announcement and housekeeping.

## Phase 6 — Safety copies and ownership (Helper)

- [ ] **Schema snapshot is current.** The repo's `schema/` folder
      holds the database blueprint (doc: `schema/README.md`). If
      anything about the database changed since its date (printed
      at the top of `02-full-schema-snapshot.sql`), regenerate it
      with the export tool named in that README and commit it.
      This folder is what lets a future helper rebuild the entire
      database on a fresh Supabase account in an afternoon.
- [ ] **Supabase backups:** in the Supabase dashboard, confirm
      the project's backup/pitr settings and note them in the
      handover note. The schema folder covers *structure*; backups
      cover *data* (orders, customers). Both matter.
- [ ] **The keys note** from Phase 2 (names only) is filed with
      the business papers, along with: which email owns the
      Vercel, Supabase, Stripe, and registrar accounts. Every
      account must be **Almeta's** (or her business's) — if any is
      still in a helper's name, transfer it before launch, not
      after.
- [ ] The seeded test records from the build (test orders and
      their twins, the demo customer) are either deleted by the
      helper or clearly understood to be test data — decide
      deliberately; a real customer's first order should not share
      the list with unexplained test rows. (One exception: the
      proven refund record and its journal entry belong together —
      deleting the refund would orphan its bookkeeping. Leave
      that pair, or have the helper reverse it properly in
      Accounting.)

## Phase 7 — Announce and after (Owner)

- [ ] Social accounts connected (doc 02 → the keys guide,
      section 4) **when ready** — this is deliberately *not* a
      launch blocker; the store sells without it. Budget it as
      its own afternoon.
- [ ] Almeta has done the daily routine once, end to end, with
      the Help Center open (doc 03's routines).
- [ ] The two print-file-less seed designs (doc 03, Known limits
      2) are re-published from the studio, or unpublished until
      they are — so no customer can buy a product whose file
      isn't ready.
- [ ] Announcement goes out only after every box above is
      ticked.

---

## Who does what — the one-table summary

| Thing | Owner | Helper |
|---|---|---|
| Owns the accounts (Stripe, suppliers, registrar, Vercel, Supabase) | ✅ always her name | |
| Pays for Vercel Pro | ✅ | helps click |
| Gets keys from each provider's site | ✅ (guide in hand) | sits beside |
| Pastes keys on Connections & Keys | ✅ | verifies Saved/last-four |
| Sets environment values in Vercel (Stripe/Resend/Algolia + secrets) | | ✅ |
| Registers the live Stripe webhook | | ✅ |
| Attaches the domain / DNS | registrar login | ✅ does the records |
| Runs the first real order + refund | ✅ buys | watches the admin |
| Daily running of the store | ✅ (doc 03 routines) | on call |
| Schema refreshes, backups check | | ✅ |

**If in doubt about any line:** the store in test mode is a safe
place to stay one more day. A launch delayed is an errand; a
launch with a broken webhook is a mess. Phase 5 exists so you'll
know — not hope — that it works.

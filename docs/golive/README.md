# Going Live — the Unsaid Memories launch map

This folder is the complete go-live documentation for the Unsaid
Memories store. It is written for two readers at once:

- **Almeta** — the owner. No technical background assumed. Every
  instruction is numbered and can be checked off.
- **A technical helper** — anyone Almeta hires later. The same pages
  name the exact files, settings, and screens involved, so nothing
  here depends on remembering how the store was built.

If a word is unfamiliar, it is explained in one line the first time
it appears.

---

## What "live" means for this store

The store is **live** when all five of these are true at the same
time:

1. A stranger can open the store at its real web address
   (unsaidmemories.com), browse products, and pay with a real
   credit card.
2. The payment lands in **Almeta's own Stripe account** (Stripe is
   the company that processes card payments) — not a test account.
3. The order appears in the admin by itself, and the printing
   company that makes the product can be sent the order from the
   admin with one action.
4. The customer can sign in to their account and see their order,
   and later its tracking number, without asking anyone.
5. Every key (a "key" is a long password-for-computers that lets
   this store talk to an outside service) belongs to **Almeta's own
   accounts** — not test accounts, not someone else's.

Right now the store is fully built and running in **test mode**:
real software, pretend money. Going live is mostly a matter of
swapping test keys for Almeta's real keys and attaching the real
web address. The software does not change.

---

## The order to do everything

Do these in order. Each step links to the page that explains it.

| # | Step | Who | Where it's explained |
|---|------|-----|----------------------|
| 1 | Upgrade Vercel to the Pro plan | Owner (card) + helper | [01-vercel-plan.md](01-vercel-plan.md) |
| 2 | Put Almeta's keys in, service by service | Owner, helper beside her | [02-integrations-and-keys.md](02-integrations-and-keys.md) |
| 3 | Switch Stripe to live mode and register the live webhook | Helper | [04-launch-checklist.md](04-launch-checklist.md) |
| 4 | Attach the unsaidmemories.com domain | Helper + owner (registrar login) | [01-vercel-plan.md](01-vercel-plan.md) |
| 5 | Connect each supplier's store and confirm one can receive an order | Owner + helper | [02-integrations-and-keys.md](02-integrations-and-keys.md) |
| 6 | Learn the daily admin routine | Owner | [03-admin-portal-manual.md](03-admin-portal-manual.md) |
| 7 | Run the go/no-go checklist, including one real test order | Both | [04-launch-checklist.md](04-launch-checklist.md) |
| 8 | Keep the safety copies current (database schema folder, key list) | Helper | [04-launch-checklist.md](04-launch-checklist.md) |

Two companion documents already in this repository:

- [`../getting-your-own-keys.md`](../getting-your-own-keys.md) —
  the friendly, click-by-click guide to getting each key from each
  service's website. The integrations doc in this folder adds the
  store-side details (which box each key goes in, and how to prove
  it worked).
- [`../../schema/README.md`](../../schema/README.md) — the database
  handover folder: the entire database blueprint, so the store can
  be rebuilt on a fresh account in an afternoon if anything ever
  happens to the current one.

---

## Launch-day checklist (the short version)

The full, ordered version with every verification is
[04-launch-checklist.md](04-launch-checklist.md). This is the
one-screen summary for the day itself:

- [ ] Vercel plan is **Pro** (a store is a business; the free plan
      is for hobbies — see doc 01).
- [ ] Stripe shows **live mode** keys in place, and the live
      **webhook** (the automatic "payment confirmed" phone call
      between Stripe and the store) is registered and enabled.
- [ ] Every supplier Almeta sells through has a **store connected**
      in that supplier's own dashboard, and its key + store ID are
      saved (Printful especially — see the lesson in doc 02).
- [ ] unsaidmemories.com opens the store, with the padlock
      (secure connection) showing in the browser.
- [ ] One **real** order has been placed with a real card, seen in
      the admin, sent to a supplier, and then refunded from the
      admin — the whole circle, once, before announcing anything.
- [ ] The schema folder is current (doc 04 says how to refresh it).
- [ ] Almeta has signed in to the admin herself and opened every
      section once, with the Help Center (top bar → **Help**) open
      beside her.

---

## How this store is put together (one paragraph)

The store is one program. **Vercel** hosts it (Vercel is the
company whose computers run the website). **Supabase** holds the
database (every product, order, customer, and setting) and the
sign-in system. **Stripe** takes payments. **Printing suppliers**
(Printful, Gelato, Prodigi, and others) make and ship each product
when an order comes in. Two small clocks inside Supabase wake the
store up every minute to publish scheduled social posts and every
ten minutes to fetch tracking numbers — they were built there
because the free Vercel plan only allows its own clock to ring
once a day (doc 01 explains this properly). Everything Almeta
touches day-to-day is in one admin, explained in doc 03.

# 02 — Integrations and keys: every service, what it needs, how to prove it works

An **integration** is a connection between this store and an
outside company's service. Each connection is proven by a **key** —
a long password-for-computers. This page lists every service the
store is wired for, in the same words the admin uses.

**Where keys go.** In the admin: **Integrations → Connections &
Keys**. Each service has a card with labelled boxes. Paste, press
**Save**, and the card reports one of three states for every field:

- **Saved** — the value is stored, locked (encrypted), in the
  store's own database. The page shows only its last four
  characters, so you can tell *which* key is in without anyone
  seeing it.
- **Server** — no value was typed on the page, but the server
  already has one (a helper set it in Vercel's environment — doc
  01). The service works; the page is simply not where it lives.
- *(nothing)* — not connected yet.

**The friendly companion.** [`../getting-your-own-keys.md`](../getting-your-own-keys.md)
walks through each provider's own website, click by click, for
getting the keys in the first place. This page is the store side:
which box, and how to prove it worked. Use both together.

**One warning that matters more than any other on this page:**
three services — **Stripe, Resend, and Algolia** — are read by
their parts of the store from the **server environment only**
(a helper's setting in Vercel, doc 01). Their boxes exist on the
Connections page and saving there is harmless, but it does **not**
switch those services over. For those three, the helper must set
the values in Vercel *as well* (Stripe especially — checkout and
payment confirmation read the environment copies; the saved-cards
feature on customer accounts is the one Stripe reader that uses
the page's saved key). Every affected section below repeats this
where it applies.

**Required for launch** means the store cannot sell properly
without it. **Optional** means the store runs fine and the service
adds something extra.

---

## Payments

### Stripe — REQUIRED

**What it does.** Takes card payments at checkout; the money lands
in the bank account connected to Almeta's Stripe account. Stripe
also stores customers' saved cards (the numbers never touch this
store's database) and sends the "payment confirmed" message (the
**webhook**) that turns a payment into an order the staff work
from.

**Boxes on the Connections card** (and where each lives in Stripe):

1. **Secret key** (`STRIPE_SECRET_KEY`) — Stripe dashboard →
   **Developers → API keys → Secret key**. Starts `sk_live_` in
   live mode, `sk_test_` in test mode.
2. **Publishable key** (`STRIPE_PUBLISHABLE_KEY`) — same screen →
   **Publishable key**. Starts `pk_live_` / `pk_test_`. Safe to be
   public; it's the half the shopper's browser uses.
3. **Webhook signing secret** (`STRIPE_WEBHOOK_SECRET`) — Stripe →
   **Developers → Webhooks → the store's endpoint → Signing
   secret**. Starts `whsec_`. This proves the "payment confirmed"
   message really came from Stripe; the store refuses payment
   messages without it — by design, not by error.

**Environment warning.** All three must *also* be set by a helper
in Vercel's environment (doc 01): checkout, the checkout's
publishable-key feed, and the webhook read the environment only.

**How to verify.**

1. Save the keys; the card shows **Saved** (or **Server**) with the
   right last-four for each field.
2. Place a test order on the store. The card payment step appears
   (it is served by `/api/checkout/config`, which answers only
   when a publishable key is configured).
3. After paying, the order shows as **paid** in the admin within a
   few seconds — that is the webhook working. If it stays
   "pending payment," the webhook secret or endpoint is the first
   place a helper looks (doc 04's checklist includes the live-mode
   registration steps).

---

## Suppliers (the factories that print and ship)

How products reach these suppliers is explained in doc 03. The
short version: when staff press the push action on a paid order in
the Orders module, the order splits by supplier and each factory
gets only its own items. Printful orders are created as **drafts**
at Printful — nothing is printed or charged until a person
confirms them (a separate, deliberate button). Gelato and Prodigi
orders are sent through the store's saved translation tables
("supplier mappings") and are only marked submitted when the
factory returns a real order number.

### Printful — REQUIRED (if any product is fulfilled by Printful)

**Boxes:**

1. **API key** (`PRINTFUL_API_KEY`) — Printful → **Settings → API
   → Private tokens** → create a token.
2. **Store ID** (`PRINTFUL_STORE_ID`) — shown in Printful next to
   the store's name. Both boxes are read from the page's saved
   values first, so this pair works exactly as the page suggests.

**The lesson learned in production — read this before launch.**
During testing, the store's push reached Printful successfully and
Printful answered, in its own words, that **the endpoint requires
a store ID**, and Printful's own store list for the account behind
that test key came back **empty** — the account had *no store
connected at all*. Two rules came out of that:

1. An **account-level** Printful key cannot place orders by
   itself; the store must send the Store ID with it. (Hence both
   boxes above.)
2. The Printful account must actually **have a store**: sign in at
   printful.com and confirm the store exists in the dashboard
   (its name and ID are what go in the box). A key from an account
   with no store will authenticate and still fail every order.

**How to verify.** Save both values → the card shows **Saved** for
both → push one real paid order from the Orders module: the result
names a Printful order number, and that order appears in
Printful's own dashboard as a draft. Anything less (an error
naming the store, or "not configured") is the connection, not the
order.

### Gelato — REQUIRED (if any product is fulfilled by Gelato)

**Box:** **API key** (`GELATO_API_KEY`) — Gelato dashboard →
**Developer → API Keys** → create a key enabled for orders.

**How to verify.** Save → push a paid order containing a Gelato
item: success means the result carries Gelato's order number.
Failure messages name the real cause (for example, a design
whose print file is missing is refused *before* anything is sent,
in plain words — that is the store protecting the customer, not a
broken connection).

### Prodigi — REQUIRED (if any product is fulfilled by Prodigi)

**Box:** **API key** (`PRODIGI_API_KEY`) — Prodigi dashboard →
**Settings → API keys**. Verification is the same pattern as
Gelato: a pushed order returns Prodigi's order reference.

### Gooten — OPTIONAL, and partial today (read carefully)

**Box on the page:** **Partner billing key**
(`GOOTEN_PARTNER_BILLING_KEY`) — provided by Gooten when the
partner account was set up.

**What is actually wired:** Gooten's **product catalog** can be
synced into the store (a helper runs it; it reads a different
value — the **Recipe ID**, `GOOTEN_RECIPE_ID` — from the server
environment only, not from the page's box). What is **not** wired
yet: sending orders to Gooten. If a paid order contains a
Gooten-routed item, the push holds that item and says why, in
plain words; the rest of the order still goes out. **Launch rule:
do not publish products whose fulfillment route is Gooten until a
helper confirms an order-submission connection exists.**

### Teemill — OPTIONAL, key storage only today

**Box:** **API key** (`TEEMILL_API_KEY`) — Teemill → the store's
API settings page. The key can be saved on the page, but no part of
the store sends orders or syncs products with Teemill yet; orders
routed to Teemill would be held like Gooten's. Same launch rule:
don't publish Teemill-routed products yet.

### SpreadConnect — OPTIONAL, key storage only today

**Box:** **API key** (`SPREADCONNECT_API_KEY`) — SpreadConnect →
**Settings → API access**. Same status as Teemill: saved-key
storage exists; order submission does not. Same launch rule.

---

## Design tools

### Pollinations (AI pictures) — OPTIONAL (needed for AI artwork in the studio)

**What it does.** Creates the AI artwork in the Design Studio when
staff describe a picture and press Generate.

**Box:** **API key** (`POLLINATIONS_API_KEY`) — from the
Pollinations account page. Read from the page's saved value first;
the page works as expected for this one.

**How to verify.** Save → open the Design Studio → describe any
picture → Generate. A picture coming back *is* the proof (this was
verified from the live site during the build).

### Algolia (store search) — OPTIONAL

**What it does.** Powers the fast product search shoppers use.
Without it, the store's search falls back to its built-in search —
shoppers still find products; Algolia is the faster, smarter
engine for a large catalog.

**Boxes:**

1. **Application ID** (`ALGOLIA_APP_ID`)
2. **Admin / write key** (`ALGOLIA_WRITE_API_KEY`)
3. **Search key** (`ALGOLIA_SEARCH_API_KEY`)

All three live in Algolia → **Settings → API Keys**. One more
value exists that has no box: the **index name**
(`ALGOLIA_PRODUCTS_INDEX`, default `unsaid_products`) — a helper
sets it in the environment if it ever differs.

**Environment warning.** Storefront search reads Algolia's values
from the **server environment only**. A helper must set them in
Vercel (doc 01); saving them on the page alone does not switch the
shopper search over. A helper also runs the index sync (the
admin's sync action) once keys are in, so the index holds the
catalog.

**How to verify.** Helper sets the environment values and syncs →
search the store for a product word that appears in only one
product's description → it appears.

---

## Email

### Resend — OPTIONAL today (needed for staff-sent customer email)

**What it actually does in the code today:** when staff send a
customer a message from the CRM, email goes out through Resend.
**What it does not do:** the catalog card's wording mentions order
confirmations and password resets — order-confirmation email is
not sent by the store's checkout code, and password resets are
sent by the sign-in system (Supabase) itself, not Resend. Plan
accordingly: customers today see their confirmation on the
order-status page and in their account.

**Box:** **API key** (`RESEND_API_KEY`) — Resend → **API Keys →
Create API Key** (starts `re_`). A second value, the *from*
address (`RESEND_FROM_EMAIL`), is environment-only.

**Environment warning.** The CRM sending code reads
`RESEND_API_KEY` from the **environment only** — a helper sets it
in Vercel.

**How to verify.** Helper sets the environment key → open any CRM
customer → send a message by email → it arrives.

---

## Visitor statistics (both optional, both free)

### Google Analytics (GA4)

**Box:** **Measurement ID** (`GA4_MEASUREMENT_ID`) — Google
Analytics → **Admin → Data streams → the website → Measurement
ID** (looks like `G-XXXXXXXXXX`). Read from the page's saved value
first — the page works as expected here.

**Verify.** Save → visit the store in a private window → within a
day, Google's **Realtime** report shows the visit. (The store
loads GA4 automatically store-wide once an ID is present — no
code step.)

### PostHog

**Boxes:** **Project key** (`POSTHOG_KEY`, starts `phc_`) —
PostHog → **Project settings → Project API Key**; and **PostHog
address** (`POSTHOG_HOST`) — leave as `https://us.i.posthog.com`
unless the account is European. Read from the page first, like
GA4.

**Verify.** Save → click around the store → PostHog's activity
feed shows the events arriving.

---

## Marketing

### Metricool — OPTIONAL, and not connected in code yet

**Boxes:** **API token** (`METRICOOL_API_TOKEN`) and **User ID**
(`METRICOOL_USER_ID`) — Metricool → **Settings → API access**.

**Honest status:** the card and boxes exist so the values have a
proper home, but **no part of the store reads them yet** — saving
them changes nothing today. Social scheduling in this store runs
through its own built-in system (next section), not Metricool.
Treat this card as "for later," and do not count it as a launch
step.

---

## Social accounts (Facebook, Instagram, TikTok, X, LinkedIn, YouTube, Pinterest, Threads)

The store can publish posts to Almeta's own social accounts from
**Integrations → Social Accounts**, on a schedule she controls,
through the store's own built-in system: she composes once, picks
networks and a time, and the Supabase clock (doc 01) calls the
publisher every minute to send whatever is due. Tokens (the
networks' proof that she said yes) are stored encrypted on the
server, never in her browser.

Each network requires a small free "developer app" of her own —
the click-by-click for every network (Meta's tester/system-user
route, TikTok's sandbox binding, X's read-write permissions,
LinkedIn's instant products, YouTube's testing-mode consent) is in
[`../getting-your-own-keys.md`](../getting-your-own-keys.md)
section 4. This set does not duplicate it. Launch note: social is
**optional for opening day** — the store sells without it — and it
is the longest errand on the list, so it is scheduled last in doc
04.

---

## The Store API (only if Almeta's other app needs the products)

**What it does.** A read-only product feed: another program (her
other app) can fetch the list of published studio products —
names, prices, pictures — and show them. It cannot see orders or
customers and cannot change anything.

**The key.** On the Connections page, the **Your Store API** card
has **Create my key**. The key starts with `usk_`. It is shown
**once**; only a locked fingerprint of it is stored, so if it is
lost, create a new one (creating a new one switches the old one
off immediately).

**How the other app uses it.** It sends the key in a header named
`x-store-api-key` when it calls `GET /api/store/v1/products` on
the store's address.

**How to verify.** A helper calls that address with the header:
the product list comes back. Without the header, the answer is a
refusal (401) — both results together are the proof.

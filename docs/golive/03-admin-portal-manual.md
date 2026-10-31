# 03 — The admin portal manual: every module, and how the flows work

The **admin** is the private side of the store — the part only
staff see. This manual explains each section, the daily and weekly
routines, and — most importantly — **how the flows and logic work
underneath**, so nothing ever feels like magic: every screen's
behaviour traces back to a rule written here.

---

## Getting in, and the three built-in helpers

1. Go to the store's address + `/admin` (today:
   `unsaid-theta.vercel.app/admin`; after doc 01's domain step,
   `unsaidmemories.com/admin`).
2. Sign in with a staff account. A shopper's account will *not*
   open the admin — the system checks two things: a valid sign-in,
   **and** a staff seat (a row giving that person a role). The
   owner role sees everything; other staff see only the modules
   they've been granted (see *Admin Users & roles* below).
3. Three helpers are always with you:
   - **Tooltips.** Rest the mouse on (or tap) any button and a
     short bubble explains what it does, in plain words, before
     you commit to it. Destructive actions say what will happen.
   - **Help Center.** Top bar → **Help**: a library of
     plain-language articles (getting started, orders, the studio,
     accounting, connections…) with a search box. Open it beside
     your work the first weeks.
   - **Workspace tabs.** See the next section — the admin remembers
     where you were.

## Workspace tabs — the admin remembers your desk

The admin works like a browser's tabs, and it is deliberate:

1. Clicking a section in the top navigation opens it as a **tab**;
   the page you were on stays open behind it, exactly as you left
   it — half-typed forms, scroll position, all of it.
2. Switching back is instant because nothing was thrown away. (The
   one exception is the Design Studio, which always takes the full
   screen — canvas space wins.)
3. The limit is **15 tabs**; the admin tells you kindly when you
   reach it rather than silently closing anything.
4. Your **set of open tabs is saved to your account**: sign in on
   another computer and your desk is restored as you left it.
   (What you had *typed* into a form on the other machine is not
   carried over — open tabs yes, half-typed words no.)
5. Tabs talk to each other: publishing a product in the studio
   refreshes the Products tab behind it, so lists never show you
   yesterday's state after a change.

**Habit to build:** keep a daily desk — Dashboard, Orders, Support
Desk, and the Design Studio — and close tabs you finished with.
The × on a tab never deletes anything real; it just puts the page
away.

---

## The modules, one by one

The top navigation groups everything into sections. Names below
match the navigation exactly.

### Dashboard (`/admin`)

The front page: today's orders, money, and the things needing
attention, gathered from every module. Start the day here; it
answers "what happened while I was away?" in one screen.

### Design Studio (`/admin/studio`, Collections at `/admin/collections`)

Where products are *created*. Staff pick a blank product from a
supplier's catalog (a mug, a shirt), place artwork and words on it
on the canvas, set the price, and publish it to the shop. The
studio has its own full-screen layout: product/theme panel on the
left, canvas in the middle, design controls on the right. The
Collection Builder groups designs into collections (a set sold
together, like a theme). How publishing works — and the two rules
that guard it — is in *The studio publish chain* below.

### CRM — customers (`/admin/crm`, Customers at `/admin/customers`)

**CRM** = the address book and memory for customer relationships:
customer records, segments (groups, like "repeat buyers"), leads
(people who showed interest but haven't bought), automations
(saved follow-up actions), a de-duplication tool (merging two
records for the same person), and a global search across it all.

**Where the records come from — stated plainly:** CRM records are
created and maintained by staff here (and the same records are
shared with Accounting, which bills those customers). A shopper
who creates a storefront account and orders is *not* automatically
turned into a CRM record — their account, addresses, and order
history live in their customer account (see *Ecommerce* and the
customer-side flow below), and staff add a CRM record when they
want the follow-up tooling (segments, messages, notes) for that
person. From a customer record, staff can send a message — by
email, through Resend, when a helper has set that key (doc 02).

### Orders (`/admin/orders`, plus Fulfillment, Returns & Issues, Inventory, Product Catalog, Purchasing, Shipping & Labels, Operations Reporting)

The working heart of the store. Every paid storefront order
arrives here automatically (the *how* is the order lifecycle,
below). From an order's page, staff can:

- see its lines, buyer, address, and status history;
- **push** it to its suppliers (the button that sends each item to
  the factory that makes it);
- confirm a Printful draft (Printful orders are created as drafts
  and only printed after this deliberate second step);
- add notes, move its status, arrange returns, and print packing
  paperwork from the shipping station.

Neighbouring screens: **Fulfillment** (all supplier orders and
their states in one list), **Inventory** (stock levels),
**Product Catalog** (the supplier products the studio designs
onto), **Purchasing** (buying for the business itself),
**Shipping & Labels**.

### Accounting (`/admin/accounting` — 29 pages)

A full double-entry bookkeeping system (every entry must balance
— money in equals money out on paper, or the system refuses it):
chart of accounts, journal, general ledger, invoices, deposits,
payments, refunds & disputes, gift cards & store credit, bills &
vendors, banking and payouts, taxes, and the reports (trial
balance, profit & loss, balance sheet). How sales and refunds
reach the books is in *Accounting logic* below.

### Marketplace (`/admin/catalog`, reached as "Supplier Catalog")

The store has no outside sellers — "Marketplace" here means the
**supplier catalog**: the thousands of blank products Printful,
Gelato, and the others offer, which staff browse, import, and map
onto the shop's departments and categories so the studio and the
storefront can use them. Its menu also gathers shortcuts to the
shared Orders/Products/Analytics screens.

### Ecommerce (`/admin/ecommerce`)

The storefront's own controls: the shop's order stream (the raw
customer orders, before the Orders module works them), product
collections and publishing, shipping settings, taxes, and returns
settings for the shop side. Think of Orders as the workshop and
Ecommerce as the shop window's control panel.

### Trust & Safety (`/admin/trust`)

Verification, risk review, disputes & chargebacks, fraud review,
policies, moderation, and appeals. Its most important everyday
rule lives in the Support Desk flow: **money actions at or above
$100 wait for an approver** — a refund, store credit, or similar
action of $100+ cannot be completed by the person who started it;
it queues for a second person with approval rights. Under $100,
staff act directly. (The exact line is a named rule in the code,
`APPROVAL_THRESHOLD = 100`, so it can be changed deliberately —
by a developer, in one place.)

### Support Desk (`/admin/support`)

Customer messages and tickets: the queue, each ticket's history,
assignment, replies, links to the related order/customer/payment,
and the action approvals from the rule above. Shoppers reach the
store through the storefront's contact/support pages; those
messages land here as tickets.

### Analytics & Reports (`/admin/analytics`)

The store's own numbers: sales and product performance from the
store's database. Separate from (and more trustworthy for money
questions than) the visitor statistics in GA4/PostHog, which count
browsing, not buying.

### Website (`/admin/website`)

The public site's settings, its CMS (content management — the
editable pages and banners), and website analytics.

### Integrations (`/admin/integrations`)

- **Connections & Keys** — every outside service's key, in plain
  language (doc 02 is its companion).
- **Social Accounts** — connect the store's social networks,
  compose and schedule posts, and see them on the **Scheduling
  Calendar**. Publishing is automatic at the scheduled time (the
  every-minute clock from doc 01).
- **Share a Product** — one-click sharing of a product to the
  connected networks.
- **Partner Portals** — connections for partner sites that carry
  the store's products.

### Admin Users (`/admin/users`) and Settings (`/admin/system`)

Who can sign in to the admin and what each person may touch.
Access is granted **per module** at three strengths — **read**
(look), **write** (work), **full** — across the store's thirteen
modules (CRM, Orders, Accounting, Inventory, Catalog/Studio,
Integrations, Trust & Safety, Support, Analytics, Ecommerce,
Website, Administration). The owner and platform administrators
see everything. Invitations, roles, and each person's module
matrix live here; broader settings (brand, documents, financial
settings, security, audit logs) are under System.

---

## How the flows and logic work

### The order lifecycle, end to end

This is the path every real order travels. Each numbered step
names where it happens, so any helper can trace a stuck order.

1. **Checkout.** The shopper's card is taken by Stripe. The store
   creates the order in a waiting state: `pending_payment`
   ("not yet confirmed paid").
2. **Stripe confirms.** Stripe calls the store back at a private
   address (the **webhook**, `/api/webhooks/stripe`). The store
   checks the message's signature against the webhook secret — an
   unsigned or wrongly-signed message is refused, always; there is
   no way to mark an order paid except through a verified message
   or staff action.
3. **The order flips to `paid`, and three things happen in the
   same moment:**
   - any designed item gets its **print-file snapshot** attached
     (the exact artwork file the factory will print, carried on
     the order line itself, so later edits to the design can never
     change what this customer bought);
   - one **fulfillment draft** is created per supplier involved,
     with the routing decision recorded (which factory, by which
     saved route);
   - an **ERP twin** of the order is created in the Orders module
     — the working copy staff actually handle, linked to the
     storefront order. (The twin is a shell: number, buyer,
     totals, status. The push below reads its lines from the
     storefront order, where the designs and supplier variants
     live.) If the twin step ever fails, the payment still stands —
     money first, paperwork second — and the twin heals itself if
     Stripe re-sends the message.
4. **Staff push the order** from the Orders module. The push:
   - groups the lines **by supplier** — a mixed order becomes one
     factory order per supplier, never a mixed parcel;
   - **refuses by name** anything it cannot send honestly: a line
     with no supplier route, a variant the factory doesn't know, a
     designed item whose print file is missing, an address it
     cannot parse to a carrier address (no ZIP). A refused line is
     held and explained; good lines still go;
   - skips anything already sent, so pressing push twice can never
     order twice;
   - sends: **Printful** orders are created as **drafts** (staff
     confirm them as the deliberate second step — confirming moves
     them to *in production*), while **Gelato** and **Prodigi**
     orders are translated through the **supplier mappings**
     (saved translation tables: this store variant = that factory
     SKU and print job) and submitted directly;
   - records the outcome truthfully: a fulfillment is only marked
     **submitted** when the factory returns a real order number.
     Failures are recorded as failed, *with the factory's own
     error message*, never dressed up as success. Statuses you'll
     see: draft → submitted → in_production → shipped → delivered
     (or failed / cancelled).
   - **Gooten, Teemill, and SpreadConnect cannot receive orders
     yet** — their lines are held with a plain explanation (doc
     02). Nothing is ever silently dropped.
   - **Plainly: every order still needs its manual push in the Orders
     module.** Nothing in this flow submits an order to a factory on
     its own — not checkout, not payment, not the ERP twin. Until a
     staff member presses Push on that order in the Orders module,
     the order has gone nowhere, no matter how paid it is.
5. **Tracking flows back.** Every ten minutes the tracking clock
   asks Printful about submitted orders; when a shipment exists,
   its tracking number and link are written onto the fulfillment,
   the order's status moves to shipped/delivered, and the
   **customer sees the tracking in their own account** (their
   order history shows each shipment and its tracking, next to the
   same information on their order-status page).
6. **The customer's side of the same story.** In their account, a
   customer sees: their profile and saved addresses; their saved
   cards (held by Stripe — the store shows brand and last four
   digits only); their orders with items, totals, fulfillment
   status, and tracking when it exists. Nothing in the admin is
   visible to them — the two worlds meet only at the order.

### The studio publish chain

How a design becomes a sellable product, and the guards on the
gate:

1. **Design.** On the canvas, staff place artwork on a supplier's
   blank product. The canvas records *surfaces* (Front, Back) as
   layers of text and images.
2. **Preflight + the DPI gate.** Before a design may even be
   submitted for review, an automatic check examines it against
   the *real* print template for that product: artwork inside the
   print area, title/price/category present, a supplier chosen —
   and **sharpness**: artwork is measured in **DPI** (dots per
   inch — how much detail the picture carries at the size it will
   print). The target is **300 DPI**; low-detail artwork *blocks*
   the design from advancing. Errors block; warnings (things
   worth a look) don't. The studio's status bar shows the live DPI
   and the fulfillment system while you work, and the Publish
   control explains itself — if it's unavailable, it says why.
3. **The lifecycle.** Every design moves:
   `draft → needs_review → ready_to_publish → published`
   (submit and approve are the preflight-gated steps; a published
   design can be unpublished back to ready, or archived). On
   **Publish**, the studio first exports the production files —
   the shop-ready mockup picture and the exact-size transparent
   print file — and saves them with the design.
4. **Publishing mirrors the product into the shop.** The publish
   action creates (or updates) the storefront product and its
   variants — each variant's SKU secretly carries the supplier's
   own variant ID, which is how fulfillment later finds the right
   factory item — links the design to every variant (that link is
   what order lines carry), and writes a **catalog mirror** of the
   product, which is what makes its product page exist in the shop
   the moment it's published. It also writes each variant's
   **supplier mapping** (the translation table the Gelato/Prodigi
   push reads). Unpublishing reverses the mirror: the product page
   disappears with the card. Re-publishing updates instead of
   duplicating.
5. **Rule A — one supplier per collection.** A collection's
   designs must come from a **single supplier**, so a customer who
   buys the set gets one shipment, not three. The studio enforces
   it while you build (the Publish control names the supplier
   conflict), and collection publishing refuses a mixed set unless
   a person deliberately forces it, knowing customers would get
   separate shipments.

### Accounting logic

- The books are **double-entry**: every journal entry's debits
  must equal its credits or the entry is rejected outright — the
  system will not post an unbalanced entry for anyone.
- **Refunds post their journal entry automatically** when issued
  from the admin's refund screens: the refund becomes a balanced
  credit-memo entry tied to the refund record (one was proven
  end-to-end during the build: refund **RFD-6005**, visible in the
  journal).
- **Recording a customer payment** (Accounting → Payments) posts
  its balanced entry the same way: money to the bank account
  against the customer's balance.
- **Stated plainly — what is *not* automatic:** a storefront sale
  does not, by itself, write a journal entry. Sales reach the
  books when staff record them through the Accounting module's
  sales/invoice/payment screens (the Checkouts screen under Sales
  is where storefront checkouts are reviewed for exactly this).
  The order, the money movement in Stripe, and the fulfillment are
  automatic; the bookkeeping entry is a staff action today. A
  helper should know this before promising anyone "the books
  update themselves."

### CRM logic

Covered under CRM above: staff-maintained records, shared with
Accounting; segments group records by saved rules; automations
run saved follow-ups; the dedupe screen merges duplicate people.
Messages sent from a record are logged on that record.

### Social scheduling logic

Compose in **Integrations → Social Accounts**, pick networks and
a time, save. The post waits as *scheduled*. Every minute, the
publisher (woken by the Supabase clock, doc 01) sends whatever is
due, refreshing a network's sign-in first if it expired, and
records the result **per network** — a post can succeed on
Facebook and fail on X, and the screen will say exactly that,
with the network's own error. Nothing posts early, and a failed
post is retried by editing/re-scheduling it, never by hoping.

---

## Daily and weekly routines

**Daily (10 minutes):**

1. Dashboard: scan today's orders and anything flagged.
2. Orders: push every paid order that hasn't gone to its
   factories; confirm any Printful drafts; read any refusal
   messages and fix the named cause (they always name one).
3. Support Desk: answer new tickets; approve or decline anything
   waiting in Action Approvals (the $100 rule).
4. glance at Fulfillment for anything marked failed overnight.

**Weekly:**

1. Accounting: record the week's receipts/payments, reconcile
   Stripe payouts under Banking, glance at Profit & Loss.
2. Analytics: what sold, what didn't; check the studio pipeline
   (drafts waiting on review).
3. Integrations: confirm Connections still shows every service
   connected (Saved/Server) — keys occasionally get rotated by a
   provider.
4. Studio: publish anything ready; the shop only sells what's
   published.

---

## Known limits — stated plainly, on purpose

A manual that hides limits teaches people to distrust it. These
are the true ones at launch:

1. **Supplier coverage.** Orders can be *sent* to Printful,
   Gelato, and Prodigi. Gooten products can be synced into the
   catalog but not ordered; Teemill and SpreadConnect are not
   connected for orders at all. Products routed to those three
   are held at push time with a plain explanation.
2. **Two seed designs are published without print files**
   (Chosen Family Tee, Golden Hour Mug). Until each is opened in
   the studio and re-published (unpublish → publish, which runs
   the export), an order containing one will be refused at push
   time — by name, before money moves — because there is no file
   to print from. Kin Keeper Tee already has its file.
3. **Print files are generated in the studio**, in the browser,
   at publish time. There is no background service that creates
   them later; if a design was published before its file existed
   (limit 2), the fix is the re-publish above.
4. **Design surfaces are Front and Back.** The template registry
   knows more angles for some products (the mug's wrap, for
   example), but the studio canvas works Front/Back today.
5. **No automatic order-confirmation email.** Customers get their
   confirmation on the order-status page and in their account
   (doc 02, Resend). Staff-sent email from the CRM does work when
   its key is set.
6. **Bookkeeping entries for sales are a staff action**, as
   described in Accounting logic above. Refunds issued from the
   admin do post automatically.
7. **CRM records are staff-made.** Storefront shoppers are not
   auto-copied into the CRM (see CRM above).
8. **Tooltips** explain every action on the shell and on the
   high-traffic pages; inside Marketplace, Website, Analytics,
   and Admin Users the coverage is the section-level explanations
   plus the Help Center, with a deeper per-button sweep the
   natural next improvement.

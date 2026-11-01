# 01 — The Vercel plan: what to buy, and why

**Vercel** is the company whose computers run this store's website.
Like a phone plan, Vercel has tiers. This page recommends the tier,
explains the reasons *for this store specifically*, and gives the
exact steps for the upgrade and for attaching the real web address.

*Prices and limits below were checked in October 2026. Vercel
changes them from time to time — confirm on vercel.com/pricing
before paying. The reasons do not depend on the exact numbers.*

---

## The recommendation

**Use Vercel Pro. One seat is enough to start** (a "seat" is one
person who can sign in to Vercel's own dashboard — Almeta, or her
helper; shoppers never count).

### Reason 1 — the free plan is not for businesses (the decisive one)

Vercel's free **Hobby** plan is for personal, non-commercial
projects. Vercel's own terms say so. A store that sells products is
a business, so the store does not belong on Hobby no matter how
small it is. This reason alone settles the question.

### Reason 2 — room to grow: visitors and product pictures

A store's pages are mostly product pictures, and pictures are the
heavy part of web traffic.

- Hobby includes about **100 GB of data transfer a month** and a
  few thousand **image transformations** (each time Vercel resizes
  a product photo for a phone or a laptop, that is one
  transformation). A modest catalog with steady visitors can reach
  those ceilings.
- Pro includes about **1 TB of transfer** and a usage credit each
  month, and past that it simply meters — the store keeps running
  instead of hitting a wall.

### Reason 3 — builds: how often the store can update itself

Every improvement to the store is a "build" (Vercel assembles the
new version and puts it live). Hobby allows about **6,000 build
minutes a month and one build at a time**. That is plenty for
launch week, but Pro removes the queue and the ceiling pressure
when a helper is iterating — fixes stop waiting in line behind
each other.

### Reason 4 — a second pair of hands

Hobby is a one-person plan. The moment a helper needs to sign in to
Vercel — to check a failed build, set a variable, attach the
domain — Pro's seats are how that works safely, with each person's
own login instead of a shared password.

### Reason 5 — support and safety nets

Pro adds things a business leans on when something breaks at the
worst moment: longer-kept deployment history (rolling back to
yesterday's version is one click), Vercel's Web Analytics and
Speed Insights (how many visitors, how fast pages load), and
priority support.

### What Pro does *not* change

The store's scheduled jobs (next section) run exactly the same on
any plan, by design. The database, payments, and suppliers do not
care which Vercel plan is active. Upgrading is a billing change,
not a rebuild — nothing about the store is re-done.

---

## The clock problem — and how this store already solved it

Two jobs must run on a schedule, around the clock:

1. **Social publishing** — posts Almeta schedules in the admin
   should go out when their time comes.
2. **Tracking sync** — every few minutes the store asks Printful
   "has this order shipped?" so customers see tracking numbers
   without anyone checking by hand.

Vercel's own scheduler (**Cron Jobs**) on the Hobby plan can ring
**at most once a day** per job. That would mean scheduled posts
going out up to a day late and tracking arriving in one daily
batch. Pro lifts Vercel's limit to once a minute — but this store
does not depend on it, because the jobs were moved:

**The design that is live today (works on any plan):**

- The two endpoints (web addresses only the system itself calls)
  are `/api/cron/social-publish` and `/api/cron/printful-tracking`
  in the app. Both refuse any caller who does not present the
  **CRON_SECRET** — a private password set in Vercel's environment
  (see the inventory below).
- Inside **Supabase** (the database host), two built-in tools do
  the waking: **pg_cron** is the clock, **pg_net** is the messenger
  that places the call. The jobs are:
  - `social-publish-minutely` — every minute, calls the social
    endpoint.
  - `printful-tracking-10min` — every ten minutes, calls the
    tracking endpoint.
- A Vercel cron entry also remains in the project's `vercel.json`
  file (social publishing, daily at 14:00 UTC) as a harmless
  backstop: if the Supabase clock ever stopped, posts would still
  go out once a day rather than never.

A helper can confirm the jobs exist in Supabase: SQL Editor →
`select jobname, schedule, active from cron.job;` — both rows
should show `active = true`. Recent runs are in
`cron.job_run_details`.

**Practical consequence:** the plan upgrade is *not* urgent for the
clocks. It is urgent for Reason 1 (businesses do not belong on the
free plan) and wise for Reasons 2–5.

---

## Steps: upgrade to Pro

1. Sign in at **vercel.com** with the account that owns this
   project (the project is named **unsaid**).
2. Top-left team menu → **Settings** → **Billing** (wording may
   vary slightly; it is under the team that owns the project, not
   under the project itself).
3. Choose **Pro**, enter the payment card, confirm. The change is
   immediate; nothing about the store restarts or rebuilds.
4. Check: the project dashboard now shows the team as Pro, and the
   usage page shows the monthly credit.
5. If a helper needs access: **Settings → Members → Invite**, with
   their own email. Never share the owner password.

## Steps: attach the real domain (unsaidmemories.com)

The store currently answers on its Vercel addresses
(unsaid-theta.vercel.app and its alias). Attaching the real domain
points her existing name at this store.

1. In Vercel: open the **unsaid** project → **Settings →
   Domains** → type `unsaidmemories.com` → **Add**. Add
   `www.unsaidmemories.com` the same way, and set one of them to
   redirect to the other when Vercel offers the choice (pick the
   bare domain as the main one).
2. Vercel will show that the domain is **not configured yet** and
   will display the exact records to copy: typically an **A
   record** for the bare domain and a **CNAME record** for `www`.
   **Copy the values from that screen, character for character** —
   those values are Vercel's instructions for *this* project; do
   not copy values from any guide (including this one).
   (A "DNS record" is a line in the internet's phone book that says
   where a name points. Her **registrar** — the company the domain
   was bought from, such as GoDaddy, Namecheap, or Google/Squarespace
   Domains — is where those lines are edited.)
3. Sign in at the registrar, open the domain's **DNS** page, and
   add the records Vercel displayed. If old records for the same
   names exist (pointing at her previous website), Vercel's screen
   will say they conflict — replacing them is the point of this
   step; the old site is being retired by this move.
4. Wait. DNS changes spread across the internet in minutes to a
   few hours. Vercel's Domains page flips each domain to **Valid**
   on its own when it sees the records, and issues the security
   certificate automatically (the padlock — "SSL" — needs no
   separate purchase or step).
5. Check: open `https://unsaidmemories.com` in a private/incognito
   browser window. The store should load with a padlock. Then do
   the same for the `www` address and confirm it lands on the same
   store.
6. Tell Stripe nothing about the domain — payments do not depend
   on it. But if the store's public address shown anywhere in the
   admin's Website settings still names the vercel.app address, a
   helper should update it so emails and shares carry the real
   address.

---

## Environment variables — the full inventory

**Environment variables** are the store's private settings kept on
Vercel's side (project → Settings → Environment Variables) rather
than in the code. Some can *also* be typed on the admin's
**Integrations → Connections & Keys** page, which stores them
encrypted in the database; where both exist, the page's saved value
wins — **except Stripe, Resend, and Algolia, whose checkout/search
code reads the environment value only** (each exception is spelled
out in doc 02; a helper must set those in Vercel, not only on the
page).

Never send these values by email or chat. Names and purposes only:

### The foundation (helper-set, environment only)

| Name | What it is |
|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | The database project's public address. |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | The database's public key (safe to be public; the database's own rules guard the data). |
| `SUPABASE_URL` / `SUPABASE_ANON_KEY` | Server-side copies of the same two values, used by parts of the code that ask for them by these names. |
| `SUPABASE_SERVICE_ROLE_KEY` | The database's master key. The server uses it after its own staff checks. **Most sensitive value in this list — never paste it anywhere public.** |
| `SUPABASE_TENANT_ID` (fallback: `UNSAID_TENANT_ID`) | Which store's data this copy of the app serves. Set once; never changes. |
| `INTEGRATIONS_ENCRYPTION_KEY` | The key that locks/unlocks every key saved on the Connections page. If this is lost, saved keys must be re-typed — keep it unchanged. |
| `CRON_SECRET` | The password the Supabase clock presents when it calls the store's scheduled endpoints. Set in Vercel; the matching value lives inside the two Supabase cron jobs. They must match. |
| `DATABASE_URL` / `DIRECT_URL` | Direct database connection addresses, used by maintenance scripts (not by the website itself day-to-day). |
| `NEXT_PUBLIC_APP_URL` / `NEXT_PUBLIC_SITE_URL` / `NEXTAUTH_URL` | The store's own public address, used when the app must name itself (links in emails, redirects). Update these when the custom domain attaches. |

### Service keys (also enterable on Connections & Keys — see doc 02)

`STRIPE_SECRET_KEY`, `STRIPE_PUBLISHABLE_KEY` (plus
`NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY`, an environment-only alias the
checkout reads), `STRIPE_WEBHOOK_SECRET`, `PRINTFUL_API_KEY`,
`PRINTFUL_STORE_ID`, `PRINTFUL_BASE_URL` (the supplier's address;
leave at its default), `GELATO_API_KEY`, `PRODIGI_API_KEY`,
`GOOTEN_RECIPE_ID` (environment only — see doc 02's Gooten note),
`POLLINATIONS_API_KEY`, `ALGOLIA_APP_ID`, `ALGOLIA_SEARCH_API_KEY`,
`ALGOLIA_WRITE_API_KEY`, `ALGOLIA_PRODUCTS_INDEX` (the search
index's name), `RESEND_API_KEY`, `RESEND_FROM_EMAIL` (the address
store emails are sent *from*), `POSTHOG_KEY`, `POSTHOG_HOST`,
`GA4_MEASUREMENT_ID`, `METRICOOL_API_TOKEN`, `METRICOOL_USER_ID`.

### How a helper changes one safely

1. Vercel → project **unsaid** → **Settings → Environment
   Variables**.
2. Edit the value, scoped to **Production**.
3. **Redeploy** (Deployments tab → newest deployment → ⋯ →
   Redeploy) — variables only take effect in a fresh deployment.
4. Verify on the live store (doc 02 gives a concrete check per
   service).

# CRM UNIFICATION — CHECKPOINT 1: FACE VERDICT, SIDEBAR CENSUS, PATTERN CHECK

Branch: build/crm-unify (from origin/main 2d1e7f6). Scope: Checkpoint 1 only —
face resolution with evidence, sidebar census against the owner's tree
(notes/owner-admin-tree.md section 1), and a pattern check of the surviving
shell's chrome against the imported Orders/Accounting pattern (Products
precedent: commit 4440bb3). No page internals were touched; no component was
deleted, changed, or modified. This checkpoint changed NO code — the findings
below are why, item by item, with the evidence the gate can re-check.

## 1. FACE VERDICT

**The surviving CRM face is the NATIVE face: `src/app/admin/crm/**`, framed by
`src/components/admin/CrmShell.tsx`, reached under the FabricShell chrome.**

The imported face — `(portals)` route group, `src/app/(portals)/admin/customers/page.tsx`
rendering `src/components/pawz/CustomersView`, which renders
`src/components/pawz/CustomerDetailsView.tsx` at URL `/admin/customers` — is
the duplicate. It is NOT where the live navigation lands users.

### Evidence (all on origin/main 2d1e7f6, re-greppable)

1. **Nav tree** (`src/lib/admin/nav-tree.ts`, section `id: "crm"`): all six
   children point at native hrefs — `/admin/crm`, `/admin/crm/segments`,
   `/admin/crm/leads`, `/admin/crm/automations`, `/admin/crm/dedupe`,
   `/admin/crm/search`. The tree contains ZERO `/admin/customers` hrefs
   (grep `admin/customers` over nav-tree.ts + FabricShell.tsx: no hits).
2. **Mega menu / flyout** (`src/components/admin/FabricShell.tsx`): module
   cards render from the nav-tree sections and open
   `sectionHref(s) = s.href ?? s.children?.[0]?.href`. The CRM section has no
   section-level `href`, so the CRM card opens its first child: **`/admin/crm`**
   — the native face.
3. **Shell strip suppression** (FabricShell, comment at the strip): the shell's
   section strip is suppressed for CRM precisely because "The CRM module
   carries its section links the same way (components/admin/CrmShell, rendered
   by src/app/admin/crm/layout.tsx)" — the shell itself treats CrmShell as the
   CRM module's navigation.
4. **FabricShell tip map** keys every CRM page tip to `/admin/crm*` hrefs.
5. **Native profile is native**: `/admin/crm/customers/[id]`
   (`src/app/admin/crm/customers/[id]/page.tsx`) is a full server-rendered
   profile built on `src/components/crm/*` (CustomerActions, ProfilePanels,
   TemplateTools) + `src/lib/crm/data` — it does not import anything from
   `components/pawz`.

### CustomerDetailsView reachability

**CustomerDetailsView is NOT reachable from the native face.** Its only
renderer is `CustomersView` (import at CustomersView.tsx:6, render at :954),
whose only page is `(portals)/admin/customers/page.tsx`. The imported face is
reachable only through portals-chrome surfaces and direct URL:

- direct URL `/admin/customers`;
- `(portals)/admin/messages/page.tsx:2322` — an "Open in Customers" link;
- `src/app/api/admin/dashboard/widgets/route.ts:196` — a dashboard widget
  link to `/admin/customers`;
- `GlobalCommandPalette` / `QuickActionModals` `?customer_id=` deep links into
  CustomersView (comments at GlobalCommandPalette.tsx:85,
  QuickActionModals.tsx:1221).

Nothing in `src/app/admin/**`, `src/lib/admin/nav-tree.ts`, or FabricShell
links to `/admin/customers`. Consequence for the checkpoint plan: the de-pet
pass over CustomerDetailsView (CP2) is a pass over the DUPLICATE face's
profile, not the live one — whether that face is retired or re-pointed is a
later decision for the lead/owner; CP1 does not touch it. (Two sibling portals
pages — `(portals)/admin/accounting/customers` and
`(portals)/admin/notifications/customers` — belong to the Accounting and
Notifications modules, not to either CRM face.)

Note: the native profile page's header comment claims "/admin/customers/[id]
redirects here." No `[id]` route exists under `(portals)/admin/customers/`
(only `page.tsx`) and no redirect for it exists in next.config — the claim is
aspirational; the portals face's profile is the `?customer_id=` deep link
inside CustomersView itself.

## 2. SIDEBAR CENSUS — before = after (already exact; no change made)

Owner's tree, section 1, top-level children, mapped to routes:

| Tree child | Route | In CrmShell sidebar |
|---|---|---|
| 1.2 Customers | `/admin/crm` (list + `/admin/crm/customers/[id]` profile beneath it) | YES — "Customers" |
| 1.6 Customer Segments | `/admin/crm/segments` (+ `/[id]`) | YES — "Customer Segments" |
| 1.7 Leads | `/admin/crm/leads` | YES — "Leads" |
| 1.9 Automations | `/admin/crm/automations` | YES — "Automations" |
| 1.10 Customer Data Management | `/admin/crm/dedupe` | YES — "Customer Data Management" |
| 1.11 Global Search | `/admin/crm/search` | YES — "Global Search" |
| 1.3 Customer Profile | `/admin/crm/customers/[id]` — real route, a DETAIL page | Not a sidebar item — reached from the Customers list; the "Customers" item prefix-covers it (longest-match active rule in CrmShell). A sidebar link would need a customer id; listing it would fake a landing page. |
| 1.12 Shared CRM Actions | No page exists | Not a sidebar item — these are in-page actions (Send Message, Take Payment, Create Invoice, …) rendered by `components/crm/CustomerActions` on the list/profile. GAP (by design of the tree: actions, not a page). |

Sidebar BEFORE (CrmShell NAV, tree order): Customers · Customer Segments ·
Leads · Automations · Customer Data Management · Global Search.
Sidebar AFTER: **identical** — same six items, same labels, same hrefs, same
order. The sidebar already enumerates exactly the tree's CRM children that
have real pages, contains no other module's pages, and invents no routes.
Changing it would have broken the checkpoint's own rule, so none was made.

### Real route that is NOT a tree top-level child

- `/admin/crm/templates` (Message Templates) — a real page, framed by
  CrmShell and prefix-covered by "Customers". In the owner's tree, Templates
  live under 1.3 Customer Profile → Communication, not as a top-level CRM
  child, so it was NOT added to the sidebar (the tree governs). It is
  reachable in the UI only by direct URL today — no page links to it
  (grep: only its own channel chips and the `/api/admin/crm/templates`
  fetches in ProfilePanels/TemplateTools). Flagged for the lead: either the
  profile's Communication tab should link it, or the tree gains a child —
  owner's-tree question, not a CP1 fix.

## 3. PATTERN CHECK — shell chrome vs Orders/Accounting (Products precedent)

`crm-shell.css` was diffed rule-for-rule against `orders-shell.css` (the
Accounting-pattern frame) and `products-shell.css` (4440bb3), class names
normalized:

- **Identical to Orders**: `.crmsh-shell` flex row, gap 24px; sidebar 220px
  white card, 1px `var(--line)` border, radius 12px, padding 16px 10px,
  sticky top 88px; side-title Space Grotesk 700 15px ink; items block,
  7px 10px padding, radius 8px, `color: var(--ink)` in EVERY state (readable-
  text law: inactive labels full ink, never faded); hover + active shown by
  `#f2efff` tint, active adds weight 700; body `flex: 1; min-width: 0`;
  sticky page-head mechanics (top -26px, margin-top -38px, padding-top 38px,
  literal `#f7f7fa` background so tab frames stay opaque); 900px column
  collapse; print hides the sidebar. One bar: CrmShell adds no page-level bar;
  the pages' own `.crm-head` is the only title bar and the frame only makes
  it sticky — no duplicated chrome.
- **Variance 1 (deliberate, documented in the CSS)**: sticky-head cushion is
  padding-bottom 9px / margin-bottom 9px vs Orders' 12px / 12px. Each frame
  preserves its own pages' original in-flow cushion (Orders pages: 24px,
  CRM pages: 18px) so no page's layout shifts when framed. Same convention,
  different constant — left as-is; forcing 12/12 would move every CRM page's
  content, which is page-internals work (CP3), not shell alignment.
- **Variance 2 (Products-only, correctly absent here)**: ProductsShell's CSS
  re-scopes the (portals) design tokens (`--primary: #7258e8`, etc.) onto
  `.prd-shell` because Products pages are (portals)-style pages using
  Tailwind token utilities. Orders does NOT re-scope, and neither does CRM:
  CRM pages carry their own token scope (`.crm-root` in
  `src/app/admin/crm/crm.css`, `--crm-accent: #7258e8` — already the pattern
  purple). Adding a re-scope to `.crmsh-shell` would be a no-op at best and
  an unrequested cascade change at worst.
- **Table header band**: page-level, lives in `crm.css` (`.crm-*` table
  styles), not in the shell. Per the checkpoint plan that is CP3
  (page-level restyle); CP1 makes no claim on it and changed nothing there.

**Conclusion**: the surviving shell's chrome already sits on the
Orders/Accounting pattern at layout level. There was nothing to restyle
without inventing work or touching page internals/components, both of which
the checkpoint forbids.

## 4. WHAT CP1 DID NOT DO (by design / for later checkpoints)

- No code changes at all in this checkpoint; docs only (this file). No build
  was run — the task's rule is build only when code beyond docs changed.
- De-pet: not started. The pet vocabulary sits in page internals
  (CustomerDetailsView on the duplicate face; the native tree labels
  "Appointments" etc. inside pages) — CP2, and CP2's target face depends on
  the lead's ruling on the duplicate face (§1).
- The duplicate `(portals)` face was not removed, re-pointed, or hidden —
  retiring a face is not a CP1 action and would delete reachable surfaces.
- `/admin/crm/templates` discoverability (§2) — flagged, not fixed.

# FIX-1 — Remove POS/pet/grooming/appointment nav entries + rebrand All About Pawz → UnSaid Memories

## Task scope

The user (owner directive): *"This is e-commerce. There is no point of sale.
All pet/grooming/POS references must be changed to e-commerce or dropped
completely."*

Goal: Remove POS, appointment, grooming, pet, and vet entries from admin
navigation SURFACES (sidebar/header/quick-action palette/portal pillar
maps) — WITHOUT deleting any files or components (the no-delete rule).
Components stay on disk, just unrouted/unshown.

## Files edited

1. `src/lib/admin/portal-nav.ts`
   - Removed `'POS'` from the `AdminPillar` type union.
   - Removed `pets`, `appointments`, `grooming-records`, `calendar`,
     `pos`, `schedule` keys from `SECTION_MODULE`. `staff` remapped to
     `'crm'` (still shown in the admin CRM sidebar).
   - Removed `POS: ['payments']` and `appointments` / `staff_groomer_management`
     entries from CRM's module list in `PILLAR_MODULES`.

2. `src/lib/admin/modules.ts`
   - Removed `"appointments"` and `"staff_groomer_management"` from the
     `ModuleCode` union, the `MODULE_CODES` runtime array, and the
     `MODULE_LABELS` record.
   - Cleaned the AAPAWZ references in the file-header comment to UnSaid
     Memories.

3. `src/components/pawz/Sidebar.tsx`
   - Admin ORDERS: `Orders & POS` → `Orders`.
   - Admin ACCOUNTING: `Payments & Register` → `Payments`.
   - Removed the entire `POS` category block (Cloud Register + Subscriptions).
   - Customer portal subtitle: `Pet Parent Portal` → `Customer Portal`.
   - Employee Portal (groomer variant): removed `appointments` (Assigned
     Appointments), `grooming-records` (Handling Notes), `pets` (Style Records).
   - CUSTOMER_NAV: removed the `Book a New Appointment` pinned row, the
     entire `My Appointments` block (Grooming/Vet Appointments), the
     entire `My Pet Health` block (Records/Prescriptions/Vet/Insurance/
     Telemedicine/Book a Vet Visit/Vet Directory/Symptom Triage/Health
     File Cabinet), and `My Pets` + `Pet Gallery` from `My Profile`.

4. `src/components/pawz/Header.tsx`
   - `getPillarFromSection`: removed the `case 'pos': case 'subscriptions':
     return 'POS';` branch (and the `pets`/`appointments`/`grooming-records`/
     `calendar`/`schedule` cases in the CRM branch).
   - `subRoutesByPillar`: removed `Pets & Patients`, `Appointments`,
     `Grooming Records`, `Calendar`, `Shifts` from CRM; relabeled
     `Orders & POS` → `Orders`; removed the entire `POS` pillar block
     (`Register`, `Subscriptions`).
   - `pillarDefaultSection` and the `pillars` array: removed `POS`.
   - Removed the `Groomer` switcher button in the signed-out branch.
   - Sheet header: `ALL ABOUT PAWZ` → `UNSAID MEMORIES`; description
     dropped the "book a groom" phrasing; removed the BOOK APPOINTMENT
     pinned link from the drawer header.
   - `booking@aapawz.com` → `hello@unsaidmemories.com`.
   - Cleaned the customer/groomer/seller comment text and the "salon's"
     references in the site-nav drawer comment.

5. `src/config/quickActionRegistry.ts`
   - Removed CRM: `crm-new-appointment`, `crm-add-pet`, and the `pet_id`
     field from `crm-intake-form`.
   - Removed Customer: `cust-book-next`, `cust-rebooking-link`,
     `cust-grooming-history`.
   - Removed all 14 appointment quick actions (`apt-check-in` …
     `apt-create-invoice`).
   - Removed the customer-portal `cp-schedule` (Schedule Appointment).
   - Removed cash-register actions: `accts-register-open`,
     `accts-register-close`, `accts-register-x-report`,
     `accts-register-z-report`, `accts-register-refunds`,
     `accts-register-credits`.
   - Removed settings booking actions: `set-toggle-booking`,
     `set-edit-hours`, `set-add-blackout`, `set-edit-deposit-settings`,
     `set-edit-cancellation-policy`, `set-edit-no-show-penalty`.
   - Removed analytics: `rpt-commission` (Groomer Commission Report),
     `analytics-view-bookings-funnel`, `analytics-view-groomer-performance`,
     `analytics-run-appointment-report`.
   - Removed system automations: `sys-run-appt-reminders`,
     `sys-run-rebooking`.
   - Removed `appointment: 'Appointment'` from `DOMAIN_LABELS`.
   - Removed `appointment_id` field from `accts-collect-deposit` payload.
   - Removed the `appointments` / `staff_groomer_management` options from
     the `set-edit-role` module_code select list.
   - Removed pet-specific surcharge options: `senior_pet`, `aggressive_pet`,
     `severe_matting`, `de_shedding`, `flea_treatment`.
   - Rebrand placeholders: `All About Pawz – Midtown` → `UnSaid Memories`;
     role placeholder `groomer` → `staff` (both `set-add-user` and
     `staff-add-member`); `Full Groom` → `Custom Design`;
     `Salon Phone Number` → `Store Phone`;
     `20% Off All Grooming!` → `20% Off Your First Order!`.
   - Updated the `requiresPayload` doc comment example from
     `sys-run-rebooking` to `sys-run-winback`.

6. `src/components/site/AuthExperience.tsx`
   - All visible "All About Pawz" strings → "UnSaid Memories"
     (logo alt, eyebrow, h1 "pet life needs" → "shopping life needs",
     body copy "book care" dropped, promises "Pet-first/One Pawz account"
     → "Customer-first/One account", back link, mobile logo, form intro,
     sign-in CTA, signup kicker, legal notes ×2).
   - Left `/AaPAWZFOOGTERLOGOTRANAPARENT.png` (public asset filename)
     and the `aapawz-login.html` / `aapawz-create-account.html` comment
     (factual references to source HTML mockup files) untouched.

7. `src/components/analytics-loader.tsx`
   - Comment: `adapted from All About Pawz` → `UnSaid Memories analytics`.

8. `src/components/admin/AnalyticsDashboard.tsx`
   - Comment: `the AAPawZ salon report runner AnalyticsView (bookings,
     groomers, no-shows: concepts that do not exist in Unsaid)` →
     `the analytics report runner AnalyticsView (concepts that do not
     exist in Unsaid)`.

## Type-safety notes

- The `'POS'` literal was removed from `AdminPillar`. Only Header.tsx and
  portal-nav.ts import `AdminPillar`; both were updated to drop the POS
  pillar entries.
- The `'appointments'` and `'staff_groomer_management'` literals were
  removed from the `ModuleCode` union. Other files that import
  `ModuleCode` (`gate.ts`, `franchise-access.ts`, `nav-tree.ts`,
  `FabricShell.tsx`, `AdminSidebar.tsx`, `StaffWidgets.tsx`) only use
  it as a type annotation or cast target — they don't reference the
  specific removed literals as `ModuleCode` values, so they still type-check.
  Files that hold the literal strings `"appointments"` / `"staff_groomer_management"`
  in plain string arrays (`module-grant-sync.ts`, `roles.ts`,
  `permissions/route.ts`, `_provision.ts`) do not type them as `ModuleCode`
  (`as const` or `string[]`), so they remain valid.
- The `'appointment'` literal was kept in the `QuickActionDomain` union
  type (no items use it now, but the type is imported by other surfaces).

## Lint result

`bun run lint` runs to completion; no NEW errors introduced in any of
the 8 edited files. Pre-existing errors elsewhere (require()-style
imports in generated files, react-hooks/rules-of-hooks in konva/table
components, etc.) are unchanged and out of scope.

## Dev server

`bun run dev` log shows the home / shop / checkout / login / signup
pages all still serve 200 — none of the edited files break the public
storefront.

## What was NOT done

- No files deleted. The no-delete rule was honored: every component,
  page, route, and API for the pet/grooming/POS/appointment features
  still exists on disk; only the nav entries and quick actions that
  surface them were removed.
- No TypeScript interfaces removed. The `onSwitchToGroomer` prop stays
  on the `HeaderProps` interface (callers may still pass it; the
  Header just no longer renders a button for it).
- The Register-shortcut actions `reg-print-receipts`, `reg-refunds`,
  `reg-credits`, `reg-discounts`, `reg-gift-card`, `reg-coupons`
  were left in place — they're general e-commerce operations
  (printing receipts, refunds, discounts, gift cards, coupons) and
  were not in the user's explicit removal list.

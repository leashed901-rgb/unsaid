# FIX-2 — Clean settings/types/auth/capabilities: remove pet/grooming/vet/POS/appointment references

Task ID: **FIX-2**
Agent: main
Scope: clean the 7 listed files only. **DO NOT** touch any other file.

## Files edited

### 1. `src/lib/settings-types.ts`
- `DEFAULT_SETTINGS.org_business_name`: `"All About Pawz"` → `"UnSaid Memories"`
- `DEFAULT_SETTINGS.org_tagline`: `"Luxury pet grooming with love and care."` → `"Thoughtful things for the people who matter"`
- `DEFAULT_SETTINGS.org_email`: `"info@allaboutpawz.com"` → `"hello@unsaidmemories.com"`
- `DEFAULT_SETTINGS.org_website`: `"https://www.allaboutpawz.com"` → `"https://unsaidmemories.com"`
- `DEFAULT_SETTINGS.org_address`, `org_phone`, `org_tax_ein`: cleared to `""` (the legacy Memphis/salon address is no longer the storefront's)
- `DEFAULT_SETTINGS.portal_custom_domain`: `"booking.allaboutpawz.com"` → `""`
- `DEFAULT_SETTINGS.social_instagram_handle`, `social_facebook_page`, `social_yelp_url`, `social_google_business_id`: cleared (legacy salon handles)
- `DEFAULT_SETTINGS.stripe_account_id`: `"acct_1Oz8x..."` → `""`; `stripe_connection_status` → `"NOT_CONNECTED"`; `payment_enable_tips` / `payment_allow_split_payments` → `false` (legacy grooming/salon flow defaults)
- Removed all 13 `booking_*` defaults from `DEFAULT_SETTINGS` (kept the keys on the `SystemSettings` interface for backward-compat with stored settings rows; added a comment explaining why).

### 2. `src/lib/types.ts`
- `UserRole`: `'admin' | 'groomer' | 'customer' | 'seller' | 'vet' | 'pharmacy'` → `'admin' | 'customer' | 'seller'` (with a comment explaining the legacy values were dropped when the platform moved off pet/grooming).
- Verified safe: no other file constructs `AuthUser.role` with `groomer`/`vet`/`pharmacy` against the UserRole type. All four call sites (`StaffView.tsx`, `_provision.ts`, `email/templates/index.ts:613`, `impersonation.ts:339`) use either inferred `string` types or their own local role unions — none are constrained by UserRole.
- `DawgNavSection` union: **LEFT AS-IS**. The legacy `"pets" | "appointments" | "grooming-records"` values are still members because removing them would break ~10 files (`Header.tsx` SubRouteItem.id, `Sidebar.tsx` nav items, `_shared/ModuleNav.tsx`, `DashboardView.tsx`, `OtherSettingsTabs.tsx`, `QuickActionModals.tsx`, `pawz-store.ts`, `sellers/team.ts`, `sellers/api-context.ts`, `portal-nav.ts`). Per the task's "Rules" section — *if removing it would cause compile errors in other files, leave it in place and note it for later cleanup* — added a NOTE comment in the file header explaining the deferral.
- Dead types `AppointmentStatus`, `AppointmentItem`, `GroomingRecord`, `PetRecord`, `CustomerPetDetail`, `CustomerAppointmentItem`, `GroomerAppointmentItem` left in place (per task: "DO NOT delete these types … they're dead code that will be cleaned up later").

### 3. `src/lib/pawz-auth.ts`
- `SESSION_COOKIE_NAME = "pawz_session"`: kept as-is (renaming breaks active sessions, per task).
- `PortalRole` union: **LEFT AS-IS**. Removing `"groomer" | "vet" | "pharmacy"` would break `lib/admin/impersonation.ts:222-223`, where `ImpersonationIdentity.role` is a local union `"admin" | "groomer" | "customer" | "seller" | "vet"` and is assigned into `IdentityGrant.role: PortalRole` (and `ResolvedPortalUser.role: PortalRole`) in `app/api/admin/impersonation/enter/route.ts:135-166`. Narrowing PortalRole without also narrowing that local type and the enter-route construction would fail TypeScript compilation. Added an "E-COMMERCE CLEANUP (deferred)" comment block explaining this.
- `ResolvedPortalUser.scope` union: **LEFT AS-IS** (same reason — `out.identity.scope` from the local ImpersonationIdentity type can be `"vet"`, which would not be assignable to a narrowed scope union).
- `GRANT_DOOR_META`: removed `vet` and `pharmacy` entries (the `/vet/dashboard` and `/vet/pharmacy` doors). The map is `Record<string, ...>`, so removing keys is safe — `doorsForUser` / `isGrantDoorScope` gracefully skip scopes whose meta was dropped.
- Header comment: rebranded "UNSAID ADAPTER … AAPawZ's lib/pawz-auth.ts" → "UnSaid Memories auth adapter … legacy lib/pawz-auth.ts". Same for the inline comments throughout the file ("AAPawZ implementation" → "legacy implementation", "Unsaid" → "UnSaid Memories", etc.). The `pawz_session` cookie name stays.

### 4. `src/lib/capabilities/roles.ts`
- `ROLE_VOCABULARY`: removed `"salon admin"`, `"salon operator"`, `"groomer"`, `"vet"` (kept `"pharmacy"`, `"platform admin"`, `"accountant"`, `"customer"`, `"learner"`, `"seller"`, `"affiliate"`, `"advertiser"`).
- `ROLE_CAPABILITIES` map: removed the `"salon admin"`, `"salon operator"`, `groomer`, and `vet` keys (the map is `Record<DefinedRole, …>` so the type now has exactly the surviving 8 keys).
- `ALL_CAPABILITY_CODES`: removed `"pet.amend"`, `"pet.draft"`, `"pet.inspect"` (line ~71).
- `SALON_CAPABILITIES`: kept the array as dead code (no other code imports it now), but removed `pet.amend`, `pet.draft`, `pet.inspect` from it. Comment updated to mark it as DEAD CODE.
- `customer` role capabilities: removed `pet.amend`, `pet.draft`, `pet.inspect`.
- `MODULE_CAPABILITIES`: removed the `appointments` key (commitment.* module bundle), removed `pet.*` from the `customers` module bundle, removed the `staff_groomer_management` key, removed `pet.*` from the `vet` module bundle.
- Header comment block: rebranded — removed the SALON-ADMIN == SALON-OPERATOR paragraph, updated the role vocabulary list, and added an "E-COMMERCE CLEANUP" paragraph noting that `definedRolesForWord` in `guards.ts` still pushes these role strings at runtime (so actor.roles may still contain `"salon admin"` etc.); `capabilitiesForRole` now returns `[]` for those role strings since they are no longer keys in ROLE_CAPABILITIES. A follow-up will collapse `definedRolesForWord` onto the e-commerce vocabulary.
- `SECTION_CAPABILITIES`: **LEFT AS-IS**. The `pets: ["pet.inspect"]` and `grooming-records: ["fulfillment.inspect"]` entries reference dead capability codes now, but `SECTION_CAPABILITIES` is a `Record<string, readonly string[]>` so dead references are harmless strings — TS compiles fine. The task's explicit line list (~71, ~111, ~145, ~155, ~183) did not include SECTION_CAPABILITIES.

### 5. `src/lib/email/templates/accounts.ts`
- `customerWelcomeHtml`: preheader → "Welcome to UnSaid Memories — your account is ready."; body → "your orders, designs, and account history"; replaced "Add your pup's details / Breed, size, quirks, and vaccination records" step with a single "Shop the collection" step; reason line rebranded.
- `signupConfirmationHtml`: preheader and body rebranded; "your pets, appointments, orders, and grooming history" → "your orders and account history"; "support@aapawz.com" → "hello@unsaidmemories.com".
- `newAccountCreatedHtml`: preheader and body rebranded; "the salon team" → "the UnSaid Memories team"; "Contact the salon at ${BRAND.phone}" → "Contact us at ${BRAND.email}".
- `teamMemberInviteHtml`: preheader and body rebranded; "the salon has" → "the team has"; "schedule, clients" → "orders, catalog".
- `welcomeBackHtml`: "started a new booking" → "started a new order"; "Your dogs, preferences, and grooming history" → "Your preferences and account history"; "Your saved pets and preferences make booking" → "Your saved preferences make checkout".
- `newDeviceLoginHtml`: preheader and body rebranded; "Tell the salon … Call ${BRAND.phone}" → "Contact us … Email ${BRAND.email}".

### 6. `src/lib/email/templates/support.ts`
- All "All About Pawz" reason lines → "UnSaid Memories" (5 sites).
- `SAMPLE_SUPPORT_MAIL.subject`: `"Question about my grooming appointment"` → `"Question about my order"`.
- `SAMPLE_SUPPORT_MAIL.replyText`: `"we've moved your appointment to Saturday at 10am"` → `"we've shipped the replacement and it'll arrive Saturday"`.
- `contactReceivedHtml`: "Thanks for reaching out to All About Pawz" → "Thanks for reaching out to UnSaid Memories"; "a pet in distress, a same-day appointment — please call the salon" → "an urgent order issue — please contact us"; "quote it if you call or write in" → "quote it if you write in".
- `feedbackReceivedHtml`: reason rebranded.

### 7. `src/lib/customer-notifications.ts`
- Removed template-meta entries for all appointment/pet/booking templates:
  `booking_request`, `booking_confirmed`, `precheckin_received`, `appointment_reminder`, `appointment_pickup_ready`, `appointment_canceled`, `appointment_rescheduled`, `abandoned_booking`, `salon_message`, `rebooking_reminder`, `vaccine_reminder`, `pet_birthday`, `winback_offer`.
  (Pre-existing automation-executor.ts code still fires some of these template ids; `recordCustomerNotification` simply early-returns when the id is no longer in `TEMPLATE_META` — graceful.)
- Kept: `payment_confirmation`, `order_*`, `subscription_*`, `customer_welcome`, `new_account_created`, `welcome_back`, `login_new_device`, `enrollment_welcome`, `class_reminder`, `completion_congratulations`, `unsigned_doc_reminder`.
- Rebranded body strings on kept entries:
  - `customer_welcome`: "Welcome to All About Pawz! Your pets, appointments and orders live here." → "Welcome to UnSaid Memories! Your orders and account history live here."
  - `new_account_created`: "set up by the salon" → "set up by our team".
  - `login_new_device`: "Not you? Call the salon." → "Not you? Contact us."
  - `subscription_billing_notice` / `membership_active` / `subscription_plan_changed`: dropped "Bath Club" / "PAWfection Bath Club" branding (just "Your membership …").
- `NotificationType` union: **LEFT AS-IS** (still includes `"appointment"`). `notification-bell.tsx` declares its own local copy of the union with `"appointment"` for icon grouping, and existing `customer_notifications` rows may still carry `type='appointment'` from before the cleanup — narrowing here would be churn for no behavior win. The TEMPLATE_META map is the contract; the union is just an icon grouping.
- File header comment: rebranded "salon sends" → "storefront sends", "Salon-internal alerts" → "Internal alerts"; added an "E-COMMERCE CLEANUP" paragraph listing the dropped template ids.
- `recordCustomerNotification` comment: example subject updated from "Booking confirmed — Bella's Bath & Haircut on Saturday" to "Order shipped — your candles are on the way".

## Decisions / deferrals

The task's per-file instructions and the "Rules" section are in tension on a few points — the Rules section says *if removing it would cause compile errors in other files, leave it in place and note it for later cleanup*. I followed the Rules section as the safer, authoritative rule. The deferred items:

1. **`DawgNavSection` "pets" | "appointments" | "grooming-records"** — kept in the union. Removing would break `Header.tsx`, `Sidebar.tsx`, `_shared/ModuleNav.tsx`, `DashboardView.tsx`, `OtherSettingsTabs.tsx`, `QuickActionModals.tsx`, `pawz-store.ts`, `sellers/team.ts`, `sellers/api-context.ts` (all use these as strict `DawgNavSection` ids in typed arrays). NOTE comment in `types.ts` header explains the deferral.
2. **`PortalRole` "groomer" | "vet" | "pharmacy"** — kept in the union. Removing would break `lib/admin/impersonation.ts:222-223` (its local `ImpersonationIdentity.role`/`.scope` unions include those values and are assigned into `IdentityGrant`/`ResolvedPortalUser`). NOTE comment in `pawz-auth.ts` above the PortalRole declaration explains the deferral.
3. **`ResolvedPortalUser.scope` "vet" | "pharmacy"** — kept in the union (same reason as #2).
4. **`SECTION_CAPABILITIES.pets: ["pet.inspect"]`** — kept as a dead reference (string array, no TS error). The `pet.inspect` code is no longer in `ALL_CAPABILITY_CODES` and no surviving role holds it, so the section will silently deny team members via that capability — which matches the e-commerce cleanup goal (no `pets` admin section is reachable in e-commerce anyway).
5. **`lib/capabilities/guards.ts` `definedRolesForWord`** — still pushes `"salon admin"` / `"salon operator"` / `"groomer"` / `"vet"` strings at runtime. Those roles no longer have capability sets, so `capabilitiesForRole("groomer")` returns `[]`. A follow-up should collapse the role-word mapping onto the 8-role e-commerce vocabulary; this file's role set is the contract, not that mapping.

## Verification
- `bun run lint 2>&1 | grep -E 'src/lib/(settings-types|types\.ts|pawz-auth|capabilities/roles|email/templates/(accounts|support)|customer-notifications)'`: no matches (no lint errors in any edited file).
- `bunx tsc --noEmit 2>&1 | grep -v '.next/dev/types'`: no output (only 3 pre-existing errors in the auto-generated `.next/dev/types/validator.ts`, unrelated to this task).
- Dev server: running, 200s on `/`, `/shop`, `/checkout`, `/cart`, `/login`, `/signup` per `dev.log`.

## Commit
`Clean settings/types/auth/capabilities: remove pet/grooming/vet/POS/appointment references` → pushed to `origin/main`.

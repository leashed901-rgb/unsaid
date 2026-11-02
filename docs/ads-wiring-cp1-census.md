# Ads portal wiring — CP1 census (Muse's own greps on main, 2026-11-02)

## Verified state
- (adportal) pages: 313 page.tsx. Pages importing the ads data layer
  (@/lib/ads-server, @/lib/ads/*, components/ads/ads-data): **0**.
  Pages containing any fetch( or /api/ reference: **0**. Sunny's claim
  verifies exactly: every portal page renders hardcoded data.
- Named hardcoded examples (from Sunny, consistent with the census):
  campaigns list ("Summer Launch 2026", "Brand Awareness Push"),
  billing ("$4,320 balance", "Visa ....4242").

## The API layer that already exists (the wiring targets)
- Advertiser-facing: /api/ads/{account, analytics, audiences,
  audiences/[id], automations, billing/charge,
  billing/payment-methods (+[id], [id]/default), billing/setup-intent, ...}
- Admin-facing: /api/admin/ads/{advertisers (+[id]), campaigns (+[id]),
  creatives (+[id]), house, overview, placements, rate-cards,
  review-queue}
- Data layer on disk: src/lib/ads-server.ts, src/lib/ads/{admin,
  advertiser, serve-core}.ts, src/components/ads/ads-data.ts (the shared
  layer the pages ignore).

## Build shape (checkpointed by portal section)
campaigns (47) -> analytics (37) -> creatives (26) -> account (24) ->
audiences (17) -> billing (15) -> settings (15) -> dashboard (12) ->
the rest. Per page: replace the hardcoded dataset with the section's
/api/ads endpoint via the shared layer; keep every component and layout
as mocked (preservation law); honest-empty states when the API returns
no rows (the business tables hold 3 advertisers / 1 campaign /
1 rate card — most pages will render truthfully empty, which is the
correct wired state, not a defect).

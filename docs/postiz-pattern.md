# Postiz pattern — how native social integrations work, and what Unsaid copies

Research date: 2026-10-29. Sources: Postiz public docs/blog (postiz.com), the
gitroomhq/postiz-app repository structure as indexed by DeepWiki, Postiz
public API documentation summaries, and Railway/self-hosting guides.
Metricool used as the secondary reference (and is literally the incumbent
in Unsaid's schema — `social_accounts.metricool_brand_id`,
`social_posts.metricool_post_id`).

## 1. The core idea

Postiz is "a calendar with a queue behind it". A **channel** is one
connected social account. The user never hands Postiz a password: each
channel is authorized **once, via the network's own OAuth flow**, and from
then on Postiz acts with the stored token. Everything else — composing,
scheduling, publishing — is built on top of that one primitive.

## 2. How a user connects their own account (the OAuth pattern)

1. **The operator registers a developer app on each network** (X developer
   portal, Meta for Developers, LinkedIn Developers, TikTok, Google for
   YouTube, Pinterest, …) and puts that app's client id/secret in the
   server configuration (Postiz: environment variables such as
   `TWITTER_CLIENT_ID` / `TWITTER_CLIENT_SECRET`; redirect URI registered
   as `<app>/api/auth/callback/<provider>`). This is *the app's* OAuth
   client — one per network, not per user.
2. In the UI the user opens **Settings → Providers / Integrations** and
   clicks **Connect** on a network.
3. The backend **provider class** for that network builds an authorization
   URL: provider authorize endpoint + client id + redirect URI + the
   network's **scopes** + a `state` value. The user is redirected to the
   network, signs in *on the network's own pages*, and approves the
   scopes (e.g. LinkedIn `openid profile w_member_social`, TikTok
   `user.info.basic,video.publish`, X `tweet.read tweet.write users.read
   offline.access`).
4. The network redirects back to the callback with `code` + `state`. The
   backend verifies `state`, exchanges the code at the network's token
   endpoint (server-side, with the client secret), and receives an
   **access token + refresh token + expiry**.
5. The backend immediately calls the network's "me" endpoint to learn
   **who** was connected (account id, handle/name, avatar) and stores an
   **Integration record**: organization/user owner, provider identifier,
   external account id, profile name/picture, access token, refresh
   token, expiry. Tokens live only in the server database — never in the
   browser, never returned by list APIs.
6. Disconnect = delete/revoke the Integration record. Reconnect repeats
   the flow and upserts by (owner, provider, external account id).

## 3. The provider plugin contract (why it scales to 30+ networks)

Every network is one class implementing a shared abstract contract
(`social.abstract.ts` in postiz-app, registry in `IntegrationManager` /
`socialIntegrationList`):

- `identifier` — stable string key (`x`, `linkedin`, `tiktok`, …) used
  for registry lookup and stored on the Integration record.
- `scopes` — the OAuth scopes that network needs.
- `generateAuthUrl` / `authenticate` — build the authorize URL; exchange
  the callback code for tokens and return the connected profile.
- `refreshToken` — exchange a refresh token for a fresh access token at
  the network's token endpoint.
- `checkValidity` — server-side validation of media/settings against the
  network's rules *before* a post is attempted.
- Error taxonomy — provider errors are mapped to typed failures:
  **refresh-token** (token expired → run `refreshToken` and retry),
  **bad-body** (platform rejected the payload → fail the post with the
  platform's message), auth failures (mark the channel as needing
  reconnect).
- `maxConcurrentJob` — per-network concurrency cap for the publisher.

Adding a network = adding one provider class + registering it + setting
its OAuth app credentials. Nothing else in the system changes.

## 4. Scheduling and publishing (the headless engine)

- A **Post** holds content (text, media), a `publishDate`, a status
  (draft / scheduled / published / failed), and one child row **per
  targeted integration** carrying that channel's own settings and its
  own publish result — one post can fan out to many channels and fail on
  one while succeeding on another.
- Posts are created with `type: "now"` (publish immediately) or
  `type: "schedule"` (publish at `publishDate`) — the same call either
  way, including via the public REST API (`POST /public/v1/posts`,
  integrations listed via `GET /public/v1/integrations`).
- A **background workflow engine** (Temporal in current Postiz; a
  Redis-backed queue in earlier versions) wakes at each post's
  `publishDate`, loads the integration's token, refreshes it first if
  expired (a `RefreshToken` failure during publish triggers the refresh
  path and one retry), then calls the network's publish endpoint and
  records the external post id / URL or the mapped error.
- The **calendar is the source of truth UI**: month view of scheduled
  posts, drag a post to a new slot to reschedule, queue of upcoming
  posts, per-post status visible on the calendar itself. Review/approve
  flows sit on top (a scheduled post can be cancelled before its time).

## 5. What this means headless (Vercel)

Nothing in the pattern needs a long-lived server: the OAuth callback is
a route handler, token storage is a database row, and the "worker" is a
**scheduled invocation** — on Vercel, a Cron Job hitting a dispatcher
route every few minutes that publishes due posts (exactly the pattern
AAPAWZ already uses for its CRON_SECRET-gated cron routes). The only
long-lived things are the database and the registered OAuth apps.

## 6. Metricool (secondary reference)

Metricool organizes connections per **brand**: connect each network's
account once per brand, then plan from the brand's **planner calendar**
(best-time hints, drag-and-drop rescheduling, per-network preview).
Unsaid's existing tables were designed against Metricool
(`metricool_brand_id`, `metricool_post_id`) — the build keeps those
columns for compatibility but implements the **native** Postiz pattern,
so no Metricool subscription sits between Unsaid and the networks.

## 7. What Unsaid implements from this (build/integrations)

- Provider registry in `src/lib/integrations/providers.ts` — one entry
  per network with authorize/token/profile endpoints, scopes, and its
  OAuth app credential keys (env first, then the `integration_secrets`
  store, which is Unsaid's Settings → Providers equivalent).
- OAuth connect/callback routes under
  `/api/admin/integrations/social/{connect,callback}/[network]` —
  state cookie, server-side code exchange, profile fetch, account
  upsert into `social_accounts` with tokens encrypted at rest
  (AES-256-GCM, server-only key) in new token columns added by
  migration.
- Posts in `social_posts` + per-network fan-out rows in
  `social_post_networks` (the Postiz post/integration split), statuses
  draft → scheduled → publishing → published / failed, `approved_by`
  used for the review step.
- Dispatcher at `/api/cron/social-publish` (CRON_SECRET-gated, Vercel
  Cron) that publishes due posts, refreshes expired tokens first, and
  records per-network results — Postiz's workflow engine, headless.
- Calendar at `/admin/integrations/calendar` (month + week + queue,
  drag to reschedule) and a share composer at
  `/admin/integrations/share/[productId]` ("share now" = type now,
  "schedule" = type schedule) driven from published products.
- Honest configuration states: a network whose OAuth app credentials
  are not yet registered shows **Not configured** with the exact env /
  settings keys it needs — the connect flow is fully built and activates
  the moment the credentials exist.

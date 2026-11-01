# Getting Your Own Keys — a step-by-step guide for Almeta

**What this is.** Your store talks to a handful of outside services —
Stripe takes payments, the printing companies make and ship your
products, and the social networks publish your posts. Each service
gives you a private "key" (a long password for computers). This guide
walks you through getting your own keys, one service at a time, and
pasting each one into your store.

**Where keys go.** In your admin, open **Integrations → Connections
& Keys**. Every service there has its own box. Paste the key, press
**Save**, done — the store starts using it right away. Your keys are
stored locked (encrypted), and the page never shows them again — it
only shows the last four characters so you can tell which key is in.

**A promise about the steps below.** None of these need a programmer.
Each one is: sign in → find the key → copy → paste → Save. If a site
asks you to "create an app," that's normal — it's just the name they
give your connection. Take your time; you can do one service a day.

---

## 1. Stripe (payments) — do this one first

1. Go to **stripe.com** and sign in (or create your account and
   finish their business questions — they ask every shop this).
2. Click **Developers** (top right), then **API keys**.
3. Copy the **Publishable key** (starts `pk_`) → paste it into the
   Stripe "Publishable key" box on Connections & Keys → Save.
4. Click **Reveal** next to the **Secret key** (starts `sk_`) → copy →
   paste into the "Secret key" box → Save.
5. Still in Developers, click **Webhooks** → **Add endpoint**. The
   address is your store's: `https://unsaid-theta.vercel.app/api/webhooks/stripe`
   (update this if your store's address changes). Choose the events
   it suggests for checkout and payments, create it, then copy its
   **Signing secret** (starts `whsec_`) → paste into the "Webhook
   signing secret" box → Save. This is what lets orders confirm
   themselves automatically.

## 2. Your printing suppliers

You already have accounts with your printers. Each one hides its key
in roughly the same place — your account settings, under "API".

- **Printful:** printful.com → **Settings → API → Private tokens** →
  create a token → paste into the Printful box. Your **Store ID** is
  shown next to your store's name — paste that too.
- **Gelato:** dashboard.gelato.com → **Developer → API Keys** →
  create a key for orders → paste into the Gelato box.
- **Prodigi:** prodigi.com dashboard → **Settings → API keys** →
  paste into the Prodigi box.
- **Gooten, Teemill, SpreadConnect:** same idea — settings, API,
  copy, paste into their boxes. If you don't use one of them, leave
  its box empty. Nothing breaks.

## 3. Visitor statistics (optional, free)

- **Google Analytics:** analytics.google.com → **Admin → Data
  streams → your website** → copy the **Measurement ID** (looks like
  `G-XXXXXXX`) → paste into the GA4 box. Your visitor charts start
  collecting the same day.
- **PostHog:** posthog.com → **Project settings → Project API Key**
  (starts `phc_`) → paste into the PostHog box.

## 4. Social posting (Facebook, Instagram, TikTok, X, LinkedIn, YouTube)

Your store can post to your social accounts by itself. Each network
asks you to make a free "developer app" once, with your own account,
so the posts are truly yours. This is the longest errand — pour a
coffee. You do **not** need any public approval or review for your
own channels when you follow these steps.

### Facebook & Instagram (together — one app covers both)

1. Go to **developers.facebook.com** and sign in with the Facebook
   account that manages your Page.
2. **Create App** → choose **Other**, then **Business** → name it
   something like "Unsaid Memories Social" → Create.
3. In the app, open **App Roles → Roles** and add your own Facebook
   profile as a **Tester**. (This is the step that lets your app
   work for your own Page without waiting on any review.)
4. Open **Business Settings** (business.facebook.com → Settings) →
   **Users → System Users** → **Add** → name it "Publisher", role
   **Admin**.
5. Click **Add Assets** for that system user and give it your
   **Facebook Page** and your **Instagram account** (your Instagram
   must be a free "Professional" account linked to your Page — in
   the Instagram app: Settings → Account type → Professional).
6. Click **Generate New Token** → pick your app → tick these three:
   **instagram_content_publish**, **pages_manage_posts**,
   **pages_read_engagement** → Generate. Copy the long token.
7. Back in your admin: **Integrations → Social accounts** — connect
   Facebook/Instagram there, or paste the app details on the
   platform-keys page if your helper set one up. Ask Sunny's team if
   you get stuck on this one; it's the fiddliest.

### TikTok

1. **developers.tiktok.com** → sign in → **Create App** → add the
   **Content Posting API** product.
2. In the app's menu find **Sandbox Accounts** → **Add Account** →
   type your store's exact **@handle**.
3. On your phone, open TikTok with that account → **Settings and
   Privacy → Creator Tools → Developer Notifications** → accept.
4. Then connect TikTok from **Integrations → Social accounts** in
   your admin and sign in when it asks.

### X (Twitter)

1. **developer.x.com** → sign in with your store's X account →
   create a free developer account → **Add Project** → create an App.
2. In the app: **User Authentication Settings → Set Up** → set
   permissions to **Read and Write**, type **Web App**, and put
   `https://localhost:3000/api/callback` as the callback for now.
3. **Keys and Tokens** tab → under **Access Token and Secret** click
   **Generate** → copy both into a safe note; you'll paste them when
   you connect X in the admin.

### LinkedIn

1. **linkedin.com/developers** → **Create App** → link it to your
   LinkedIn **Company Page**.
2. **Products** tab → request **Share on LinkedIn** and **Sign In
   with LinkedIn** (these approve instantly).
3. **Auth** tab → copy the **Client ID** and **Client Secret**; the
   same page has a **Token Generator** — tick **w_member_social**
   and generate.

### YouTube

1. **console.cloud.google.com** → sign in with the Google account
   that owns your channel → **New Project** → name it.
2. Search **YouTube Data API v3** → **Enable**.
3. **OAuth consent screen** → External → Create → leave it in
   **Testing** (do not publish it) → under **Test Users** add your
   own Gmail address.
4. **Credentials** → create an **OAuth client ID** → you'll use it
   when connecting YouTube in the admin.

---

## 5. Your Store API key (only if your other app needs products)

If your other app or website should display this store's products:
**Connections & Keys → Your Store API** → **Create my key** → copy
it into the other app. It can only *read* the product list — it
cannot see orders or customers, and it cannot change anything.
Creating a new key switches the old one off.

## If you get stuck

- A key in the wrong box just doesn't work — nothing breaks. Clear
  it and try the right box.
- Every Save on the Connections page tells you plainly whether it
  worked.
- The Help Center in your admin (top bar, **Help**) explains every
  screen in plain words.

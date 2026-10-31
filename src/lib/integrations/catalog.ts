/**
 * Connections & Keys catalog — every service the platform is wired
 * for, in plain language, with the exact fields she can paste a key
 * into and a button that opens the service's own website. Shared by
 * the admin page and the keys API so they can never drift apart.
 */

export interface IntegrationField {
  keyName: string;
  label: string;
  secret: boolean;
  placeholder: string;
  help: string;
}

export interface IntegrationService {
  id: string;
  name: string;
  category: string;
  blurb: string;
  dashboardUrl: string | null;
  dashboardLabel: string;
  fields: IntegrationField[];
}

export const INTEGRATION_SERVICES: IntegrationService[] = [
  {
    id: "stripe",
    name: "Stripe",
    category: "Payments",
    blurb: "Takes credit-card payments at checkout. Money from sales lands in the bank account connected to Stripe.",
    dashboardUrl: "https://dashboard.stripe.com",
    dashboardLabel: "Open Stripe",
    fields: [
      { keyName: "STRIPE_SECRET_KEY", label: "Secret key", secret: true, placeholder: "sk_live_… or sk_test_…", help: "In Stripe: Developers → API keys → Secret key." },
      { keyName: "STRIPE_PUBLISHABLE_KEY", label: "Publishable key", secret: false, placeholder: "pk_live_… or pk_test_…", help: "In Stripe: Developers → API keys → Publishable key." },
      { keyName: "STRIPE_WEBHOOK_SECRET", label: "Webhook signing secret", secret: true, placeholder: "whsec_…", help: "In Stripe: Developers → Webhooks → your endpoint → Signing secret. Needed so orders are confirmed automatically." },
    ],
  },
  {
    id: "posthog",
    name: "PostHog",
    category: "Analytics",
    blurb: "Shows what visitors do on the store — which products they view, where they stop, and what they buy.",
    dashboardUrl: "https://us.posthog.com",
    dashboardLabel: "Open PostHog",
    fields: [
      { keyName: "POSTHOG_KEY", label: "Project key", secret: false, placeholder: "phc_…", help: "In PostHog: Project settings → Project API Key." },
      { keyName: "POSTHOG_HOST", label: "PostHog address", secret: false, placeholder: "https://us.i.posthog.com", help: "Leave as https://us.i.posthog.com unless your PostHog account is in Europe (then https://eu.i.posthog.com)." },
    ],
  },
  {
    id: "ga4",
    name: "Google Analytics (GA4)",
    category: "Analytics",
    blurb: "Google's free visitor statistics — how many people visit, where they come from, and what they look at.",
    dashboardUrl: "https://analytics.google.com",
    dashboardLabel: "Open Google Analytics",
    fields: [
      { keyName: "GA4_MEASUREMENT_ID", label: "Measurement ID", secret: false, placeholder: "G-XXXXXXXXXX", help: "In Google Analytics: Admin → Data streams → your website → Measurement ID." },
    ],
  },
  {
    id: "metricool",
    name: "Metricool",
    category: "Marketing",
    blurb: "Schedules and tracks social-media posts across your networks from one calendar. Your token is kept here for safekeeping — the store itself does not post through Metricool yet.",
    dashboardUrl: "https://app.metricool.com",
    dashboardLabel: "Open Metricool",
    fields: [
      { keyName: "METRICOOL_API_TOKEN", label: "API token", secret: true, placeholder: "Your Metricool API token", help: "In Metricool: Settings → API access → API token." },
      { keyName: "METRICOOL_USER_ID", label: "User ID", secret: false, placeholder: "Your Metricool user ID", help: "Shown next to the API token in Metricool's API access settings." },
    ],
  },
  {
    id: "printful",
    name: "Printful",
    category: "Suppliers (printing & shipping)",
    blurb: "Prints and ships apparel and gifts. One of the factories that makes your products when an order comes in.",
    dashboardUrl: "https://www.printful.com/dashboard",
    dashboardLabel: "Open Printful",
    fields: [
      { keyName: "PRINTFUL_API_KEY", label: "API key", secret: true, placeholder: "Your Printful private token", help: "In Printful: Settings → API → Private tokens." },
      { keyName: "PRINTFUL_STORE_ID", label: "Store ID", secret: false, placeholder: "1234567", help: "Shown in Printful next to your store's name." },
    ],
  },
  {
    id: "gelato",
    name: "Gelato",
    category: "Suppliers (printing & shipping)",
    blurb: "Prints and ships products from factories close to each customer, so delivery is fast worldwide.",
    dashboardUrl: "https://dashboard.gelato.com",
    dashboardLabel: "Open Gelato",
    fields: [
      { keyName: "GELATO_API_KEY", label: "API key", secret: true, placeholder: "Your Gelato API key", help: "In Gelato: Developer → API Keys → create a key for orders." },
    ],
  },
  {
    id: "prodigi",
    name: "Prodigi",
    category: "Suppliers (printing & shipping)",
    blurb: "Prints and ships wall art, mugs, and gifts through its global factory network.",
    dashboardUrl: "https://www.prodigi.com",
    dashboardLabel: "Open Prodigi",
    fields: [
      { keyName: "PRODIGI_API_KEY", label: "API key", secret: true, placeholder: "Your Prodigi API key", help: "In Prodigi: Dashboard → Settings → API keys." },
    ],
  },
  {
    id: "gooten",
    name: "Gooten",
    category: "Suppliers (printing & shipping)",
    blurb: "Another print-and-ship factory network connected to the store.",
    dashboardUrl: "https://www.gooten.com",
    dashboardLabel: "Open Gooten",
    fields: [
      { keyName: "GOOTEN_PARTNER_BILLING_KEY", label: "Partner billing key", secret: true, placeholder: "Your Gooten key", help: "Provided by Gooten when your partner account was set up." },
      { keyName: "GOOTEN_RECIPE_ID", label: "Recipe ID (for catalog sync)", secret: false, placeholder: "Your Gooten recipe ID", help: "Gooten gives each store setup a recipe ID — the catalog sync uses it to pull your Gooten products in." },
    ],
  },
  {
    id: "teemill",
    name: "Teemill",
    category: "Suppliers (printing & shipping)",
    blurb: "Prints organic apparel and ships it plastic-free.",
    dashboardUrl: "https://teemill.com",
    dashboardLabel: "Open Teemill",
    fields: [
      { keyName: "TEEMILL_API_KEY", label: "API key", secret: true, placeholder: "Your Teemill API key", help: "In Teemill: your store's API settings page." },
    ],
  },
  {
    id: "spreadconnect",
    name: "SpreadConnect",
    category: "Suppliers (printing & shipping)",
    blurb: "Spreadshirt's print-and-ship service for apparel and accessories.",
    dashboardUrl: "https://www.spreadconnect.app",
    dashboardLabel: "Open SpreadConnect",
    fields: [
      { keyName: "SPREADCONNECT_API_KEY", label: "API key", secret: true, placeholder: "Your SpreadConnect key", help: "In SpreadConnect: Settings → API access." },
    ],
  },
  {
    id: "pollinations",
    name: "Pollinations (AI pictures)",
    category: "Design tools",
    blurb: "Creates the AI artwork in the Design Studio when you describe a picture and press Generate.",
    dashboardUrl: "https://pollinations.ai",
    dashboardLabel: "Open Pollinations",
    fields: [
      { keyName: "POLLINATIONS_API_KEY", label: "API key", secret: true, placeholder: "Your Pollinations key", help: "From your Pollinations account page." },
    ],
  },
  {
    id: "algolia",
    name: "Algolia (store search)",
    category: "Design tools",
    blurb: "Powers the fast product search shoppers use on the store.",
    dashboardUrl: "https://www.algolia.com/dashboard",
    dashboardLabel: "Open Algolia",
    fields: [
      { keyName: "ALGOLIA_APP_ID", label: "Application ID", secret: false, placeholder: "Your Algolia app ID", help: "In Algolia: Settings → API Keys." },
      { keyName: "ALGOLIA_WRITE_API_KEY", label: "Admin / write key", secret: true, placeholder: "Your Algolia admin key", help: "In Algolia: Settings → API Keys → Admin API Key." },
      { keyName: "ALGOLIA_SEARCH_API_KEY", label: "Search key", secret: false, placeholder: "Your Algolia search key", help: "In Algolia: Settings → API Keys → Search-Only API Key." },
    ],
  },
  {
    id: "vercel-ai-gateway",
    name: "Vercel AI Gateway (shopping assistant)",
    category: "Design tools",
    blurb: "Powers the store's shopping assistant — the helper that listens to what a gift is for and suggests real products from the shop. Without a key, the assistant still works: it shows the closest matching products, just without the conversational touch.",
    dashboardUrl: "https://vercel.com/dashboard",
    dashboardLabel: "Open Vercel",
    fields: [
      { keyName: "AI_GATEWAY_API_KEY", label: "AI Gateway API key", secret: true, placeholder: "vck_…", help: "In Vercel: your team → AI Gateway → API Keys. One key reaches the models the assistant can use." },
    ],
  },
  {
    id: "resend",
    name: "Resend (email)",
    category: "Email",
    blurb: "Sends the store's emails — order confirmations, receipts, and password resets.",
    dashboardUrl: "https://resend.com/api-keys",
    dashboardLabel: "Open Resend",
    fields: [
      { keyName: "RESEND_API_KEY", label: "API key", secret: true, placeholder: "re_…", help: "In Resend: API Keys → Create API Key." },
    ],
  },
];

export const ALL_KEY_NAMES: string[] = INTEGRATION_SERVICES.flatMap((s) => s.fields.map((f) => f.keyName));

import type { NextConfig } from "next";
import { withPayload } from "@payloadcms/next/withPayload";
import path from "path";

// On Vercel, `output: "standalone"` is unnecessary and the custom `cp`
// commands in the build script would fail. We only enable standalone for
// Docker / bare-metal deployments (detected via VERCEL env absence).
const isVercel = !!process.env.VERCEL;

const nextConfig: NextConfig = {
  ...(isVercel ? {} : { output: "standalone" }),
  // typescript.ignoreBuildErrors is OFF — tsc --noEmit passes clean
  // (0 errors). Type errors now fail the build instead of being
  // silently shipped. Do not re-enable without fixing the errors.
  reactStrictMode: false,
  allowedDevOrigins: ["external", "localhost", "127.0.0.1"],
  // pg is a CJS package with an optional native addon (pg-native) that the
  // bundler chokes on at runtime on Vercel — externalize it so the route
  // requires it from node_modules instead (used by /api/admin/ensure-indexes
  // and /api/product-questions for pooled DDL).
  serverExternalPackages: ["pg"],
  // Manual webpack alias for @payload-config — the withPayload plugin should
  // set this up, but it's not resolving on Vercel's webpack build. This
  // ensures the alias points at our payload.config.ts regardless.
  webpack: (config) => {
    config.resolve = config.resolve || {};
    config.resolve.alias = {
      ...config.resolve.alias,
      "@payload-config": path.resolve(process.cwd(), "payload.config.ts"),
    };
    return config;
  },
  // Audit fix (T126 / claim #73): the FAQ lives at /help/faq; /faq 404'd.
  // Permanent redirect so every published /faq link lands on the real page.
  async redirects() {
    return [
      { source: "/faq", destination: "/help/faq", permanent: true },
      // Deprecated fabric CRM routes — the mega menu and sidebar now serve
      // the portals customers page; old fabric customers URLs land there.
      { source: "/admin/crm", destination: "/admin/customers", permanent: true },
      { source: "/admin/crm/customers/:id", destination: "/admin/customers", permanent: true },
      { source: "/admin/customers/:id", destination: "/admin/customers", permanent: true },
    ];
  },
  // City guides: the 400 SEO pages live as static files in public/guides/
  // ({slug}.html + images/) and are served at clean /guides/{slug} URLs.
  // The single-segment pattern does not match /guides/images/* (two
  // segments), so guide photos keep serving directly.
  async rewrites() {
    return [
      { source: "/guides", destination: "/guides/index.html" },
      { source: "/guides/:slug", destination: "/guides/:slug.html" },
    ];
  },
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "images.unsplash.com",
      },
    ],
  },
};

export default withPayload(nextConfig, {
  // The Payload config path relative to the project root
  // withPayload will handle loading it
});

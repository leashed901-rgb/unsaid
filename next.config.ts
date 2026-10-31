import type { NextConfig } from "next";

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
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "images.unsplash.com",
      },
    ],
  },
};

export default nextConfig;

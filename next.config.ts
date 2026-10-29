import type { NextConfig } from "next";

// On Vercel, `output: "standalone"` is unnecessary and the custom `cp`
// commands in the build script would fail. We only enable standalone for
// Docker / bare-metal deployments (detected via VERCEL env absence).
const isVercel = !!process.env.VERCEL;

const nextConfig: NextConfig = {
  ...(isVercel ? {} : { output: "standalone" }),
  typescript: {
    ignoreBuildErrors: true,
  },
  reactStrictMode: false,
  allowedDevOrigins: ["external", "localhost", "127.0.0.1"],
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

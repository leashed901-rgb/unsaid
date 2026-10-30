import type { Metadata } from "next";
import "./globals.css";
import { Toaster } from "@/components/ui/toaster";
import { SiteShell } from "@/components/site-shell";
import AnalyticsLoader from "@/components/analytics-loader";

// Fonts are loaded via <link> (Google Fonts CDN) instead of next/font/google.
// next/font/google crashes the Vercel Turbopack build with
// "next/font/google queries have exactly one entry" on Next.js 16.1.3.
// The <link> approach is build-safe and renders identically.
export const metadata: Metadata = {
  title: "UnSaid — Make the feeling tangible",
  description: "Meaningful gifts, considered essentials, and everyday ways to say what matters.",
  // Owner-supplied mark (favicon_io set, 2026-10-30). The PNGs are
  // transparent (white background converted to alpha) so the mark lays
  // directly against the browser tab color; the largest (512) is listed
  // first. apple-touch-icon keeps its white backing on purpose — iOS
  // fills transparency with black, which would hide the black mark.
  icons: {
    icon: [
      { url: "/favicon-512x512.png", sizes: "512x512", type: "image/png" },
      { url: "/favicon-192x192.png", sizes: "192x192", type: "image/png" },
      { url: "/favicon-32x32.png", sizes: "32x32", type: "image/png" },
      { url: "/favicon-16x16.png", sizes: "16x16", type: "image/png" },
    ],
    apple: "/apple-touch-icon.png",
  },
  manifest: "/site.webmanifest",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" suppressHydrationWarning>
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link
          rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&family=Questrial&family=Inter:wght@400;500;600;700&family=Space+Grotesk:wght@500;600;700&display=swap"
        />
      </head>
      <body className="antialiased">
        <SiteShell>{children}</SiteShell>
        <AnalyticsLoader />
        <Toaster />
      </body>
    </html>
  );
}

import { Suspense } from "react";
import type { Metadata } from "next";
import "./../marketplace.css";
import { MarketplaceSidebar } from "@/components/marketplace-sidebar";
import { MarketplaceTopbar } from "@/components/marketplace-topbar";
import {
  MarketplaceQuickAdd,
  MarketplaceToast,
} from "@/components/marketplace-quick-add";

export const metadata: Metadata = {
  title: "UnSaid — Marketplace",
  description:
    "Shop the UnSaid marketplace — apparel, accessories, drinkware, keepsakes and everyday essentials designed around the people who matter.",
};

/**
 * Marketplace layout — renders the mockup's exact shell (sidebar + topbar +
 * content area) and imports marketplace.css verbatim. The Inter font is loaded
 * via a Google Fonts <link> (Next hoists it to <head>) so the mockup's
 * `font-family:Inter` rule resolves without modifying the CSS.
 *
 * The SiteShell bypass in site-shell.tsx means this layout owns the full page
 * chrome for everything under /marketplace.
 */
export default function MarketplaceLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <>
      <link
        rel="stylesheet"
        href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
      />
      <div className="shell">
        <MarketplaceSidebar />
        <main>
          <Suspense fallback={null}>
            <MarketplaceTopbar />
          </Suspense>
          {children}
        </main>
        <MarketplaceQuickAdd />
        <MarketplaceToast />
      </div>
    </>
  );
}

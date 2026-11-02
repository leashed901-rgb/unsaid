import type { Metadata } from "next";
import { BrandPage } from "@/components/brand-page";
import { findBrandPage } from "@/lib/brand-pages";
import { CityGuideFinder } from "@/components/city-guide-finder";

// /guides-stories — the owner's brand page (ported from guides-stories.html)
// PLUS the city guide finder: a state → city directory that routes to the
// 4,955 SEO city-guide pages at /guides/{slug}. The finder sits below the
// brand content so the page keeps its identity while making the city guides
// discoverable from the main site navigation (previously sitemap-only).
const page = findBrandPage("guides-stories")!;

export const metadata: Metadata = { title: page.title };

export default function Page() {
  return (
    <>
      <BrandPage page={page} />
      <section className="cg-section" aria-label="Browse city guides">
        <CityGuideFinder />
      </section>
    </>
  );
}

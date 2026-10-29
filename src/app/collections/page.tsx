import Link from "next/link";
import { ArrowRight, ArrowUpRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { collections } from "@/lib/catalog";

export const metadata = { title: "Collections — UnSaid" };

// /collections — every collection as an editorial card linking to its own
// /collections/[slug] page. Reuses the home page's `.collection-grid` pattern.
//
// The first three collections use the CSS-defined background photos
// (`.collection-one/two/three`). Any collection beyond that (e.g. Kin Keeper
// Month) uses its own photo via an inline background-image style.
const cssPhotoClasses = ["one", "two", "three"];

export default function CollectionsPage() {
  return (
    <main>
      <PageHero
        eyebrow="The feeling behind the gift"
        title="Made for"
        titleEm="your people."
        subtitle="Shop by the connection, not the calendar. Each collection gathers a feeling — find the one that fits."
        ctaLabel="Find your people"
        ctaHref="/relationships"
      />

      <section className="section collection-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">All collections / 01 — 04</span>
            <h2>Shop the <em>connection.</em></h2>
          </div>
          <Link href="/shop" className="text-link">Shop the full edit <ArrowRight size={15} /></Link>
        </div>
        <div className="collection-grid">
          {collections.map((c, i) => {
            const cssClass = cssPhotoClasses[i];
            const photoStyle = cssClass
              ? undefined
              : { backgroundImage: `url('${c.photo}')` };
            return (
              <Link
                key={c.slug}
                href={`/collections/${c.slug}`}
                className="collection-card"
              >
                <div
                  className={`collection-photo${cssClass ? ` collection-${cssClass}` : ""}`}
                  style={photoStyle}
                />
                <span className="collection-label">{c.label}</span>
                <div className="collection-title">
                  <h3>{c.title}</h3>
                  <ArrowUpRight size={18} />
                </div>
              </Link>
            );
          })}
        </div>
      </section>
    </main>
  );
}

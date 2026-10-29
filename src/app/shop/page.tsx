import Link from "next/link";
import { ArrowRight, ArrowUpRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { ProductCard } from "@/components/product-card";
import { products } from "@/lib/catalog";

export const metadata = { title: "Shop — UnSaid" };

// /shop — the full considered edit. All 8 products, with the same product
// toolbar header as the home page's edit section.
export default function ShopPage() {
  return (
    <main>
      <PageHero
        eyebrow="The considered edit"
        title="Good things."
        titleEm="Good people."
        subtitle="Everyday essentials, meaningful objects, and small reminders of the people who matter most."
        ctaLabel="Browse the relationships"
        ctaHref="/relationships"
      />

      <section className="section shop-section">
        <div className="section-heading">
          <div>
            <span className="eyebrow">The edit / 001 — 008</span>
            <h2>Thoughtful pieces, <em>made to mean more.</em></h2>
          </div>
          <div className="heading-aside">
            <p>Every piece in the UnSaid edit is made for the people who make your world. Browse all, or filter by what feels right.</p>
            <Link href="/departments" className="text-link">Shop by department <ArrowRight size={15} /></Link>
          </div>
        </div>
        <div className="product-toolbar">
          <div className="product-count">The full edit <span>{String(products.length).padStart(2, "0")} products</span></div>
          <Link href="/collections" className="filter-link">Shop by collection <ArrowUpRight size={15} /></Link>
        </div>
        <div className="product-grid">
          {products.map((p, i) => (
            <ProductCard key={p.id} p={p} index={i} />
          ))}
        </div>
      </section>
    </main>
  );
}

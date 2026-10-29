import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { ProductCard } from "@/components/product-card";
import { products } from "@/lib/catalog";

export const metadata = { title: "UnSaid signature — UnSaid" };

// /signature — the editorial split-image + content section from the home
// page, with a different Unsplash image, followed by a small product grid
// of "signature pieces".
export default function SignaturePage() {
  // Reuse the same 4 featured products from the home page's edit section.
  const signaturePieces = products.slice(0, 4);

  return (
    <main>
      <PageHero
        eyebrow="A little more personal"
        title="Say it without saying"
        titleEm="everything."
        subtitle="The signature line turns the words that stay with us into pieces you can wear, share, and keep close."
        ctaLabel="Shop the signature"
        ctaHref="/shop"
      />

      <section className="editorial">
        <div
          className="editorial-image"
          style={{
            backgroundImage:
              "url('https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=1500&q=85')",
          }}
        >
          <div className="editorial-image-overlay" />
          <div className="image-label">THE UNSAID SIGNATURE <span>— 02 / 03</span></div>
          <div className="editorial-quote">For all the things<br />you <em>never quite say.</em></div>
        </div>
        <div className="editorial-content">
          <span className="eyebrow">A little more personal</span>
          <h2>Say it without<br />saying <em>everything.</em></h2>
          <p>Some people just know. Others deserve a reminder. The UnSaid signature line is for the words you carry — the ones you&apos;ve said, the ones you haven&apos;t, the ones that just need a quiet object to hold them.</p>
          <Link className="button button-dark" href="/shop">Shop the signature <ArrowRight size={16} /></Link>
          <div className="editorial-bottom"><span>02</span><i /><span>Thoughtfully made for connection</span></div>
        </div>
      </section>

      <section className="section shop-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">Signature pieces / 01 — 04</span>
            <h2>Wear it. <em>Share it.</em></h2>
          </div>
          <Link href="/shop" className="text-link">Shop the full edit <ArrowRight size={15} /></Link>
        </div>
        <div className="product-toolbar">
          <div className="product-count">Signature pieces <span>{String(signaturePieces.length).padStart(2, "0")} products</span></div>
          <Link href="/collections" className="filter-link">Shop by collection <ArrowRight size={15} /></Link>
        </div>
        <div className="product-grid">
          {signaturePieces.map((p, i) => (
            <ProductCard key={p.id} p={p} index={i} />
          ))}
        </div>
      </section>
    </main>
  );
}

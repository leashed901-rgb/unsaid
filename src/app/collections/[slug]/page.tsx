import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { ArrowRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { ProductCard } from "@/components/product-card";
import {
  collections,
  findCollection,
  products,
} from "@/lib/catalog";

export function generateStaticParams() {
  return collections.map((c) => ({ slug: c.slug }));
}

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const collection = findCollection(slug);
  if (!collection) return { title: "Collection — UnSaid" };
  return { title: `${collection.title} — UnSaid Collections` };
}

export default async function CollectionPage({ params }: Props) {
  const { slug } = await params;
  const collection = findCollection(slug);
  if (!collection) notFound();

  const featured = products.slice(0, 4);

  return (
    <main>
      <PageHero
        eyebrow={collection.label}
        title={collection.title}
        subtitle={collection.description}
        ctaLabel="Shop the full edit"
        ctaHref="/shop"
      />

      <section className="section shop-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">{collection.label} / Featured pieces</span>
            <h2>Made for <em>this feeling.</em></h2>
          </div>
          <Link href="/collections" className="text-link">Back to all collections <ArrowRight size={15} /></Link>
        </div>
        <div className="product-toolbar">
          <div className="product-count">Featured in {collection.title} <span>{String(featured.length).padStart(2, "0")} products</span></div>
          <Link href="/shop" className="filter-link">Shop the full edit <ArrowRight size={15} /></Link>
        </div>
        <div className="product-grid">
          {featured.map((p, i) => (
            <ProductCard key={p.id} p={p} index={i} />
          ))}
        </div>
      </section>
    </main>
  );
}

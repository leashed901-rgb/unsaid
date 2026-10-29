import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { ArrowRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { ProductCard } from "@/components/product-card";
import {
  relationships,
  findRelationship,
  products,
} from "@/lib/catalog";

export function generateStaticParams() {
  return relationships.map((r) => ({ slug: r.slug }));
}

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const relationship = findRelationship(slug);
  if (!relationship) return { title: "Relationship — UnSaid" };
  return { title: `${relationship.name} — UnSaid Relationships` };
}

export default async function RelationshipPage({ params }: Props) {
  const { slug } = await params;
  const relationship = findRelationship(slug);
  if (!relationship) notFound();

  const featured = products.slice(0, 4);

  return (
    <main>
      <PageHero
        eyebrow={relationship.number}
        title={relationship.name}
        subtitle={relationship.tagline}
        ctaLabel="Shop the full edit"
        ctaHref="/shop"
      />

      <section className="section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">{relationship.number} / {relationship.name}</span>
            <h2>The feeling, <em>{relationship.tagline.toLowerCase()}.</em></h2>
          </div>
          <Link href="/relationships" className="text-link">All relationships <ArrowRight size={15} /></Link>
        </div>

        <div className="editorial-content" style={{ padding: "0 0 30px", maxWidth: 540 }}>
          <p style={{ fontSize: "14px", lineHeight: 1.95, color: "#706b77", margin: "0 0 18px" }}>
            {relationship.description}
          </p>
          <Link className="button button-dark" href="/shop">Made for this connection <ArrowRight size={16} /></Link>
        </div>
      </section>

      <section className="section shop-section" style={{ paddingTop: 0 }}>
        <div className="product-toolbar">
          <div className="product-count">Made for {relationship.name} <span>{String(featured.length).padStart(2, "0")} products</span></div>
          <Link href="/collections" className="filter-link">Shop by collection <ArrowRight size={15} /></Link>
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

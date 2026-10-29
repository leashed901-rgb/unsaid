import Link from "next/link";
import { ArrowRight, ArrowUpRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { RelationshipArt } from "@/components/relationship-art";
import { relationships } from "@/lib/catalog";

export const metadata = { title: "Relationships — UnSaid" };

// /relationships — the orbital art band from the home page, plus a card list
// of every relationship. Each card links to /relationships/[slug].
const relationshipPhotos = [
  "https://images.unsplash.com/photo-1529139574466-a303027c1d8b?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1523398002811-999ca8dec234?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1516257984-b1b4d707412e?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1513201099705-a9746e1e201f?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1514228742587-6b1558fdda3d?auto=format&fit=crop&w=900&q=85",
  "https://images.unsplash.com/photo-1590874103328-eac38a683ce7?auto=format&fit=crop&w=900&q=85",
];

export default function RelationshipsPage() {
  return (
    <main>
      <PageHero
        eyebrow="Our world is people"
        title="Every relationship has its own"
        titleEm="language."
        subtitle="Kin Keeper. Work Bestie. Chosen family. The ones who make the hard days lighter and the good days better. Find the words that feel like yours."
        ctaLabel="Browse the edit"
        ctaHref="/shop"
      />

      <section className="relationship-band">
        <RelationshipArt />
        <div className="relationship-copy">
          <span className="eyebrow">Relationships, celebrated</span>
          <h2>Eight connections.<br />One <em>point of view.</em></h2>
          <p>The relationships we don&apos;t always name. The ones that shape our days. Find the right words for each of them.</p>
          <Link className="button button-dark" href="/collections">See the collections <ArrowRight size={16} /></Link>
          <div className="relationship-meta">
            <span>EST. WITH LOVE&nbsp; / &nbsp;UNSAID</span>
            <span>{String(relationships.length).padStart(2, "0")} CONNECTIONS</span>
          </div>
        </div>
      </section>

      <section className="section collection-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">Find your people / 01 — 08</span>
            <h2>For the ones who <em>show up.</em></h2>
          </div>
          <Link href="/collections" className="text-link">Shop by collection <ArrowRight size={15} /></Link>
        </div>
        <div className="collection-grid">
          {relationships.map((r, i) => (
            <Link
              key={r.slug}
              href={`/relationships/${r.slug}`}
              className="collection-card"
            >
              <div
                className="collection-photo"
                style={{ backgroundImage: `url('${relationshipPhotos[i % relationshipPhotos.length]}')` }}
              />
              <span className="collection-label">{r.number}</span>
              <div className="collection-title">
                <h3>{r.name}</h3>
                <ArrowUpRight size={18} />
              </div>
              <p style={{ fontSize: "10px", color: "#77717e", marginTop: "6px", lineHeight: 1.5 }}>{r.tagline}</p>
            </Link>
          ))}
        </div>
      </section>
    </main>
  );
}

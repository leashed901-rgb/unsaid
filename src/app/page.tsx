import Link from "next/link";
import {
  ArrowRight, ArrowUpRight, Gift, Heart, ShieldCheck, Truck,
} from "lucide-react";
import { departments, collections } from "@/lib/catalog";
import { CatalogCard, type CatalogProduct } from "@/components/catalog-card";
import { createServerClient } from "@/lib/supabase";
import { unstable_cache } from "next/cache";

import { RelationshipArt } from "@/components/relationship-art";
import { getWebsiteSettings } from "@/lib/site-settings";

// Home page — content sections only. Site chrome (announcement bar, header,
// mega menu, quick-add modal, search overlay, mobile drawer, footer) lives in
// SiteShell, which is mounted in the root layout.
//
// Featured products come from the LIVE catalogue (supplier_catalog_
// products): the demo list in lib/catalog linked to product URLs that
// never resolved — the PDP only serves catalogue products — which is
// what broke the home page's product cards. Studio-published designs
// lead; the rest are the newest priced products with photos.
type FeaturedRow = {
  id: string; name: string; image_url: string | null;
  brand_name: string | null; external_id: string | null; variant_count: number | null;
};

async function withPrices(
  sb: ReturnType<typeof createServerClient>,
  rows: FeaturedRow[],
): Promise<CatalogProduct[]> {
  const min = new Map<string, number>();
  for (let i = 0; i < rows.length; i += 100) {
    const chunk = rows.slice(i, i + 100);
    const { data } = await sb
      .from("supplier_catalog_variants")
      .select("supplier_catalog_product_id, price_snapshot")
      .in("supplier_catalog_product_id", chunk.map((r) => r.id))
      .not("price_snapshot", "is", null);
    for (const v of data ?? []) {
      const price = Number(v.price_snapshot);
      if (!Number.isFinite(price) || price <= 0) continue;
      const key = v.supplier_catalog_product_id as string;
      const cur = min.get(key);
      if (cur === undefined || price < cur) min.set(key, price);
    }
  }
  return rows
    .filter((r) => min.has(r.id))
    .map((r) => ({
      id: r.id, name: r.name, brand: r.brand_name, image: r.image_url,
      images: null, variantCount: r.variant_count ?? 0,
      minPrice: min.get(r.id)!, sizes: [], colors: [],
    }));
}

const getHomeFeatured = unstable_cache(
  async (): Promise<CatalogProduct[]> => {
    const sb = createServerClient();
    const cols = "id, name, image_url, brand_name, external_id, variant_count";
    const { data: studio } = await sb
      .from("supplier_catalog_products")
      .select(cols)
      .like("external_id", "studio-%")
      .order("created_at", { ascending: false })
      .limit(12);
    let featured = await withPrices(sb, (studio ?? []) as FeaturedRow[]);
    if (featured.length < 8) {
      const { data: recent } = await sb
        .from("supplier_catalog_products")
        .select(cols)
        .not("image_url", "is", null)
        .order("created_at", { ascending: false })
        .limit(400);
      const priced = await withPrices(sb, (recent ?? []) as FeaturedRow[]);
      const seen = new Set(featured.map((f) => f.id));
      featured = [...featured, ...priced.filter((f) => !seen.has(f.id))];
    }
    return featured.slice(0, 8);
  },
  ["home-featured"],
  { revalidate: 3600, tags: ["home-featured"] },
);

export default async function Home() {
  const featured = await getHomeFeatured();
  const settings = await getWebsiteSettings();
  const heroStyle = settings.heroImageUrl
    ? { backgroundImage: `url("${settings.heroImageUrl}")` }
    : undefined;

  // CMS-managed content — fetch all published blocks + global copy
  // Falls back to hardcoded values if no CMS data exists (graceful degradation)
  const { getCmsHero, getCmsCopy } = await import("@/lib/cms/storefront");
  const { getContentBlocks } = await import("@/lib/cms");
  const [cmsHero, copy, allBlocks] = await Promise.all([
    getCmsHero().catch(() => null),
    getCmsCopy().catch(() => ({} as Record<string, string>)),
    getContentBlocks({ status: "published", locale: "en-US" }).catch(() => []),
  ]);

  // Find specific section blocks from the CMS
  const trustBlock = allBlocks.find(b => b.component_type === "TrustStrip");
  const editorialBlock = allBlocks.find(b => b.component_type === "EditorialFeature");
  const newsletterBlock = allBlocks.find(b => b.component_type === "NewsletterSignup");
  const statementBlock = allBlocks.find(b => b.component_type === "StatementBlock");

  return (
    <main>
      <section className="hero">
        <div className="hero-image" style={heroStyle} />
        <div className="hero-shade" />
        <div className="hero-copy">
          <div className="eyebrow light">
            <span className="eyebrow-line" /> {copy["hero.eyebrow"] || "A new language for connection"}
          </div>
          <h1>
            {cmsHero?.headline ? (
              cmsHero.headline
            ) : (
              <>Some things<br />are better <em>felt.</em></>
            )}
          </h1>
          <p>{cmsHero?.subtitle || copy["hero.subtitle"] || "Wear it. Give it. Keep it close. Thoughtful pieces for the people who make your world."}</p>
          <div className="hero-ctas">
            <Link className="button button-light" href={cmsHero?.ctaPrimaryHref || "/shop"}>{cmsHero?.ctaPrimaryLabel || copy["hero.cta_primary"] || "Shop the collection"} <ArrowRight size={16} /></Link>
            <Link className="hero-secondary" href={cmsHero?.ctaSecondaryHref || "/our-story"}>{cmsHero?.ctaSecondaryLabel || copy["hero.cta_secondary"] || "Discover our world"} <ArrowUpRight size={15} /></Link>
          </div>
        </div>
      </section>

      <section className="trust-strip">
        <div><span className="trust-icon"><Truck size={19} /></span><p><b>Free shipping</b><small>On orders $75 and over</small></p></div>
        {(trustBlock?.props?.items || [
          { icon: "ShieldCheck", title: "Considered quality", sub: "Made for everyday living" },
          { icon: "Gift", title: "Gift-ready by design", sub: "Meaningful, from the start" },
          { icon: "Heart", title: "Made around connection", sub: "Because people are the point" },
        ]).map((item: any, i: number) => {
          const Icon = { ShieldCheck, Gift, Heart }[item.icon] || ShieldCheck;
          return <div key={i}><span className="trust-icon"><Icon size={19} /></span><p><b>{item.title}</b><small>{item.sub}</small></p></div>;
        })}
      </section>

      <section className="section shop-section">
        <div className="section-heading">
          <div>
            <span className="eyebrow">The considered edit / 001</span>
            <h2>Good things.<br /><em>Good people.</em></h2>
          </div>
          <div className="heading-aside">
            <p>Everyday essentials, meaningful objects, and small reminders of the people who matter most.</p>
            <Link href="/shop" className="text-link">Shop all products <ArrowRight size={15} /></Link>
          </div>
        </div>
        <div className="product-toolbar">
          <div className="product-count">A few things we love <span>{String(featured.length).padStart(2, "0")} featured</span></div>
          <Link href="/shop" className="filter-link">Explore all <ArrowUpRight size={15} /></Link>
        </div>
        <div className="product-grid">
          {featured.slice(0, 4).map((p, i) => (
            <CatalogCard key={p.id} p={p} index={i} />
          ))}
        </div>
      </section>

      <section className="editorial">
        <div className="editorial-image">
          <div className="editorial-image-overlay" />
          <div className="image-label">THE UNSAID SIGNATURE <span>— 01 / 03</span></div>
          <div className="editorial-quote">For all the things<br />you <em>never quite say.</em></div>
        </div>
        <div className="editorial-content">
          <span className="eyebrow">A little more personal</span>
          <h2>Say it without<br />saying <em>everything.</em></h2>
          <p>Some people just know. Others deserve a reminder. Our signature line turns the words that stay with us into pieces you can wear, share, and keep close.</p>
          <Link className="button button-dark" href="/signature">Discover the signature <ArrowRight size={16} /></Link>
          <div className="editorial-bottom"><span>01</span><i /><span>Thoughtfully made for connection</span></div>
        </div>
      </section>

      <section className="section department-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">Find your kind of something</span>
            <h2>Shop by <em>department.</em></h2>
          </div>
          <Link href="/departments" className="text-link">View all departments <ArrowRight size={15} /></Link>
        </div>
        <div className="department-grid">
          {departments.map((d, i) => (
            <Link
              key={d.slug}
              className={`department-card dept-${i === 0 ? "men" : i === 1 ? "home" : "gifts"}`}
              href={`/shop/${d.slug}`}
            >
              <div className="dept-photo" />
              <span className="dept-number">{d.number}</span>
              <div className="dept-bottom">
                <h3>{d.title}{d.em && <em>{d.em}</em>}</h3>
                <span className="round-arrow"><ArrowUpRight size={18} /></span>
              </div>
              <p>{d.description}</p>
            </Link>
          ))}
        </div>
      </section>

      <section className="relationship-band">
        <RelationshipArt />
        <div className="relationship-copy">
          <span className="eyebrow">Our world is people</span>
          <h2>Every relationship<br />has its own <em>language.</em></h2>
          <p>Kin Keeper. Work Bestie. Chosen family. The ones who make the hard days lighter and the good days better. Find the words that feel like yours.</p>
          <Link className="button button-dark" href="/relationships">Find your people <ArrowRight size={16} /></Link>
          <div className="relationship-meta">
            <span>Relationships, celebrated</span>
            <span>EST. WITH LOVE&nbsp; / &nbsp;UNSAID</span>
          </div>
        </div>
      </section>

      <section className="section collection-section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">The feeling behind the gift</span>
            <h2>Made for <em>your people.</em></h2>
          </div>
          <p className="section-description">Shop by the connection, not the calendar.</p>
        </div>
        <div className="collection-grid">
          {collections.slice(0, 3).map((c, i) => (
            <Link
              key={c.slug}
              href={`/collections/${c.slug}`}
              className="collection-card"
            >
              <div className={`collection-photo collection-${i === 0 ? "one" : i === 1 ? "two" : "three"}`} />
              <span className="collection-label">{c.label}</span>
              <div className="collection-title">
                <h3>{c.title}</h3>
                <ArrowUpRight size={18} />
              </div>
            </Link>
          ))}
        </div>
      </section>

      <section className="quote-section">
        <div className="quote-left">
          <span className="quote-mark">&ldquo;</span>
          <p>Connection isn&apos;t always a grand gesture.<br />Sometimes it&apos;s a <em>small thing, said well.</em></p>
          <span className="quote-attribution">THE UNSAID POINT OF VIEW</span>
          <div className="quote-decoration"><span>u.</span><i /><span>MEAN MORE</span></div>
        </div>
        <div className="quote-right">
          <div className="section-head">
            <div>
              <div className="eyebrow">Shop by relationship</div>
              <h2>For the people who are your people.</h2>
            </div>
            <p className="section-intro">Every connection has its own language. Explore a point of view made for the people who show up, stay close, and make a difference.</p>
          </div>
          <div className="relationship-grid">
            <Link className="relationship" href="/relationships/kin-keeper"><div className="rel-icon">✳</div><strong>Kin Keeper</strong><span>For the heart of it ↗</span><i className="rel-blob" /></Link>
            <Link className="relationship" href="/relationships/work-bestie"><div className="rel-icon">✦</div><strong>Work Bestie</strong><span>Better, together ↗</span><i className="rel-blob" /></Link>
            <Link className="relationship" href="/relationships/chosen-family"><div className="rel-icon">♡</div><strong>Chosen Family</strong><span>Love is who you choose ↗</span><i className="rel-blob" /></Link>
            <Link className="relationship" href="/relationships/mentor"><div className="rel-icon">✧</div><strong>Mentor</strong><span>For the ones who guide ↗</span><i className="rel-blob" /></Link>
            <Link className="relationship" href="/relationships"><div className="rel-icon">∞</div><strong>Ride or Die</strong><span>Always in your corner ↗</span><i className="rel-blob" /></Link>
          </div>
        </div>
      </section>

      {/* Video feature: Made for your people. Above-footer fixture with the
          uploaded video as background. DO NOT change the styling here — it
          was fixed per user feedback (purple-to-pink gradient, no blue,
          light white overlay over the video). */}
      <section className="video-feature" aria-label="Made for your people">
        <video autoPlay muted loop playsInline>
          <source src="/made-for-your-people.mp4" type="video/mp4" />
        </video>
        <div className="video-band" />
        <div className="video-frame" />
        <div className="video-type">Made for<br /><span>your people.</span><small>UNSAID · THOUGHTFUL BY DESIGN</small></div>
        <span className="video-side-label">Every bond · Every chapter · Every day</span>
        <span className="video-index">02 / 04</span>
        <span className="video-caption">MADE FOR YOUR PEOPLE</span>
      </section>
    </main>
  );
}

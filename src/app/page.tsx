import Link from "next/link";
import {
  ArrowRight, ArrowUpRight, Gift, Heart, ShieldCheck, Truck,
} from "lucide-react";
import { products, departments, collections } from "@/lib/catalog";
import { ProductCard } from "@/components/product-card";
import { Newsletter } from "@/components/newsletter";
import { RelationshipArt } from "@/components/relationship-art";

// Home page — content sections only. Site chrome (announcement bar, header,
// mega menu, quick-add modal, search overlay, mobile drawer, footer) lives in
// SiteShell, which is mounted in the root layout.
export default function Home() {
  return (
    <main>
      <section className="hero">
        <div className="hero-image" />
        <div className="hero-shade" />
        <div className="hero-copy">
          <div className="eyebrow light">
            <span className="eyebrow-line" /> A new language for connection
          </div>
          <h1>Some things<br />are better <em>felt.</em></h1>
          <p>Wear it. Give it. Keep it close. Thoughtful pieces for the people who make your world.</p>
          <div className="hero-ctas">
            <Link className="button button-light" href="/shop">Shop the collection <ArrowRight size={16} /></Link>
            <Link className="hero-secondary" href="/our-world">Discover our world <ArrowUpRight size={15} /></Link>
          </div>
          <div className="hero-note">
            <span className="note-star">✳</span>
            <span>Designed for real life.<br /><b>Made to mean more.</b></span>
          </div>
        </div>
        <div className="hero-index"><span>01</span><i /><span>04</span></div>
      </section>

      <section className="trust-strip">
        <div><span className="trust-icon"><Truck size={19} /></span><p><b>Complimentary shipping</b><small>On orders $75 and over</small></p></div>
        <div><span className="trust-icon"><ShieldCheck size={19} /></span><p><b>Considered quality</b><small>Made for everyday living</small></p></div>
        <div><span className="trust-icon"><Gift size={19} /></span><p><b>Gift-ready by design</b><small>Meaningful, from the start</small></p></div>
        <div><span className="trust-icon"><Heart size={19} /></span><p><b>Made around connection</b><small>Because people are the point</small></p></div>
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
          <div className="product-count">A few things we love <span>08 products</span></div>
          <Link href="/shop" className="filter-link">Explore all <ArrowUpRight size={15} /></Link>
        </div>
        <div className="product-grid">
          {products.slice(0, 4).map((p, i) => (
            <ProductCard key={p.id} p={p} index={i} />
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
          <div className="relationships">
            <Link className="relationship" href="/relationships/kin-keeper"><span className="rel-number">01 / CONNECTION</span><strong>Kin Keeper</strong><span className="rel-bottom">For the heart of the family <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/work-bestie"><span className="rel-number">02 / CONNECTION</span><strong>Work Bestie</strong><span className="rel-bottom">Better, together <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/chosen-family"><span className="rel-number">03 / CONNECTION</span><strong>Chosen Family</strong><span className="rel-bottom">Family by choice <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/caregiver"><span className="rel-number">04 / CONNECTION</span><strong>Caregiver</strong><span className="rel-bottom">For the ones who care <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/mentor"><span className="rel-number">05 / CONNECTION</span><strong>Mentor</strong><span className="rel-bottom">For the ones who guide <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/godparent"><span className="rel-number">06 / CONNECTION</span><strong>Godparent</strong><span className="rel-bottom">A bond all your own <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/sister-friend"><span className="rel-number">07 / CONNECTION</span><strong>Sister-Friend</strong><span className="rel-bottom">Chosen and cherished <b className="rel-arrow">&#8599;</b></span></Link>
            <Link className="relationship" href="/relationships/ride-or-die"><span className="rel-number">08 / CONNECTION</span><strong>Ride or Die</strong><span className="rel-bottom">Always in your corner <b className="rel-arrow">&#8599;</b></span></Link>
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

      <Newsletter />
    </main>
  );
}

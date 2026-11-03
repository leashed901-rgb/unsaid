import Link from "next/link";
import { Suspense } from "react";
import type { Metadata } from "next";
import { Mail, MessageCircle } from "lucide-react";
import { helpArticles } from "@/lib/catalog";
import { faqEntries, faqCategories } from "@/lib/faq";
import { brandFaq } from "@/lib/brand-pages";
import { CustomerSupport } from "@/components/site/customer-support";

export async function generateMetadata(): Promise<Metadata> {
  return { title: "FAQ & Help — UnSaid" };
}

// /help/faq — the single help surface. Full-bleed (no BrandPage wrapper):
// the brand FAQ, the operational FAQ entries grouped by category, and the
// long-form help articles (shipping, returns, terms, privacy, etc.) all
// on one page. /help and /help/[slug] redirect here.
export default function FaqPage() {
  const byCategory = faqCategories.map((cat) => ({
    category: cat,
    entries: faqEntries.filter((e) => e.category === cat),
  }));

  const articles = helpArticles.filter(
    (a) => a.slug !== "faq" && a.slug !== "contact-us",
  );

  return (
    <main className="faq-main">
      <section className="faq-hero">
        <div className="faq-hero-inner">
          <span className="eyebrow">Help &amp; care</span>
          <h1>
            How can we <em>help?</em>
          </h1>
          <p>
            Plain answers about ordering, shipping, returns, designing, and
            everything else. If you can&rsquo;t find yours, a real person is one
            message away — we reply within one business day.
          </p>
        </div>
      </section>

      {/* The signed-in customer's support home: their conversations with
          the desk, opened on the ?ticket= ref when one arrives. Renders
          nothing for signed-out visitors. (This component shipped with
          the Support Desk build but was never mounted — the 2026-11-03
          verification run found customers landing here with no way to
          reach their thread.) */}
      <section className="faq-section" style={{ paddingTop: 0, paddingBottom: 0 }}>
        <Suspense fallback={null}>
          <CustomerSupport />
        </Suspense>
      </section>

      <section className="faq-section">
        <div className="faq-section-head">
          <span className="eyebrow">EXPLORE THE DETAILS</span>
          <h2>The basics</h2>
        </div>
        <div className="brand-faq-list">
          {brandFaq.map((item) => (
            <details className="brand-faq" key={item.q}>
              <summary>
                <span>{item.q}</span>
                <b aria-hidden="true">+</b>
              </summary>
              <p>{item.a}</p>
            </details>
          ))}
        </div>
      </section>

      {byCategory.map((group) => (
        <section className="faq-section" key={group.category}>
          <div className="faq-section-head">
            <span className="eyebrow">{group.category}</span>
          </div>
          <div className="brand-faq-list">
            {group.entries.map((entry) => (
              <details className="brand-faq" key={entry.question}>
                <summary>
                  <span>{entry.question}</span>
                  <b aria-hidden="true">+</b>
                </summary>
                <div>
                  {entry.answer.map((para, i) => (
                    <p key={i}>{para}</p>
                  ))}
                </div>
              </details>
            ))}
          </div>
        </section>
      ))}

      <section className="faq-section">
        <div className="faq-section-head">
          <span className="eyebrow">Guides &amp; policies</span>
          <h2>The full guides</h2>
        </div>
        <div className="brand-faq-list">
          {articles.map((article) => (
            <details className="brand-faq" key={article.slug} id={article.slug}>
              <summary>
                <span>{article.title}</span>
                <b aria-hidden="true">+</b>
              </summary>
              <div>
                {article.answer.map((para, i) => (
                  <p key={i}>{para}</p>
                ))}
              </div>
            </details>
          ))}
        </div>
      </section>

      <section className="faq-contact-band">
        <div>
          <span className="help-contact-icon"><Mail size={18} /></span>
          <p>
            <b>Email &amp; messages</b>
            <small>
              Reach us any time through the{" "}
              <Link href="/help/contact-us">contact page</Link> — order number
              handy, if you have one.
            </small>
          </p>
        </div>
        <div>
          <span className="help-contact-icon"><MessageCircle size={18} /></span>
          <p>
            <b>We reply fast</b>
            <small>Within one business day, usually faster.</small>
          </p>
        </div>
      </section>
    </main>
  );
}

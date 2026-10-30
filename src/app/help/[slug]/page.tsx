import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { ArrowLeft, ArrowRight } from "lucide-react";
import { ContactForm } from "@/components/contact-form";
import { helpArticles, findHelpArticle } from "@/lib/catalog";
import { faqCategories, faqEntries } from "@/lib/faq";

export function generateStaticParams() {
  return helpArticles.map((a) => ({ slug: a.slug }));
}

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const article = findHelpArticle(slug);
  if (!article) return { title: "Help & care — UnSaid" };
  return { title: `${article.title} — UnSaid Help` };
}

// /help/[slug] — the same simple point-and-card language as /help:
// a small heading, the answer in plain paragraphs, a way back.
// The FAQ slug renders the full question list, grouped by topic,
// each question on its own card.
export default async function HelpArticlePage({ params }: Props) {
  const { slug } = await params;
  const article = findHelpArticle(slug);
  if (!article) notFound();

  if (slug === "faq") {
    return (
      <main className="help-main">
        <p className="help-back">
          <Link href="/help">
            <ArrowLeft size={14} /> All help
          </Link>
        </p>
        <div className="help-head">
          <span className="eyebrow">Help &amp; care / FAQ</span>
          <h1>
            Questions, <em>answered.</em>
          </h1>
          <p>
            The things people ask us most — ordering, shipping, returns, designing, and your
            account. Still stuck? <Link href="/help/contact-us">Contact us</Link> and a real person
            will reply within one business day.
          </p>
        </div>

        {faqCategories.map((category) => {
          const entries = faqEntries.filter((e) => e.category === category);
          if (!entries.length) return null;
          return (
            <section key={category}>
              <h2 className="help-section-title">{category}</h2>
              <div className="help-grid">
                {entries.map((entry) => (
                  <div key={entry.question} className="help-card help-card-static">
                    <span className="help-card-question">{entry.question}</span>
                    {entry.answer.map((para, i) => (
                      <span key={i} className="help-card-answer">
                        {para}
                      </span>
                    ))}
                  </div>
                ))}
              </div>
            </section>
          );
        })}
      </main>
    );
  }

  return (
    <main className="help-main">
      <p className="help-back">
        <Link href="/help">
          <ArrowLeft size={14} /> All help
        </Link>
      </p>
      <div className="help-head">
        <span className="eyebrow">Help &amp; care / {article.title}</span>
        <h1>{article.question}</h1>
      </div>
      <div className="help-article-body">
        {article.answer.map((para, i) => (
          <p key={i}>{para}</p>
        ))}
        {slug === "contact-us" ? (
          <ContactForm />
        ) : (
          <p className="help-more-row" style={{ marginTop: 34 }}>
            <Link className="button button-dark" href="/shop">
              Continue shopping <ArrowRight size={16} />
            </Link>
          </p>
        )}
      </div>
    </main>
  );
}

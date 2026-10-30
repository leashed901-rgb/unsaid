import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { ArrowRight } from "lucide-react";
import { PageHero } from "@/components/page-hero";
import { ContactForm } from "@/components/contact-form";
import { helpArticles, findHelpArticle } from "@/lib/catalog";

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

export default async function HelpArticlePage({ params }: Props) {
  const { slug } = await params;
  const article = findHelpArticle(slug);
  if (!article) notFound();

  return (
    <main>
      <PageHero
        eyebrow="Help & care"
        title={article.title}
        subtitle={article.question}
        ctaLabel="Back to help"
        ctaHref="/help"
      />

      <section className="section">
        <div className="section-heading compact">
          <div>
            <span className="eyebrow">Help & care / {article.title}</span>
            <h2>{article.question}</h2>
          </div>
          <Link href="/help" className="text-link">All help articles <ArrowRight size={15} /></Link>
        </div>

        <div className="editorial-content" style={{ padding: "0", maxWidth: 620 }}>
          {article.answer.map((para, i) => (
            <p
              key={i}
              style={{
                fontSize: "14px",
                lineHeight: 1.95,
                color: "#706b77",
                margin: "0 0 18px",
              }}
            >
              {para}
            </p>
          ))}
          {slug === "contact-us" ? (
            <ContactForm />
          ) : (
            <Link className="button button-dark" href="/shop">Continue shopping <ArrowRight size={16} /></Link>
          )}
        </div>
      </section>
    </main>
  );
}

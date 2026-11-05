import Link from "next/link";
import { Suspense } from "react";
import { CustomerSupport } from "@/components/site/customer-support";
import { ArrowRight, ArrowUpRight, Mail, MessageCircle } from "lucide-react";
import { helpArticles } from "@/lib/catalog";
import { faqEntries } from "@/lib/faq";
import { legalDocs } from "@/lib/legal-documents";

export const metadata = { title: "Help & care — UnSaid" };

// /help — deliberately simple: a page of plain cards, the way a good
// help page should be. Topic cards lead to short guides; the most
// common questions are answered on cards right here, with the full
// list on /help/faq. No hero, no fanfare.
export default function HelpPage() {
  const quickAnswers = faqEntries.slice(0, 6);

  return (
    <main className="help-main">
      <div className="help-head">
        <span className="eyebrow">Help &amp; care</span>
        <h1>
          How can we <em>help?</em>
        </h1>
        <p>
          Plain answers about ordering, shipping, returns, and designing. If you can&rsquo;t find
          yours, a real person is one message away — we reply within one business day.
        </p>
      </div>

      <Suspense fallback={null}>
        <CustomerSupport />
      </Suspense>

      <h2 className="help-section-title">Guides</h2>
      <div className="help-grid">
        {helpArticles.map((article) => (
          <Link key={article.slug} href={`/help/${article.slug}`} className="help-card">
            <span className="help-card-kicker">{article.title}</span>
            <span className="help-card-question">{article.question}</span>
            <span className="help-card-teaser">{article.answer[0]}</span>
            <span className="help-card-more">
              Read <ArrowRight size={14} />
            </span>
          </Link>
        ))}
      </div>

      <h2 className="help-section-title">Quick answers</h2>
      <div className="help-grid">
        {quickAnswers.map((entry) => (
          <div key={entry.question} className="help-card help-card-static">
            <span className="help-card-kicker">{entry.category}</span>
            <span className="help-card-question">{entry.question}</span>
            <span className="help-card-teaser">{entry.answer[0]}</span>
          </div>
        ))}
      </div>
      <p className="help-more-row">
        <Link href="/help/faq" className="text-link">
          See every question &amp; answer <ArrowUpRight size={15} />
        </Link>
      </p>

      <h2 className="help-section-title">Policies &amp; documents</h2>
      <div className="help-grid">
        {legalDocs.map((doc) => (
          <Link key={doc.slug} href={`/legal/${doc.slug}`} className="help-card">
            <span className="help-card-kicker">Policy &amp; documents</span>
            <span className="help-card-question">{doc.title}</span>
            <span className="help-card-teaser">{doc.summary}</span>
            <span className="help-card-more">
              Read <ArrowRight size={14} />
            </span>
          </Link>
        ))}
      </div>

      <div className="help-contact-band">
        <div>
          <span className="help-contact-icon"><Mail size={18} /></span>
          <p>
            <b>Email &amp; messages</b>
            <small>
              Reach us any time through the <Link href="/help/contact-us">contact page</Link> — order
              number handy, if you have one.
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
      </div>
    </main>
  );
}
